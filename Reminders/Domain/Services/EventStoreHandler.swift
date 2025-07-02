//
//  EventStoreHandler.swift
//  Reminders
//
//  Created by Максим Грищенков on 17.11.2025.
//
internal import EventKit
import SwiftData
import SwiftUI


public actor EventStoreHandler : ModelActor{
    public let modelContainer: ModelContainer
    
    public let modelExecutor: any ModelExecutor

    var eventStore: EKEventStore
    private var currentPauses: Int = 0
    private var isPaused: Bool {
        currentPauses > 0
    }
    var mlService: ReminderListClassifier?
    private var context: ModelContext { modelExecutor.modelContext }
    private var observers: [NSObjectProtocol] = []
    private let setSyncState: @MainActor (Bool) -> Void

  
    init(
        eventStore: EKEventStore,
        modelContainer: ModelContainer,
        setSyncState: @escaping @MainActor (Bool) -> Void
    ) {
        self.eventStore = eventStore
        self.setSyncState = setSyncState
        self.modelContainer = modelContainer
        let context = ModelContext(modelContainer)
        modelExecutor = DefaultSerialModelExecutor(
            modelContext: context
        )
       
    }
    
    func pauseSync(_ isPaused: Bool) {
        if(isPaused){
            currentPauses += 1
        }
        else{
            if(currentPauses > 0 ){
                currentPauses -= 1
            }
        }
    }

    func prepareService() async {
        self.mlService = ReminderListClassifier(
            container: modelContainer
        )
        setupNotificationObservers()
        await handleEventStoreChange()
    }

    func requestAccessAndSync() async -> Bool {
        do {
            let granted = try await eventStore.requestFullAccessToReminders()
            if granted {

                await prepareService()
            }
            return granted
        } catch {
            return false
        }
    }

    func syncAllReminders() async {

        await setSyncState(true)
    }

    private func setupNotificationObservers() {
        // Отслеживание изменений в EventKit
        let observer = NotificationCenter.default.addObserver(
            forName: .EKEventStoreChanged,
            object: eventStore,
            queue: .main
        ) { [weak self] notification in
            Task { [weak self] in
                await self?.handleEventStoreChange()
            }
        }
        observers.append(observer)
    }

    private func handleEventStoreChange() async {
        while isPaused {
            do{
                try await Task.sleep(nanoseconds: 200_000_000)
            }
            catch{}
        }
        await setSyncState(true)

        await handleCalendarChanges()
        await handleReminders()
        do{
            if modelContext.hasChanges{
                try modelContext.save()}
        }
        catch{
        }
        await setSyncState(false)
    }

    func handleCalendarChanges() async {
        var newReminderLists: [EKCalendarType: [ReminderList]] = [:]
        let currentEKCalendars = eventStore.calendars(for: .reminder)
        let currentCalendarIDs = Set(
            currentEKCalendars.map {
                return $0.calendarIdentifier
            }
        )

        guard
            let swiftDataLists = try? modelContext.fetch(
                FetchDescriptor<ReminderList>()
            )

        else {
            await setSyncState(false)
            return
        }

        let existingCalendarIDs = Set(
            swiftDataLists.map { $0.calendarIdentifier }
        )

        for list in swiftDataLists {
            if let ekCalendar = currentEKCalendars.first(where: {
                $0.calendarIdentifier == list.calendarIdentifier
            }) {

                let titleChanged =
                    list.ekCalendar?.title != ekCalendar.title
                let colorChanged =
                    list.ekCalendar?.cgColor != ekCalendar.cgColor

                if titleChanged || colorChanged {
                    list.ekCalendar = ekCalendar
                    if newReminderLists[ekCalendar.type] == nil {
                        newReminderLists[ekCalendar.type] = [list]
                    } else {
                        newReminderLists[ekCalendar.type]?.append(list)
                    }

                }

            } else {

                modelContext.delete(list)

            }
        }

        let newCalendarIDs = await Task.detached {
            currentCalendarIDs.subtracting(existingCalendarIDs)
        }.value
        for id in newCalendarIDs {
            if let ekCalendar = currentEKCalendars.first(where: {
                $0.calendarIdentifier == id
            }) {
                if newReminderLists[ekCalendar.type] == nil {
                    newReminderLists[ekCalendar.type] = [
                        syncCalendar(ekCalendar)
                    ]
                } else {
                    newReminderLists[ekCalendar.type]?.append(
                        syncCalendar(ekCalendar)
                    )
                }

            }
        }

    }

    private func handleReminders() async {
        let currentEKReminderIDs =
            await fetchAllEKReminderIDs()

        Task {
            guard
                let swiftDataReminders = try? modelContext.fetch(
                    FetchDescriptor<Reminder>()
                )
            else {
                await setSyncState(false)
                return
            }
            let existingIDs = Set(
                swiftDataReminders.map {
                    $0.calendarItemIdentifier
                }
            )

            for reminder in swiftDataReminders {

                let ekIdentifier = reminder.calendarItemIdentifier
                let lastModifiedDate = reminder.lastModifiedDate

                if let ekReminder = eventStore.calendarItem(
                    withIdentifier: ekIdentifier
                ) as? EKReminder {

                    if lastModifiedDate != ekReminder.lastModifiedDate {
                        Task {
                            _ = self.syncReminder(
                                ekReminder
                            )
                        }

                    }
                } else {

                    do {

                        try modelContext
                            .delete(
                                model: Reminder.self,
                                where: #Predicate {
                                    $0.calendarItemIdentifier == ekIdentifier
                                }
                            )

                    } catch {
                       
                    }

                }

            }
            let newIDs =
                Set(currentEKReminderIDs).subtracting(
                    existingIDs
                )

            for id in newIDs {
                if let ekReminder = self.eventStore.calendarItem(
                    withIdentifier: id
                )
                    as? EKReminder
                {
                    _ = self.syncReminder(ekReminder)

                }

            }
        }

    }

    func fetchAllEKReminderIDs() async -> [String] {
        let calendars = eventStore.calendars(for: .reminder)
        let predicate = eventStore.predicateForReminders(in: calendars)
        return await withCheckedContinuation { continuation in
            eventStore.fetchReminders(matching: predicate) { reminders in
                let ids = (reminders ?? []).compactMap {
                    reminder -> String? in
                    let id = reminder.calendarItemIdentifier
                    guard !id.isEmpty else {
                        return nil
                    }
                    return id
                }
                continuation.resume(returning: ids)
            }
        }
    }

    func syncCalendar(_ ekCalendar: EKCalendar)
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
            filterSettings: SortSettings.init(
                sortByData: nil,
                sortOrderData: nil
            )
        )
        modelContext.insert(list)
        list.ekCalendar = ekCalendar
        return list
    }

    func syncReminder(_ ekReminder: EKReminder) -> Reminder {
        let id = ekReminder.calendarItemIdentifier
       
        let descriptor = FetchDescriptor<Reminder>(
            predicate: #Predicate { $0.calendarItemIdentifier == id }
        )

        if let existing = try? modelContext.fetch(descriptor).first {
            existing.ekReminder = ekReminder
            existing.lastModifiedDate = ekReminder.lastModifiedDate
            let newTitle = ekReminder.title ?? ""
            if existing.title != newTitle && !existing.isCompleted {
                existing.title = newTitle

                Task {
                    do {
                        try await mlService?.updateAILists(
                            ekReminder: ekReminder
                        )
                    } catch {
                    }
                }
            }

            return existing
        }
        Task {
            do {
                try await mlService?.updateAILists(ekReminder: ekReminder)
            } catch {
            }
        }

        let reminder = Reminder(
            ekIdentifier: id,
            listIdentifier: ekReminder.calendar.calendarIdentifier,
            ekReminder: ekReminder,
            lastModifiedDate: ekReminder.lastModifiedDate
        )

        modelContext.insert(reminder)
        return reminder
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
    
    func getEKReminderByIDentifier(_ identifier: String) async throws ->  EKReminder? {
        
        let granted = try await eventStore.requestFullAccessToEvents()
        if !granted {
            return nil
        }
        return eventStore.calendarItem(withIdentifier: identifier) as? EKReminder
    }
    
    func getListByIdentifier(_ identifier: String) async throws -> ReminderList? {
        let granted = try await eventStore.requestFullAccessToEvents()
        if !granted {
            return nil
        }
        if let ekCalendar = eventStore.calendar(
            withIdentifier: identifier
        ) {
            return syncCalendar(ekCalendar)
        }
        return nil
    }

}
