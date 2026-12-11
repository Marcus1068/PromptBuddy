//
//  PromptAssistantError.swift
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

import Foundation

/// Why the writing help couldn't answer, as a message for the person.
nonisolated enum PromptAssistantError: LocalizedError, Equatable {
    case unavailable
    case tooLong
    case refused
    case unsupportedLanguage
    case failed

    var errorDescription: String? {
        switch self {
        case .unavailable:
            String(localized: "Apple Intelligence ist auf diesem Gerät nicht verfügbar oder ausgeschaltet.")
        case .tooLong:
            String(localized: "Der Text ist zu lang für das Sprachmodell auf dem Gerät.")
        case .refused:
            String(localized: "Das Sprachmodell hat diesen Text abgelehnt.")
        case .unsupportedLanguage:
            String(localized: "Das Sprachmodell unterstützt die Sprache dieses Textes nicht.")
        case .failed:
            String(localized: "Das Sprachmodell konnte gerade keinen Vorschlag machen. Versuche es noch einmal.")
        }
    }
}
