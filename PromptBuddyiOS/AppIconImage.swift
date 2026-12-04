//
//  AppIconImage.swift
//  PromptBuddyiOS
//

import SwiftUI

/// The app icon for the About screen. iOS has no API for the icon itself, so a copy lives in the asset catalog.
struct AppIconImage: View {
    var body: some View {
        Image("AppIconImage")
            .resizable()
            .clipShape(.rect(cornerRadius: 28))
    }
}
