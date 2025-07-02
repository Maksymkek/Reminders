//
//  MeasureSizeViewExtension.swift
//  Reminders
//
//  Created by Максим Грищенков on 15.11.2025.
//

import SwiftUI

struct SizeKey: PreferenceKey {
    static var defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = max(value, nextValue())
    }
}

extension View {
    func measureHeight(_ onChange: @escaping (CGFloat) -> Void) -> some View {
        background(
            GeometryReader { proxy in
                Color.clear
                    .preference(key: SizeKey.self, value: proxy.size.height)
            }
        )
        .onPreferenceChange(SizeKey.self, perform: onChange)
    }
}
