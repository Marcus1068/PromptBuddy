//
//  PromptDeepLink.swift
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

/// Links into the app, such as `promptbuddy://prompt/<id>` and `promptbuddy://fill/<id>`.
/// Widgets use them for prompts with placeholders, which can only be filled in inside the app.
nonisolated enum PromptDeepLink: Hashable, Sendable {
    /// Shows the prompt.
    case open(UUID)
    /// Shows the prompt and copies it; a prompt with placeholders asks for their values first.
    case fill(UUID)

    static let scheme = "promptbuddy"

    var url: URL {
        var components = URLComponents()
        components.scheme = Self.scheme
        switch self {
        case .open(let id):
            components.host = "prompt"
            components.path = "/\(id.uuidString)"
        case .fill(let id):
            components.host = "fill"
            components.path = "/\(id.uuidString)"
        }
        // The components are all fixed or a UUID string, so they always form a valid URL.
        return components.url ?? URL(filePath: "/")
    }

    init?(url: URL) {
        guard url.scheme?.lowercased() == Self.scheme,
              let id = UUID(uuidString: url.lastPathComponent) else { return nil }
        switch url.host()?.lowercased() {
        case "prompt": self = .open(id)
        case "fill": self = .fill(id)
        default: return nil
        }
    }

    var promptID: UUID {
        switch self {
        case .open(let id), .fill(let id): id
        }
    }
}
