//
//  AppInfoTests.swift
//  PromptBuddyTests
//

import Foundation
@testable import PromptBuddy
import Testing

struct AppInfoTests {
    @Test func readsVersionFromInfoDictionary() {
        let info = AppInfo(infoDictionary: [
            "CFBundleName": "PromptBuddy",
            "CFBundleShortVersionString": "1.4",
            "CFBundleVersion": "27"
        ])
        #expect(info.name == "PromptBuddy")
        #expect(info.version == "1.4")
        #expect(info.build == "27")
        #expect(info.versionDescription.contains("1.4"))
        #expect(info.versionDescription.contains("27"))
    }

    @Test func fallsBackWhenKeysAreMissing() {
        let info = AppInfo(infoDictionary: [:])
        #expect(info.name == "PromptBuddy")
        #expect(info.version == "1.0")
    }

    @Test func copyrightShowsYearRangeAfterFirstRelease() {
        #expect(AppInfo.copyright(currentYear: 2026) == "© 2026 Marcus Deuß")
        #expect(AppInfo.copyright(currentYear: 2028) == "© 2026–2028 Marcus Deuß")
    }

    @Test func linksPointToTheGitHubProject() {
        #expect(AppInfo.projectURL.absoluteString == "https://github.com/Marcus1068/PromptBuddy")
        #expect(AppInfo.issuesURL.path() == "/Marcus1068/PromptBuddy/issues")
    }
}
