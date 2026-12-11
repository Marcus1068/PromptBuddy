//
//  SmartFolderConditionRow.swift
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

/// One condition in the smart folder editor: what it checks and its value.
struct SmartFolderConditionRow: View {
    @Binding var condition: SmartFolderCondition
    let onDelete: () -> Void
    @Query private var tags: [PromptTag]

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Picker("Bedingung", selection: $condition.kind) {
                ForEach(SmartFolderConditionKind.allCases) { kind in
                    Text(kind.displayName).tag(kind)
                }
            }
            .labelsHidden()
            .fixedSize()

            SmartFolderConditionValue(condition: $condition, tagNames: tagNames)

            Spacer(minLength: 0)

            Button("Bedingung entfernen", systemImage: "minus.circle.fill", action: onDelete)
                .labelStyle(.iconOnly)
                .buttonStyle(.borderless)
                .foregroundStyle(.secondary)
        }
    }

    private var tagNames: [String] {
        tags.map(\.name).sorted { $0.localizedStandardCompare($1) == .orderedAscending }
    }
}
