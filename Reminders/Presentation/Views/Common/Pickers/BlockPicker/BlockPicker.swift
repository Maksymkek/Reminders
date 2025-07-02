//
//  BlockPicker.swift
//  Reminders
//
//  Created by Максим Грищенков on 13.09.2025.
//

//
//  DayPicker.swift
//  Reminders
//
//  Created by Максим Грищенков on 09.09.2025.
//

import SwiftUI

struct BlockPicker<Item: View>: View {
    // 7 гибких колонок: равномерно делят доступную ширину
    let columns: [GridItem]
    let selectAction: (NSNumber) -> Void
    private var selectedObjects: [NSNumber]
    var amountOfItems: Int
    @ViewBuilder var itemBuilder: (NSNumber) -> Item
    var aspectRatio: CGFloat = 1.0
    

    init(
        selectAction: @escaping (NSNumber) -> Void,
        selectedObjects: [NSNumber] = [],
        columns: [GridItem],
        itemBuilder: @escaping (NSNumber) -> Item,
        amountOfItems: Int,
        aspectRatio: CGFloat = 1.0
    ) {
        self.selectAction = selectAction
        self.selectedObjects = selectedObjects
        self.columns = columns
        self.itemBuilder = itemBuilder
        self.amountOfItems = amountOfItems
        self.aspectRatio = aspectRatio
    }

    var body: some View {
        LazyVGrid(
            columns: columns,
            alignment: .center,
            spacing: 0
        ) {
            ForEach(1..<amountOfItems, id: \.self) { num in
                let nsNum = NSNumber(value: num)
                let isSelected: Bool = selectedObjects.contains(nsNum)
                Button(action: {
                    withAnimation(.easeInOut(duration: 0.1)) {
                        selectAction(nsNum)
                    }

                }) {
                    ZStack {

                        Rectangle()
                            .fill(
                                isSelected ? Color.blue : AppColors.listBackground
                            )

                        itemBuilder(nsNum)
                            .foregroundStyle(isSelected ? .white : .primary)
                            .fontWeight(.medium)

                    }

                    .aspectRatio(aspectRatio, contentMode: .fit)

                    .overlay(
                        Rectangle()
                            .stroke(AppColors.background, lineWidth: 1)
                    )
                }.buttonStyle(.plain)
            }
        }

        .padding(.all, 0)  // без внешних отступов
    }
}

#Preview {
    VStack(spacing: 24) {
        Form {
            BlockPicker(
                selectAction: {num in},
                selectedObjects: [1,3,10],
                columns: Array.init(repeating: GridItem(.flexible(),spacing: 0), count: 4),
                itemBuilder: { num in
                    Text("\(num)")},
                amountOfItems: 13,
                aspectRatio: 1.7
            ).clipShape(RoundedRectangle(cornerRadius: 20))
            
            BlockPicker(
                selectAction: {num in},
                selectedObjects: [10,15,20,25],
                columns: Array.init(repeating: GridItem(.flexible(),spacing: 0), count: 7),
                itemBuilder: { num in
                    Text("\(num)")},
                amountOfItems: 32,
                aspectRatio: 1
            ).clipShape(RoundedRectangle(cornerRadius: 20))
        }
    }
    //.background(Color.black.ignoresSafeArea())
}
