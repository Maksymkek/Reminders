//
//  AddListViewModel.swift
//  Reminders
//
//  Created by Максим Грищенков on 17.08.2025.
//

internal import Combine
internal import EventKit
import SwiftData
import SwiftUI

enum ListType: String, CaseIterable, Identifiable {
    case list = "List"
    case smartList = "Smart List"
    case aiList = "AI List"
    var id: String { self.rawValue }
}

class FormListState: ObservableObject {
    private var newList: ReminderList
    private var newSmartList: ReminderSmartList
    private var newAIList: ReminderAIList
    var smartListQueryState: SmartListQueryState

    private enum ReminderContainer {
        case list(ReminderList)
        case smart(ReminderSmartList)
        case ai(ReminderAIList)
    }

    private var lists: [String: ReminderContainer] = [
        "List": .list(ReminderList.getDefaultList()),
        "Smart List": .smart(ReminderSmartList.getDefaultSmartList()),
        "AI List": .ai(ReminderAIList.getDefaultAIList()),
    ]
    @Published var errorMessage: String?
    @Published var isShowingError: Bool = false
    @Published var listType: ListType
    @Published var title: String
    @Published var systemImage: String
    @Published var color: Color
    @Published var aiListLabel: AIListLabel = .chores

    init(
        list: ReminderList = ReminderList.getDefaultList()
    ) {
        self.listType = .list
        self.newSmartList = ReminderSmartList.getDefaultSmartList()
        self.newList = list
        self.title = list.ekCalendar?.title ?? ""
        self.systemImage = list.systemImage
        self.color = list.color
        self.newAIList = ReminderAIList.getDefaultAIList()
        self.smartListQueryState = SmartListQueryState(
            .all,
            []
        )
    }

    init(
        smartList: ReminderSmartList
    ) {
        self.listType = .smartList
        self.newSmartList = smartList
        self.newList = ReminderList.getDefaultList()
        self.title = smartList.title
        self.systemImage = smartList.systemImage
        self.color = Color(hex: smartList.colorHex) ?? .blue
        self.newAIList = ReminderAIList.getDefaultAIList()
        self.smartListQueryState = SmartListQueryState(
            smartList.matchingRule,
            smartList.queries
        )
    }
    
    init(
        aiList: ReminderAIList
    ) {
        self.listType = .aiList
        self.newSmartList = ReminderSmartList.getDefaultSmartList()
        self.newList = ReminderList.getDefaultList()
        self.title = ""
        self.systemImage = "list.bullet"
        self.color =  AppColors.listBlue
        self.aiListLabel = aiList.label
        self.smartListQueryState = SmartListQueryState(
            .all,
            []
        )
        self.newAIList = aiList
        
    }
    

    private func saveReminderList() async {
        newList.ekCalendar = newList.ekCalendar ?? EKCalendar(
            for: .reminder,
            eventStore: EventKitSyncService.shared!.eventStore
        )
        newList.ekCalendar?.title = title
        newList.color = color
        newList.systemImage = systemImage
        newList.ekCalendar?.cgColor = color.cgColor
        newList.title = title
        if listType == .list {
            do {
                try await EventKitSyncService.shared?.updateCalendar(newList)
            } catch {
                errorMessage = error.localizedDescription
                isShowingError = true
            }
        }
    }
    
    private func saveAIList(context: ModelContext) async throws {
        newAIList.label = aiListLabel
        do {
            newAIList.remindersId = try await EventKitSyncService.shared?.mlService?
                .updateAIList(aiListLabel) ?? []
            if newAIList.persistentModelID.storeIdentifier != nil {
                try context.save()
            }
            else{
                context.insert(newAIList)
                try context.save()
            }
        }
        catch{
            print("Error saving AI List: \(error)")
        }

    }
    
    private func saveSmartList(context: ModelContext) async throws{
        newSmartList.title = title
        newSmartList.systemImage = systemImage
        newSmartList.colorHex = color.hexString
        newSmartList.queries = smartListQueryState.buildQueries()
        newSmartList.matchingRule = smartListQueryState.matchingRule
        
        if newSmartList.persistentModelID.storeIdentifier != nil {
            try context.save()
        }
        else{
            context.insert(newSmartList)
            try context.save()
        }
    }
    
    func saveList(context: ModelContext) async throws {
        switch listType {
        case .list:
            await saveReminderList()
        case .smartList:
            try await saveSmartList(context: context)
        case .aiList:
            try await saveAIList(context: context)
        }
        
    }

}
