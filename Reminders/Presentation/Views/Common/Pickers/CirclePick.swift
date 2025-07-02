//
//  CirclePick.swift
//  Reminders
//
//  Created by Максим Грищенков on 20.08.2025.
//

import SwiftUI

extension Color {
    func adjust(hue: CGFloat = 0, saturation: CGFloat = 0, brightness: CGFloat = 0, opacity: CGFloat = 1) -> Color {
        let color = UIColor(self)
        var currentHue: CGFloat = 0
        var currentSaturation: CGFloat = 0
        var currentBrigthness: CGFloat = 0
        var currentOpacity: CGFloat = 0
        
        if color.getHue(&currentHue, saturation: &currentSaturation, brightness: &currentBrigthness, alpha: &currentOpacity) {
            return Color(hue: currentHue + hue, saturation: currentSaturation + saturation, brightness: currentBrigthness + brightness, opacity: currentOpacity + opacity)
        }
        return self
    }
}

import SwiftUI

struct CirclePick: View {
    let item: Color
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Circle()
            .fill(item)
            .frame(width: 40, height: 40)
            .padding(5)
            .overlay {
                if isSelected {
                    Circle()
                        .stroke(Color.gray.opacity(0.7) , lineWidth: 3)
                }
            }
            .onTapGesture(perform: action)
        
    }
}

#Preview {
    VStack {
        CirclePick(item: .red, isSelected: true, action: {})
        CirclePick(item: .red, isSelected: false, action: {})
    }
}
