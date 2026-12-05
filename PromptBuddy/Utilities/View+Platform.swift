//
//  View+Platform.swift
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

/// Modifiers that only apply on one platform. They keep `#if` out of modifier chains,
/// which Xcode Previews can't compile.
extension View {
    /// A minimum size for sheets and windows on the Mac. iPhone and iPad size sheets themselves.
    func macMinimumSize(width: CGFloat, height: CGFloat) -> some View {
        #if os(macOS)
        frame(minWidth: width, minHeight: height)
        #else
        self
        #endif
    }

    /// A fixed width on the Mac; on iPhone and iPad at most this width, so it fits narrow screens.
    func macFixedWidth(_ width: CGFloat) -> some View {
        #if os(macOS)
        frame(width: width)
        #else
        frame(maxWidth: width)
        #endif
    }

    /// A help text that differs by platform: on the Mac it can name keyboard shortcuts and Finder, which iPhone and
    /// iPad don't have. iOS shows help as a tooltip and VoiceOver reads it as a hint, so it gets the plain text.
    func platformHelp(mac: LocalizedStringKey, iOS: LocalizedStringKey) -> some View {
        #if os(macOS)
        help(mac)
        #else
        help(iOS)
        #endif
    }

    /// The Delete key action of a list on the Mac.
    func macDeleteCommand(perform action: @escaping () -> Void) -> some View {
        #if os(macOS)
        onDeleteCommand(perform: action)
        #else
        self
        #endif
    }

    /// Text field suggestions on the Mac. iOS doesn't offer them.
    func macTextInputSuggestions<Suggestions: View>(
        @ViewBuilder _ suggestions: () -> Suggestions
    ) -> some View {
        #if os(macOS)
        textInputSuggestions(suggestions)
        #else
        self
        #endif
    }

    /// The text a Mac text field suggestion fills in. iOS doesn't offer suggestions.
    func macTextInputCompletion(_ completion: String) -> some View {
        #if os(macOS)
        textInputCompletion(completion)
        #else
        self
        #endif
    }

    /// Rebuilds the view on the Mac whenever `value` changes. A Mac list measures a new row only once, right when
    /// it's inserted, and keeps that height while the row grows, so a new prompt showed only its title.
    /// Rebuilding the list measures every row again. iPhone and iPad size their rows themselves.
    func macRebuild(when value: some Hashable) -> some View {
        #if os(macOS)
        id(value)
        #else
        self
        #endif
    }

    /// A background that is only drawn on the Mac.
    func macBackground<Background: View>(@ViewBuilder _ background: () -> Background) -> some View {
        #if os(macOS)
        self.background(background())
        #else
        self
        #endif
    }

    /// Only the icon of a label on iPhone and iPad. There a narrow column, such as the list beside the editor on an
    /// unfolded iPhone Duo or in Split View, moves wide toolbar buttons into the overflow menu, and a `PasteButton`
    /// can't be shown in a menu, so it would vanish. The Mac keeps its label.
    func iOSIconOnlyLabel() -> some View {
        #if os(iOS)
        labelStyle(.iconOnly)
        #else
        self
        #endif
    }

    /// Turns off auto-correction and auto-capitalization on iPhone and iPad, for values such as paths and names
    /// that must stay exactly as typed.
    func iOSLiteralTextInput() -> some View {
        #if os(iOS)
        autocorrectionDisabled()
            .textInputAutocapitalization(.never)
        #else
        self
        #endif
    }

    /// Shows `title` above a control on iPhone and iPad, where a segmented picker in a form hides its own label.
    /// The Mac shows the label beside the control already.
    func iOSTitleAbove(_ title: LocalizedStringKey) -> some View {
        #if os(iOS)
        VStack(alignment: .leading) {
            Text(title)
            labelsHidden()
        }
        #else
        self
        #endif
    }

    /// Shows the keyboard that fits a placeholder on iPhone and iPad: one for web addresses, or digits for numbers.
    /// The digits come with punctuation, because the plain number pad has no Return key to move on to the next field.
    func iOSKeyboard(for kind: PlaceholderKind) -> some View {
        #if os(iOS)
        let type: UIKeyboardType = switch kind {
        case .url: .URL
        case .number: .numbersAndPunctuation
        case .path, .text: .default
        }
        return keyboardType(type)
        #else
        self
        #endif
    }

    /// Makes the Return key of a multi-line text field on iPhone and iPad act like submitting: the typed line break is
    /// removed and `action` runs. Line breaks in pasted text stay. On the Mac, Return already submits.
    func iOSReturnSubmits(_ text: Binding<String>, perform action: @escaping () -> Void) -> some View {
        #if os(iOS)
        onChange(of: text.wrappedValue) { old, new in
            guard let withoutReturn = TypedReturn.removing(from: new, previous: old) else { return }
            text.wrappedValue = withoutReturn
            action()
        }
        #else
        self
        #endif
    }

    /// Ways to hide the on-screen keyboard of a long text on iPhone and iPad: a "Done" button above the keyboard
    /// and swiping down in the text. The Mac has no on-screen keyboard.
    func iOSKeyboardDismissal(perform dismiss: @escaping () -> Void) -> some View {
        #if os(iOS)
        scrollDismissesKeyboard(.interactively)
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Fertig", action: dismiss)
                }
            }
        #else
        self
        #endif
    }

    /// A swipe action to delete a list row on iPhone and iPad.
    /// The button may only ask for confirmation, so it has no destructive role: with that role iOS removes the row
    /// right away and it stays hidden when the deletion is cancelled.
    func iOSSwipeToDelete(
        _ title: LocalizedStringKey = "Löschen …",
        perform action: @escaping () -> Void
    ) -> some View {
        #if os(iOS)
        swipeActions {
            Button(title, systemImage: "trash", action: action)
                .tint(.red)
        }
        #else
        self
        #endif
    }
}
