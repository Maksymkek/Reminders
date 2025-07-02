//
//  RemindersList.swift
//  Reminders
//
//  Created by Максим Грищенков on 26.08.2025.
//

import SwiftUI
import SwiftData

struct RemindersListView: View {
    @EnvironmentObject private var syncService: EventKitSyncService
    @State var list: ListProtocol
    @Query private var reminders: [Reminder]
    @State private var sortBy: SortBy
    @State private var sortOrder: SortOrder
    
    
    init(list: ListProtocol) {
        self._list = State(wrappedValue: list)
        self._reminders = Query(
            filter: list.predicate,
            sort: \.title
        )
        sortBy = list.sortSettings.sortBy
        sortOrder = list.sortSettings.sortOrder
    }
    
    var body: some View {
        if(reminders.isEmpty){
            Text("No reminders")
        }
            List{
                ForEach(reminders) { reminder in
                    
                    syncService.syncReminder(reminder)
                    
                    return CompactReminderView(
                        reminder: reminder,
                        tint: list.color
                    )
                }.listRowSeparator(.hidden)
                    .listRowInsets(.vertical,10)
                    .listRowBackground(Color.clear)
            }.listStyle(.plain).animation(.default,value: reminders)
            .toolbar{
                ToolbarItem {
                    Menu{
                        Button("Show completed", systemImage: "eye.slash", action: {})
                        Button("Show overdue",systemImage: "eye", action: {})
                        Picker(selection: $sortBy) {
                            ForEach(SortBy.allCases, id: \.self){ value in
                                Text(value.rawValue).tag(value)
                            }
                           
                        }  label: {
                            Label("Sort By", systemImage: "arrow.up.arrow.down")
                            Text(sortBy.rawValue)
                        }
                        .pickerStyle(.menu)
                        Picker( selection: $sortOrder){
                            ForEach(
                                SortOrder.allCases,
                                id: \.self
                            ){ value in
                                Text(value.rawValue).tag(value)
                            }
                        } label: {
                            Label("Sort Order", systemImage: "arrow.up.arrow.down")
                            Text(sortOrder.rawValue)
                        }
                        .pickerStyle(.menu)
                    }
                    label:{
                        Image(systemName: "ellipsis")
                    }
                    
                }
            }
            
        
    }
}

#Preview{
    let list: ReminderList = ReminderList.getDefaultList()
   
    NavigationStack {
        RemindersListView(list: list)
    }
}
