//  Menu.swift
//  Reminders
//
//  Created by Максим Грищенков on 16.07.2025.
//

import SwiftData
import SwiftUI

struct ReminderSmartLists: View {
    //@ObservedObject var groupSmartListViewModel: GroupSmartListViewModel
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \ReminderSmartList.title) private var smartLists:
        [ReminderSmartList]
    @Query private var aiLists: [ReminderAIList]
    private var standartReminders: [ReminderSmartList] =
        getStandartSmartReminderList()
    private var columns: [GridItem] = [
        GridItem(.flexible(), spacing: 10),
        GridItem(.flexible(), spacing: 10),
    ]
    var body: some View {

        VStack(alignment: .leading, spacing: 0) {
            LazyVGrid(
                columns: columns,
                spacing: 10,
            ) {

                ForEach(
                    standartReminders + smartLists

                ) { list in

                    PinnedListBlock(
                        model: PinnedBlockModel(list: list)
                    )

                }
                ForEach(
                    aiLists

                ) { list in

                    PinnedListBlock(
                        model: PinnedBlockModel(list: list)
                    )

                }
            }
        }
    }
}

#Preview {
    NavigationStack {
        ScrollView {
            ReminderSmartLists().background(.white)
        }
    }
}
