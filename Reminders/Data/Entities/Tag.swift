//
//  Tag.swift
//  Reminders
//
//  Created by Максим Грищенков on 05.08.2025.
//
import SwiftData
import SwiftUI
import UIKit

@Model
class Tag {
    var title: String
    var colorHex: String
    @MainActor var color: Color {
        get {
            Color(hex: colorHex) ?? .blue
        }
        set {
            colorHex = newValue.hexString
        }
    }
    @Relationship var reminders: [Reminder]

    @MainActor
    init(
        title: String,
        colorHex: String = Color.blue.hexString,
        reminders: [Reminder] = []
        

    ) {
        self.title = title
        self.colorHex = colorHex
        self.reminders = reminders
    }
}
