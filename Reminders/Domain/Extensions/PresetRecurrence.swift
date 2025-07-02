//
//  PresetRecurrence.swift
//  Reminders
//
//  Created by Максим Грищенков on 09.10.2025.
//

internal import EventKit

extension PresetsRecurrence {
    var recurrenceRule: EKRecurrenceRule? {
        switch self {
        case .never:
            return nil
        case .daily:
            return EKRecurrenceRule(
                recurrenceWith: .daily,
                interval: 1,
                end: nil
            )
        case .weekdays:
            let daysOfWeek = [
                EKRecurrenceDayOfWeek(.monday),
                EKRecurrenceDayOfWeek(.tuesday),
                EKRecurrenceDayOfWeek(.wednesday),
                EKRecurrenceDayOfWeek(.thursday),
                EKRecurrenceDayOfWeek(.friday)
            ]
            return EKRecurrenceRule(
                recurrenceWith: .weekly,
                interval: 1,
                daysOfTheWeek: daysOfWeek,
                daysOfTheMonth: nil,
                monthsOfTheYear: nil,
                weeksOfTheYear: nil,
                daysOfTheYear: nil,
                setPositions: nil,
                end: nil
            )
        case .weekends:
            let daysOfWeek = [
                EKRecurrenceDayOfWeek(.saturday),
                EKRecurrenceDayOfWeek(.sunday)
            ]
            return EKRecurrenceRule(
                recurrenceWith: .weekly,
                interval: 1,
                daysOfTheWeek: daysOfWeek,
                daysOfTheMonth: nil,
                monthsOfTheYear: nil,
                weeksOfTheYear: nil,
                daysOfTheYear: nil,
                setPositions: nil,
                end: nil
            )
        case .weekly:
            return EKRecurrenceRule(
                recurrenceWith: .weekly,
                interval: 1,
                end: nil
            )
        case .biweekly:
            return EKRecurrenceRule(
                recurrenceWith: .weekly,
                interval: 2,
                end: nil
            )
        case .monthly:
            return EKRecurrenceRule(
                recurrenceWith: .monthly,
                interval: 1,
                end: nil
            )
        case .every3month:
            return EKRecurrenceRule(
                recurrenceWith: .monthly,
                interval: 3,
                end: nil
            )
        case .every6month:
            return EKRecurrenceRule(
                recurrenceWith: .monthly,
                interval: 6,
                end: nil
            )
        case .yearly:
            return EKRecurrenceRule(
                recurrenceWith: .yearly,
                interval: 1,
                end: nil
            )
        case .custom:
            return nil
        }
    }
}
