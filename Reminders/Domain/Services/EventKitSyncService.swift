//
//  EventKitSyncService.swift
//  Reminders
//
//  Created by Максим Грищенков on 16.10.2025.
//

internal import Combine
@preconcurrency internal import EventKit
import SwiftData
import SwiftUI
import UIKit

class EventKitSyncService: ObservableObject {
    private(set) var eventStore = EKEventStore()
    private let modelContext: ModelContext
    var mlService: ReminderListClassifier?
    private(set) static var shared: EventKitSyncService?
    private(set) var eventStoreHandler: EventStoreHandler?
    @Published var isSyncing = false
    @Published var reminderLists: [EKCalendarType: [ReminderList]] = [:]

    init(modelContext: ModelContext) {
        self.modelContext = modelContext

        Self.shared = self
    }

    func prepareService() async {
        self.eventStoreHandler = EventStoreHandler(
            eventStore: EKEventStore(),
            modelContainer: modelContext.container,
            setSyncState: {
                self.isSyncing = $0
            }
        )
        self.mlService = ReminderListClassifier(
            container: modelContext.container
        )
        await self.eventStoreHandler?.prepareService()
    }

    // Создание/обновление ReminderList из EKCalendar
    private func syncCalendar(_ ekCalendar: EKCalendar)
        -> ReminderList
    {
        let calendarId = ekCalendar.calendarIdentifier
        let descriptor = FetchDescriptor<ReminderList>(
            predicate: #Predicate { $0.calendarIdentifier == calendarId }
        )

        if let existing = try? modelContext.fetch(descriptor).first {
            existing.ekCalendar = ekCalendar
            return existing
        }

        let list = ReminderList(
            calendarIdentifier: calendarId,
            title: ekCalendar.title,
            systemImage: "list.bullet",
            cgColor: ekCalendar.cgColor,
            filterSettings: SortSettings()
        )
        modelContext.insert(list)
        list.ekCalendar = ekCalendar
        return list
    }

    func syncCalendar(_ list: ReminderList) {
        let calendar = eventStore.calendar(
            withIdentifier: list.calendarIdentifier
        )
        list.ekCalendar = calendar
    }

    func syncReminder(_ reminder: Reminder) {
        let ekIdentifier = reminder.calendarItemIdentifier
        let ekReminder =
            eventStore.calendarItem(withIdentifier: ekIdentifier) as? EKReminder
        reminder.ekReminder = ekReminder
    }

    func updateCalendar(_ list: ReminderList) async throws {
        guard try await checkPermission() else {
            throw EKSyncError.permissionDenied
        }
        var operation: String = "update"

        let calendarIdentifier = list.calendarIdentifier
        var calendar: EKCalendar?

        if eventStore.calendar(
            withIdentifier: calendarIdentifier
        ) != nil {
            calendar = list.ekCalendar
        } else if let newCalendar = list.ekCalendar {
             operation = "create"
            calendar = newCalendar
            let sources = eventStore.sources
            if let iCloud = sources.first(where: {
                $0.sourceType == .calDAV
                    && $0.title.lowercased().contains("icloud")
            }) {
                calendar?.source = iCloud
            } else if let local = sources.first(where: {
                $0.sourceType == .local
            }) {
                calendar?.source = local
            } else if let first = sources.first {
                calendar?.source = first
            }
        }

        guard let calendar else { return }
        do {

            try eventStore.saveCalendar(calendar, commit: true)
        } catch {
            throw EKSyncError.undefined
        }

        if list.calendarIdentifier != calendar.calendarIdentifier {
            list.calendarIdentifier = calendar.calendarIdentifier
            modelContext.insert(list)
        }

        do{
            if modelContext.hasChanges {
                try modelContext.save()
            }
        }
        catch{
            throw DatabaseError
                .operationFailed(
                    operation: operation,
                    object: "list",
                    reason: error.localizedDescription
                )
        }
    }

    func deleteCalendar(_ calendarIdentifier: String) async throws {

        if let calendar = eventStore.calendar(
            withIdentifier: calendarIdentifier
        ) {
            try eventStore.removeCalendar(calendar, commit: true)
        }

    }

    private func checkPermission() async throws -> Bool {

        let granted = try await eventStore.requestFullAccessToReminders()
        return granted

    }
    
