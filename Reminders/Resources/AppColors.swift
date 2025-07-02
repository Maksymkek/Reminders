//
//  Colors.swift
//  Reminders
//
//  Created by Максим Грищенков on 23.07.2025.
//

import Foundation
import SwiftUI

nonisolated class AppColors{
    static let background = Color("Background")
    static let sheetBackground = Color("SheetBackground")
    static let listBackground = Color("ListBackground")
    static let text = Color("TextColor")
    //255, 45, 85
    static let listBlue = Color(hex: "#0088FF")!
    static let listIndigo = Color(hex: "#5856d6")!
    static let localListBlue = Color(red: 0.0, green: 0.478431, blue: 1.0)
   // static listLightBlue =
    static let listPink = Color(hex: "#ff2d55")!
    static let listGreen = Color(hex: "#83d754")!
    static let listGray = Color(red: 0.356863, green: 0.384314, blue: 0.415686)
    static let listBeige = Color(red: 0.85098, green: 0.65098, blue: 0.623529)
    // Converted from CGColor logs provided by user
    static let listAccentPurple = Color(red: 0.796078, green: 0.188235, blue: 0.878431)
    static let listWarmBrown = Color(red: 0.67451, green: 0.498039, blue: 0.368627)
    static let listLightCyan = Color(red: 0.352941, green: 0.784314, blue: 0.980392)
}
