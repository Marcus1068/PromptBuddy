//
//  PlaceholderFillSheet.swift
//  PromptBuddy
//

import SwiftData
import SwiftUI

/// Asks for placeholder values next to a live preview, then copies or shares the filled-in prompt.
struct PlaceholderFillSheet: View {
    @Environment(LibraryModel.self) private var library
    @Environment(\.dismiss) private var dismiss
    let prompt: Prompt
    let action: PlaceholderFillAction
    @State private var model: PlaceholderFillModel
    @State private var sharingPresenter = SharingPickerPresenter()
    @State private var sharedVia: String?

    init(prompt: Prompt, action: PlaceholderFillAction) {
        self.prompt = prompt
        self.action = action
        _model = State(initialValue: PlaceholderFillModel(text: prompt.content))
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                Form {
                    Section {
                        PlaceholderFormView(names: model.names, values: $model.values)
                    } header: {
                        Text("Platzhalter")
                    } footer: {
                        Text("\(model.filledCount) von \(model.names.count) ausgefüllt")
                            .foregroundStyle(.secondary)
                    }
                    Section {
                        Toggle("Werte für nächstes Mal merken", isOn: $model.remembersValues)
                    }
                }
                .formStyle(.grouped)
                .frame(width: 340)

                Divider()

                ScrollView {
                    VStack(alignment: .leading) {
                        Text("Vorschau")
                            .font(.headline)
                            .foregroundStyle(.secondary)
                        PlaceholderPreviewText(segments: model.segments, values: model.values)
                    }
                    .padding()
                }
            }

            Divider()

            PlaceholderFillBar(
                status: statusText,
                isWarning: sharedVia == nil && (!model.isComplete || !model.namesWithInvalidURL.isEmpty),
                hasShared: sharedVia != nil,
                prefersSharing: action == .share,
                sharingPresenter: sharingPresenter,
                onCancel: { dismiss() },
                onCopy: copy,
                onShare: share
            )
        }
        .frame(minWidth: 760, minHeight: 440)
        .navigationTitle(prompt.displayTitle)
        .onAppear {
            model.values = library.rememberedPlaceholderValues(for: model.names)
        }
    }

    private var statusText: String {
        if let sharedVia {
            return String(localized: "Geteilt über \(sharedVia).")
        }
        if let name = model.namesWithInvalidURL.first {
            return String(localized: "„\(name)“ ist keine gültige Adresse.")
        }
        if !model.isComplete {
            return String(localized: "Leere Platzhalter bleiben im Text stehen.")
        }
        return ""
    }

    private func copy() {
        Clipboard.copy(model.filledText)
        library.recordUse(of: prompt, values: model.values, remember: model.remembersValues)
        dismiss()
    }

    private func share() {
        sharingPresenter.present(text: model.filledText, subject: prompt.displayTitle) { serviceName in
            library.recordUse(of: prompt, values: model.values, remember: model.remembersValues)
            sharedVia = serviceName
        }
    }
}

#Preview {
    let container = PreviewSampleData.makeContainer()
    let prompt = Prompt(
        title: "Server aufsetzen",
        content: "My ISO is at <path>.\nInstall Ubuntu {{Version}} and open <website URL>.\n<rules>Keep this.</rules>"
    )
    PlaceholderFillSheet(prompt: prompt, action: .share)
        .environment(LibraryModel(modelContext: container.mainContext))
        .environment(ThemeStore())
        .modelContainer(container)
}
