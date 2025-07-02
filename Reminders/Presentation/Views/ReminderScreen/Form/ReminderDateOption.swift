//
//  FormDateOptionView.swift
//  Reminders
//
//  Created by Максим Грищенков on 17.12.2025.
//
import SwiftUI

struct ReminderDateOption: View {
    @State private var isDateFolded: Bool = true
    @State private var isTimeFolded: Bool = true
    @ObservedObject var formReminderState: FormReminderState

    init(_ formReminderState: FormReminderState) {
        self.formReminderState = formReminderState
    }
    
    var body: some View {
        Button {
            withAnimation {
                if formReminderState.isDateEnabled {
                    isDateFolded.toggle()
                }
            }
        } label: {
            HStack {
                Label {
                    Text("Date")
                    if formReminderState.isDateEnabled {
                        Text(
                            formReminderState.date
                                .formatted(
                                    date: .complete,
                                    time: .omitted
                                )
                        ).foregroundStyle(.link).font(.footnote)
                    }

                } icon: {
                    Image(systemName: "calendar").foregroundStyle(
                        .secondary
                    ).font(.footnote)
                }
                Spacer()
                Toggle("Date", isOn: Binding(
                    get: { formReminderState.isDateEnabled },
                    set: { newValue in
                        withAnimation {
                            formReminderState.isDateEnabled = newValue
                            isDateFolded = true
                        }
                    }
                ))
                    .labelsHidden()
            }
        }.foregroundStyle(.text)
        if formReminderState.isDateEnabled && !isDateFolded {
            DatePicker(
                "Date",
                selection: $formReminderState.date,
                displayedComponents: [.date]
            ).datePickerStyle(.graphical).listRowInsets(
                .vertical,
                0
            ).labelsHidden()
        }
        Button {
            withAnimation {
                if formReminderState.isTimeEnabled {
                    isTimeFolded.toggle()
                }
            }
        } label: {
            Label {
                Toggle("Time", isOn: Binding(
                    get: { formReminderState.isTimeEnabled },
                    set: { newValue in
                        withAnimation {
                            formReminderState.isTimeEnabled = newValue
                            isTimeFolded = true
                        }
                    }
                ))
                if formReminderState.isTimeEnabled {
                    Text(
                        formReminderState.date
                            .formatted(
                                date: .omitted,
                                time: .shortened
                            )
                    )
                    
                    .foregroundStyle(.link).font(.footnote)
                }

            } icon: {
                Image(systemName: "clock").foregroundStyle(.secondary).font(
                    .footnote
                )
            }
        }.foregroundStyle(.text)
        if formReminderState.isTimeEnabled && !isTimeFolded {
            DatePicker(
                "Time",
                selection: $formReminderState.date,
                displayedComponents: [.hourAndMinute]
            ).datePickerStyle(.wheel).listRowInsets(.vertical, 0)
                .labelsHidden()
        }
    }

}
