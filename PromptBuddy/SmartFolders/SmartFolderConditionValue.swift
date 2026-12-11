//
//  SmartFolderConditionValue.swift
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

/// The value of a smart folder condition: a tag, a format, a text or a number, depending on its kind.
struct SmartFolderConditionValue: View {
    @Binding var condition: SmartFolderCondition
    let tagNames: [String]

    var body: some View {
        switch condition.kind {
        case .tag:
            if tagNames.isEmpty {
                TextField("Tag", text: $condition.text)
            } else {
                Picker("Tag", selection: $condition.text) {
                    if !tagNames.contains(condition.text) {
                        Text(condition.text.isEmpty ? String(localized: "Tag wählen") : condition.text)
                            .tag(condition.text)
                    }
                    ForEach(tagNames, id: \.self) { name in
                        Text(name).tag(name)
                    }
                }
                .labelsHidden()
                .fixedSize()
            }
        case .format:
            Picker("Format", selection: $condition.format) {
                Text("Beliebiger Code").tag(SmartFolderCondition.anyCodeFormat)
                ForEach(PromptFormat.allCases, id: \.rawValue) { format in
                    Text(format.displayName).tag(format.rawValue)
                }
            }
            .labelsHidden()
            .fixedSize()
        case .containsText:
            TextField("Text", text: $condition.text)
        case .favorite:
            EmptyView()
        case .usedAtLeast:
            Stepper("\(condition.number) Mal", value: $condition.number, in: 1...999)
                .fixedSize()
        case .usedWithinDays, .notUsedWithinDays, .modifiedWithinDays, .createdWithinDays:
            Stepper("\(condition.number) Tage", value: $condition.number, in: 1...3650)
                .fixedSize()
        }
    }
}
