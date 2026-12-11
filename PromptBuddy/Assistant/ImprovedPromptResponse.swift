//
//  ImprovedPromptResponse.swift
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

import FoundationModels

/// The answer of the on-device model when it improves a prompt.
@Generable
struct ImprovedPromptResponse {
    @Guide(description: """
        The improved prompt, ready to send to an AI assistant, in the same language as the original. \
        Every placeholder such as {{Name}}, {{Tone:formal|casual}}, {{>Snippet}} or <Path> appears unchanged.
        """)
    var text: String

    @Guide(description: "Short notes on what was changed, in the language of the prompt", .maximumCount(4))
    var changes: [String]
}
