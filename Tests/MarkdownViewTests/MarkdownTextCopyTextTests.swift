//
//  MarkdownTextCopyTextTests.swift
//  MarkdownView
//

#if canImport(RichText)

import Foundation
import Markdown
import RichText
import SwiftUI
import Testing

@testable import MarkdownView

@Suite("Markdown Text Copy Text")
struct MarkdownTextCopyTextTests {
    enum LinkView: CaseIterable {
        case icon
        case customLink

        var registration: MarkdownElementRendererRegistration {
            switch self {
            case .icon: .linkIcon(MarkdownLinkIconTests.IconStub(), urlScheme: "https")
            case .customLink: .link(MarkdownViewTestSupport.LinkRendererStub(), urlScheme: "https")
            }
        }

        /// Copy text of the link: an icon copies as nothing, keeping its word joiner; a custom link copies as its label.
        func copied(_ label: String) -> String {
            switch self {
            case .icon: "\u{2060}" + label
            case .customLink: label
            }
        }
    }

    /// The text copying all of the content produces: each embedded view becomes its replacement.
    @MainActor
    private func copiedText(_ textContent: TextContent) -> String {
        String(MarkdownViewTestSupport.attributedString(in: textContent).replacingInlineViewsWithReplacements().characters)
    }

    @Test("Copies a block quote's links as their labels", .tags(.textConversion), arguments: LinkView.allCases)
    @MainActor
    func blockQuoteCopiesLinkLabels(linkView: LinkView) throws {
        let textContent = MarkdownViewTestSupport.makeTextContent(
            markdown: "> A [quoted link](https://example.com/q) here.",
            elementRenderers: [linkView.registration]
        )

        #expect(copiedText(textContent) == "A \(linkView.copied("quoted link")) here.")
    }

    @Test("Copies a table's links as their labels", .tags(.textConversion), arguments: LinkView.allCases)
    @MainActor
    func tableCopiesLinkLabels(linkView: LinkView) throws {
        let textContent = MarkdownViewTestSupport.makeTextContent(
            markdown: "| Source |\n|---|\n| [cell link](https://example.com/c) |",
            elementRenderers: [linkView.registration]
        )

        #expect(copiedText(textContent) == "Source\t\n\(linkView.copied("cell link"))\t\n")
    }
}

#endif
