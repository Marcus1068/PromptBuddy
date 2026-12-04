//
//  Clipboard.swift
//  PromptBuddyiOS
//

import UIKit

/// Access to the general pasteboard. SwiftUI has no API to write to it; this is the iOS counterpart
/// of the Mac app's `Clipboard`, which uses AppKit.
enum Clipboard {
    static func copy(_ string: String) {
        UIPasteboard.general.string = string
    }

    static func string() -> String? {
        UIPasteboard.general.string
    }
}
