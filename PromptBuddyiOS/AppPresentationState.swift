//
//  AppPresentationState.swift
//  PromptBuddyiOS
//

import Observation

/// Sheets that are separate windows on the Mac: Settings and About.
@MainActor
@Observable
final class AppPresentationState {
    var showsSettings = false
    var showsAbout = false
}
