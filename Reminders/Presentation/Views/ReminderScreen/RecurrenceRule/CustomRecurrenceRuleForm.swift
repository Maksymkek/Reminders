//
//  CustomRecurrenceRuleForm.swift
//  Reminders
//
//  Created by Максим Грищенков on 08.09.2025.
//

internal import EventKit
import SwiftUI

struct CustomRecurrenceRuleForm: View {

    @ObservedObject var formState: FormReminderState
    @StateObject private var state: RecurrenceRuleState
    @Environment(\.dismiss) private var dismiss

    init(formState: FormReminderState) {
        self.formState = formState
        self._state = StateObject(
            wrappedValue: RecurrenceRuleState(
                ekRecurrenceRule: formState.ekRecurrenceRule
                    ?? EKRecurrenceRule(
                        recurrenceWith: .daily,
                        interval: 1,
                        end: nil
                    )
            )
        )
    }
    
    @ViewBuilder
    private var subSection: some View {

        switch state.frequency {
        case .daily:
            EmptyView()
        case .weekly:
            CustomWeeklyRecurrence(formState: state)
        case .monthly:
            CustomMonthlyRecurrence(formState: state)
        case .yearly:
            CustomYearlyRecurrence(formState: state)
        @unknown default:
            EmptyView()
        }
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Picker("Frequency", selection: $state.frequency) {
                        Text("daily").tag(Frequency.daily)
                        Text("weekly").tag(Frequency.weekly)
                        Text("monthly").tag(Frequency.monthly)
                        Text("yearly").tag(Frequency.yearly)
                    }
                    .pickerStyle(.menu).tint(.secondary)
                    .onChange(of: state.frequency) { oldValue, newValue in
                        state
                            .updateOnlyRecurrenceRule(
                                frequency: newValue.EKValue
                            )
                    }

                    HStack {
                        Text("Every")
                        Spacer().frame(maxWidth: .infinity)

                        // Привязка к строке с валидацией 1...999
                        TextField(
                            "1",
                            text: bindingIntervalString
                        )
                        .keyboardType(.numberPad)
                        .scaledToFit()
                        .padding(.horizontal, 10)
                        .background(.quaternary.opacity(0.3))
                        .clipShape(
                            ButtonBorderShape.roundedRectangle(radius: 10)
                        )
                    }
                } footer: {
                    Text(state.ekRecurrenceRule.stringValue)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                subSection

            }
            .navigationTitle("Custom").navigationBarTitleDisplayMode(.inline)
            .contentMargins(.top, 0, for: .scrollContent)
            .listSectionSpacing(.default)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", systemImage: "xmark", role: .cancel) {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done", systemImage: "checkmark", role: .cancel) {
                        formState.ekRecurrenceRule = state.ekRecurrenceRule
                        dismiss()
                    }
                }
            }
        }

    }

    // Кастомный биндинг String <-> Int с ограничением 1...999
    private var bindingIntervalString: Binding<String> {
        Binding<String>(
            get: { String(state.ekRecurrenceRule.interval) },
            set: { newValue in
                // Оставляем только цифры
                let digits = newValue.filter { $0.isNumber }
                // Ограничиваем длину до 3 символов
                let trimmed = String(digits.prefix(3))
                // Преобразуем в число
                if let value = Int(trimmed) {
                    // Кладем в диапазон 1...999 (можно заменить на 0...999 при необходимости)
                    state.updateRecurrenceRule(
                        interval: min(max(value, 1), 999)
                    )
                } else {
                    // Если пусто — решите, что делать. Здесь не даем уйти в 0, держим 1.
                    state.updateRecurrenceRule(interval: 1)
                }

            }
        )
    }
}

#Preview {
    let store = EKEventStore()
    NavigationStack {
        CustomRecurrenceRuleForm(
            formState: FormReminderState(
                reminder: Reminder.getDefaultReminder(),
                ekReminder: EKReminder(eventStore: store),
                list: ReminderList.getDefaultList()
            )
        )
    }
}
