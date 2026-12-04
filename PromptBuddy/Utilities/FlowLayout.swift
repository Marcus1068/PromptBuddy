//
//  FlowLayout.swift
//  PromptBuddy
//

import SwiftUI

/// Places subviews in rows and wraps to the next row when the width runs out.
/// Uses the system spacing between subviews.
///
/// A subview wider than the available width, such as a long tag at the largest text sizes,
/// gets a row of its own and is offered only that width, so it truncates instead of overflowing.
struct FlowLayout: Layout {
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        arrange(maxWidth: proposal.width ?? .infinity, subviews: subviews).size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let arrangement = arrange(maxWidth: bounds.width, subviews: subviews)
        for (index, frame) in arrangement.frames.enumerated() {
            subviews[index].place(
                at: CGPoint(x: bounds.minX + frame.minX, y: bounds.minY + frame.minY),
                proposal: ProposedViewSize(frame.size)
            )
        }
    }

    private func arrange(maxWidth: CGFloat, subviews: Subviews) -> (size: CGSize, frames: [CGRect]) {
        let rowSpacing = subviews.first.map { $0.spacing.distance(to: $0.spacing, along: .vertical) } ?? 0
        var frames: [CGRect] = []
        var cursorX: CGFloat = 0
        var cursorY: CGFloat = 0
        var rowHeight: CGFloat = 0
        var widestRow: CGFloat = 0

        for index in subviews.indices {
            var size = subviews[index].sizeThatFits(.unspecified)
            if size.width > maxWidth {
                size = subviews[index].sizeThatFits(ProposedViewSize(width: maxWidth, height: nil))
            }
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

            frames.append(CGRect(origin: CGPoint(x: cursorX, y: cursorY), size: size))
            cursorX += size.width
            rowHeight = max(rowHeight, size.height)
            widestRow = max(widestRow, cursorX)
        }

        return (CGSize(width: widestRow, height: cursorY + rowHeight), frames)
    }
}
