//
//  LoginItemControlling.swift
//  PromptBuddy
//

#if os(macOS)
import Foundation

/// Turns starting at login on and off. Tests use a stand-in, so they never change the real login items.
@MainActor
protocol LoginItemControlling {
    var status: LoginItemStatus { get }
    func register() throws
    func unregister() throws
}
#endif
