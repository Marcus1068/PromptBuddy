//
//  LibraryModel+Placeholders.swift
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

/// Copying and sharing prompts, filling in placeholders and remembering the entered values.
extension LibraryModel {
    /// How many earlier values are offered per placeholder.
    static let placeholderHistoryLimit = 8

    // MARK: Copying and sharing

    /// Copies a prompt. Prompts with placeholders first ask for the values.
    func copy(_ prompt: Prompt) {
        if prompt.placeholders.isEmpty {
            Clipboard.copy(prompt.expandedContent)
            prompt.markUsed()
            save()
        } else {
            fillRequest = PlaceholderFillRequest(prompt: prompt, action: .copy)
        }
    }

    /// Copies a prompt as a fenced Markdown code block tagged with its language, for pasting into a chat.
    /// Placeholders stay as written.
    func copyAsCodeBlock(_ prompt: Prompt) {
        Clipboard.copy(CodeBlockFormatter.codeBlock(prompt.expandedContent, format: prompt.format))
        prompt.markUsed()
        save()
    }

    /// Copies a prompt with its placeholders replaced and, if wanted, remembers the values for next time.
    func copy(_ prompt: Prompt, filledWith values: [String: String], remember: Bool = true) {
        Clipboard.copy(PlaceholderParser.fill(prompt.expandedContent, with: values))
        recordUse(of: prompt, values: values, remember: remember)
    }

    /// Asks for the placeholder values before sharing. Prompts without placeholders use the share menu directly.
    func share(_ prompt: Prompt) {
        fillRequest = PlaceholderFillRequest(prompt: prompt, action: .share)
    }

    /// Counts a copy or share and remembers the values, if wanted.
    func recordUse(of prompt: Prompt, values: [String: String], remember: Bool) {
        if remember {
            rememberPlaceholderValues(values)
        }
        prompt.markUsed()
        save()
    }

    // MARK: Remembered values

    /// The values last entered for these placeholder names.
    func rememberedPlaceholderValues(for names: [String]) -> [String: String] {
        let stored = defaults.dictionary(forKey: PlaceholderKeys.lastValues) as? [String: String] ?? [:]
        return stored.filter { names.contains($0.key) }
    }

    /// Earlier values for a placeholder, most recent first.
    func placeholderHistory(for name: String) -> [String] {
        let history = defaults.dictionary(forKey: PlaceholderKeys.history) as? [String: [String]] ?? [:]
        return history[name] ?? []
    }

    func rememberPlaceholderValues(_ values: [String: String]) {
        let entered = values
            .mapValues { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.value.isEmpty }
        guard !entered.isEmpty else { return }

        var lastValues = defaults.dictionary(forKey: PlaceholderKeys.lastValues) as? [String: String] ?? [:]
        lastValues.merge(entered) { _, new in new }
        defaults.set(lastValues, forKey: PlaceholderKeys.lastValues)

        var history = defaults.dictionary(forKey: PlaceholderKeys.history) as? [String: [String]] ?? [:]
        for (name, value) in entered {
            let earlier = (history[name] ?? []).filter { $0 != value }
            history[name] = Array(([value] + earlier).prefix(Self.placeholderHistoryLimit))
        }
        defaults.set(history, forKey: PlaceholderKeys.history)
    }

    private enum PlaceholderKeys {
        static let lastValues = "placeholders.lastValues"
        static let history = "placeholders.history"
    }
}
