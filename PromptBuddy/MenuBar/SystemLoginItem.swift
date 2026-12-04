//
//  SystemLoginItem.swift
//  PromptBuddy
//

#if os(macOS)
import ServiceManagement

/// Registers the app itself as a login item. Works in the sandbox without a helper app.
struct SystemLoginItem: LoginItemControlling {
    var status: LoginItemStatus {
        switch SMAppService.mainApp.status {
        case .enabled: .enabled
        case .requiresApproval: .requiresApproval
        case .notRegistered: .notRegistered
        case .notFound: .notFound
        @unknown default: .notFound
        }
    }

    func register() throws {
        try SMAppService.mainApp.register()
    }

    func unregister() throws {
        try SMAppService.mainApp.unregister()
    }

    /// Opens System Settings → General → Login Items, where the user allows or blocks starting at login.
    static func openLoginItemsSettings() {
        SMAppService.openSystemSettingsLoginItems()
    }
}
#endif
