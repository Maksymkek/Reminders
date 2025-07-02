//
//  CustomMonthlyRecurrence.swift
//  Reminders
//
//  Created by Максим Грищенков on 09.09.2025.
//

import SwiftUI
internal import EventKit

struct CustomMonthlyRecurrence: View {
    @ObservedObject var formState: RecurrenceRuleState
    @StateObject var state: MonthlyRecurrenceRuleState

    init(formState: RecurrenceRuleState) {
        self.formState = formState
        self._state = StateObject(
            wrappedValue: MonthlyRecurrenceRuleState(
                formState: formState
            )
        )
    }
    var body: some View {
        

            Section {
                Picker("Select mode", selection: $state.selectedVariable) {
                        Text("Each").tag(MonthPattern.each)
                        Text("On the").tag(MonthPattern.onThe)
                    }
                    .pickerStyle(.segmented).padding(.vertical,0)
                ZStack {
                    DayPicker(
                        selectDay: state.toggleDay,
                        selectedDays: state.monthDays,
                    ).background(AppColors.background)
                        .clipShape(RoundedRectangle(cornerRadius: 22))
                        .animation(
                            .bouncy,
                            value: state.selectedVariable
                        ).animation(
                            .bouncy,
                            body: {
                                content in
                                content.opacity(
                                    state.selectedVariable == .each ? 1 : 0
                                )
                            }
                        )
                    VStack {
                        Spacer()
                        HStack(spacing: 0) {
                            Picker(
                                "Week Number",
                                selection: $state.weekNumber
                            ) {
                                ForEach(
                                    WeekNumber.allCases,
                                    id: \.self
                                ) { number in
                                    Text(number.stringValue ).tag(number)
                                }
                                
                            }.pickerStyle(.wheel)
                                .clipShape(.rect.offset(x: -30))
                                .padding(.trailing, -30)
                            Picker("Day Type", selection: $state.dayOfWeek) {
                                ForEach(
                                    DaysOfWeek.allCases,
                                    id: \.self
                                ) { number in
                                    Text(number.rawValue).tag(number)
                                }
                                
                            }.pickerStyle(.wheel)
                                .pickerStyle(.wheel)
                                .clipShape(.rect.offset(x: 30))
                                .padding(.leading, -30)
                        }
                        Spacer()

                    }.background(AppColors.listBackground)
                        .clipShape(RoundedRectangle(cornerRadius: 22))
                        .animation(
                            .bouncy,
                            body: {
                                content in
                                content.opacity(
                                    state.selectedVariable == .onThe ? 1 : 0
                                )
                            }
                        )
                }
            
            .listRowInsets(
                EdgeInsets(top: 0, leading: 0, bottom: 0, trailing: 0)
            )
        }.listRowSeparator(.hidden)
        .listRowInsets(EdgeInsets(top: 0, leading: 0, bottom: 0, trailing: 0))
        .listRowBackground(Color.clear)
        .onChange(of: state.selectedVariable) { _, _ in
              state.buildRecurrenceRule(formState)
            
          }
          .onChange(of: state.weekNumber) { _, _ in
              state.buildRecurrenceRule(formState)
              
          }
          .onChange(of: state.dayOfWeek) { _, _ in
              state.buildRecurrenceRule(formState)
          }
          .onChange(of: state.monthDays) { _, _ in
              state.buildRecurrenceRule(formState)
          }

    }

}

#Preview {
    Form {
        CustomMonthlyRecurrence(formState: RecurrenceRuleState(
            ekRecurrenceRule: EKRecurrenceRule())
        )
    }
}
