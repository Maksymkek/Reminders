//
//  RemindersList.swift
//  Reminders
//
//  Created by Максим Грищенков on 16.07.2025.
//

import SwiftData
import SwiftUI
import Swipy

struct RemindersList: View {
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject private var syncService: EventKitSyncService
    @Query var lists: [ReminderList]
    @State private var listToEdit: ReminderList? = nil
    @State private var hitTest: Bool = false
    @State private var dragOffset: CGSize = .zero
    
    init( mockLists: [ReminderList]? = nil) {
        self.mockLists = mockLists
    }

    var mockLists: [ReminderList]?

    private var data: [ReminderList] {
        mockLists ?? lists
    }

    var body: some View {
        if !data.isEmpty {
            LazyVStack(spacing: 0) {
                ForEach(data) {
                    list in

                    CustomReminderListRow(
                        list,
                        isFirst: data.first == list,
                        isLast: data.last == list,
                    )

                }
                

                .sheet(item: $listToEdit) {
                    list in
                    FormListScreen(list: list)
                }
            }
            .clipShape(
                RoundedRectangle(cornerRadius: 24)
            )
            
            
         
        } else {

            Text("No lists found").padding()

        }

    }
}

#Preview("Mock Reminders List") {
    // Build a non-throwing in-memory ModelContainer for previews
    let container: ModelContainer = {
        if let c = try? ModelContainer(
            for: Reminder.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        ) {
            return c
        } else {
            // Fallback: use the default in-memory schema to ensure preview works
            // This should not fail in practice, but guarantees the closure is non-throwing
            return try! ModelContainer(
                for: Reminder.self,
                configurations: ModelConfiguration(isStoredInMemoryOnly: true)
            )
        }
    }()

    return NavigationStack {
        ZStack {
            AppColors.background.ignoresSafeArea()
            ScrollView {
                RemindersList(
                    mockLists: [
                        ReminderList.getDefaultList(),
                        ReminderList.getDefaultList(),
                        ReminderList.getDefaultList(),
                    ]
                    
                )
                .environmentObject(
                    EventKitSyncService(modelContext: container.mainContext)
                )

            }
            .padding(.horizontal)

        }
    }
}
