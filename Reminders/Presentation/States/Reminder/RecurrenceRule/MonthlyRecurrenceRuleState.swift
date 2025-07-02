//
//  MonthlyRecurrenceRuleViewModel.swift
//  Reminders
//
//  Created by Максим Грищенков on 10.09.2025.
//

import Foundation
internal import Combine
internal import EventKit
import SwiftUI

enum MonthPattern: String, Hashable, CaseIterable {
    case each = "Each"
    case onThe = "On the"
}

final class MonthlyRecurrenceRuleState: ObservableObject, RecurrenceRuleBuilder {
  
    @Published var selectedVariable: MonthPattern = .each
    @Published var weekNumber: WeekNumber = .first
    @Published var dayOfWeek: DaysOfWeek = .monday
    @Published var monthDays: [NSNumber] = []

    init(
        formState: RecurrenceRuleState
    ) {
        self.monthDays = formState.ekRecurrenceRule.daysOfTheMonth ?? []
        self.dayOfWeek = (formState.ekRecurrenceRule.daysOfTheWeek ?? [])
            .toDaysOfWeek()
        self.weekNumber = WeekNumber(
            rawValue: (formState.ekRecurrenceRule.daysOfTheWeek ?? []).first?.weekNumber ?? 1
        ) ?? .first
        if monthDays.isEmpty{
            selectedVariable = .onThe
            monthDays.append( NSNumber(value: Calendar.current
                .component(.day, from: Date.now)))

        }
        buildRecurrenceRule(formState)
    }
    
    func toggleDay(day: NSNumber) {
        if let index = monthDays.firstIndex(of: day) {
            guard monthDays.count > 1 else {
                return
            }
            monthDays.remove(at: index)
        } else {
            monthDays.append(day)
        }
    }
    
    func buildRecurrenceRule(
       _ state: RecurrenceRuleState
    ) {
        if(selectedVariable == .each){
            state.updateRecurrenceRule(selectedMonthDays: monthDays)
        }
        else{
            if(dayOfWeek == .day){
                state
                    .updateRecurrenceRule(
                        selectedMonthDays: [NSNumber(value: weekNumber.rawValue)]
                    )
            }
            state
                .updateRecurrenceRule(
                    selectedDays: dayOfWeek
                        .toEKDaysOfWeek(weekNumber)
                )
        }
        
    }
}
