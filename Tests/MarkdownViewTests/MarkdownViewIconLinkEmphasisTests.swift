//
//  MarkdownViewIconLinkEmphasisTests.swift
//  MarkdownView
//

import AppKit
import SwiftUI
import Testing

@testable import MarkdownView

@Suite("Links with icon renderers in the view-based renderer")
struct MarkdownViewIconLinkEmphasisTests {
    /// A clear icon, so the counted ink is the label's text alone.
    struct ClearIcon: MarkdownLinkIconRenderer {
        func makeBody(configuration: MarkdownLinkIconRendererConfiguration) -> some View {
            Color.clear.frame(width: 14, height: 14)
        }
    }

    /// A solid icon that would add ink wherever it's drawn.
    struct SolidIcon: MarkdownLinkIconRenderer {
        func makeBody(configuration: MarkdownLinkIconRendererConfiguration) -> some View {
            Color.black.frame(width: 14, height: 14)
        }
    }

    /// Renders the markdown and counts dark pixels.
    @MainActor
    private func ink(_ markdown: String, icon: MarkdownElementRendererRegistration? = .linkIcon(ClearIcon(), urlScheme: "https")) throws -> Int {
        let view = MarkdownView(markdown)
            .font(NSFont.systemFont(ofSize: 13, weight: .light), for: .body)
            .tint(.black, for: .link)
            .markdownElementRenderer(icon ?? .linkIcon(ClearIcon(), urlScheme: "unused"))
            .frame(width: 400, alignment: .leading)
            .background(Color.white)
            .environment(\.colorScheme, .light)
        let renderer = ImageRenderer(content: view)
        renderer.scale = 2
        let image = try #require(renderer.cgImage)

        var pixels = [UInt8](repeating: 0, count: image.width * image.height * 4)
        let context = try #require(CGContext(
            data: &pixels, width: image.width, height: image.height, bitsPerComponent: 8,
            bytesPerRow: image.width * 4, space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ))
        context.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
        return stride(from: 0, to: pixels.count, by: 4).filter { pixels[$0] < 128 && pixels[$0 + 1] < 128 && pixels[$0 + 2] < 128 }.count
    }

    @Test("Keeps strong emphasis on an icon link's label")
    @MainActor
    func strongEmphasisReachesIconLinkLabel() throws {
        let bold = try ink("**[the link label](https://example.com)**")
        let plain = try ink("[the link label](https://example.com)")

        #expect(Double(bold) > Double(plain) * 1.15, "bold \(bold) vs plain \(plain) dark pixels")
    }

    @Test("Draws links without their icon, so they wrap with the surrounding text")
    @MainActor
    func linksHaveNoIcon() throws {
        let markdown = "Read [the link label](https://example.com) and more words."
        let withIcon = try ink(markdown, icon: .linkIcon(SolidIcon(), urlScheme: "https"))
        let withoutIcon = try ink(markdown, icon: nil)

        #expect(withIcon == withoutIcon, "with icon \(withIcon) vs without \(withoutIcon) dark pixels")
    }
}
