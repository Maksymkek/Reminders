//
//  AnimatingCollapse.swift
//  Reminders
//
//  Created by Максим Грищенков on 15.09.2025.
//
import SwiftUI

struct AnimatingCollapse<Content: View>: View, Animatable {
    var targetProgress: CGFloat
    var maxHeight: CGFloat
    var anchor: UnitPoint = .top
    @ViewBuilder var content: () -> Content

    var animatableData: CGFloat {
        get { currentProgress }
        set { currentProgress = newValue }
    }

    private var currentProgress: CGFloat = 0

    init(
        targetProgress: CGFloat,
        maxHeight: CGFloat,
        anchor: UnitPoint = .top,
        @ViewBuilder content: @escaping () -> Content
    ) {
        self.targetProgress = targetProgress
        self.maxHeight = maxHeight
        self.anchor = anchor
        self.content = content
        self.currentProgress = targetProgress
    }

    var body: some View {
        let p = max(currentProgress, 0)
        let height = maxHeight * p
        let scale = max(p, 0)
        let d = print(height)

        content()
            .scaleEffect(scale, anchor: anchor)
            .opacity(p)
            .frame(height: height, alignment: .top)
            .clipped()
    }
}
