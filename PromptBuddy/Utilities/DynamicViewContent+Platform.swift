//
//  DynamicViewContent+Platform.swift
//  PromptBuddy
//

import SwiftUI

extension DynamicViewContent {
    /// Swipe to delete on iPhone and iPad. The Mac uses the Delete key instead.
    func iOSOnDelete(perform action: @escaping (IndexSet) -> Void) -> some View {
        #if os(iOS)
        onDelete(perform: action)
        #else
        self
        #endif
    }
}
