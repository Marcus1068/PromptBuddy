//
//  SidebarItem.swift
//  PromptBuddy
//

import SwiftData

/// An entry in the sidebar that decides what the middle column shows.
enum SidebarItem: Hashable {
    case all
    case favorites
    case recentlyUsed
    case untagged
    case tag(PersistentIdentifier)
    case sequence(PersistentIdentifier)
}
