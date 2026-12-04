//
//  ThemedRowBackground.swift
//  PromptBuddy
//

import SwiftUI

/// A milky card behind a list row, so text stays readable while the theme gradient shows around it.
/// A selected row is filled with the accent color, because a custom row background replaces the system highlight
/// while the row still shows its text in white.
struct ThemedRowBackground: View {
    var isSelected = false

    var body: some View {
        RoundedRectangle(cornerRadius: 12)
            .fill(isSelected ? AnyShapeStyle(.tint) : AnyShapeStyle(.background.opacity(0.55)))
            .padding(.vertical, 2)
            .padding(.horizontal, 6)
    }
}

#Preview {
    VStack {
        ThemedRowBackground()
        ThemedRowBackground(isSelected: true)
    }
    .frame(width: 300, height: 140)
    .background(.orange.gradient)
}
