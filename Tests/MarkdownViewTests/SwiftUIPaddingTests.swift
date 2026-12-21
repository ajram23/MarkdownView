//
//  SwiftUIPaddingTests.swift
//  MarkdownView
//

import AppKit
import SwiftUI
import Testing

import MarkdownView

/// MarkdownView's heading-padding modifiers share SwiftUI's `padding` name; importing MarkdownView must not change what a plain `.padding` does.
@Suite("SwiftUI padding with MarkdownView imported")
struct SwiftUIPaddingTests {
    enum Style {
        static let itemSpacing: CGFloat = 6
    }

    @MainActor
    private func height<V: View>(_ view: V) -> CGFloat {
        let hosting = NSHostingView(rootView: view)
        let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 300, height: 200), styleMask: [.borderless], backing: .buffered, defer: false)
        window.contentView = hosting
        hosting.layoutSubtreeIfNeeded()
        return hosting.fittingSize.height
    }

    @Test("Pads by edges and length inside a view builder")
    @MainActor
    func edgesAndLengthInViewBuilder() {
        let unpadded = height(Button(action: {}) { Text("Label") }.buttonStyle(.plain))
        let padded = height(Button(action: {}) { Text("Label").padding(.vertical, Style.itemSpacing + 3) }.buttonStyle(.plain))

        #expect(padded == unpadded + 2 * (Style.itemSpacing + 3))
    }

    @Test("Pads by edge insets inside a view builder")
    @MainActor
    func edgeInsetsInViewBuilder() {
        let insets = EdgeInsets(top: Style.itemSpacing, leading: 0, bottom: Style.itemSpacing, trailing: 0)
        let unpadded = height(Button(action: {}) { Text("Label") }.buttonStyle(.plain))
        let padded = height(Button(action: {}) { Text("Label").padding(insets) }.buttonStyle(.plain))

        #expect(padded == unpadded + 2 * Style.itemSpacing)
    }
}
