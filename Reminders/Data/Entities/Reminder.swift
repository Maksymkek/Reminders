internal import EventKit
//
//  ReminderModel.swift
//  Reminders
//
//  Created by Максим Грищенков on 26.07.2025.
//
import Foundation
import SwiftData

@Model
final class Reminder {
    var calendarItemIdentifier: String
    var title: String
    var dueDate: Date?
    var dueHour: Int?
    var isCompleted: Bool
    var creationDate: Date
    var lastModifiedDate: Date?
    var calendarIdentifier: String
    @Relationship var tags: [Tag] 
    @Transient var ekReminder: EKReminder? = nil

    init(
        ekIdentifier: String = "",
        listIdentifier: String,
        tags: [Tag] = [],
        ekReminder: EKReminder? = nil,
        lastModifiedDate: Date? = nil,

    ) {
        self.calendarItemIdentifier = ekIdentifier
        self.tags = tags
        self.ekReminder = ekReminder
        self.title = ekReminder?.title ?? ""
        let dateComponents = ekReminder?.dueDateComponents
        self.dueDate = dateComponents?.date
        self.dueHour = dateComponents?.hour
        self.isCompleted = ekReminder?.isCompleted ?? false
        self.creationDate = ekReminder?.creationDate ?? Date()
        self.calendarIdentifier = listIdentifier
        self.lastModifiedDate = lastModifiedDate
    }

    @MainActor static func getDefaultReminder() -> Reminder {
        return Reminder(
            ekIdentifier: "",
            listIdentifier: "",
            tags: [],
            ekReminder: nil
        )
    }
}
