//
//  _MarkdownText.swift
//  MarkdownView
//
//  Created by Yanan Li on 2025/10/20.
//

import SwiftUI

/// A view that displays parsed HTML asynchronously.
///
/// Convert HTML into  `AttributedString` asynchronously to avoid `AttributeGraph` crash.
struct _MarkdownText: View {
    var text: AttributedString
    @State private var attributedString: RenderedState?
    @Environment(\.font) private var font
    @Environment(\.fontResolutionContext) private var fontResolutionContext
    
    init(_ text: AttributedString) {
        self.text = text
    }

    var body: some View {
        Group {
            if let attributedString {
                Text(Self.strongEmphasisResolved(Self.visibleText(input: text, rendered: attributedString), font: font ?? .body, context: fontResolutionContext))
            } else {
                Text(Self.strongEmphasisResolved(text, font: font ?? .body, context: fontResolutionContext))
            }
        }
        .task(id: text) {
            var attributedString = text
            for run in text.runs.reversed() where (run.isHTML ?? false) {
                let range = run.range

                if let htmlAttrString = try? AttributedString(
                    NSAttributedString(
                        data: Data(String(text.characters[range]).utf8),
                        options: [
                            .documentType: NSAttributedString.DocumentType.html
                        ],
                        documentAttributes: nil
                    )
                ) {
                    attributedString.replaceSubrange(range, with: htmlAttrString)
                }
            }

            // Streaming updates can start a new render before an older render finishes.
            // Avoid committing work SwiftUI already cancelled for a superseded input.
            guard !Task.isCancelled else { return }
            self.attributedString = RenderedState(input: text, output: attributedString)
        }
    }

    /// Gives strongly emphasized runs that have no font of their own a bold font.
    ///
    /// `Text` bolds strong emphasis with the bold trait, which a font with an explicit light or thin weight doesn't reach.
    /// Its emphasis treatment also undoes a weight change on a font made from a platform font, so the run gets the
    /// concrete bold face where the font can be resolved (OS 26), and otherwise the bold weight without the strong
    /// emphasis attribute. Italic stays with `Text`'s own handling.
    static func strongEmphasisResolved(_ text: AttributedString, font: Font, context: Font.Context) -> AttributedString {
        var text = text
        for run in text.runs where run.font == nil {
            guard let intent = run.inlinePresentationIntent, intent.contains(.stronglyEmphasized) else { continue }

            if #available(iOS 26.0, macOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *) {
                text[run.range].font = Font(font.resolve(in: context).ctFont.bold())
            } else {
                text[run.range].font = font.weight(.bold)
                text[run.range].inlinePresentationIntent = intent.subtracting(.stronglyEmphasized)
            }
        }
        return text
    }

    static func visibleText(input: AttributedString, rendered: RenderedState) -> AttributedString {
        // `renderedState` is asynchronous cache state. During streaming, an older
        // partial input can finish after the latest input and briefly live in
        // `@State`. Only use the cached output when it was produced from the
        // exact input currently being displayed; otherwise fall back to `input`
        // so the visible text cannot regress while the next render catches up.
        guard rendered.input == input else { return input }
        return rendered.output
    }

    struct RenderedState {
        /// The source markdown text that produced `output`.
        var input: AttributedString

        /// The same content after asynchronous HTML runs have been converted.
        var output: AttributedString
    }
}
