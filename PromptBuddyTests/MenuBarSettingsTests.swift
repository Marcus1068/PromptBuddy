//
//  MenuBarSettingsTests.swift
//  PromptBuddyTests
//

#if os(macOS)
import AppKit
import Foundation
@testable import PromptBuddy
import Testing

/// A login item that only remembers what was asked of it, so tests never touch the real login items.
@MainActor
private final class FakeLoginItem: LoginItemControlling {
    var status: LoginItemStatus = .notRegistered
    var statusAfterRegistering: LoginItemStatus = .enabled
    var error: (any Error)?

    func register() throws {
        if let error { throw error }
        status = statusAfterRegistering
    }

    func unregister() throws {
        if let error { throw error }
        status = .notRegistered
    }
}

private struct LoginItemFailure: LocalizedError {
    var errorDescription: String? { "Nicht erlaubt" }
}

@MainActor
struct MenuBarSettingsTests {
    private let defaults = UserDefaults(suiteName: "MenuBarSettingsTests-\(UUID().uuidString)") ?? .standard
    private let loginItem = FakeLoginItem()

    private func makeSettings(appliedPolicies: AppliedPolicies = AppliedPolicies()) -> MenuBarSettings {
        MenuBarSettings(defaults: defaults, loginItem: loginItem) { appliedPolicies.values.append($0) }
    }

    @Test func showsBothIconsByDefault() {
        let settings = makeSettings()
        #expect(settings.showsMenuBarIcon)
        #expect(settings.showsDockIcon)
        #expect(settings.activationPolicy == .regular)
    }

    @Test func settingsAreStored() {
        makeSettings().showsDockIcon = false
        #expect(!makeSettings().showsDockIcon)
        #expect(!MenuBarSettings.showsDockIcon(in: defaults))
    }

    @Test func bothIconsCantBeHidden() {
        let settings = makeSettings()
        settings.showsDockIcon = false
        settings.showsMenuBarIcon = false
        #expect(!settings.showsMenuBarIcon)
        #expect(settings.showsDockIcon)

        settings.showsDockIcon = false
        #expect(settings.showsMenuBarIcon)
    }

    @Test func menuBarAppShowsTheDockIconWhileAWindowIsOpen() {
        let applied = AppliedPolicies()
        let settings = makeSettings(appliedPolicies: applied)
        settings.showsDockIcon = false
        #expect(settings.activationPolicy == .accessory)

        settings.windowDidOpen()
        settings.windowDidOpen()
        settings.windowDidClose()
        #expect(settings.activationPolicy == .regular)

        settings.windowDidClose()
        settings.windowDidClose()
        #expect(settings.activationPolicy == .accessory)
        #expect(settings.openWindowCount == 0)
        #expect(applied.values.last == .accessory)
    }

    @Test func startsAtLogin() {
        let settings = makeSettings()
        #expect(!settings.launchesAtLogin)

        settings.setLaunchesAtLogin(true)
        #expect(settings.launchesAtLogin)
        #expect(loginItem.status == .enabled)

        settings.setLaunchesAtLogin(false)
        #expect(!settings.launchesAtLogin)
    }

    @Test func waitingForApprovalCountsAsOn() {
        loginItem.statusAfterRegistering = .requiresApproval
        let settings = makeSettings()
        settings.setLaunchesAtLogin(true)
        #expect(settings.launchesAtLogin)
        #expect(settings.loginItemStatus == .requiresApproval)
    }

    @Test func failureIsReported() {
        loginItem.error = LoginItemFailure()
        let settings = makeSettings()
        settings.setLaunchesAtLogin(true)
        #expect(!settings.launchesAtLogin)
        #expect(settings.loginItemError == "Nicht erlaubt")
    }
}

/// Collects the activation policies the settings apply, instead of changing the test host.
@MainActor
private final class AppliedPolicies {
    var values: [NSApplication.ActivationPolicy] = []
}
#endif
