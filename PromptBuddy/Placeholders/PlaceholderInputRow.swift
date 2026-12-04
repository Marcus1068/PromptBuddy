//
//  PlaceholderInputRow.swift
//  PromptBuddy
//

import SwiftUI
import UniformTypeIdentifiers

/// The text field and its helpers for one placeholder. Paths get a file picker and accept files dropped from Finder,
/// web addresses are checked, and earlier values are offered as suggestions.
struct PlaceholderInputRow: View {
    let name: String
    let suggestions: [String]
    @Binding var value: String
    /// The focused placeholder of the form, so Return can move on to the next field.
    var focus: FocusState<String?>.Binding
    /// Whether this is the last field, whose Return key hides the keyboard instead.
    var isLast: Bool
    /// Runs when Return is pressed in the field.
    var onReturn: () -> Void
    @State private var isChoosingFile = false
    @State private var isDropTargeted = false

    private var kind: PlaceholderKind { PlaceholderKind(name: name) }

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            TextField(name, text: $value, prompt: examplePrompt, axis: .vertical)
                .lineLimit(1...4)
                .iOSLiteralTextInput()
                .iOSKeyboard(for: kind)
                .focused(focus, equals: name)
                .submitLabel(isLast ? .done : .next)
                .iOSReturnSubmits($value, perform: onReturn)
                .macTextInputSuggestions {
                    ForEach(matchingSuggestions, id: \.self) { suggestion in
                        Text(suggestion)
                            .macTextInputCompletion(suggestion)
                    }
                }

            #if os(iOS)
            if !suggestions.isEmpty {
                PlaceholderHistoryMenu(suggestions: suggestions, value: $value)
            }
            #endif

            if kind == .path {
                Button("Datei oder Ordner wählen …", systemImage: "folder") {
                    isChoosingFile = true
                }
                .labelStyle(.iconOnly)
                .buttonStyle(.borderless)
                .platformHelp(
                    mac: "Datei oder Ordner wählen – oder aus dem Finder hierher ziehen",
                    iOS: "Datei oder Ordner wählen"
                )
            }

            if kind == .url, !PlaceholderKind.isValidURL(value) {
                Label("Keine gültige Adresse", systemImage: "exclamationmark.triangle.fill")
                    .labelStyle(.iconOnly)
                    .foregroundStyle(.orange)
                    .help("Keine gültige Adresse, zum Beispiel https://example.com")
            }
        }
        .dropDestination(for: URL.self) { urls, _ in
            guard let url = urls.first else { return false }
            value = url.isFileURL ? url.path(percentEncoded: false) : url.absoluteString
            return true
        } isTargeted: { isTargeted in
            isDropTargeted = isTargeted
        }
        .background {
            if isDropTargeted {
                RoundedRectangle(cornerRadius: 6)
                    .strokeBorder(.tint, lineWidth: 2)
            }
        }
        .fileImporter(isPresented: $isChoosingFile, allowedContentTypes: [.item, .folder]) { result in
            if case .success(let url) = result {
                #if os(macOS)
                value = url.path(percentEncoded: false)
                #else
                // On iOS the path points into the app's sandbox and means nothing elsewhere, so the name is used.
                value = url.lastPathComponent
                #endif
            }
        }
    }

    private var examplePrompt: Text? {
        switch kind {
        case .path: Text("/Pfad/zur/Datei")
        case .url: Text("https://…")
        case .number, .text: nil
        }
    }

    /// Earlier values that fit what's typed so far, without the current value itself.
    private var matchingSuggestions: [String] {
        let query = value.trimmingCharacters(in: .whitespaces)
        return suggestions.filter { $0 != query && (query.isEmpty || $0.localizedStandardContains(query)) }
    }
}
