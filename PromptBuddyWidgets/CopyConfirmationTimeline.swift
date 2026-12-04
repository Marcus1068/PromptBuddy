//
//  CopyConfirmationTimeline.swift
//  PromptBuddyWidgets
//

import Foundation

/// When the checkmark after a copy in a widget goes away again.
enum CopyConfirmationTimeline {
    /// The time the checkmark of the most recent copy ends, or `nil` if no copy is shown.
    static func checkmarkEnd(now: Date) -> Date? {
        CopyConfirmation.recent(now: now).map {
            $0.date.addingTimeInterval(TimeInterval(CopyConfirmation.duration.components.seconds))
        }
    }
}
