//
//  PlaceholderHistoryMenu.swift
//  PromptBuddy
//

import SwiftUI

/// Earlier values of a placeholder as a menu. Used on iPhone and iPad, which have no
/// text field suggestions like the Mac.
struct PlaceholderHistoryMenu: View {
    let suggestions: [String]
    @Binding var value: String

    var body: some View {
        Menu("Letzte Werte", systemImage: "clock.arrow.circlepath") {
            ForEach(suggestions, id: \.self) { suggestion in
                Button(suggestion) {
                    value = suggestion
                }
            }
        }
        .labelStyle(.iconOnly)
    }
}
