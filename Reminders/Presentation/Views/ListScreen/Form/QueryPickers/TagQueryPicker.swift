//
//  TagQueryPicker.swift
//  Reminders
//
//  Created by Максим Грищенков on 05.10.2025.
//

import SwiftData
import SwiftUI

struct TagQueryPicker: FilterQueryPicker {
    @ObservedObject var state: TagQueryState
    @Environment(\.modelContext) private var context
    @Query private var filteredTags: [Tag]
    @State private var showTagPicker = false
    @State private var tagToEdit: Tag? = nil
    @State private var firstAppear = true

    init(
        state: TagQueryState,
        showTagForm: Bool = false,
        tagToEdit: Tag? = nil
    ) {
        self.state = state
        let tagsIdentifiers = state.tagsIdentifiers
        let filter = #Predicate<Tag> {
            tag in
            return tagsIdentifiers.contains(tag.id)
        }
        self._filteredTags = Query(filter: filter)
        self.showTagPicker = showTagForm
        self.tagToEdit = tagToEdit
    }

    var body: some View {
        LabelPicker(labelOptionPickable: state).onAppear {
            guard firstAppear else { return }
            state.selectedTags = filteredTags
            firstAppear = false
        }
        if ["any selected tags", "all selected tags"].contains(
            state.selectedOption
        ) {
            ZStack(alignment: .leading) {
                ScrollView(.horizontal) {
                    LazyHStack {
                        ForEach(state.selectedTags, id: \.self) { tag in

                            HStack {
                                Image(systemName: "tag.fill")
                                    .font(.caption)
                                    .foregroundStyle(tag.color)
                                Text(tag.title)
                                Button(
                                    action: {
                                        state.selectedTags
                                            .removeAll(
                                                where: {
                                                    $0.persistentModelID
                                                        == tag.persistentModelID
                                                })
                                    }
                                ) {
                                    Image(systemName: "xmark.circle.fill")
                                        .tint(.gray)
                                }
                            }.padding(.leading, 10)
                                .padding(.trailing, 3)
                                .padding(.vertical, 3)

                                .background(.quaternary.opacity(0.5))
                                .clipShape(.capsule)
                        }
                    }
                }
                Button(
                    action: {
                        showTagPicker = true
                    }) {
                        Image(systemName: "plus")

                    }.buttonStyle(.borderedProminent)
                    .background(.ultraThinMaterial).clipShape(.capsule)
                    .tint(.blue.opacity(0.7))
                    .padding(
                        .leading,
                        15
                    )

            }.listRowInsets(.horizontal, 0).contentMargins(.leading, 70)
                .sheet(
                    isPresented: $showTagPicker,
                    onDismiss: {
                        state.updateTagsIdentifiers()
                    }
                ) {
                    TagPicker(
                        selectedTags: $state.selectedTags, context
                    )
                }
                .sheet(item: $tagToEdit) {
                    tag in
                    FormTag(tag, context).presentationDetents([.medium])
                }
        }
    }
}

#Preview {
    Form {
        TagQueryPicker(
            state: TagQueryState()
        )
    }
}
