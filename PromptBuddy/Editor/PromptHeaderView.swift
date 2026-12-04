//
//  PromptHeaderView.swift
//  PromptBuddy
//

import SwiftData
import SwiftUI

/// Title, format and tags above the editor.
///
/// On iPhone and at the accessibility text sizes the tags go below the format picker, since both don't fit side
/// by side.
struct PromptHeaderView: View {
    @Bindable var prompt: Prompt
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    #if os(iOS)
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    #endif

    var body: some View {
        let formatAndTags = stacksTags
            ? AnyLayout(VStackLayout(alignment: .leading))
            : AnyLayout(HStackLayout(alignment: .firstTextBaseline))

        VStack(alignment: .leading) {
            TextField("Titel", text: $prompt.title, prompt: Text("Ohne Titel"))
                .textFieldStyle(.plain)
                .font(.title2.bold())

            formatAndTags {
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

    private var stacksTags: Bool {
        #if os(iOS)
        if horizontalSizeClass == .compact { return true }
        #endif
        return dynamicTypeSize.isAccessibilitySize
    }
}
