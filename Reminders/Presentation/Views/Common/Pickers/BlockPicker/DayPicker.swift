//
//  DayPicker.swift
//  Reminders
//
//  Created by Максим Грищенков on 09.09.2025.
//

import SwiftUI

struct DayPicker: View {
    let selectDay: (NSNumber) -> Void
    private var selectedDays: [NSNumber]

    init(
        selectDay: @escaping (NSNumber) -> Void,
        selectedDays: [NSNumber] = []
    ) {
        self.selectDay = selectDay
        self.selectedDays = selectedDays
    }

    var body: some View {
        BlockPicker(
            selectAction: selectDay,
            selectedObjects: selectedDays,
            columns: Array.init(repeating: GridItem(.flexible(),spacing: 0), count: 7),
            itemBuilder: { num in
                Text("\(num)")},
            amountOfItems: 32,
            aspectRatio: 1
        ) // без внешних отступов
    }
}

#Preview {
    VStack(spacing: 24) {
        // Вариант А: внутри Form без белого фона и без скруглений
        Form {
            DayPicker(selectDay: { num in }, selectedDays: [23, 1, 4])
                .listRowInsets(
                    EdgeInsets(top: 0, leading: 0, bottom: 0, trailing: 0)
                )
                //.listRowBackground(Color.white)  // убрать фон строки
        }
        // убрать общий фон Form
        //.background(Color.black)          // фон под списком (чтобы не было белого)
        .frame(height: 300)

        // Вариант Б: вне Form — полный контроль
        DayPicker(selectDay: { num in }, selectedDays: [])
            .frame(maxWidth: .infinity)
            .background(Color.black)
            .padding(.horizontal, 16)
    }
    //.background(Color.black.ignoresSafeArea())
}
