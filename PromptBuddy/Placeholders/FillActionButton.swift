//
//  FillActionButton.swift
//  PromptBuddy
//

import SwiftUI

/// A button in the fill-in dialog that is drawn prominently when it's the action the dialog was opened for.
struct FillActionButton: View {
    let title: LocalizedStringKey
    let systemImage: String
    let isPrimary: Bool
    let action: () -> Void

    var body: some View {
        if isPrimary {
            Button(title, systemImage: systemImage, action: action)
                .buttonStyle(.borderedProminent)
        } else {
            Button(title, systemImage: systemImage, action: action)
        }
    }
}
