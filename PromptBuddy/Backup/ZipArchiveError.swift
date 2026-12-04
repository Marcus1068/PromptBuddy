//
//  ZipArchiveError.swift
//  PromptBuddy
//

import Foundation

/// Reasons a ZIP archive can't be read or written.
nonisolated enum ZipArchiveError: Error, Equatable {
    case notAZipArchive
    case damaged
    case unsupportedCompression(UInt16)
    case checksumMismatch(path: String)
    case tooLarge
}
