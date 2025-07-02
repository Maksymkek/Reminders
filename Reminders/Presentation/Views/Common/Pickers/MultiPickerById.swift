////
////  MultiPickerById.swift
////  Reminders
////
////  Created by Максим Грищенков on 12.11.2025.
////
//
//import SwiftUI
//
//struct MultiPickerById<Content : View, Item: Hashable>: View {
//    @Binding var selectionIds: [String]
//    let items: [Item]
//    let label: (Item) -> Content
//    let minimumSelectionCount: Int
//    
//
//    init(
//        selectionIds: Binding<[String]>,
//        items: [Item],
//        minimumSelectionCount: Int = 1,
//        label: @escaping (Item) ->Content
//    ) {
//        self._selectionIds = selectionIds
//        self.items = items
//        self.minimumSelectionCount = minimumSelectionCount
//        self.label = label
//    }
//
//    var body: some View {
//        List(items, id: \.self) { item in
//            Button(action: {
//                withAnimation (.bouncy(duration: 0.2)) {
//                    toggle(item)
//                }
//            }) {
//                HStack {
//                    label(item)
//                    Spacer()
//                    Image(systemName:"checkmark")
//                        .scaleEffect(selectionIds.contains(item.) ? 1 : 0)
//                       
//                }
//            }
//           
//        }
//    }
//
//    private func toggle(_ item: Item) {
//        if let index = selections.firstIndex(of: item) {
//            if selections.count <= minimumSelectionCount { return }
//            selections.remove(at: index)
//        } else {
//            selections.append(item)
//        }
//    }
//}
//
//extension MultiPicker where Item: CustomStringConvertible, Content == Text {
//    init(
//        selections: Binding<[Item]>,
//        items: [Item],
//        minimumSelectionCount: Int = 1
//    ) {
//        self.init(
//            selections: selections,
//            items: items,
//            minimumSelectionCount: minimumSelectionCount
//        ) { item in
//            Text(item.description)
//                .foregroundStyle(.black)
//        }
//    }
//}
