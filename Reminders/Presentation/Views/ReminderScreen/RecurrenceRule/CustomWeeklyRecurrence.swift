//
//  CustomHourlyRecurrence.swift
//  Reminders
//
//  Created by Максим Грищенков on 11.09.2025.
//

import SwiftUI
internal import EventKit
internal import Combine

struct CustomWeeklyRecurrence: View {
    @ObservedObject var formState: RecurrenceRuleState
    @StateObject var state: WeekRecurrenceRuleState
    init(formState: RecurrenceRuleState) {
        self.formState = formState
        self._state = StateObject(
            wrappedValue: WeekRecurrenceRuleState(
                formState: formState,
            )
        )
        
    }
    var body: some View {
        MultiPicker(
            selections: $state.selectedDays,
            items: [.monday,.tuesday,.wednesday,.thursday,.friday,.saturday,.sunday],
            
        ){ label in
            Text(label.rawValue).foregroundStyle(.text)
        }.onChange(of: state.selectedDays, {
            _, _ in
            state.buildRecurrenceRule(formState)
        })
    }
}

#Preview {
    Form{
        Section{
            CustomWeeklyRecurrence(
                formState: RecurrenceRuleState(
                    ekRecurrenceRule: EKRecurrenceRule.init()
                )
            )
        }
    }
}
