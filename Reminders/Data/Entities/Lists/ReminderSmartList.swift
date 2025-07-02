//
//  SmartFilters.swift
//  Reminders
//
//  Created by Максим Грищенков on 05.08.2025.
//

import Foundation
import SwiftData
import SwiftUI

@Model
final class ReminderSmartList {

    var title: String
    var systemImage: String
    var colorHex: String

    @MainActor var color: Color {
        get {
            Color(hex: colorHex) ?? .blue
        }
        set {
            colorHex = newValue.hexString
        }
    }

    var sortSettings: SortSettings
    private var queriesData: [Data]
    @MainActor
    var queries: [FilterQuery] {
        get {
            let array: [FilterQuery] = queriesData.compactMap({
                data in
                DataMapper.mapObjectFromData(data, as: FilterQuery.self)
            })
            return array
        }
        set {
            queriesData = newValue.compactMap { query in
                DataMapper.mapObjectToData(query)
            }
        }
    }
    private var matchingRuleData: Data?

    var matchingRule: MatchingRule {
        get {
            guard let data = matchingRuleData,
                let rule = DataMapper.mapObjectFromData(
                    data,
                    as: MatchingRule.self
                )
            else {
                return .any  // Значение по умолчанию
            }
            return rule
        }
        set {
            matchingRuleData = DataMapper.mapObjectToData(newValue)
        }
    }

    @MainActor
    init(
        title: String,
        systemImage: String,
        colorHex: String,
        filterSettings: SortSettings,
        queries: [FilterQuery] = [],
        matchingRule: MatchingRule = .all,
    ) {
        self.title = title
        self.systemImage = systemImage
        self.colorHex = colorHex
        self.sortSettings = filterSettings
        self.queriesData = queries.compactMap({ query in
            DataMapper.mapObjectToData(query)
        })
        self.matchingRuleData = DataMapper.mapObjectToData(matchingRule)
    }

    @MainActor
    static func getDefaultSmartList() -> ReminderSmartList {
        return ReminderSmartList(
            title: "New Smart List",
            systemImage: "list.bullet",
            colorHex: "#007AFF",
            filterSettings: SortSettings()
        )
    }

}

extension ReminderSmartList: ListProtocol {
    var type: ListType { .smartList }

    var predicate: Predicate<Reminder> {
        return FilterQuery.buildPredicate(from: self) ?? #Predicate { _ in true
        }
    }

    var editFormScreen: FormListScreen {
        return FormListScreen(smartList: self)
    }

    var previewRemindersCount: Bool {
        var res: Bool = true

        for query in self.queries {
            switch query {

            case .special(let rule):
                do {
                    switch rule {
                    case .completed:
                        do {
                            res = false
                        }
                    }
                }
            default: do {}
            }
        }
        return res
    }
}

func getStandartSmartReminderList() -> [ReminderSmartList] {
    // Умный список "Сегодня"
    let todayFilterSettings = SortSettings(
        showCompleted: false,
        showOverdue: true,
        sortBy: .dueDate,
        sortOrder: .normal
    )
    let todaySmartList = ReminderSmartList(
        title: "Today",
        systemImage: "calendar",
        colorHex: "#007AFF",
        filterSettings: todayFilterSettings,
        queries: [
            .date(.today)
        ],
        matchingRule: .all
    )

    // Умный список "Важные"
    let importantFilterSettings = SortSettings(
        showCompleted: false,
        showOverdue: true,
        sortBy: .dueDate,
        sortOrder: .normal
    )
    let importantSmartList = ReminderSmartList(
        title: "Scheduled",
        systemImage: "calendar",
        colorHex: "#FF3B30",
        filterSettings: importantFilterSettings,
        queries: [],
        matchingRule: .any
    )

    // Умный список "Без времени"
    let allListsFilterSettings = SortSettings(
        showCompleted: false,
        showOverdue: false,
        sortBy: .dueDate,
        sortOrder: .normal
    )
    let allListsSmartList = ReminderSmartList(
        title: "All",
        systemImage: "tray.fill",
        colorHex: "#222222",
        filterSettings: allListsFilterSettings,
        queries: [],
        matchingRule: .all
    )

    // Умный список "Рабочие задачи"
    let taggedFilterSettings = SortSettings(
        showCompleted: false,
        showOverdue: true,
        sortBy: .dueDate,
        sortOrder: .normal
    )
    let taggedSmartList = ReminderSmartList(
        title: "Tagged",
        systemImage: "tag.fill",
        colorHex: "#34C759",
        filterSettings: taggedFilterSettings,
        queries: [
            .tags(.anyTag)
        ],
        matchingRule: .any
    )
    let completedFilterSettings = SortSettings(
        showCompleted: false,
        showOverdue: true,
        sortBy: .dueDate,
        sortOrder: .normal
    )
    let completedSmartList = ReminderSmartList(
        title: "Completed",
        systemImage: "checkmark",
        colorHex: "#838B91",
        filterSettings: completedFilterSettings,
        queries: [
            .special(.completed)
        ],
        matchingRule: .any
    )

    return [
        todaySmartList,
        importantSmartList,
        allListsSmartList,
        taggedSmartList,
        completedSmartList,
    ]
}

enum MatchingRule: String, Codable, CaseIterable, Identifiable {
    case all = "all"
    case any = "any"
    var id: String {
        rawValue
    }
}
