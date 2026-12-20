//
//  MarkdownTextStrongEmphasisTests.swift
//  MarkdownView
//

import AppKit
import SwiftUI
import Testing

@testable import MarkdownView

@Suite("Strong emphasis in the view-based renderer")
struct MarkdownTextStrongEmphasisTests {
    static let lightFonts: [Font] = [
        .system(size: 13, weight: .light),
        Font(NSFont.systemFont(ofSize: 13, weight: .light)),
        Font(NSFont.systemFont(ofSize: 13, weight: .thin)),
    ]

    private func text(_ string: String, intent: InlinePresentationIntent?) -> AttributedString {
        var text = AttributedString(string)
        text.inlinePresentationIntent = intent
        return text
    }

    @Test("Gives strongly emphasized text a bold font in light and thin fonts", arguments: lightFonts)
    @MainActor
    func strongEmphasisIsBold(font: Font) throws {
        guard #available(macOS 26.0, *) else { return }
        let context = EnvironmentValues().fontResolutionContext
        let resolved = _MarkdownText.strongEmphasisResolved(text("bold", intent: .stronglyEmphasized), font: font, context: context)

        let runFont = try #require(resolved.runs.first?.font)
        let ctFont = runFont.resolve(in: context).ctFont
        let weight = try #require((CTFontCopyTraits(ctFont) as NSDictionary)[kCTFontWeightTrait] as? CGFloat)
        #expect(weight >= NSFont.Weight.bold.rawValue)
        #expect(CTFontGetSize(ctFont) == 13)
    }

    @Test("Leaves italic to Text and leaves runs with their own font alone")
    @MainActor
    func keepsItalicAndExplicitFonts() throws {
        guard #available(macOS 26.0, *) else { return }
        let context = EnvironmentValues().fontResolutionContext
        var input = text("both", intent: [.stronglyEmphasized, .emphasized])
        var code = AttributedString(" code")
        code.inlinePresentationIntent = .stronglyEmphasized
        code.font = .system(size: 13, design: .monospaced)
        input += code

        let resolved = _MarkdownText.strongEmphasisResolved(input, font: .system(size: 13, weight: .light), context: context)
        let runs = Array(resolved.runs)

        #expect(runs.first?.inlinePresentationIntent?.contains(.emphasized) == true)
        #expect(runs.last?.font == .system(size: 13, design: .monospaced))
    }
}
