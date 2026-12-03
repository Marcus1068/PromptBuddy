//
//  PromptTag.swift
//  PromptBuddy
//

import Foundation
import SwiftData

/// A keyword used to group and filter prompts.
///
/// Uniqueness cannot be enforced with CloudKit, so duplicate names are merged
/// by `TagStore.mergeDuplicates()` instead.
@Model
final class PromptTag {
    var name: String = ""
    var colorRawValue: String = TagColor.blue.rawValue
    var createdAt: Date = Date.now
    var prompts: [Prompt]? = []

    init(name: String, color: TagColor = .blue) {
        self.name = name
        self.colorRawValue = color.rawValue
        self.createdAt = .now
    }
}

extension PromptTag {
    /// Typed access to the stored color.
    var color: TagColor {
        get { TagColor(rawValue: colorRawValue) ?? .blue }
        set { colorRawValue = newValue.rawValue }
    }

    /// Number of prompts with this tag.
    var promptCount: Int {
        prompts?.count ?? 0
    }

    /// Case-insensitive key used to detect duplicate tags.
    var normalizedKey: String {
        TagNameNormalizer.key(for: name)
    }
}
