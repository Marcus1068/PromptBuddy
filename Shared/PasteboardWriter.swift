//
//  PasteboardWriter.swift
//  PromptBuddy
//

#if os(iOS)
import UIKit
#else
import AppKit
#endif

/// Puts text on the general pasteboard. Used by app intents, which also run in the widget extensions.
@MainActor
enum PasteboardWriter {
    static func copy(_ text: String) {
        #if os(iOS)
        UIPasteboard.general.string = text
        #else
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(text, forType: .string)
        #endif
    }
}
