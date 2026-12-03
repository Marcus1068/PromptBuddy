//
//  MarkdownToken.swift
//  PromptBuddy
//

import Foundation

/// A highlighted region in prompt text.
nonisolated struct MarkdownToken: Equatable, Sendable {
    enum Kind: Equatable, Sendable {
        case heading
        case bold
        case italic
        case inlineCode
        case codeBlock
        case codeFence
        case listMarker
        case blockquote
        case link
        case horizontalRule
        case placeholder
    }

    let kind: Kind
    let range: Range<String.Index>
}
