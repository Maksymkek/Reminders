//
//  FormTag.swift
//  Reminders
//
//  Created by Максим Грищенков on 05.10.2025.
//

import SwiftData
import SwiftUI

struct FormTag: View {
    var tag: Tag
    @State private var newTag: Tag
    @Environment(\.dismiss) private var dismiss
    private var context : ModelContext
    private let colors: [Color] = [
        .blue, .purple, .pink, .red, .orange, .yellow,
        .green, .mint, .indigo, .brown,
        .gray, .cyan,
    ]
    private let adaptiveColumn = [
        GridItem(.adaptive(minimum: 45))
    ]

    init(_ tag: Tag, _ context: ModelContext) {
        self.tag = tag
        self.context = context
        self._newTag = State(initialValue: tag)
    }

    var body: some View {
        NavigationStack {
            Form {
                VStack(spacing: 15) {
                    ZStack(alignment: .center) {
                        Circle().fill(newTag.color.opacity(0.2))
                            .frame(width: 100, height: 100)
                            .tint(.white)

                        Image(systemName: "tag.fill")
                            .resizable()
                            .fontWeight(.semibold)
                            .scaledToFit()
                            .frame(width: 50, height: 50)
                            .foregroundStyle(newTag.color)
                    }.frame(maxWidth: .infinity).padding(5)
                    TextField("Tag name", text: $newTag.title)
                        .padding(10)
                        .multilineTextAlignment(.center)
                        .font(.system(size: 24, weight: .semibold))
                        .background(.secondary.opacity(0.2))
                        .clipShape(
                            RoundedRectangle(cornerRadius: 16)
                        )
                }
                Section {
                    LazyVGrid(columns: adaptiveColumn, spacing: 10) {
                        ForEach(colors, id: \.self) { item in
                            CirclePick(
                                item: item,
                                isSelected: item.hexString
                                    == newTag.colorHex
                            ) {

                                newTag.color = item
                            }
                        }
                    }
                }
            }
            .contentMargins(.top, 0)
            .navigationTitle("Tag form")
            .navigationBarTitleDisplayMode(.inline)
            .listSectionSpacing(.compact)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", systemImage: "xmark") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done", systemImage: "checkmark") {
                        do {
                            if !context.insertedModelsArray
                                .contains(where: { $0.id == newTag.id })
                            {
                                context.insert(newTag)
                            }
//                            if context.hasChanges {
//                                try context.save()
//                            }
                            dismiss()
                        } catch {
                            print("Error saving context: \(error)")
                        }
                    }.disabled(newTag.title.isEmpty)
                }
            }
        }
    }
}

#Preview {
//    FormTag(
//
//        Tag.init(
//            name: "Test",
//            colorHex: Color.blue.hexString,
//           
//        )
//
//    )
}
