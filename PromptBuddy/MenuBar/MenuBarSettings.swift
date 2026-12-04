//
//  MenuBarSettings.swift
//  PromptBuddy
//
//  Copyright (C) 2026 Marcus Deuß
//  SPDX-License-Identifier: GPL-3.0-or-later
//
//  This program is free software: you can redistribute it and/or modify
//  it under the terms of the GNU General Public License as published by
//  the Free Software Foundation, either version 3 of the License, or
//  (at your option) any later version.
//
//  This program is distributed in the hope that it will be useful,
//  but WITHOUT ANY WARRANTY; without even the implied warranty of
//  MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
//  GNU General Public License for more details.
//
//  You should have received a copy of the GNU General Public License
//  along with this program.  If not, see <https://www.gnu.org/licenses/>.
//

#if os(macOS)
import AppKit
import Observation

/// How PromptBuddy lives on the Mac: starting at login, the menu bar icon and the Dock icon.
///
/// Without the Dock icon PromptBuddy runs as a menu bar app. While one of its windows is open it still shows the
/// Dock icon and its menus, so keyboard shortcuts and ⌘Tab work; when the last window closes the icon goes away.
@Observable @MainActor
final class MenuBarSettings {
    static let showsMenuBarIconKey = "general.showsMenuBarIcon"
    static let showsDockIconKey = "general.showsDockIcon"

    /// The icon in the menu bar. Can't be turned off together with the Dock icon, or the app would be unreachable.
    var showsMenuBarIcon: Bool {
        didSet {
            if !showsMenuBarIcon && !showsDockIcon { showsDockIcon = true }
            defaults.set(showsMenuBarIcon, forKey: Self.showsMenuBarIconKey)
        }
    }

    /// The icon in the Dock. Without it the main window also stays closed at launch.
    var showsDockIcon: Bool {
        didSet {
            if !showsDockIcon && !showsMenuBarIcon { showsMenuBarIcon = true }
            defaults.set(showsDockIcon, forKey: Self.showsDockIconKey)
            applyActivationPolicy()
        }
    }

    private(set) var loginItemStatus: LoginItemStatus
    /// Why starting at login couldn't be changed, if it failed.
    private(set) var loginItemError: String?
    /// How many of the app's windows are open. The menu bar window doesn't count.
    private(set) var openWindowCount = 0

    @ObservationIgnored private let defaults: UserDefaults
    @ObservationIgnored private let loginItem: any LoginItemControlling
    @ObservationIgnored private let setActivationPolicy: @MainActor (NSApplication.ActivationPolicy) -> Void

    init(
        defaults: UserDefaults = .standard,
        loginItem: any LoginItemControlling = SystemLoginItem(),
        setActivationPolicy: @escaping @MainActor (NSApplication.ActivationPolicy) -> Void = MenuBarSettings.applyToApp
    ) {
        self.defaults = defaults
        self.loginItem = loginItem
        self.setActivationPolicy = setActivationPolicy
        showsMenuBarIcon = defaults.object(forKey: Self.showsMenuBarIconKey) as? Bool ?? true
        showsDockIcon = Self.showsDockIcon(in: defaults)
        loginItemStatus = loginItem.status
    }

    /// The stored Dock setting, for the app delegate, which runs before any settings object exists.
    static func showsDockIcon(in defaults: UserDefaults) -> Bool {
        defaults.object(forKey: showsDockIconKey) as? Bool ?? true
    }

    // MARK: Dock icon

    /// A regular app with Dock icon and menus, or a menu bar app without both.
    var activationPolicy: NSApplication.ActivationPolicy {
        showsDockIcon || openWindowCount > 0 ? .regular : .accessory
    }

    func windowDidOpen() {
        openWindowCount += 1
        applyActivationPolicy()
    }

    func windowDidClose() {
        openWindowCount = max(0, openWindowCount - 1)
        applyActivationPolicy()
    }

    private func applyActivationPolicy() {
        setActivationPolicy(activationPolicy)
    }

    /// Switches the running app, and brings it to the front when it gets its Dock icon back,
    /// so a window opened from the menu bar isn't hidden behind other apps.
    static func applyToApp(_ policy: NSApplication.ActivationPolicy) {
        guard NSApp.activationPolicy() != policy else { return }
        NSApp.setActivationPolicy(policy)
        if policy == .regular {
            NSApp.activate()
        }
    }

    // MARK: Start at login

    /// Registered counts as on, even while the user still has to allow it in System Settings.
    var launchesAtLogin: Bool {
        loginItemStatus == .enabled || loginItemStatus == .requiresApproval
    }

    func setLaunchesAtLogin(_ isOn: Bool) {
        do {
            if isOn {
                try loginItem.register()
            } else {
                try loginItem.unregister()
            }
            loginItemError = nil
        } catch {
            loginItemError = error.localizedDescription
        }
        refreshLoginItemStatus()
    }

    /// Reads the state from macOS again, since the user can change it in System Settings at any time.
    func refreshLoginItemStatus() {
        loginItemStatus = loginItem.status
    }
}
#endif
