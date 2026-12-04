//
//  ZipEntry.swift
//  PromptBuddy
//

import Foundation

/// One file inside a ZIP archive.
nonisolated struct ZipEntry: Equatable, Sendable {
    /// The path inside the archive, with `/` as separator.
    var path: String
    var contents: Data
}
