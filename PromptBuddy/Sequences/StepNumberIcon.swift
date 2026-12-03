//
//  StepNumberIcon.swift
//  PromptBuddy
//

import SwiftUI

/// A circled step number. SF Symbols only has numbered circles up to 50.
struct StepNumberIcon: View {
    let number: Int
    var isDone = false

    var body: some View {
        if isDone {
            Image(systemName: "checkmark.circle.fill")
                .foregroundStyle(.green)
                .accessibilityLabel("Schritt \(number), kopiert")
        } else if number <= 50 {
            Image(systemName: "\(number).circle.fill")
                .foregroundStyle(.tint)
                .accessibilityLabel("Schritt \(number)")
        } else {
            Text("\(number)")
                .monospacedDigit()
                .foregroundStyle(.tint)
        }
    }
}
