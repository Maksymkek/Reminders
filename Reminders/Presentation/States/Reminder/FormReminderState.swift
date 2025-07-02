internal import Combine
internal import EventKit
//
//  FormReminderViewModel.swift
//  Reminders
//
//  Created by Максим Грищенков on 28.08.2025.
//
import Foundation
import SwiftData

enum EndRepeatOption: String, CaseIterable {
    case never = "Never"
    case onDate = "On Date"
}

class FormReminderState: ObservableObject {
    var updatedEKReminder: EKReminder
    var updatedReminder: Reminder
    @Published var errorMessage: String?
    @Published var isShowingError: Bool = false
    @Published var presetRecurrence: PresetsRecurrence = .never
    @Published var endOption: EndRepeatOption = .never
    @Published var title: String
    @Published var notes: String
    @Published var date: Date
    @Published var list: ReminderList
    @Published var ekRecurrenceRule: EKRecurrenceRule?
    @Published var recurrenceEndDate: Date
    @Published var tags: [Tag] = []
    @Published var isDateEnabled: Bool = false
    @Published var isTimeEnabled: Bool = false
    private var cancellables = Set<AnyCancellable>()

    init(reminder: Reminder, ekReminder: EKReminder, list: ReminderList) {
        self.updatedEKReminder = ekReminder
        self.updatedReminder = reminder
        self.title = reminder.title
        self.notes = updatedEKReminder.notes ?? ""
        self.date = updatedEKReminder.dueDateComponents?.date ?? Date.now
        if let dateComponents = updatedEKReminder.dueDateComponents, dateComponents.hour != nil{
            isDateEnabled = true
            isTimeEnabled = true
        }
        else {
            isDateEnabled = true
        }
        self.list = list

        if let ekRecurrenceRule = updatedEKReminder.recurrenceRules?.last {
            self.presetRecurrence =
                PresetsRecurrence
                .fromEKValue(recurrenceRule: ekRecurrenceRule)
        }
        self.ekRecurrenceRule = updatedEKReminder.recurrenceRules?.last
        let recurrenceEnd: Date? = updatedEKReminder.recurrenceRules?.last?
            .recurrenceEnd?.endDate
        self.recurrenceEndDate =
            recurrenceEnd ?? Date()
        if recurrenceEnd != nil {
            endOption = .onDate
        }
        self.tags = reminder.tags
        setObservers()
    }

    private func setObservers() {
        if !cancellables.isEmpty {
            return
        }
        Publishers
            .CombineLatest($endOption, $recurrenceEndDate).dropFirst()
            .sink { [weak self] (endOption, recurrenceEndDate) in
                guard let self, let rule = self.ekRecurrenceRule else { return }
                self.ekRecurrenceRule = EKRecurrenceRule(
                    recurrenceWith: rule.frequency,
                    interval: rule.interval,
                    daysOfTheWeek: rule.daysOfTheWeek,
                    daysOfTheMonth: rule.daysOfTheMonth,
                    monthsOfTheYear: rule.monthsOfTheYear,
                    weeksOfTheYear: rule.weeksOfTheYear,
                    daysOfTheYear: rule.daysOfTheYear,
                    setPositions: rule.setPositions,
                    end: self.getReccurrenceEndDate(
                        endOption,
                        recurrenceEndDate
                    )
                )
            }
            .store(in: &cancellables)

        $presetRecurrence.dropFirst()
            .sink { [weak self] preset in
                guard let self else { return }
                self.ekRecurrenceRule = preset.EKValue(
                    self.getReccurrenceEndDate()
                )
            }
            .store(in: &cancellables)
        $isDateEnabled.dropFirst()
            .sink { [weak self] isEnabled in
                guard let self else { return }
                if !isEnabled && self.isTimeEnabled{
                    self.isTimeEnabled = false
                }
                    
            }.store(in: &cancellables)
        $isTimeEnabled.dropFirst()
            .sink { [weak self] isEnabled in
                guard let self else { return }
                if isEnabled && !self.isDateEnabled{
                    self.isDateEnabled = true
                }
                    
            }.store(in: &cancellables)
        
    }

    func getReccurrenceEndDate(
        _ endOption: EndRepeatOption? = nil,
        _ recurrenceEndDate: Date? = nil
    ) -> EKRecurrenceEnd? {
        switch endOption ?? self.endOption {
        case .never:
            return nil
        case .onDate:
            return EKRecurrenceEnd(
                end: recurrenceEndDate ?? self.recurrenceEndDate
            )
        }

    }

    func changeTitle(to newTitle: String) {
        title = newTitle
    }

    func changeNotes(to newNotes: String) {
        notes = newNotes
    }
    func changeDate(to newDate: Date) {
        date = newDate
    }

    func updateReminder(modelContext: ModelContext) async -> Bool {
        if isDateEnabled {
            updatedEKReminder.dueDateComponents = Calendar.current
                .dateComponents([.year, .month, .day], from: date)
            if isTimeEnabled {
                updatedEKReminder.dueDateComponents = Calendar.current
                    .dateComponents([.year, .month, .day, .hour, .minute], from: date)
            }
        }
        updatedEKReminder.title = title
        updatedEKReminder.notes = notes
        if let recurrenceRule = ekRecurrenceRule {
            updatedEKReminder.recurrenceRules = [recurrenceRule]
        }
        else{
            updatedEKReminder.recurrenceRules = []
        }

        updatedReminder.calendarIdentifier = list.calendarIdentifier
        updatedReminder.title = title
        updatedReminder.dueDate = date
        updatedReminder.tags = tags
        updatedReminder.ekReminder = updatedEKReminder
        do{
            try await EventKitSyncService.shared?
                .updateReminder(updatedReminder, updatedEKReminder, tags)
            return true
        }
        catch {
            errorMessage = error.localizedDescription
            isShowingError = true
            return false
        }

    }

}
