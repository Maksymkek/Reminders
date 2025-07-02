//
//  ListLabel.swift
//  Reminders
//
//  Created by Максим Грищенков on 08.11.2025.
//

import SwiftUI

struct ListLabel: View {
    let title: String
    let systemImageName: String
    var body: some View {
        Label {
            Text(title)
        } icon: {
            Image(systemName: systemImageName).font(.footnote)
                .foregroundColor(.secondary)
        }
    }
}

#Preview {
    ListLabel(title: "Groceries", systemImageName: "repeat")
}
