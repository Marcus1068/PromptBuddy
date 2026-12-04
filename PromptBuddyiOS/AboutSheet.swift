//
//  AboutSheet.swift
//  PromptBuddyiOS
//

import SwiftUI

/// The About window of the Mac app as a sheet.
struct AboutSheet: View {
    @Environment(ThemeStore.self) private var themeStore
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                AboutView()
                    .frame(maxWidth: .infinity)
            }
            .background {
                ThemeBackground(palette: themeStore.palette, opacity: BackgroundIntensity.vivid.opacity)
                    .ignoresSafeArea()
            }
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Fertig") {
                        dismiss()
                    }
                }
            }
        }
        .themedWindow()
    }
}
