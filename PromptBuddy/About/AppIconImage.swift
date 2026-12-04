//
//  AppIconImage.swift
//  PromptBuddy
//

import AppKit
import SwiftUI

/// The app icon for the About window.
struct AppIconImage: View {
    var body: some View {
        Image(nsImage: NSApplication.shared.applicationIconImage)
            .resizable()
    }
}
