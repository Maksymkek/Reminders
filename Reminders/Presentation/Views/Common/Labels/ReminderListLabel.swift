//
//  Label.swift
//  Reminders
//
//  Created by Максим Грищенков on 05.10.2025.
//

import SwiftUI

struct ReminderListLabel: View {
    let title: String
    let imageName: String
    let color: Color
    var isCircled: Bool = false
    var body: some View {
        let imageSize : CGFloat = isCircled ? 16 : 18
        Label {
            Text(title).padding(.leading, 2)
        } icon: {
            ZStack {
                RoundedRectangle(cornerRadius: isCircled ? 30 : 8 )
                    .fill(color)
                    .frame(width: 30, height: 30)
                Image(systemName: imageName)
                    .resizable()
                    .scaledToFit()
                    .frame(width: imageSize, height: imageSize)
                    .foregroundColor(.white)
            }
        }
    }
}

#Preview {
    ReminderListLabel(title: "Work", imageName: "briefcase.fill", color: .blue)
    ReminderListLabel(
        title: "Work",
        imageName: "book.fill",
        color: .blue,
        isCircled: true
    )
    ReminderListLabel(
        title: "Work",
        imageName: "list.bullet",
        color: .blue,
        isCircled: true
    )
}
