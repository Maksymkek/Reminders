//
//  TagList.swift
//  Reminders
//
//  Created by Максим Грищенков on 07.10.2025.
//
import SwiftUI
import _SwiftData_SwiftUI

struct TagIDPicker: View {
    @Binding var selectedTags: [String]
    @Query private var tags: [Tag]
    private var context: ModelContext
    @Environment(\.dismiss) private var dismiss
    @State private var showTagForm = false
    
    init(
        selectedTags: Binding<[String]>,
        _ context: ModelContext,
        
    ) {
        self._selectedTags =  selectedTags
        self.context = context
      
    }
    
    private func toggle(_ item: String) {
        if let index = selectedTags.firstIndex(of: item) {
            selectedTags.remove(at: index)
        } else {
            selectedTags.append(item)
        }
    }
    
    var body: some View {
        NavigationStack {
            List(tags, id: \.self) { item in
                Button(action: {
                    withAnimation (.bouncy(duration: 0.2)) {
                        toggle(item.title)
                    }
                }) {
                    HStack {
                        Label {
                            Text(item.title)
                                .foregroundStyle(AppColors.text)
                        } icon: {
                            Image(systemName: "tag.fill")
                                .foregroundStyle(item.color)
                        }
                        Spacer()
                        Image(systemName:"checkmark")
                            .scaleEffect(
                                selectedTags
                                    .contains(item.title) ? 1 : 0
                            )
                           
                    }
                }
               
            }
            .sheet(isPresented: $showTagForm) {
                NavigationStack {
                    FormTag(Tag(title: "", colorHex: Color.blue.hexString), context)
                }
                .presentationDetents([.medium])
            }
            .navigationTitle("Select Tags")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarSpacer(placement: .bottomBar)
                ToolbarItem(placement: .bottomBar) {
                    Button("Add", systemImage: "plus", role: .confirm) {
                        showTagForm = true
                    }
                }
            }

        }
    }
}

struct TagPicker: View {
    @Binding var selectedTags: [Tag]
    @Query private var tags: [Tag]
    @Environment(\.dismiss) private var dismiss
    private var context: ModelContext
    @State private var showTagForm = false
    
    init(
        selectedTags: Binding<[Tag]>,
        _ context: ModelContext,
        
    ) {
        self._selectedTags = selectedTags
        self.context = context
      
    }
    
    private func toggle(_ item: Tag) {
        if let index = selectedTags.firstIndex(of: item) {
            selectedTags.remove(at: index)
        } else {
            selectedTags.append(item)
        }
    }
    
    var body: some View {
        NavigationStack {
            MultiPicker(
                selections: $selectedTags,
                items: tags
            ) { tag in
               
                HStack {
                    Label {
                        Text(tag.title)
                            .foregroundStyle(AppColors.text)
                    } icon: {
                        Image(systemName: "tag.fill")
                            .foregroundStyle(tag.color)
                    }
                    
                }
                
               
            }
            .sheet(isPresented: $showTagForm) {
                NavigationStack {
                    FormTag(Tag(title: "", colorHex: Color.blue.hexString), context)
                }
                .presentationDetents([.medium])
            }
            .navigationTitle("Select Tags")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarSpacer(placement: .bottomBar)
                ToolbarItem(placement: .bottomBar) {
                    Button("Add", systemImage: "plus", role: .confirm) {
                        showTagForm = true
                    }
                }
            }

        }
    }
}

#Preview {
   
}
