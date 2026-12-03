//
//  FlowLayout.swift
//  PromptBuddy
//

import SwiftUI

/// Places subviews in rows and wraps to the next row when the width runs out.
/// Uses the system spacing between subviews.
struct FlowLayout: Layout {
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        arrange(maxWidth: proposal.width ?? .infinity, subviews: subviews).size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let arrangement = arrange(maxWidth: bounds.width, subviews: subviews)
        for (index, origin) in arrangement.origins.enumerated() {
            subviews[index].place(
                at: CGPoint(x: bounds.minX + origin.x, y: bounds.minY + origin.y),
                proposal: .unspecified
            )
        }
    }

    private func arrange(maxWidth: CGFloat, subviews: Subviews) -> (size: CGSize, origins: [CGPoint]) {
        let rowSpacing = subviews.first.map { $0.spacing.distance(to: $0.spacing, along: .vertical) } ?? 0
        var origins: [CGPoint] = []
        var cursorX: CGFloat = 0
        var cursorY: CGFloat = 0
        var rowHeight: CGFloat = 0
        var widestRow: CGFloat = 0

        for index in subviews.indices {
            let size = subviews[index].sizeThatFits(.unspecified)
            let spacing = index == subviews.startIndex
                ? 0
                : subviews[index - 1].spacing.distance(to: subviews[index].spacing, along: .horizontal)

            if cursorX > 0, cursorX + spacing + size.width > maxWidth {
                cursorY += rowHeight + rowSpacing
                cursorX = 0
                rowHeight = 0
            } else if cursorX > 0 {
                cursorX += spacing
            }

            origins.append(CGPoint(x: cursorX, y: cursorY))
            cursorX += size.width
            rowHeight = max(rowHeight, size.height)
            widestRow = max(widestRow, cursorX)
        }

        return (CGSize(width: widestRow, height: cursorY + rowHeight), origins)
    }
}
