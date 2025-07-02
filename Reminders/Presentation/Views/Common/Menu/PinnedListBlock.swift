//
//  MenuBlock.swift
//  Reminders
//
//  Created by Максим Грищенков on 16.07.2025.
//

import SwiftData
import SwiftUI

class PinnedBlockModel {
    let color: Color
    let list: ListProtocol
    let systemImageStyle: AnyShapeStyle
    let textColor: Color
    let backGroundStyle: AnyShapeStyle
    let backGroundColor: Color
    init(list: ListProtocol) {
        self.list = list
        if list.type == .aiList {
            let gradient = getAIGradient()
            color = .clear
            systemImageStyle = AnyShapeStyle(gradient.opacity(0.6))
            textColor = AppColors.text.opacity(0.8)
            backGroundColor = AppColors.listBackground
            backGroundStyle = AnyShapeStyle(gradient)

        } else {
            color = list.color
            systemImageStyle = AnyShapeStyle(.white.opacity(0.8))
            textColor = .white.opacity(0.8)
            backGroundColor = .white
            backGroundStyle = AnyShapeStyle(
                LinearGradient(
                    colors: [
                        list.color.opacity(0.6),
                        list.color.opacity(0.8),
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
        }
    }
}

struct PinnedListBlock: View {
    @EnvironmentObject private var syncService: EventKitSyncService
    @Environment(\.modelContext) private var context: ModelContext
    let alignment: Alignment
    var model: PinnedBlockModel
    @State private var remindersCount: Int = 0
    init(
        alignment: Alignment = .leading,
        model: PinnedBlockModel
    ) {
        self.alignment = alignment
        self.model = model

    }

    var body: some View {

        NavigationLink(
            destination: ListScreen(
                title: model.list.title,
                tintColor: model.list.color,
            ) {
                RemindersListView(list: model.list)
                    .environmentObject(syncService)
            }.environmentObject(
                syncService
            )
        ) {

            VStack(alignment: .leading, spacing: 5) {
                HStack {
                    Image(systemName: model.list.systemImage)

                        .foregroundStyle(
                            model.systemImageStyle
                        )

                    Spacer()
                    if model.list.previewRemindersCount {
                        Text(remindersCount.description).fontWeight(.semibold)
                    }
                }.font(
                    .system(size: 28)
                )
                Text(model.list.title)
                    .lineLimit(1)
                    .font(
                        .system(size: 16, weight: .semibold, design: .rounded)
                    )
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .foregroundStyle(
                model.textColor
            )

        }
        .padding(.all, 10)
        .frame(
            idealWidth: .infinity,
            maxWidth: .infinity,
            idealHeight: 80,
            maxHeight: 80,
            alignment: alignment
        )
        .background(
            RoundedRectangle(cornerRadius: 20)
                .foregroundStyle(
                    model.backGroundStyle

                ).mask({
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(lineWidth: 6)
                        .blur(radius: 8)
                })
        )
        .background(
            RoundedRectangle(cornerRadius: 20)
                .foregroundStyle(
                    LinearGradient(
                        colors: [
                            model.color.opacity(0.6),
                            model.color.opacity(0.8),
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        )
        .background(
            model.backGroundColor
        )
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .onAppear {
            if model.list.previewRemindersCount {
                Task {
                    remindersCount =
                        try context
                        .fetchCount(
                            FetchDescriptor<Reminder>(
                                predicate: model.list.predicate
                            )
                        )
                }
            }
        }
    }
}

#Preview {
    var mockRepo = getStandartSmartReminderList()[2]
    let v = PinnedListBlock(model: PinnedBlockModel(list: mockRepo))
        .frame(maxWidth: 200, maxHeight: 100, alignment: .center)
    var mockAIList = ReminderAIList.getDefaultAIList()

    let p = PinnedListBlock(model: PinnedBlockModel(list: mockAIList))
        .frame(maxWidth: 200, maxHeight: 100, alignment: .center)
    Group {
        p
        v
    }
}
