//
//  PrintAccessoryView.swift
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

#if os(macOS)
import SwiftUI

/// The PromptBuddy section of the Print panel.
struct PrintAccessoryView: View {
    @Bindable var options: PrintOptions
    /// Only sequences have steps that can start on a new page.
    let showsStepOption: Bool

    var body: some View {
        VStack(alignment: .leading) {
            Toggle("Details drucken", isOn: $options.includesDetails)
                .help("Tags, Format und Datum der letzten Änderung unter dem Titel drucken")
            Toggle("Platzhalter hervorheben", isOn: $options.highlightsPlaceholders)
                .help("Platzhalter fett auf hellem Grund drucken, damit sie auf Papier auffallen")
            if showsStepOption {
                Toggle("Jeden Schritt auf neuer Seite", isOn: $options.startsStepsOnNewPage)
            }
        }
        .padding()
        .frame(minWidth: 300, alignment: .leading)
    }
}

#Preview {
    PrintAccessoryView(options: PrintOptions(), showsStepOption: true)
}
#endif
