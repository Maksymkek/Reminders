//
//  FlowLayout.swift
//  Reminders
//
//  Created by Максим Грищенков on 30.09.2025.
//

import SwiftUI

struct FlowLayout: Layout {
    var alignment: Alignment
    var spacing: CGFloat

    init(alignment: Alignment = .leading, spacing: CGFloat = 8) {
        self.alignment = alignment
        self.spacing = spacing
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.width ?? 0
        var totalHeight: CGFloat = 0
        var rowHeight: CGFloat = 0
        var rowWidth: CGFloat = 0

        for subview in subviews {
            let subviewSize = subview.sizeThatFits(.unspecified)
            if rowWidth + subviewSize.width + spacing > width {
                totalHeight += rowHeight + spacing
                rowWidth = subviewSize.width
                rowHeight = subviewSize.height
            } else {
                rowWidth += subviewSize.width + spacing
                rowHeight = max(rowHeight, subviewSize.height)
            }
        }
        totalHeight += rowHeight
        return CGSize(width: width, height: totalHeight)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard !subviews.isEmpty else { return }

        let subviewSizes = subviews.map { $0.sizeThatFits(.unspecified) }
        var currentX = bounds.minX
        var currentY = bounds.minY
        var rowHeight: CGFloat = 0
        var rowSubviews: [LayoutSubview] = []
        var rowSubviewSizes: [CGSize] = []

        for i in 0..<subviews.count {
            let subview = subviews[i]
            let subviewSize = subviewSizes[i]

            if currentX + subviewSize.width > bounds.maxX {
                placeRow(rowSubviews, sizes: rowSubviewSizes, in: CGRect(x: bounds.minX, y: currentY, width: bounds.width, height: rowHeight))
                currentY += rowHeight + spacing
                currentX = bounds.minX
                rowHeight = 0
                rowSubviews.removeAll()
                rowSubviewSizes.removeAll()
            }

            rowSubviews.append(subview)
            rowSubviewSizes.append(subviewSize)
            currentX += subviewSize.width + spacing
            rowHeight = max(rowHeight, subviewSize.height)
        }
        placeRow(rowSubviews, sizes: rowSubviewSizes, in: CGRect(x: bounds.minX, y: currentY, width: bounds.width, height: rowHeight))
    }

    private func placeRow(_ subviews: [LayoutSubview], sizes: [CGSize], in rect: CGRect) {
        let totalWidth = sizes.map(\.width).reduce(0, +) + CGFloat(subviews.count - 1) * spacing
        var currentX: CGFloat
        
        switch alignment.horizontal {
        case .leading:
            currentX = rect.minX
        case .trailing:
            currentX = rect.maxX - totalWidth
        case .center:
            currentX = rect.minX + (rect.width - totalWidth) / 2
        default:
            currentX = rect.minX
        }

        for i in 0..<subviews.count {
            let subview = subviews[i]
            let subviewSize = sizes[i]
            let yPosition: CGFloat
            
            switch alignment.vertical {
            case .top:
                yPosition = rect.minY
            case .bottom:
                yPosition = rect.maxY - subviewSize.height
            case .center:
                yPosition = rect.minY + (rect.height - subviewSize.height) / 2
            default:
                yPosition = rect.minY
            }
            
            subview.place(at: CGPoint(x: currentX, y: yPosition), anchor: .topLeading, proposal: ProposedViewSize(subviewSize))
            currentX += subviewSize.width + spacing
        }
    }
}
