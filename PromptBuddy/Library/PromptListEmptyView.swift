//
//  PromptListEmptyView.swift
//  PromptBuddy
//

import SwiftUI

/// Shown when the prompt list has no entries.
struct PromptListEmptyView: View {
    let isSearching: Bool

    var body: some View {
        if isSearching {
            ContentUnavailableView.search
        } else {
            ContentUnavailableView {
                Label("Keine Prompts", systemImage: "text.bubble")
            } description: {
                #if os(iOS)
                Text(
                    """
                    Tippe auf das Stift-Symbol, um einen neuen Prompt anzulegen, \
                    oder füge Text mit „Einsetzen“ aus der Zwischenablage ein.
                    """
                )
                #else
                Text(
                    """
                    Lege mit ⌘N einen neuen Prompt an, füge Text mit ⇧⌘V aus der Zwischenablage ein \
                    oder ziehe .md- und .txt-Dateien hierher.
                    """
                )
                #endif
            }
        }
    }
}
