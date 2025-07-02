internal import Combine
import SwiftData
//
//  CustomListRow.swift
//  Reminders
//
//  Created by Максим Грищенков on 19.07.2025.
//
import SwiftUI
import SwipeActions
import Swipy

struct CustomReminderListRow: View {

    var list: ListProtocol
    var isLast: Bool = false
    var isFirst: Bool = false
    @State private var isPresented: Bool = false
    @Environment(\.modelContext) private var context: ModelContext
    @EnvironmentObject private var syncService: EventKitSyncService
    @State private var isOpenSwipeActions: Bool = false
    @State private var isShowingEditForm: Bool = false
    @State private var corners: CGFloat = .zero
    @State private var remindersCount: Int = 0

    init(_ list: ListProtocol, isFirst: Bool, isLast: Bool) {
        self.list = list
        self.isFirst = isFirst
        self.isLast = isLast
    }

    var body: some View {
        SwipeView {
            VStack(spacing: 0) {
                Spacer(minLength: 12)
                HStack {
                    ReminderListLabel(
                        title: list.title,
                        imageName: list.systemImage,
                        color: list.color,
                        isCircled: true
                    ).foregroundStyle(Color.text)
                    Spacer()
                    Text(remindersCount.description).foregroundStyle(.secondary)
                    Image(systemName: "chevron.right")
                        .foregroundStyle(.separator)
                        .fontWeight(.medium)
                }

                .navigationDestination(
                    isPresented: $isPresented,
                    destination: {
                        ListScreen(
                            title: list.title,
                            tintColor: list.color,
                            list:  list.type == .list ? list as? ReminderList : nil

                        ) {
                            RemindersListView(list: list)

                        }.environmentObject(
                            syncService
                        )
                    }
                )
                Spacer(minLength: 12)

                if !isLast {
                    Divider().padding(.leading, 42)

                }

            }
            .contentShape(Rectangle())
            .padding(.horizontal, 14)
            .background(.listBackground)
            .clipShape(RoundedRectangle(cornerRadius: corners))
            .onTapGesture {
                isPresented.toggle()
            }
        } trailingActions: { _ in
            Button {
                isShowingEditForm = true
            } label: {
                Image(systemName: "info")
                    .background(
                        Circle().fill(.gray).frame(width: 40, height: 40)
                    )
            }.foregroundStyle(.white)
            Button {
            } label: {
                Image(systemName: "trash.fill").background(
                    Circle().fill(.red).frame(width: 40, height: 40)
                )
            }.foregroundStyle(.white)
        }.swipeMinimumDistance(30).swipeActionWidth(50)
            .onAppear {
                Task {
                    remindersCount =
                        try context
                        .fetchCount(
                            FetchDescriptor<Reminder>(
                                predicate: list.predicate
                            )
                        )
                }
            }

            .sheet(isPresented: $isShowingEditForm) {
                if list.type == .list {
                    var _ = syncService.syncCalendar(list as! ReminderList)
                }
                list.editFormScreen
            }

    }
}
