//
//  UIColorExtension.swift
//  Reminders
//
//  Created by Максим Грищенков on 04.08.2025.
//

import SwiftUI

#if canImport(UIKit)
import UIKit
private typealias PlatformColor = UIColor
#elseif canImport(AppKit)
import AppKit
private typealias PlatformColor = NSColor
#endif

extension Color {
    nonisolated var hexString: String {
        let uiColor = UIColor(self)
        

        var red: CGFloat = 0
        var green: CGFloat = 0
        var blue: CGFloat = 0
        var alpha: CGFloat = 0
        
        uiColor.getRed(&red, green: &green, blue: &blue, alpha: &alpha)

        let r = Int(round(red * 255))
        let g = Int(round(green * 255))
        let b = Int(round(blue * 255))
       // print("Color: \(r), \(g), \(b)")
        return String(format: "#%02X%02X%02X", r, g, b)
    }

    nonisolated init?(hex: String) {
        var hexSanitized = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        hexSanitized = hexSanitized.replacingOccurrences(of: "#", with: "")

        var rgb: UInt64 = 0
        guard Scanner(string: hexSanitized).scanHexInt64(&rgb) else {
            return nil
        }

        let r = Double((rgb & 0xFF0000) >> 16) / 255.0
        let g = Double((rgb & 0x00FF00) >> 8) / 255.0
        let b = Double(rgb & 0x0000FF) / 255.0

        self.init(.sRGB, red: r, green: g, blue: b, opacity: 1)
    }
    
    public static func adjustedIfTooDark(_ color: Color, thresholdLuminance: Double = 0.2, lightenBy: Double = 0.4) -> Color {
        let lighten = clamp01(lightenBy)
        let (r, g, b, a) = rgbaComponents(of: color)
        let colorLum = luminance(r: r, g: g, b: b)
        guard colorLum < thresholdLuminance else { return color }
        let nr = blendTowardWhite(r, amount: lighten)
        let ng = blendTowardWhite(g, amount: lighten)
        let nb = blendTowardWhite(b, amount: lighten)
        return Color(.sRGB, red: nr, green: ng, blue: nb, opacity: a)
    }
    
    public func ensuredReadable(thresholdLuminance: Double = 0.2, lightenBy: Double = 0.4) -> Color {
        return Color.adjustedIfTooDark(self, thresholdLuminance: thresholdLuminance, lightenBy: lightenBy)
    }
    
}

private func clamp01(_ x: Double) -> Double { min(1.0, max(0.0, x)) }

private func luminance(r: Double, g: Double, b: Double) -> Double {
    return 0.299 * r + 0.587 * g + 0.114 * b
}

private func blendTowardWhite(_ v: Double, amount: Double) -> Double {
    return clamp01(v + (1.0 - v) * amount)
}

private func rgbaComponents(of color: Color) -> (Double, Double, Double, Double) {
    #if canImport(UIKit)
    let ui = PlatformColor(color)
    var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
    if ui.getRed(&r, green: &g, blue: &b, alpha: &a) {
        return (Double(r), Double(g), Double(b), Double(a))
    }
    if let conv = ui.cgColor.converted(to: CGColorSpace(name: CGColorSpace.sRGB)!, intent: .defaultIntent, options: nil),
       let comps = conv.components, comps.count >= 3 {
        let r = Double(comps[0])
        let g = Double(comps[1])
        let b = Double(comps[2])
        let a = comps.count >= 4 ? Double(comps[3]) : 1.0
        return (r, g, b, a)
    }
    return (0, 0, 0, 1)
    #elseif canImport(AppKit)
    let ns = PlatformColor(color)
    let srgb = ns.usingColorSpace(.sRGB) ?? ns
    var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
    srgb.getRed(&r, green: &g, blue: &b, alpha: &a)
    return (Double(r), Double(g), Double(b), Double(a))
    #else
    return (0, 0, 0, 1)
    #endif
}
