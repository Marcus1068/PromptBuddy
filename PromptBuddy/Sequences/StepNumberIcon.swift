//
//  StepNumberIcon.swift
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

/// A circled step number. SF Symbols only has numbered circles up to 50.
///
/// The icon is drawn at `.title2` size so the order of a sequence is easy to see;
/// it still follows Dynamic Type.
struct StepNumberIcon: View {
    let number: Int
    var isDone = false

    var body: some View {
        Group {
            if isDone {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(.green)
                    .accessibilityLabel("Schritt \(number), kopiert")
            } else if number <= 50 {
                Image(systemName: "\(number).circle.fill")
                    .foregroundStyle(.tint)
                    .accessibilityLabel("Schritt \(number)")
            } else {
                Text("\(number)")
                    .monospacedDigit()
                    .bold()
                    .foregroundStyle(.tint)
                    .accessibilityLabel("Schritt \(number)")
            }
        }
        .font(.title2)
    }
}

#Preview {
    HStack {
        StepNumberIcon(number: 1)
        StepNumberIcon(number: 2, isDone: true)
        StepNumberIcon(number: 12)
        StepNumberIcon(number: 51)
    }
    .padding()
}
