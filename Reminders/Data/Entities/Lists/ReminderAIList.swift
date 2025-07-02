//
//  ReminderAIList.swift
//  Reminders
//
//  Created by Максим Грищенков on 22.09.2025.
//

import Foundation
import SwiftData
import SwiftUI

@Model
final class ReminderAIList {
    private var labelData: Data?
     var label: AIListLabel {
        get {
            guard let data = labelData,
                  let rule = DataMapper.mapObjectFromData(data, as: AIListLabel.self)
            else {
                return .chores  // Значение по умолчанию
            }
            return rule
        }
        set {
            labelData =  DataMapper.mapObjectToData(newValue)
        }
    }
    //@Relationship(deleteRule: .nullify)
    var remindersId: [String]
   
    var sortSettings: SortSettings

    @MainActor
    init(
        label: AIListLabel,
        remindersId: [String] = [],
        filterSettings: SortSettings
    ) {

        self.remindersId = remindersId
        self.sortSettings = filterSettings
        self.label = label
    }

    @MainActor static func getDefaultAIList() -> ReminderAIList {
        return ReminderAIList(
            label: .chores,
            filterSettings: SortSettings()
        )
    }
}

extension ReminderAIList: ListProtocol {
    var color: Color {
        .black.opacity(0.7)
    }

    var systemImage: String {
        "apple.intelligence"
    }

    var title: String { label.stringValue }

    var type: ListType { .aiList }

    var predicate: Predicate<Reminder> {
        return #Predicate {
            reminder in remindersId.contains(reminder.calendarItemIdentifier)
        }
    }

    var editFormScreen: FormListScreen {
        return FormListScreen(aiList: self)
    }
    
    var previewRemindersCount: Bool {
        return true
    }
}
