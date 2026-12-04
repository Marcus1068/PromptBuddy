//
//  LoginItemStatus.swift
//  PromptBuddy
//

#if os(macOS)
import Foundation

/// Whether PromptBuddy starts when the user logs in, as macOS reports it.
enum LoginItemStatus: Equatable, Sendable {
    /// Starts at login.
    case enabled
    /// Registered, but the user still has to allow it in System Settings → General → Login Items.
    case requiresApproval
    /// Doesn't start at login.
    case notRegistered
    /// macOS can't find the app, for example a build that isn't in the Applications folder.
    case notFound
}
#endif
