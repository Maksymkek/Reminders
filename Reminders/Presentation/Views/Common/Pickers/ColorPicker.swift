//
//  ColorPick.swift
//  Reminders
//
//  Created by Максим Грищенков on 20.08.2025.
//

import SwiftUI

struct ColorPickerView: View {
    @State private var selectedColor: Color? = nil
    
    let colors: [Color] = [.red, .green, .blue, .orange, .purple]
    
    var body: some View {
        HStack {
            ForEach(colors, id: \.self) { color in
                Circle()
                    .fill(color)
                    .frame(width: 40, height: 40)
                    .overlay(
                        Circle()
                            .stroke(selectedColor == color ? Color.black : Color.clear, lineWidth: 3)
                    )
                    .onTapGesture {
                        selectedColor = color
                    }
            }
        }
        .padding()
    }
}

#Preview {
    ColorPickerView()
}
