//
//  SyncStatusDetailView.swift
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

import SwiftUI

/// The popover behind the iCloud icon: overall state, the iCloud account, when changes last arrived and left,
/// and why the last attempt failed.
struct SyncStatusDetailView: View {
    @Environment(CloudSyncMonitor.self) private var monitor
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text("iCloud-Synchronisierung")
                    .font(.headline)
                Spacer()
                #if os(iOS)
                Button("Fertig") { dismiss() }
                    .buttonStyle(.borderedProminent)
                #endif
            }
            .padding([.horizontal, .top])

            Form {
                Section {
                    Label(monitor.statusTitle, systemImage: monitor.statusSymbol)
                        .foregroundStyle(monitor.isFailed ? AnyShapeStyle(.orange) : AnyShapeStyle(.primary))
                        .bold()
                }

                Section {
                    LabeledContent("iCloud-Konto", value: monitor.accountTitle)
                }

                Section {
                    LabeledContent("Bibliothek", value: monitor.libraryStorageTitle)
                    if monitor.state != .localOnly {
                        LabeledContent("Zuletzt empfangen") {
                            SyncDateText(date: monitor.lastReceived)
                        }
                        LabeledContent("Zuletzt gesendet") {
                            SyncDateText(date: monitor.lastSent)
                        }
                    }
                    if let message = monitor.failureMessage {
                        Label {
                            Text(message)
                                .textSelection(.enabled)
                        } icon: {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .foregroundStyle(.orange)
                        }
                    }
                } footer: {
                    if monitor.state == .localOnly {
                        Text("CloudKit ist nicht aktiv. Ist die App mit einem Team signiert?")
                    }
                }
            }
            .formStyle(.grouped)
            .scrollContentBackground(.hidden)
        }
        .frame(width: 420, height: 600)
        .task { monitor.refreshAccountState() }
    }
}
