//
//  AddListScreen.swift
//  Reminders
//
//  Created by Максим Грищенков on 17.08.2025.
//

import SwiftUI

struct FormListScreen: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @StateObject private var state: FormListState

    @State private var error: String? = nil
    @State private var showFilterEditor: Bool = false
    private let colors: [Color] = [
        .red, .orange, .yellow, AppColors.listGreen, AppColors.listLightCyan,
        AppColors.listBlue,
        AppColors.listIndigo, AppColors.listPink, AppColors.listAccentPurple,
        AppColors.listWarmBrown,
        AppColors.listGray, AppColors.listBeige,
    ]

    private let reminderIcons: [String] = [
        "checkmark.circle.fill",
        "list.bullet",
        "bell.fill",
        "flag.fill",
        "star.fill",
        "calendar",
        "clock.fill",
        "note.text",
        "square.and.pencil",
        "tag.fill",
    ]

    init(list: ReminderList? = nil) {
        if let list {
            _state = StateObject(wrappedValue: FormListState(list: list))
        } else {
            _state = StateObject(wrappedValue: FormListState())
        }
    }

    init(smartList: ReminderSmartList? = nil) {
        if let smartList {
            _state = StateObject(
                wrappedValue: FormListState(smartList: smartList)
            )
        } else {
            _state = StateObject(wrappedValue: FormListState())
        }
    }

    init(aiList: ReminderAIList? = nil) {
        if let aiList {
            _state = StateObject(wrappedValue: FormListState(aiList: aiList))
        } else {
            _state = StateObject(wrappedValue: FormListState())
        }
    }

    private let adaptiveColumn = [
        GridItem(.adaptive(minimum: 45))
    ]

    var body: some View {
        NavigationStack {

            ZStack(alignment: .top) {
                Form {
                    if state.listType != .aiList {
                        Section {
                            VStack(spacing: 0) {
                                ZStack(alignment: .center) {
                                    Circle().fill(state.color)
                                        .frame(width: 100, height: 100)
                                        .shadow(
                                            color: state.color.opacity(0.3),
                                            radius: 10
                                        )
                                    Image(systemName: state.systemImage)
                                        .resizable()
                                        .fontWeight(.semibold)
                                        .scaledToFit()
                                        .frame(width: 50, height: 50)
                                        .foregroundStyle(.white)
                                }.frame(maxWidth: .infinity).padding(5)
                                TextField("List name", text: $state.title)
                                    .padding(10)

                                    .multilineTextAlignment(.center)
                                    .font(
                                        .system(size: 24, weight: .semibold)
                                    )
                                    .background(.secondary.opacity(0.2))
                                    .clipShape(
                                        RoundedRectangle(cornerRadius: 16)
                                    ).padding(.top, 10)

                            }
                        }
                    }
                    if state.listType == .aiList {
                        Section {

                            ZStack(alignment: .center) {
                                Circle()
                                    .frame(width: 100, height: 100)
                                    .foregroundStyle(getAIGradient())
                                    .mask {
                                        Circle().stroke(lineWidth: 8).blur(
                                            radius: 15
                                        )
                                    }
                                    .shadow(
                                        color: state.color.opacity(0.3),
                                        radius: 10
                                    )
                                Image(systemName: "apple.intelligence")
                                    .resizable()
                                    .fontWeight(.regular)
                                    .scaledToFit()
                                    .frame(width: 70, height: 70)
                                    .foregroundStyle(
                                        getAIGradient().opacity(0.7)
                                    )
                            }.frame(maxWidth: .infinity).padding(5)

                        }
                    }
                    if state.listType == .aiList {
                        Picker(
                            "Select list type",
                            selection: $state.aiListLabel
                        ) {
                            ForEach(
                                AIListLabel.allCases,
                                id: \.self
                            ) { label in
                                Text(label.stringValue).tag(label)
                            }
                        }.pickerStyle(
                            .inline
                        )
                    }
                    if state.listType == .smartList {
                        Button(action: { showFilterEditor.toggle() }) {
                            HStack {
                                Text("Edit Filters")
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .fontWeight(.bold)
                                    .foregroundStyle(.tertiary)
                            }
                        }.tint(.primary)
                            .sheet(isPresented: $showFilterEditor) {
                                NavigationStack {
                                    SmartQueryPickerView(
                                        state: state.smartListQueryState
                                    ).toolbar {
                                        ToolbarItem(
                                            placement: .navigationBarLeading
                                        ) {
                                            Button(
                                                "Cancel",
                                                systemImage: "xmark",
                                                role: .cancel
                                            ) {
                                                showFilterEditor = false
                                            }
                                        }

                                        ToolbarItem(
                                            placement:
                                                .navigationBarTrailing
                                        ) {
                                            Button(
                                                "Done",
                                                systemImage: "checkmark",
                                                role: .confirm
                                            ) {
                                                showFilterEditor = false
                                            }
                                        }
                                    }.navigationTitle("Filters")
                                        .navigationBarTitleDisplayMode(
                                            .inline
                                        )
                                }
                            }
                    }
                    if state.listType != .aiList {
                        Section {
                            LazyVGrid(columns: adaptiveColumn, spacing: 10) {
                                ForEach(reminderIcons, id: \.self) { item in
                                    SystemImagePick(
                                        systemImage: item,
                                        isSelected: item == state.systemImage
                                    ) {
                                        state.systemImage = item
                                    }
                                }
                            }
                        }

                        Section {
                            LazyVGrid(columns: adaptiveColumn, spacing: 10) {
                                ForEach(colors, id: \.self) { item in
                                    CirclePick(
                                        item: item,
                                        isSelected: item.hexString
                                            == state.color.hexString
                                    ) {
                                        state.color = item
                                    }
                                }
                            }
                        }
                    }

                }.animation(.linear, value: state.listType)

                Picker("List type", selection: $state.listType) {
                    Text("Default list").tag(ListType.list)
                    Text("Smart List").tag(ListType.smartList)
                    Text("AI List").tag(ListType.aiList)
                }.pickerStyle(.palette)
                    .padding(.horizontal, 20)

            }
            .listSectionSpacing(.compact)
            .contentMargins(.top, 45)
            .navigationTitle("Create List")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel", systemImage: "xmark", role: .cancel) {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save", systemImage: "checkmark", role: .confirm) {
                        Task {
                            do {
                                try await state.saveList(context: context)
                                dismiss()
                            } catch {
                                self.error = error.localizedDescription
                            }
                        }
                    }

                }
            }
            .alert("Creation error", isPresented: .constant(error != nil)) {
                VStack {
                    Text(error ?? "Unknown error")

                    Button("OK") {
                        error = nil
                    }
                }
            }

        }
    }
}

#Preview {
    NavigationStack {
        EmptyView()
    }.sheet(isPresented: .constant(true)) {
        FormListScreen(list: ReminderList.getDefaultList())
    }
}
