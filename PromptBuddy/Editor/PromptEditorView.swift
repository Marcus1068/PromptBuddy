//
//  PromptEditorView.swift
//  PromptBuddy
//

import SwiftData
import SwiftUI

/// Edits title, format, tags and text of a prompt. Changes are saved automatically.
struct PromptEditorView: View {
    @Environment(LibraryModel.self) private var library
    #if os(iOS)
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    #endif
    @Bindable var prompt: Prompt
    @State private var isPreviewing = false

    var body: some View {
        @Bindable var library = library

        VStack(alignment: .leading) {
            PromptHeaderView(prompt: prompt)

            EditorSurface {
                if isPreviewing && prompt.format == .markdown {
                    MarkdownPreviewView(text: prompt.content, searchText: library.searchText)
                } else {
                    HighlightingTextEditor(prompt: prompt)
                }
            }

            PromptStatusBar(prompt: prompt)
        }
        .padding()
        // Inside the inspector, which brings its own opaque background and would hide the window's gradient.
        .themedBackground()
        .toolbar {
            ToolbarItemGroup {
                Button("Kopieren", systemImage: "doc.on.doc") {
                    library.copy(prompt)
                }
                .platformHelp(mac: "Prompt kopieren (⇧⌘C)", iOS: "Prompt kopieren")

                PromptShareLink(prompt: prompt)

                Button(
                    prompt.isFavorite
                        ? String(localized: "Aus Favoriten entfernen")
                        : String(localized: "Zu Favoriten hinzufügen"),
                    systemImage: prompt.isFavorite ? "star.fill" : "star"
                ) {
                    library.toggleFavorite(prompt)
                }
                .platformHelp(mac: "Favorit (⌘D)", iOS: "Favorit")

                AddToSequenceMenu(prompt: prompt)

                Toggle("Vorschau", systemImage: "eye", isOn: $isPreviewing)
                    .disabled(prompt.format != .markdown)
                    .help("Markdown-Vorschau")

                Toggle("Informationen", systemImage: "info.circle", isOn: $library.showsInspector)
                    .platformHelp(mac: "Informationen einblenden (⌥⌘I)", iOS: "Informationen einblenden")
            }
        }
        .inspector(isPresented: $library.showsInspector) {
            PromptInspectorView(prompt: prompt, isSheet: showsInspectorAsSheet)
                .inspectorColumnWidth(min: 220, ideal: 260, max: 360)
        }
        .onChange(of: prompt.title) {
            prompt.touch()
        }
        .onChange(of: prompt.formatRawValue) {
            prompt.touch()
        }
    }

    /// iPhone shows the inspector as a sheet; iPad in full width and the Mac show it as a column.
    private var showsInspectorAsSheet: Bool {
        #if os(iOS)
        horizontalSizeClass == .compact
        #else
        false
        #endif
    }
}

#Preview {
    let container = PreviewSampleData.makeContainer()
    let prompts = (try? container.mainContext.fetch(FetchDescriptor<Prompt>(sortBy: [SortDescriptor(\.title)]))) ?? []
    NavigationStack {
        if let prompt = prompts.first {
            PromptEditorView(prompt: prompt)
        }
    }
    .environment(LibraryModel(modelContext: container.mainContext))
    .themedWindow()
    .environment(ThemeStore())
    .modelContainer(container)
    .frame(width: 700, height: 500)
}
