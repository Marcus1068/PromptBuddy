//
//  StepNumberIcon.swift
//  PromptBuddy
//

import SwiftUI

/// A circled step number. SF Symbols only has numbered circles up to 50.
///
/// The icon is drawn at `.title2` size so the order of a sequence is easy to see;
/// it still follows Dynamic Type.
struct StepNumberIcon: View {
    let number: Int
    var isDone = false

    var body: some View {
        Group {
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
                    .bold()
                    .foregroundStyle(.tint)
                    .accessibilityLabel("Schritt \(number)")
            }
        }
        .font(.title2)
    }
}

#Preview {
    HStack {
        StepNumberIcon(number: 1)
        StepNumberIcon(number: 2, isDone: true)
        StepNumberIcon(number: 12)
        StepNumberIcon(number: 51)
    }
    .padding()
}
