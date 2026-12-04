//
//  WidgetSnapshot.swift
//  PromptBuddy
//

import Foundation
import OSLog

/// The prompts the widgets show. The app writes it to the App Group whenever its prompts change,
/// and the widgets only ever read it, so they never touch the SwiftData store or iCloud.
nonisolated struct WidgetSnapshot: Codable, Hashable, Sendable {
    var items: [WidgetPromptItem]

    private static let fileName = "WidgetSnapshot.json"
    private static let logger = Logger(subsystem: "de.marcus-deuss.PromptBuddy", category: "WidgetSnapshot")

    private static var fileURL: URL? {
        AppGroup.containerURL?.appending(path: fileName)
    }

    /// The last snapshot the app wrote, or `nil` if there is none yet.
    static func load() -> WidgetSnapshot? {
        guard let fileURL, let data = try? Data(contentsOf: fileURL) else { return nil }
        do {
            return try JSONDecoder().decode(WidgetSnapshot.self, from: data)
        } catch {
            logger.error("Could not read widget snapshot: \(error.localizedDescription, privacy: .public)")
            return nil
        }
    }

    /// Saves the snapshot for the widgets.
    func save() throws {
        guard let fileURL = Self.fileURL else {
            Self.logger.warning("No App Group container, widget snapshot not saved.")
            return
        }
        let data = try JSONEncoder().encode(self)
        try data.write(to: fileURL, options: .atomic)
    }
}
