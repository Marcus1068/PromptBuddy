//
//  OnDevicePromptAssistant.swift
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
import FoundationModels

/// Writing help from the Apple Intelligence model on the device. Nothing leaves the device.
nonisolated struct OnDevicePromptAssistant: PromptAssisting {
    /// The model's context window is small. Longer text is refused instead of cut, so nothing gets lost.
    static let maximumInputLength = 6_000

    var isAvailable: Bool {
        SystemLanguageModel.default.isAvailable
    }

    func improve(_ text: String, format: PromptFormat) async throws -> PromptImprovement {
        try checkInput(text)
        let session = LanguageModelSession(instructions: Self.improveInstructions(format: format))
        let response = try await respond {
            try await session.respond(
                to: "Improve this prompt:\n\n" + text,
                generating: ImprovedPromptResponse.self
            ).content
        }
        return PromptImprovement(
            text: response.text.trimmingCharacters(in: .whitespacesAndNewlines),
            changes: response.changes
        )
    }

    func suggestMetadata(for text: String, existingTags: [String]) async throws -> PromptMetadataSuggestion {
        let excerpt = String(text.prefix(Self.maximumInputLength))
        guard isAvailable else { throw PromptAssistantError.unavailable }
        let session = LanguageModelSession(instructions: Self.metadataInstructions(existingTags: existingTags))
        let response = try await respond {
            try await session.respond(
                to: "Suggest a title and tags for this prompt:\n\n" + excerpt,
                generating: PromptMetadataResponse.self
            ).content
        }
        return PromptMetadataSuggestion(rawTitle: response.title, rawTags: response.tags, existingTags: existingTags)
    }

    // MARK: - Helpers

    private func checkInput(_ text: String) throws {
        guard isAvailable else { throw PromptAssistantError.unavailable }
        guard text.count <= Self.maximumInputLength else { throw PromptAssistantError.tooLong }
    }

    /// Runs a request and turns the model's errors into messages for the person.
    private func respond<Response>(_ request: () async throws -> Response) async throws -> Response {
        do {
            return try await request()
        } catch let error as LanguageModelSession.GenerationError {
            switch error {
            case .exceededContextWindowSize: throw PromptAssistantError.tooLong
            case .guardrailViolation, .refusal: throw PromptAssistantError.refused
            case .unsupportedLanguageOrLocale: throw PromptAssistantError.unsupportedLanguage
            case .assetsUnavailable: throw PromptAssistantError.unavailable
            default: throw PromptAssistantError.failed
            }
        }
    }

    private static func improveInstructions(format: PromptFormat) -> String {
        withLocale([
            "You improve prompts that a person sends to an AI assistant.",
            "Make the prompt clearer and better structured: state the goal, the context, the constraints "
                + "and the desired form of the answer.",
            format == .markdown
                ? "Use Markdown headings or lists where they help."
                : "Write plain text without Markdown.",
            "Keep the meaning and every requirement. Do not answer the prompt and do not add new tasks.",
            "Keep every placeholder exactly as written, including its braces or angle brackets, "
                + "such as {{Name}}, {{Tone:formal|casual}}, {{>Snippet}} and <Path>.",
            "Keep the language of the original prompt; do not translate."
        ])
    }

    private static func metadataInstructions(existingTags: [String]) -> String {
        var lines = [
            "You name and tag prompts in a person's prompt library.",
            "Write the title and the tags in the language of the prompt."
        ]
        if !existingTags.isEmpty {
            lines.append("Prefer these existing tags when they fit: " + existingTags.prefix(60).joined(separator: ", "))
        }
        return withLocale(lines)
    }

    /// Adds the locale line Apple recommends for locales other than US English.
    private static func withLocale(_ lines: [String]) -> String {
        var lines = lines
        let locale = Locale.current
        if !Locale.Language(identifier: "en_US").isEquivalent(to: locale.language) {
            lines.insert("The person's locale is \(locale.identifier).", at: 0)
        }
        return lines.joined(separator: "\n")
    }
}
