//
//  ReminderFormView.swift
//  Reminders
//
//  Created by Максим Грищенков on 28.08.2025.
//

internal import EventKit
import SwiftUI
import _SwiftData_SwiftUI

struct FormReminderView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @StateObject private var formReminderState: FormReminderState
    @State private var isShowingListForm: Bool = false
    @State private var isShowingRecurrenceRuleForm: Bool = false
    @State private var isDateFolded: Bool = true
    @State private var isTimeFolded: Bool = true
    @Query private var lists: [ReminderList]

    init(reminder: Reminder, ekreminder: EKReminder, list: ReminderList) {
        UIDatePicker.appearance().minuteInterval = 5
        _formReminderState = StateObject(
            wrappedValue: FormReminderState(
                reminder: reminder,
                ekReminder: ekreminder,
                list: list
            )
        )
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    VStack(spacing: 20) {
                        TextField("Title", text: $formReminderState.title)
                            .font(.title2).bold()
                        TextField(
                            "Notes",
                            text: $formReminderState.notes
                        )
                        .font(.default)
                        .bold()
                    }
                }
                Section {
                    ReminderDateOption(formReminderState)
                }
                Section {
                    Picker(
                        selection: $formReminderState.presetRecurrence
                    ) {
                        ForEach(PresetsRecurrence.allCases, id: \.self) {
                            preset in
                            Text(preset.rawValue)
                                .tag(
                                    preset
                                        .EKValue(
                                            formReminderState
                                                .getReccurrenceEndDate()
                                        )
                                )
                            if preset == .never || preset == .yearly {
                                Divider()
                            }
                        }
                    } label: {
                        ListLabel(
                            title: "Repeat",
                            systemImageName: "repeat"
                        )
                    }

                    if formReminderState.presetRecurrence == .custom {
                        Button {
                            isShowingListForm.toggle()
                        } label: {
                            Text(
                                formReminderState.ekRecurrenceRule?.stringValue
                                    ?? "Never"
                            )
                        }.foregroundStyle(.secondary)
                    }
                    if formReminderState.presetRecurrence != .never {
                        Picker(
                            selection: $formReminderState.endOption
                        ) {
                            ForEach(
                                EndRepeatOption.allCases,
                                id: \.self
                            ) { option in
                                Text(option.rawValue).tag(option)
                            }
                        } label: {

                            ListLabel(
                                title: "End Repeat",
                                systemImageName: "repeat.badge.xmark"
                            )

                        }
                    }
                    if formReminderState.endOption == .onDate {
                        DatePicker(
                            "End Date",
                            selection: $formReminderState.recurrenceEndDate,
                            displayedComponents: [.date]
                        )
                        .listRowInsets(.vertical, 0)
                    }

                }
                Section {
                    NavigationLink(
                        destination: {
                            NavigationStack {
                                List {
                                    Picker(
                                        "List",
                                        selection: $formReminderState.list
                                    ) {
                                        ForEach(lists, id: \.self) { list in
                                            ReminderListLabel(
                                                title: list.title,
                                                imageName: list.systemImage,
                                                color: list.color,
                                                isCircled: true
                                            )
                                        }
                                    }
                                    .pickerStyle(.inline).labelsHidden()

                                }.navigationTitle(
                                    "Select list for the reminder"
                                ).navigationBarTitleDisplayMode(
                                    .inline
                                )
                            }
                        }) {
                            HStack {
                                ReminderListLabel(
                                    title: "List",
                                    imageName: formReminderState.list
                                        .systemImage,
                                    color: formReminderState.list.color,
                                    isCircled: true
                                )
                                Spacer()
                                Text(formReminderState.list.title)
                                    .foregroundStyle(.secondary)
                            }
                        }
                }
                Section {
                    NavigationLink(
                        destination:
                            TagPicker(
                                selectedTags: $formReminderState.tags,
                                context
                            )
                    ) {

                        HStack {
                            ListLabel(
                                title: "Tags",
                                systemImageName: "tag"
                            )

                            Spacer()
                            Text(formReminderState.tags.count.description)
                                .foregroundStyle(.secondary)
                        }
                    }
                }

            }
            .animation(
                .default,
                value: formReminderState.presetRecurrence
            )
            .animation(
                .default,
                value: formReminderState.endOption
            )
            .animation(
                .default,
                value: formReminderState.isDateEnabled
            )
            .animation(
                .default,
                value: formReminderState.isTimeEnabled
            )
            .contentMargins(.top, 10, for: .scrollContent)
            .listSectionSpacing(.compact)
            .navigationTitle("Create reminder")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel", systemImage: "xmark", role: .cancel) {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save", systemImage: "checkmark", role: .confirm) {
                      
                        Task{
                            
                           if await formReminderState
                                .updateReminder(modelContext: context)
                            {
                               dismiss()
                           }
                        }
                                
                            
                       
                    }.disabled(formReminderState.title.isEmpty)

                }
            }
            .sheet(
                isPresented: $isShowingListForm,
            ) {

                CustomRecurrenceRuleForm(
                    formState: formReminderState,
                )

            }
            .alert(
                formReminderState.errorMessage ?? "",
                isPresented: $formReminderState.isShowingError
            ) {
                Button("OK") {
                   // error = nil
                }

            }
        }

    }
}

#Preview {
    var list =
        ReminderList
        .getDefaultList()
    FormReminderView(
        reminder: Reminder.getDefaultReminder(),
        ekreminder: EKReminder(eventStore: EKEventStore()),
        list: list

    )
}
