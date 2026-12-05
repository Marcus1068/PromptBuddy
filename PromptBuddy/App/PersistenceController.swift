//
//  PersistenceController.swift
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
import OSLog
import Security
import SwiftData

/// Creates the SwiftData container that syncs with the private CloudKit database.
enum PersistenceController {
    static let cloudKitContainerIdentifier = "iCloud.de.marcus-deuss.PromptBuddy"

    /// The current version of the data model. `PromptBuddyMigrationPlan` lists all versions.
    static let schema = Schema(versionedSchema: SchemaV2.self)

    private static let logger = Logger(subsystem: "de.marcus-deuss.PromptBuddy", category: "Persistence")

    /// The app's container. Uses CloudKit when the app is signed with the iCloud entitlement,
    /// and a local-only store otherwise. Unit tests get an in-memory store so real data is never touched.
    /// - Returns: The container and whether it syncs with CloudKit.
    static func makeContainer() -> (container: ModelContainer, usesCloudKit: Bool) {
        if isRunningTests {
            return (makeInMemoryContainer(), false)
        }
        #if DEBUG
        if ScreenshotMode.isActive {
            return (MainActor.assumeIsolated { ScreenshotLibrary.makeContainer() }, false)
        }
        #endif

        if hasCloudKitEntitlement {
            let cloudConfiguration = ModelConfiguration(
                schema: schema,
                cloudKitDatabase: .private(cloudKitContainerIdentifier)
            )
            do {
                return (try makeContainer(configuration: cloudConfiguration), true)
            } catch {
                logger.error(
                    "CloudKit container failed, using local store: \(error.localizedDescription, privacy: .public)"
                )
            }
        } else {
            logger.warning("No iCloud entitlement (app not signed with a team?), using local store.")
        }

        let localConfiguration = ModelConfiguration(schema: schema, cloudKitDatabase: .none)
        do {
            return (try makeContainer(configuration: localConfiguration), false)
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }

    /// Whether the app runs as the host of unit tests.
    static var isRunningTests: Bool {
        ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] != nil
    }

    /// Whether the running binary is signed with the iCloud container entitlement.
    /// Without it CloudKit terminates the process, for example in unsigned builds.
    static var hasCloudKitEntitlement: Bool {
        #if os(macOS)
        guard let task = SecTaskCreateFromSelf(nil) else { return false }
        let value = SecTaskCopyValueForEntitlement(
            task,
            "com.apple.developer.icloud-container-identifiers" as CFString,
            nil
        )
        guard let identifiers = value as? [String] else { return false }
        return identifiers.contains(cloudKitContainerIdentifier)
        #else
        // iOS apps are always signed, and the iOS target has the same iCloud container entitlement.
        return true
        #endif
    }

    /// A container for the current schema that migrates older stores with `PromptBuddyMigrationPlan`.
    static func makeContainer(configuration: ModelConfiguration) throws -> ModelContainer {
        try ModelContainer(for: schema, migrationPlan: PromptBuddyMigrationPlan.self, configurations: configuration)
    }

    /// An in-memory container without CloudKit, for tests and previews.
    static func makeInMemoryContainer() -> ModelContainer {
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true, cloudKitDatabase: .none)
        do {
            return try makeContainer(configuration: configuration)
        } catch {
            fatalError("Could not create in-memory ModelContainer: \(error)")
        }
    }
}
