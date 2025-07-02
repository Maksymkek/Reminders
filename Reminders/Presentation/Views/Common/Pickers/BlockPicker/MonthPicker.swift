//
//  MonthPicker.swift
//  Reminders
//
//  Created by Максим Грищенков on 13.09.2025.
//

import SwiftUI

struct MonthPicker: View {
    let selectMonth: (NSNumber) -> Void
    private var selectedMonth: [NSNumber]

    init(
        selectMonth: @escaping (NSNumber) -> Void,
        selectedMonthes: [NSNumber] = []
    ) {
        self.selectMonth = selectMonth
        self.selectedMonth = selectedMonthes
    }
    
    private func monthName(from number: Int, locale: Locale = .current) -> String {
        let formatter = DateFormatter()
        formatter.locale = locale
        return formatter.shortMonthSymbols[number - 1]
    }

    var body: some View {
        BlockPicker(
            selectAction: selectMonth,
            selectedObjects: selectedMonth,
            columns: Array.init(repeating: GridItem(.flexible(),spacing: 0), count: 4),
            itemBuilder: { num in
                Text(monthName(from: num.intValue)).fontWeight(.regular)
            },
            amountOfItems: 13,
            aspectRatio: 1.7
        )
            
    }
}

#Preview {
    VStack(spacing: 24) {
        // Вариант А: внутри Form без белого фона и без скруглений
        Form {
            MonthPicker(selectMonth: { num in }, selectedMonthes: [2, 1, 4])
                .listRowInsets(
                    EdgeInsets(top: 0, leading: 0, bottom: 0, trailing: 0)
                )
               // .listRowBackground(Color.white)  // убрать фон строки
        }
   
    }
}
