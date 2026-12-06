//
//  CloudSyncMonitor.swift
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

import CloudKit
import CoreData
import Foundation
import OSLog

/// Follows the CloudKit sync events that SwiftData posts, logs them and exposes the current state for the UI.
@MainActor
@Observable
final class CloudSyncMonitor {
    enum State: Equatable {
        /// CloudKit isn't used, for example in unsigned builds.
        case localOnly
        /// Sync is configured but hasn't reported anything yet.
        case waiting
        case syncing
        case synced(Date)
        case failed(String)
    }

    /// Whether this device is signed in to iCloud, as CloudKit reports it.
    enum AccountState: Equatable {
        case checking
        case available
        case noAccount
        case restricted
        case temporarilyUnavailable
        case unknown

        init(_ status: CKAccountStatus) {
            self = switch status {
            case .available: .available
            case .noAccount: .noAccount
            case .restricted: .restricted
            case .temporarilyUnavailable: .temporarilyUnavailable
            case .couldNotDetermine: .unknown
            @unknown default: .unknown
            }
        }
    }

    private(set) var state: State
    private(set) var accountState: AccountState
    /// When changes from iCloud last arrived on this device, since launch.
    private(set) var lastReceived: Date?
    /// When this device last sent its changes to iCloud, since launch.
    private(set) var lastSent: Date?
    /// Whether the store already holds what iCloud had at launch: the first import finished, or sync isn't used or
    /// couldn't start. Until then an empty library may just not have synced yet.
    private(set) var hasCompletedFirstImport: Bool
    @ObservationIgnored private var observer: (any NSObjectProtocol)?
    @ObservationIgnored private var accountObserver: (any NSObjectProtocol)?
    @ObservationIgnored private let logger = Logger(subsystem: "de.marcus-deuss.PromptBuddy", category: "CloudSync")

    init(usesCloudKit: Bool) {
        state = usesCloudKit ? .waiting : .localOnly
        hasCompletedFirstImport = !usesCloudKit
        accountState = usesCloudKit ? .checking : .unknown
        guard usesCloudKit else { return }

        observer = NotificationCenter.default.addObserver(
            forName: NSPersistentCloudKitContainer.eventChangedNotification,
            object: nil,
            queue: .main
        ) { [weak self] notification in
            let key = NSPersistentCloudKitContainer.eventNotificationUserInfoKey
            guard let event = notification.userInfo?[key] as? NSPersistentCloudKitContainer.Event else { return }
            let update = EventUpdate(event)
            MainActor.assumeIsolated {
                self?.apply(update)
            }
        }
        accountObserver = NotificationCenter.default.addObserver(
            forName: .CKAccountChanged,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated {
                self?.refreshAccountState()
            }
        }
        refreshAccountState()
    }

    /// Asks CloudKit again whether this device is signed in to iCloud.
    func refreshAccountState() {
        Task {
            let container = CKContainer(identifier: PersistenceController.cloudKitContainerIdentifier)
            do {
                accountState = AccountState(try await container.accountStatus())
            } catch {
                logger.error("iCloud account status failed: \(error.localizedDescription, privacy: .public)")
                accountState = .unknown
            }
        }
    }

    #if DEBUG
    /// Shows iCloud as just synced, for App Store screenshots that run without iCloud.
    func showSyncedForScreenshots() {
        state = .synced(.now)
        accountState = .available
        lastReceived = .now
        lastSent = .now
        hasCompletedFirstImport = true
    }
    #endif

    /// The parts of a sync event the monitor needs, copied out of the non-sendable event object.
    struct EventUpdate: Sendable {
        let kind: String
        let isFinished: Bool
        let succeeded: Bool
        let errorDescription: String?
        /// For a partial failure, why CloudKit refused each record; the overall message alone says nothing.
        let recordErrors: [String]
        let endDate: Date?

        nonisolated init(
            kind: String,
            isFinished: Bool,
            succeeded: Bool,
            errorDescription: String? = nil,
            recordErrors: [String] = [],
            endDate: Date? = nil
        ) {
            self.kind = kind
            self.isFinished = isFinished
            self.succeeded = succeeded
            self.errorDescription = errorDescription
            self.recordErrors = recordErrors
            self.endDate = endDate
        }

        nonisolated init(_ event: NSPersistentCloudKitContainer.Event) {
            kind = switch event.type {
            case .setup: "Setup"
            case .import: "Import"
            case .export: "Export"
            @unknown default: "Unknown"
            }
            isFinished = event.endDate != nil
            succeeded = event.succeeded
            recordErrors = event.error.map(Self.recordErrors(in:)) ?? []
            errorDescription = recordErrors.first ?? event.error?.localizedDescription
            endDate = event.endDate
        }

        /// The distinct reasons in a partial failure, with the server's own message where CloudKit sends one,
        /// for example a record type or field missing from the Production schema.
        nonisolated private static func recordErrors(in error: any Error) -> [String] {
            guard let ckError = error as? CKError, ckError.code == .partialFailure,
                  let partialErrors = ckError.partialErrorsByItemID else { return [] }
            let reasons = partialErrors.values.map { itemError in
                let nsError = itemError as NSError
                let serverMessage = nsError.userInfo["ServerErrorDescription"] as? String
                return "\(serverMessage ?? nsError.localizedDescription) (CKError \(nsError.code))"
            }
            return Set(reasons).sorted()
        }
    }

    func apply(_ update: EventUpdate) {
        guard update.isFinished else {
            state = .syncing
            return
        }

        if update.kind == "Import" || (update.kind == "Setup" && !update.succeeded) {
            hasCompletedFirstImport = true
        }

        if update.succeeded {
            logger.notice("CloudKit \(update.kind, privacy: .public) succeeded")
            let date = update.endDate ?? .now
            switch update.kind {
            case "Import": lastReceived = date
            case "Export": lastSent = date
            default: break
            }
            state = .synced(date)
        } else {
            let message = update.errorDescription ?? String(localized: "Unbekannter Fehler")
            logger.error("CloudKit \(update.kind, privacy: .public) failed: \(message, privacy: .public)")
            for reason in update.recordErrors {
                logger.error("CloudKit record error: \(reason, privacy: .public)")
            }
            state = .failed(message)
        }
    }
}
