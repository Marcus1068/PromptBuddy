//
//  TagEditorView.swift
//  PromptBuddy
//

import SwiftData
import SwiftUI

/// Shows a prompt's tags and lets the user add new ones. Existing tags are suggested while typing.
struct TagEditorView: View {
    @Environment(LibraryModel.self) private var library
    @Query private var allTags: [PromptTag]
    @Bindable var prompt: Prompt
    @State private var newTagText = ""

    var body: some View {
        FlowLayout {
            ForEach(prompt.sortedTags) { tag in
                Button {
                    library.removeTag(tag, from: prompt)
                } label: {
                    Label(tag.name, systemImage: "xmark")
                }
                .buttonStyle(.bordered)
                .buttonBorderShape(.capsule)
                .controlSize(.small)
                .tint(tag.color.color)
                .help("Tag „\(tag.name)“ entfernen")
            }

            TextField("Tags hinzufügen …", text: $newTagText)
                .textFieldStyle(.plain)
                .frame(width: 160)
                .onSubmit(addTags)
                .textInputSuggestions {
                    ForEach(suggestions) { tag in
                        Label(tag.name, systemImage: "tag")
                            .textInputCompletion(tag.name)
                    }
                }
                .onChange(of: newTagText) { _, text in
                    if text.contains(",") {
                        addTags()
                    }
                }
        }
    }

    /// Existing tags that match the input and aren't assigned yet.
    private var suggestions: [PromptTag] {
        let assigned = Set((prompt.tags ?? []).map(\.persistentModelID))
        let query = TagNameNormalizer.normalize(newTagText)
        return allTags
            .filter { !assigned.contains($0.persistentModelID) }
            .filter { query.isEmpty || $0.name.localizedStandardContains(query) }
            .sorted { $0.promptCount > $1.promptCount }
            .prefix(8)
            .map(\.self)
    }

    private func addTags() {
        for name in TagNameNormalizer.split(newTagText) {
            library.addTag(named: name, to: prompt)
        }
        newTagText = ""
    }
}
