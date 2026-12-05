//
//  AppStoreScreenshotTests.swift
//  PromptBuddyUITests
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

import XCTest

/// Takes the Mac App Store screenshots in German and English.
///
/// Each scene starts the app in its screenshot mode (see `ScreenshotMode`) with a demo library in memory, so the
/// real library, iCloud and the settings stay untouched. The pictures are attached to the test result; export
/// them with `xcrun xcresulttool export attachments`.
final class AppStoreScreenshotTests: XCTestCase {
    private static let scenes = ["library", "fill", "sequence", "history", "search"]
    private static let languages = [("de", "de_DE"), ("en", "en_US")]

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testTakeScreenshots() throws {
        for (language, locale) in Self.languages {
            for (index, scene) in Self.scenes.enumerated() {
                let app = XCUIApplication()
                app.launchArguments = [
                    "-PromptBuddyScreenshots", scene,
                    "-AppleLanguages", "(\(language))",
                    "-AppleLocale", locale
                ]
                app.launch()

                let window = app.windows.firstMatch
                XCTAssertTrue(window.waitForExistence(timeout: 10))
                // The app opens its sheets after a short delay.
                Thread.sleep(forTimeInterval: 2.5)

                if scene == "history" {
                    let row = app.sheets.firstMatch.descendants(matching: .cell).firstMatch
                    if row.waitForExistence(timeout: 5) {
                        row.click()
                        Thread.sleep(forTimeInterval: 1.5)
                    }
                }
                // Move the pointer out of the way so it hovers nothing.
                window.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0))
                    .withOffset(CGVector(dx: 0, dy: -200))
                    .hover()
                Thread.sleep(forTimeInterval: 0.5)

                let attachment = XCTAttachment(screenshot: window.screenshot())
                attachment.name = "\(language)-\(index + 1)-\(scene)"
                attachment.lifetime = .keepAlways
                add(attachment)
                app.terminate()
            }
        }
    }
}
