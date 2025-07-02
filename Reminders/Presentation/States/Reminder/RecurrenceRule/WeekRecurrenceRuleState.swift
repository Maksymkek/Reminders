//
//  WeelRecurrenceRuleviewModel.swift
//  Reminders
//
//  Created by Максим Грищенков on 11.09.2025.
//

import Foundation
internal import Combine
internal import EventKit
import SwiftUI


class WeekRecurrenceRuleState : ObservableObject, RecurrenceRuleBuilder {
    

    

    @Published var selectedDays: [DaysOfWeek]
    
    init(
        formState: RecurrenceRuleState,
    ) {
        self.selectedDays = formState.ekRecurrenceRule.daysOfTheWeek?
            .map { $0.toDaysOfWeek()  } ?? []
        if self.selectedDays.isEmpty {
            selectedDays.append(Date().toDaysOfWeek())
        }
        buildRecurrenceRule(formState)
    }
    
    func toggleDay(day: DaysOfWeek) {
        
        if let index = selectedDays.firstIndex(of: day) {
            if(selectedDays.count == 1) {
                return
            }
            selectedDays.remove(at: index)
        } else {
            selectedDays.append(day)
        }
    }
    
    
    
    func buildRecurrenceRule(_ state: RecurrenceRuleState) {
        state.updateRecurrenceRule(selectedDays: selectedDays.map{
            day in EKRecurrenceDayOfWeek(day.toEKWeekDay())
        })
    }
 
}
