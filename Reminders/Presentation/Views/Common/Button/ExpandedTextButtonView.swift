//
//  ExpandedView.swift
//  Reminders
//
//  Created by Максим Грищенков on 08.09.2025.
//
import SwiftUI

struct ExpandedTextButtonView<Content: View, Label: View>: View {
    @State private var isExpanded: Bool = false
    var maxHeight: CGFloat
    @ViewBuilder var content: () -> Content
    @ViewBuilder var label: () -> Label

    init(
        maxHeight: CGFloat = 150,
        @ViewBuilder label: @escaping () -> Label,
        @ViewBuilder content: @escaping () -> Content
    ) {
        self.label = label
        self.content = content
        self.maxHeight = maxHeight
    }

    var body: some View {
        VStack(spacing: 0) {
            Button(action: {
                withAnimation {
                    isExpanded.toggle()
                }
            }) {
                // ВАЖНО: хит-зона = размеру label
                label()
            }
            .buttonStyle(.borderless )// отключаем «list row» стиль
            .foregroundStyle(.primary)

            AnimatingCollapse(
                targetProgress: isExpanded ? 1.0 : 0.0,
                maxHeight: maxHeight,
                anchor: .top
            ) {
                content()
            }
        }
    }
}


