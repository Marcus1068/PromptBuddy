//
//  LibraryModel+Revisions.swift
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
import SwiftData

/// The version history: the state before each editing session is kept, up to `RevisionPolicy.limit` versions.
extension LibraryModel {
    /// Remembers the state of a prompt the editor just opened.
    func beginEditing(_ prompt: Prompt) {
        revisionSession = RevisionSession(promptID: prompt.persistentModelID, baseline: prompt.snapshot)
    }

    /// Keeps the state from before the editing session once it first changes.
    func recordRevisionIfNeeded(for prompt: Prompt) {
        guard var session = revisionSession,
              session.promptID == prompt.persistentModelID,
              !session.isRecorded else { return }
        let latest = prompt.sortedRevisions.first?.snapshot
        guard RevisionPolicy.shouldRecord(baseline: session.baseline, current: prompt.snapshot, latest: latest) else {
            return
        }
        session.isRecorded = true
        revisionSession = session
        addRevision(of: session.baseline, to: prompt)
    }

    /// Replaces the prompt's title, format and text with an earlier version. The current state is kept as a version
    /// first, so restoring can be undone from the history.
    func restore(_ revision: PromptRevision, to prompt: Prompt) {
        let restored = revision.snapshot
        addRevision(of: prompt.snapshot, to: prompt)
        prompt.title = restored.title
        prompt.content = restored.content
        prompt.format = restored.format
        prompt.touch()
        save()
        if revisionSession?.promptID == prompt.persistentModelID {
            beginEditing(prompt)
        }
    }

    /// Adds `snapshot` as the newest version, unless it is the same as the newest, and drops the oldest beyond the
    /// limit.
    func addRevision(of snapshot: PromptSnapshot, to prompt: Prompt, date: Date = .now) {
        let latest = prompt.sortedRevisions.first?.snapshot
        guard snapshot != latest else { return }
        let revision = PromptRevision(snapshot: snapshot, createdAt: date)
        modelContext.insert(revision)
        revision.prompt = prompt

        let revisions = prompt.sortedRevisions
        for old in revisions.suffix(RevisionPolicy.excessCount(revisions.count)) {
            modelContext.delete(old)
        }
        save()
    }
}
