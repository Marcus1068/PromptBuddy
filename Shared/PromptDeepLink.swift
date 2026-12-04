//
//  PromptDeepLink.swift
//  PromptBuddy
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
