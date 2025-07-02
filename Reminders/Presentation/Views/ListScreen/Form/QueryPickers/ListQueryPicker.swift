//
//  ListQueryPicker.swift
//  Reminders
//
//  Created by Максим Грищенков on 05.10.2025.
//
import SwiftUI
import _SwiftData_SwiftUI

struct ListQueryPicker: FilterQueryPicker {
    @ObservedObject var state: ListQueryState
    @Query private var allLists: [ReminderList]
    @State private var firstAppear = true

    init(state: ListQueryState) {
        self.state = state
        let listsIdentifiers = state.listsIdentifiers
    }

    var body: some View {
        LabelPicker(labelOptionPickable: state)
        if state.selectedOption != "off" {
            NavigationLink(
                destination: {
                    NavigationStack {
                        List(allLists, id: \.self) { item in
                            Button(
                                action: {
                                    withAnimation(.bouncy(duration: 0.2)) {
                                        toggle(item: item)
                                    }
                                }) {
                                    HStack {
                                        ReminderListLabel(
                                            title: item.title,
                                            imageName: item.systemImage,
                                            color: item.color
                                        ).foregroundStyle(.black)
                                        Spacer()
                                        Image(systemName: "checkmark")
                                            .scaleEffect(
                                                state.listsIdentifiers
                                                    .contains(
                                                        item.calendarIdentifier
                                                    ) ? 1.0 : 0.0
                                            )

                                    }
                                }

                        }
                        .navigationTitle("Select lists")
                        .navigationBarTitleDisplayMode(.inline)
                    }
                },

            ) {
                HStack {
                    Text("Selected lists")
                    Spacer()
                    Text("\(state.listsIdentifiers.count)")
                        .foregroundStyle(.secondary)

                }

            }
        }
    }

    func toggle(item: ReminderList) {
        if state.listsIdentifiers
            .contains(item.calendarIdentifier)
        {
            var index = state.listsIdentifiers
                .firstIndex(
                    of: item.calendarIdentifier
                )
            if let unwrappedIndex = index {

                state.listsIdentifiers
                    .remove(
                        at: unwrappedIndex
                    )
            }
        } else {
            state.listsIdentifiers
                .append(item.calendarIdentifier)
        }
    }
}

#Preview {
    NavigationStack {
        Form {
            ListQueryPicker(state: ListQueryState())
        }
    }
}
