//
//  ContentView.swift
//  Reminders
//
//  Created by Максим Грищенков on 02.07.2025.
//

internal import EventKit
import SwiftData
import SwiftUI

struct MainScreen: View {
    @Environment(\.modelContext) var modelContext
    @EnvironmentObject private var syncService: EventKitSyncService
    //var defaultLists: [ReminderList]
    @State var isShowingListForm = false
    @Query private var lists: [ReminderList]
    
    @State var isShowingReminderForm = false
    

    var body: some View {
        ScrollView {
            ReminderSmartLists().padding(.horizontal)
            HStack {
                Text("My Lists")
                    .font(.title2.bold())
                    .fontDesign(.rounded)
                Spacer()
            }.padding(.horizontal, 40).padding(.top, 16)
            RemindersList().padding(.horizontal)
        }
        .background(AppColors.background)
        .contentMargins(
            .top,
            0
        )
        .listSectionSpacing(.compact)
        
        .toolbar {
            ToolbarSpacer(.flexible, placement: .bottomBar)
            ToolbarItem(placement: .bottomBar) {
                Button("Add", systemImage: "plus", role: .confirm) {
                    isShowingReminderForm.toggle()
                }.disabled(lists.isEmpty)
                .sheet(
                    isPresented: $isShowingReminderForm,
                ) {
                    if let existDefaultList = syncService.getDefaultList() {
                        FormReminderView(
                            reminder: Reminder.getDefaultReminder(),
                            ekreminder: EKReminder(
                                eventStore: syncService.eventStore
                            ),
                            list: existDefaultList
                        )
                    }

                }
            }
            ToolbarItem {
                Button(
                    "Add list",
                    systemImage: "folder.badge.plus",
                ) {
                    isShowingListForm.toggle()
                }.sheet(
                    isPresented: $isShowingListForm,
                ) {
                    FormListScreen(list: nil)
                }
            }
           // ToolbarSpacer(.fixed)
            ToolbarItem {
                Button("Edit", systemImage: "line.3.horizontal.decrease") {
                    // действие добавления
                }
            }
        }

    }
}

#Preview {
    NavigationStack {
        MainScreen()
    }.environmentObject(AppState())
}
