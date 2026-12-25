//
//  MarkdownQuoteAlertBodyTests.swift
//  MarkdownView
//

import Markdown
import Testing

@testable import MarkdownView

@Suite("Markdown quote alert needs a body")
struct MarkdownQuoteAlertBodyTests {
    // Each case matches what GitHub's renderer returns for the same input
    // (POST /markdown, mode gfm): an alert div or a plain blockquote.
    @Test(arguments: [
        ("> [!NOTE]", false),
        ("> [!NOTE]\n>", false),
        ("> [!TIP]\n>\n> The body starts after a blank quoted line.", true),
        ("> [!NOTE]\n> Body.", true),
        ("> [!NOTE]\n> - list item", true),
    ])
    @MainActor
    func rendersAnAlertOnlyWithABody(markdown: String, isAlert: Bool) throws {
        let blockQuote = try #require(Document(parsing: markdown).child(through: 0) as? BlockQuote)
        #expect((MarkdownQuoteAlertType.detect(in: blockQuote) != nil) == isAlert)
    }
}
