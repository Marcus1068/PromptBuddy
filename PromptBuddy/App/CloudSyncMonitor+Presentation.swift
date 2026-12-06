//
//  CloudSyncMonitor+Presentation.swift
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

import Foundation

/// The texts and symbols the sync status icon and its popover show, kept here so they can be tested.
extension CloudSyncMonitor {
    var isFailed: Bool {
        if case .failed = state { return true }
        return false
    }

    /// The error of the last sync attempt, if it failed.
    var failureMessage: String? {
        if case .failed(let message) = state { return message }
        return nil
    }

    var statusSymbol: String {
        switch state {
        case .localOnly: "icloud.slash"
        case .waiting, .syncing: "arrow.triangle.2.circlepath.icloud"
        case .synced: "checkmark.icloud"
        case .failed: "exclamationmark.icloud"
        }
    }

    /// A short headline for the current state.
    var statusTitle: String {
        switch state {
        case .localOnly: String(localized: "Nur lokal gespeichert")
        case .waiting: String(localized: "iCloud verbindet …")
        case .syncing: String(localized: "iCloud synchronisiert …")
        case .synced: String(localized: "Mit iCloud synchronisiert")
        case .failed: String(localized: "Problem beim Abgleich")
        }
    }

    /// One sentence for the tooltip and VoiceOver.
    var statusDetail: String {
        switch state {
        case .synced(let date):
            String(localized: "Mit iCloud synchronisiert, zuletzt \(date.formatted(date: .omitted, time: .shortened))")
        case .failed(let message):
            String(localized: "iCloud-Fehler: \(message)")
        case .localOnly:
            String(localized: "CloudKit ist nicht aktiv. Ist die App mit einem Team signiert?")
        default:
            statusTitle
        }
    }

    var accountTitle: String {
        switch accountState {
        case .checking: String(localized: "Wird geprüft …")
        case .available: String(localized: "Angemeldet")
        case .noAccount: String(localized: "Nicht angemeldet")
        case .restricted: String(localized: "Eingeschränkt")
        case .temporarilyUnavailable: String(localized: "Vorübergehend nicht verfügbar")
        case .unknown: String(localized: "Unbekannt")
        }
    }

    /// Where the library is kept.
    var libraryStorageTitle: String {
        state == .localOnly ? String(localized: "Nur auf diesem Gerät") : String(localized: "Über iCloud abgeglichen")
    }
}
