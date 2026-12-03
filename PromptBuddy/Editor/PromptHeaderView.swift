//
//  PromptHeaderView.swift
//  PromptBuddy
//

import SwiftData
import SwiftUI

/// Title, format and tags above the editor.
struct PromptHeaderView: View {
    @Bindable var prompt: Prompt

    var body: some View {
        VStack(alignment: .leading) {
            TextField("Titel", text: $prompt.title, prompt: Text("Ohne Titel"))
                .textFieldStyle(.plain)
                .font(.title2.bold())

            HStack(alignment: .firstTextBaseline) {
                Picker("Format", selection: $prompt.format) {
                    ForEach(PromptFormat.allCases) { format in
                        Text(format.displayName).tag(format)
                    }
                }
                .pickerStyle(.segmented)
                .labelsHidden()
                .fixedSize()

                TagEditorView(prompt: prompt)
            }
        }
    }
}
