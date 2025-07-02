import SwiftUI
internal import EventKit

struct CustomYearlyRecurrence: View {
    @ObservedObject var formState: RecurrenceRuleState
    @StateObject var state: YearlyRecurrenceRuleState

    init(formState: RecurrenceRuleState) {
        self.formState = formState
        self._state = StateObject(
            wrappedValue: YearlyRecurrenceRuleState(
                formState: formState
            )
        )
    }
    
    var body: some View {
        Section {
            MonthPicker(
                selectMonth: state.toggleMonth,
                selectedMonthes: state.months
            ).background(AppColors.background)
            .listRowInsets(
                EdgeInsets(top: 0, leading: 0, bottom: 0, trailing: 0)
            )
        }
        VStack(spacing: 0) {
            Toggle(isOn: $state.isDaysOfWeekSelected.animation()) {
                Text("Days of Week")
            }

            AnimatingCollapse(
                targetProgress: state.isDaysOfWeekSelected ? 1.0 : 0,
                maxHeight: 150,
                anchor: .top
            ) {
                VStack {
                    Divider().padding(.top, 16)
                    HStack(spacing: 0) {
                        Picker(
                            "Week Number",
                            selection: $state.weekNumber
                        ) {
                            ForEach(WeekNumber.allCases, id: \.self) {
                                number in
                                Text(number.stringValue).tag(number)
                            }
                        }
                        .clipShape(.rect.offset(x: -30))
                        .padding(.trailing, -30)
                        Picker(
                            "Week Number",
                            selection: $state.weekDay
                        ) {
                            ForEach(
                                DaysOfWeek.allCases,
                                id: \.self
                            ) { number in
                                Text(number.rawValue).tag(number)
                            }
                        }.clipShape(.rect.offset(x: 30))
                            .padding(.leading, -30)
                    }
                    .pickerStyle(.wheel)
                }
            }.onChange(of: state.isDaysOfWeekSelected){
                _, _ in
                state.buildRecurrenceRule(formState)
            }
            .onChange(of: state.weekDay){
                _, _ in
                state.buildRecurrenceRule(formState)
            }
            .onChange(of: state.months){
                _, _ in
                state.buildRecurrenceRule(formState)
            }
            .onChange(of: state.weekNumber){
                _, _ in
                state.buildRecurrenceRule(formState)
            }
        }
    }
}

#Preview {
    Form {
        CustomYearlyRecurrence(formState: RecurrenceRuleState(
            ekRecurrenceRule: EKRecurrenceRule())
        )
    }
}
