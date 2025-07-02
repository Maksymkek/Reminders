//
//  RecurrenceRuleViewModel.swift
//  Reminders
//
//  Created by Максим Грищенков on 09.09.2025.
//

internal import Combine
internal import EventKit
import Foundation

enum Frequency: String, CaseIterable, Identifiable, Equatable {
    case daily = "Daily"
    case weekly = "Weekly"
    case monthly = "Monthly"
    case yearly = "Yearly"

    var id: String { rawValue }

    var EKValue: EKRecurrenceFrequency {
        switch self {
        case .daily:
            EKRecurrenceFrequency.daily
        case .weekly:
            EKRecurrenceFrequency.weekly
        case .monthly:
            EKRecurrenceFrequency.monthly
        case .yearly:
            EKRecurrenceFrequency.yearly
        }
    }
    static func fromEKValue(value: EKRecurrenceFrequency) -> Frequency {
        switch value {
        case .daily:
            Frequency.daily
        case .weekly:
            Frequency.weekly
        case .monthly:
            Frequency.monthly
        case .yearly:
            Frequency.yearly
        @unknown default:
            Frequency.daily
        }
    }
}

class RecurrenceRuleState: ObservableObject {
    @Published var ekRecurrenceRule: EKRecurrenceRule
    @Published var frequency: Frequency
    @Published var interval: Int

    init(ekRecurrenceRule: EKRecurrenceRule) {
        self.frequency =
            Frequency
            .fromEKValue(value: ekRecurrenceRule.frequency)
        self.interval = ekRecurrenceRule.interval
        self.ekRecurrenceRule = ekRecurrenceRule
    }

    func updateRecurrenceRule(
        frequency: EKRecurrenceFrequency? = nil,
        interval: Int? = nil,
        selectedDays: [EKRecurrenceDayOfWeek]? = nil,
        selectedMonthDays: [NSNumber]? = nil,
        selectedMonths: [NSNumber]? = nil,
        end: EKRecurrenceEnd? = nil,
        weeksOfTheYear: [NSNumber]? = nil,
        daysOfTheYear: [NSNumber]? = nil,
        setPositions: [NSNumber]? = nil,

    ) {
        self.ekRecurrenceRule = EKRecurrenceRule(
            recurrenceWith: frequency ?? self.ekRecurrenceRule.frequency,
            interval: interval ?? self.ekRecurrenceRule.interval,
            daysOfTheWeek: selectedDays,
            daysOfTheMonth: selectedMonthDays,
            monthsOfTheYear: selectedMonths,
            weeksOfTheYear: weeksOfTheYear,
            daysOfTheYear: daysOfTheYear,
            setPositions: setPositions,
            end: self.ekRecurrenceRule.recurrenceEnd
        )
    }

    func updateOnlyRecurrenceRule(
        frequency: EKRecurrenceFrequency? = nil,
        interval: Int? = nil,
        selectedDays: [EKRecurrenceDayOfWeek]? = nil,
        selectedMonthDays: [NSNumber]? = nil,
        selectedMonths: [NSNumber]? = nil,
        end: EKRecurrenceEnd? = nil,
        weeksOfTheYear: [NSNumber]? = nil,
        daysOfTheYear: [NSNumber]? = nil,
        setPositions: [NSNumber]? = nil,
    ) {
        self.ekRecurrenceRule = EKRecurrenceRule(
            recurrenceWith: frequency ?? self.ekRecurrenceRule.frequency,
            interval: interval ?? self.ekRecurrenceRule.interval,
            daysOfTheWeek: selectedDays ?? self.ekRecurrenceRule.daysOfTheWeek,
            daysOfTheMonth: selectedMonthDays
                ?? self.ekRecurrenceRule.daysOfTheMonth,
            monthsOfTheYear: selectedMonths
                ?? self.ekRecurrenceRule.monthsOfTheYear,
            weeksOfTheYear: weeksOfTheYear
                ?? self.ekRecurrenceRule.weeksOfTheYear,
            daysOfTheYear: daysOfTheYear ?? self.ekRecurrenceRule.daysOfTheYear,
            setPositions: setPositions ?? self.ekRecurrenceRule.setPositions,
            end: end ?? ekRecurrenceRule.recurrenceEnd
        )

    }

    //    func toggleDay(day: Int) {
    //        let nsday = NSNumber(value: day)
    //        if let index = ekRecurrenceRule. selectedMonthDays.firstIndex(
    //            of: nsday
    //        ) {
    //            guard selectedDays.count > 1 else {
    //                return
    //            }
    //            selectedMonthDays.remove(at: index)
    //        } else {
    //            selectedMonthDays.append(nsday)
    //        }
    //    }
}
