//
//  CloudSyncMonitorTests.swift
//  PromptBuddyTests
//

import CloudKit
import Foundation
@testable import PromptBuddy
import Testing

@MainActor
struct CloudSyncMonitorTests {
    private let monitor = CloudSyncMonitor(usesCloudKit: false)
    private let date = Date(timeIntervalSinceReferenceDate: 800_000_000)

    @Test func importRecordsWhenChangesArrived() {
        monitor.apply(.init(kind: "Import", isFinished: true, succeeded: true, endDate: date))

        #expect(monitor.lastReceived == date)
        #expect(monitor.lastSent == nil)
        #expect(monitor.state == .synced(date))
    }

    @Test func exportRecordsWhenChangesWereSent() {
        monitor.apply(.init(kind: "Export", isFinished: true, succeeded: true, endDate: date))

        #expect(monitor.lastSent == date)
        #expect(monitor.lastReceived == nil)
    }

    @Test func failureKeepsDatesAndShowsTheReason() {
        monitor.apply(.init(kind: "Import", isFinished: true, succeeded: true, endDate: date))
        monitor.apply(.init(
            kind: "Export",
            isFinished: true,
            succeeded: false,
            errorDescription: "Cannot create or modify field (CKError 12)"
        ))

        #expect(monitor.lastReceived == date)
        #expect(monitor.lastSent == nil)
        #expect(monitor.isFailed)
        #expect(monitor.failureMessage == "Cannot create or modify field (CKError 12)")
        #expect(monitor.statusTitle == "Problem beim Abgleich")
    }

    @Test func unfinishedEventShowsSyncingWithoutDates() {
        monitor.apply(.init(kind: "Export", isFinished: false, succeeded: false))

        #expect(monitor.state == .syncing)
        #expect(monitor.lastSent == nil)
    }

    @Test func accountStatusIsMapped() {
        #expect(CloudSyncMonitor.AccountState(.available) == .available)
        #expect(CloudSyncMonitor.AccountState(.noAccount) == .noAccount)
        #expect(CloudSyncMonitor.AccountState(.couldNotDetermine) == .unknown)
    }

    @Test func localOnlyLibraryStaysOnThisDevice() {
        #expect(monitor.state == .localOnly)
        #expect(monitor.libraryStorageTitle == "Nur auf diesem Gerät")
    }
}
