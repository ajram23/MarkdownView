//
//  MarkdownLinkIconTests.swift
//  MarkdownView
//

#if canImport(RichText)

import Foundation
import Markdown
import RichText
import SwiftUI
import Testing

@testable import MarkdownView

@Suite("Markdown Link Icons")
struct MarkdownLinkIconTests {
    struct IconStub: MarkdownLinkIconRenderer {
        func makeBody(configuration: MarkdownLinkIconRendererConfiguration) -> some View {
            Image(systemName: "globe")
        }
    }

    let iconRenderers: [MarkdownElementRendererRegistration] = [
        .linkIcon(IconStub(), urlScheme: "https")
    ]

    @Test("Keeps a link's label as link text after one icon view", .tags(.textConversion))
    @MainActor
    func keepsLabelAsText() throws {
        let textContent = MarkdownViewTestSupport.makeTextContent(
            markdown: "Read [the long docs title](https://example.com/docs) now.",
            elementRenderers: iconRenderers
        )
        let attributedString = MarkdownViewTestSupport.attributedString(in: textContent)

        #expect(MarkdownViewTestSupport.embeddedViewCount(in: textContent) == 1)
        #expect(MarkdownViewTestSupport.plainText(in: textContent) == "Read \u{FFFC}\u{2060}the long docs title now.")
        #expect(
            MarkdownViewTestSupport.link(in: attributedString, matching: "the long docs title")
                == URL(string: "https://example.com/docs")
        )
    }

    @Test("Keeps the surrounding emphasis on an icon link's text", .tags(.textConversion))
    @MainActor
    func keepsEmphasisOnLabel() throws {
        let textContent = MarkdownViewTestSupport.makeTextContent(
            markdown: "**see [bold link](https://example.com)** and *an [italic link](https://example.com)*",
            elementRenderers: iconRenderers
        )
        let attributedString = MarkdownViewTestSupport.attributedString(in: textContent)

        let boldIntent = try #require(MarkdownViewTestSupport.inlinePresentationIntent(in: attributedString, matching: "bold link"))
        let italicIntent = try #require(MarkdownViewTestSupport.inlinePresentationIntent(in: attributedString, matching: "italic link"))
        #expect(boldIntent.contains(.stronglyEmphasized))
        #expect(italicIntent.contains(.emphasized))
    }

    @Test("Draws no icon for links of other schemes", .tags(.textConversion))
    @MainActor
    func ignoresOtherSchemes() throws {
        let textContent = MarkdownViewTestSupport.makeTextContent(
            markdown: "Mail [someone](mailto:someone@example.com).",
            elementRenderers: iconRenderers
        )

        #expect(MarkdownViewTestSupport.embeddedViewCount(in: textContent) == 0)
        #expect(MarkdownViewTestSupport.plainText(in: textContent) == "Mail someone.")
    }

    @Test("Lets a link renderer take the link when both are registered", .tags(.textConversion))
    @MainActor
    func linkRendererTakesPrecedence() throws {
        let textContent = MarkdownViewTestSupport.makeTextContent(
            markdown: "Read [docs](https://example.com) now.",
            elementRenderers: iconRenderers + [.link(MarkdownViewTestSupport.LinkRendererStub(), urlScheme: "https")]
        )

        #expect(MarkdownViewTestSupport.plainText(in: textContent) == "Read \u{FFFC} now.")
    }
}

#endif
