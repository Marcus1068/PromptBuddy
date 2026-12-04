//
//  PersistenceController.swift
//  PromptBuddy
//

import Foundation
import OSLog
import Security
import SwiftData

/// Creates the SwiftData container that syncs with the private CloudKit database.
enum PersistenceController {
    static let cloudKitContainerIdentifier = "iCloud.de.marcus-deuss.PromptBuddy"

    static let schema = Schema([
        Prompt.self,
        PromptTag.self,
        PromptSequence.self,
        SequenceStep.self
    ])

    private static let logger = Logger(subsystem: "de.marcus-deuss.PromptBuddy", category: "Persistence")

    /// The app's container. Uses CloudKit when the app is signed with the iCloud entitlement,
    /// and a local-only store otherwise. Unit tests get an in-memory store so real data is never touched.
    /// - Returns: The container and whether it syncs with CloudKit.
    static func makeContainer() -> (container: ModelContainer, usesCloudKit: Bool) {
        if isRunningTests {
            return (makeInMemoryContainer(), false)
        }

        if hasCloudKitEntitlement {
            let cloudConfiguration = ModelConfiguration(
                schema: schema,
                cloudKitDatabase: .private(cloudKitContainerIdentifier)
            )
            do {
                return (try ModelContainer(for: schema, configurations: cloudConfiguration), true)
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
            return (try ModelContainer(for: schema, configurations: localConfiguration), false)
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

    /// An in-memory container without CloudKit, for tests and previews.
    static func makeInMemoryContainer() -> ModelContainer {
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true, cloudKitDatabase: .none)
        do {
            return try ModelContainer(for: schema, configurations: configuration)
        } catch {
            fatalError("Could not create in-memory ModelContainer: \(error)")
        }
    }
}
