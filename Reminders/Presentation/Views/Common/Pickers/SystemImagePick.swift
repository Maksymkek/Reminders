//
//  SystemImagePick.swift
//  Reminders
//
//  Created by Максим Грищенков on 20.08.2025.
//

import SwiftUI

struct SystemImagePick: View {
    var systemImage: String
    var isSelected: Bool = false
    var action: () -> Void
    private let images = [
        "circle", "square", "triangle", "star", "heart", "bell", "flag", "bolt",
        "leaf", "moon",
    ]

    var body: some View {
        Circle()
            .fill(Color.gray.tertiary)
            .frame(width: 40, height: 40)
            .overlay(
                Image(systemName: systemImage)
                    .resizable()
                    .fontWeight(.semibold).foregroundStyle(.secondary)
                    .aspectRatio(contentMode: .fit)
                    .padding(8)
            ).padding(5)
            .overlay{
                if isSelected {
                    Circle().stroke(Color.gray.opacity(0.5), lineWidth: 3)
                }
            }.onTapGesture (perform: action)
            
    }

}

#Preview {
    SystemImagePick(systemImage: "star.fill", isSelected: true,action: {})
    SystemImagePick(systemImage: "heart", action: {})
}
