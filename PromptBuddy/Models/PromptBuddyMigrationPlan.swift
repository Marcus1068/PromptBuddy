//
//  PromptBuddyMigrationPlan.swift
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

import SwiftData

/// How SwiftData moves a store from one version of the data model to the next.
///
/// The store syncs with CloudKit, which allows only lightweight changes: new optional properties, properties with a
/// default value, and new models with optional relationships. Renaming or removing a property, or making one
/// required, would break syncing with devices that still run an older version, so a new version only ever adds.
/// After a new version ships to TestFlight or the App Store, deploy the CloudKit schema to Production.
enum PromptBuddyMigrationPlan: SchemaMigrationPlan {
    static var schemas: [any VersionedSchema.Type] {
        [SchemaV1.self]
    }

    /// Lightweight stages only, for example `.lightweight(fromVersion: SchemaV1.self, toVersion: SchemaV2.self)`.
    static var stages: [MigrationStage] {
        []
    }
}
