//
//  RecurranceRule.swift
//  Reminders
//
//  Created by Максим Грищенков on 02.08.2025.
//

import Foundation
internal import EventKit

enum MonthDaysOFWeek: String, Codable, CaseIterable {
    case monday = "Monday"
    case tuesday = "Tuesday"
    case wednesday = "Wednesday"
    case thursday = "Thursday"
    case friday = "Friday"
    case saturday = "Saturday"
    case sunday = "Sunday"
    case day = "day"
    case weekday = "weekday"
    case weekendDay = "weekend day"
}

enum WeekNumber: Int, Codable, CaseIterable {
    case first = 1
    case second = 2
    case third = 3
    case fourth = 4
    case fifth = 5
    case last = -1
}

enum DaysOfWeek: String, Codable, Identifiable, CaseIterable {
    case monday = "Monday"
    case tuesday = "Tuesday"
    case wednesday = "Wednesday"
    case thursday = "Thursday"
    case friday = "Friday"
    case saturday = "Saturday"
    case sunday = "Sunday"
    case day = "day"
    case weekday = "weekday"
    case weekendDay = "weekend day"
    var id: String { rawValue}
}

enum MonthRecurrencePattern: Codable {
    case each([Int])
    case onThe(WeekNumber, MonthDaysOFWeek)
}

enum PresetsRecurrence : String, CaseIterable{
    case never = "Never"
    case daily = "Daily"
    case weekdays = "Weekdays"
    case weekends = "Weekends"
    case weekly = "Weekly"
    case biweekly = "Biweekly"
    case monthly = "Monthly"
    case every3month = "Every 3 month"
    case every6month = "Every 6 month"
    case yearly = "Yearly"
    case custom = "Custom"
    
    func EKValue(_ end: EKRecurrenceEnd?) -> EKRecurrenceRule? {
        switch self {
        case .never:
             return nil
        case .daily:
             return EKRecurrenceRule(recurrenceWith: .daily, interval: 1, end: end)
        case .weekdays:
            return EKRecurrenceRule.init(recurrenceWith: .weekly, interval: 1, daysOfTheWeek: DaysOfWeek.weekday.toEKDaysOfWeek(nil), daysOfTheMonth: nil, monthsOfTheYear: nil, weeksOfTheYear: nil, daysOfTheYear: nil, setPositions: nil, end: end)
        case .weekends:
            return EKRecurrenceRule.init(
                recurrenceWith: .weekly,
                interval: 1,
                daysOfTheWeek: DaysOfWeek.weekendDay.toEKDaysOfWeek(nil),
                daysOfTheMonth: nil,
                monthsOfTheYear: nil,
                weeksOfTheYear: nil,
                daysOfTheYear: nil,
                setPositions: nil,
                end: end
            )
        case .weekly:
            return EKRecurrenceRule(
                recurrenceWith: .weekly,
                interval: 1,
                end: end
            )
        case .biweekly:
            return EKRecurrenceRule(
                recurrenceWith: .weekly,
                interval: 2,
                end: end
            )
        case .monthly:
            return EKRecurrenceRule(
                recurrenceWith: .monthly,
                interval: 1,
                end: end
            )
        case .every3month:
            return EKRecurrenceRule(
                recurrenceWith: .monthly,
                interval: 3,
                end: end
            )
        case .every6month:
            return EKRecurrenceRule(
                recurrenceWith: .monthly,
                interval: 6,
                end: end
            )
        case .yearly:
            return EKRecurrenceRule(
                recurrenceWith: .yearly,
                interval: 1,
                end: end
            )
        case .custom:
            return EKRecurrenceRule(recurrenceWith: .daily, interval: 1, end: end)
        }
    }
    
    static func fromEKValue(recurrenceRule: EKRecurrenceRule ) -> PresetsRecurrence{
        var selectedPreset: PresetsRecurrence = .custom
        for preset in  PresetsRecurrence.allCases {
            let presetRule: EKRecurrenceRule? = preset.EKValue(recurrenceRule.recurrenceEnd)
            if presetRule?.isEqual(to: recurrenceRule) ?? false{
                selectedPreset = preset
                break
            }
        }
        return selectedPreset
    }
}

enum PresetCustomReference: String, CaseIterable {
    case daily = "Daily"
    case weekly = "Weekly"
    case monthly = "Monthly"
    case yearly = "Yearly"
}
