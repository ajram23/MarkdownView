import Foundation

/// The values that describe the link a ``MarkdownLinkIconRenderer`` draws an icon for.
public struct MarkdownLinkIconRendererConfiguration: Sendable {
    /// The destination URL of the link.
    public var url: URL
}
