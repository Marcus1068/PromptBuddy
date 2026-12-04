//
//  LibraryModel+Placeholders.swift
//  PromptBuddy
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
            Clipboard.copy(prompt.content)
            prompt.markUsed()
            save()
        } else {
            fillRequest = PlaceholderFillRequest(prompt: prompt, action: .copy)
        }
    }

    /// Copies a prompt with its placeholders replaced and, if wanted, remembers the values for next time.
    func copy(_ prompt: Prompt, filledWith values: [String: String], remember: Bool = true) {
        Clipboard.copy(PlaceholderParser.fill(prompt.content, with: values))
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
