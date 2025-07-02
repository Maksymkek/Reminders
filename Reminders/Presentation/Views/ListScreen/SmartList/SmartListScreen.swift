//
//  SmartListScreen.swift
//  Reminders
//
//  Created by Максим Грищенков on 11.11.2025.
//

import SwiftData
import SwiftUI

struct SmartListView: View {
    @EnvironmentObject private var syncService: EventKitSyncService
    @Environment(\.modelContext) private var modelContext
    @State var smartList: ReminderSmartList
    @Query private var reminders: [Reminder]
    
    init(smartList: ReminderSmartList) {
        self._smartList = State(wrappedValue: smartList)
        let predicate = FilterQuery.buildPredicate(from: smartList)
        self._reminders = Query(
            filter: predicate,
            sort: \.title
        )
    }

    var body: some View {
        Group {
            if reminders.isEmpty {
                Text("No reminders")
            } else {
                List {
                    ForEach(reminders) { reminder in
                       let _ = syncService.syncReminder(reminder)
                       
                        CompactReminderView(
                            reminder: reminder,
                            tint: smartList.color
                        )
                    }
                    .listRowSeparator(.hidden)
                    .listRowInsets(.vertical, 10)
                    .listRowBackground(Color.clear)
                }
                .listStyle(.plain).animation(.default, value: reminders)
            }
        }
    }
}



#Preview {
    let list: ReminderList = ReminderList.getDefaultList()
    //    SmartListView(smartList: ReminderSmartList(name: "Preview", queries: []))
}
