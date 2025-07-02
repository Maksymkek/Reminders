//
//  YearlyRecurrenceRuleViewModel.swift
//  Reminders
//
//  Created by Максим Грищенков on 13.09.2025.
//

internal import Combine
internal import EventKit
import Foundation
import SwiftUI

@MainActor
class YearlyRecurrenceRuleState: ObservableObject, RecurrenceRuleBuilder {

    @Published var weekNumber: WeekNumber
    @Published var weekDay: DaysOfWeek
    @Published var isDaysOfWeekSelected: Bool = true
    @Published var months: [NSNumber] = []

    init(
        formState: RecurrenceRuleState,
    ) {
        let ekDays = formState.ekRecurrenceRule.daysOfTheWeek ?? []
        self.weekDay = (ekDays)
            .toDaysOfWeek()
        self.weekNumber =
            WeekNumber(
                rawValue: ekDays
                    .first?.weekNumber ?? 1
            ) ?? .first
        var months = formState.ekRecurrenceRule.monthsOfTheYear ?? []
        if ekDays.isEmpty {
            self.isDaysOfWeekSelected = false
            months
                .append(
                    NSNumber(
                        value: Calendar.current.component(
                            .month,
                            from: Date.now
                        )
                    )
                )
        }

        self.months = months
        buildRecurrenceRule(formState)
        
    }

    func toggleMonth(day: NSNumber) {
        if let index = months.firstIndex(of: day) {
            guard months.count > 1 else {
                return
            }
            months.remove(at: index)
        } else {
            months.append(day)
        }
    }

    func buildRecurrenceRule(_ state: RecurrenceRuleState) {
        if isDaysOfWeekSelected {
            switch weekDay {
            case .day:
                let byMonthDays: [NSNumber]
                switch weekNumber {
                case .first:  byMonthDays = [1]
                case .second: byMonthDays = [2]
                case .third:  byMonthDays = [3]
                case .fourth: byMonthDays = [4]
                case .fifth:  byMonthDays = [5]
                case .last:   byMonthDays = [-1]
                }
                DispatchQueue.main.async {
                    state.updateRecurrenceRule(
                        selectedMonthDays: byMonthDays,
                        selectedMonths: self.months,
                    )
                }

            default:
                // Текущий сценарий: «первый/второй/.../последний <день недели> месяца»
                let ekDays = weekDay.toEKDaysOfWeek(nil as WeekNumber?)
                let setPositions: [NSNumber]
                switch weekNumber {
                case .first:  setPositions = [1]
                case .second: setPositions = [2]
                case .third:  setPositions = [3]
                case .fourth: setPositions = [4]
                case .fifth:  setPositions = [5]
                case .last:   setPositions = [-1]
                }
                DispatchQueue.main.async {
                    
                    state.updateRecurrenceRule(
                        selectedDays: ekDays,
                        selectedMonths: self.months,
                        setPositions: setPositions
                    )
                }
            }
                  
        } else {
            DispatchQueue.main.async {
                state.updateRecurrenceRule(
                    selectedMonths: self.months,
                    setPositions: nil
                )
            }
        }
    }
}

