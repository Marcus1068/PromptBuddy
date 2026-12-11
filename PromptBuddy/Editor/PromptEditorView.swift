//
//  PromptEditorView.swift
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
    /// The line of the text cursor, for the status bar of source code.
    @State private var cursorLine = 1

    var body: some View {
        @Bindable var library = library

        VStack(alignment: .leading) {
            PromptHeaderView(prompt: prompt)

            EditorSurface {
                if isPreviewing && prompt.format == .markdown {
                    MarkdownPreviewView(text: prompt.content, searchText: library.searchText)
                } else if isPreviewing && prompt.format.isCode {
                    CodeReadView(text: prompt.content, format: prompt.format, searchText: library.searchText)
                } else {
                    HighlightingTextEditor(prompt: prompt, cursorLine: $cursorLine)
                }
            }

            PromptStatusBar(prompt: prompt, cursorLine: cursorLine)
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

                Button("Versionsverlauf", systemImage: "clock.arrow.circlepath") {
                    library.historyPrompt = prompt
                }
                .platformHelp(mac: "Frühere Versionen ansehen und wiederherstellen (⌥⌘Y)", iOS: "Frühere Versionen")

                if library.assistant.isAvailable && !prompt.format.isCode {
                    Button("Verbessern", systemImage: "wand.and.sparkles") {
                        library.improvementPrompt = prompt
                    }
                    .disabled(prompt.content.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    .help("Klarere Fassung auf dem Gerät vorschlagen lassen")
                }

                Toggle("Vorschau", systemImage: "eye", isOn: $isPreviewing)
                    .disabled(prompt.format == .plainText)
                    .help(prompt.format.isCode ? Text("Code mit Zeilennummern ansehen") : Text("Markdown-Vorschau"))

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
        .onChange(of: prompt.snapshot) {
            library.recordRevisionIfNeeded(for: prompt)
        }
        .onAppear {
            library.beginEditing(prompt)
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