    func updateReminder(
        _ reminder: Reminder,
        _ ekValue: EKReminder,
        _ tags: [Tag]
    ) async throws {
        var operation: String = "update"
        guard try await checkPermission() else {
            throw EKSyncError.permissionDenied
        }
        reminder.ekReminder = ekValue
        let calendarItemIdentifier = reminder.calendarItemIdentifier

        var ekReminder =
            eventStore.calendarItem(withIdentifier: calendarItemIdentifier)
            as? EKReminder

        if ekReminder == nil {
            let newEK = EKReminder(eventStore: eventStore)
            operation = "create"
            if let ekCalendar = eventStore.calendar(
                withIdentifier: reminder.calendarIdentifier
            ) {
                newEK.calendar = ekCalendar
            } else {
                if let defaultCalendar =
                    eventStore.defaultCalendarForNewReminders()
                {
                    newEK.calendar = defaultCalendar
                } else {
                    throw NSError(
                        domain: "EventKitSyncService",
                        code: 1,
                        userInfo: [
                            NSLocalizedDescriptionKey:
                                "No reminder calendar available to save EKReminder"
                        ]
                    )
                }
            }

            ekReminder = newEK
        }

        guard let ekReminder else { return }

        let source = reminder.ekReminder

        ekReminder.title = source?.title ?? ekReminder.title
        ekReminder.notes = source?.notes ?? ekReminder.notes
        ekReminder.dueDateComponents = source?.dueDateComponents
        ekReminder.priority = source?.priority ?? 0
        ekReminder.isCompleted = source?.isCompleted ?? false
        ekReminder.completionDate = source?.completionDate
        ekReminder.startDateComponents = source?.startDateComponents
        ekReminder.alarms = source?.alarms ?? []

        if let rules = source?.recurrenceRules, !rules.isEmpty {
            ekReminder.recurrenceRules = rules
        } else {
            ekReminder.recurrenceRules = nil
        }
        await eventStoreHandler?.pauseSync(true)
        do{
            try eventStore.save(ekReminder, commit: true)
        }
        catch{
            throw EKSyncError.undefined
        }

        reminder.lastModifiedDate = ekReminder.lastModifiedDate
        reminder.calendarIdentifier = ekReminder.calendar.calendarIdentifier
        if reminder.calendarItemIdentifier != ekReminder.calendarItemIdentifier
        {
            reminder.calendarItemIdentifier = ekReminder.calendarItemIdentifier
            modelContext.insert(reminder)
        }
        
        do{
            if modelContext.hasChanges {
                try modelContext.save()
            }
        }
        catch{
            await eventStoreHandler?.pauseSync(false)
            throw DatabaseError
                .operationFailed(
                    operation: operation,
                    object: "reminder",
                    reason: error.localizedDescription
                )
        }
        await eventStoreHandler?.pauseSync(false)

    }

    func completeReminder(_ reminder: Reminder) async throws {
        guard try await checkPermission() else {
            throw EKSyncError.permissionDenied
        }
        guard
            let ekReminder = eventStore.calendarItem(
                withIdentifier: reminder.calendarItemIdentifier
            ) as? EKReminder
        else {
            throw EKSyncError.reminderNotFound
        }
        ekReminder.isCompleted = true
        ekReminder.completionDate = Date()

        await eventStoreHandler?.pauseSync(true)
        try eventStore.save(ekReminder, commit: true)

        reminder.isCompleted = true
        reminder.lastModifiedDate = ekReminder.lastModifiedDate

        if modelContext.hasChanges {
            try modelContext.save()
        }
        await eventStoreHandler?.pauseSync(false)
    }


    func getDefaultList() -> ReminderList? {
        let calendar = eventStore.defaultCalendarForNewReminders()
        do {

            let list = syncCalendar(calendar!)

            if modelContext.hasChanges {
                try modelContext.save()
            }
            return list
        } catch {
            return nil
        }
    }

    func getListByIdentifier(_ identifier: String) -> ReminderList? {
        if let ekCalendar = eventStore.calendar(
            withIdentifier: identifier
        ) {
            return syncCalendar(ekCalendar)
        }
        return nil
    }

    func requestAccessAndSync() async throws {

        let granted = try await eventStore.requestFullAccessToReminders()
        guard granted else{
            throw EKSyncError.permissionDenied
        }
        await prepareService()

    }
}
