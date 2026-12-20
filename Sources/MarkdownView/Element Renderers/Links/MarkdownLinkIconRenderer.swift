import SwiftUI

/// A type that renders an icon in front of markdown links for a specific URL scheme.
///
/// Unlike ``MarkdownLinkRenderer``, the link's label stays text: it wraps with the paragraph,
/// keeps the emphasis around it, and selects and copies with the surrounding text. Only the
/// icon is a view, and it adds nothing to copied text. When a scheme has both a link renderer
/// and a link icon renderer, the link renderer handles the link.
///
/// ```swift
/// struct SiteIconRenderer: MarkdownLinkIconRenderer {
///     func makeBody(configuration: Configuration) -> some View {
///         SiteIcon(url: configuration.url)
///     }
/// }
///
/// MarkdownText("[Swift](https://swift.org)")
///     .markdownElementRenderer(.linkIcon(SiteIconRenderer(), urlScheme: "https"))
/// ```
public protocol MarkdownLinkIconRenderer: MarkdownElementRenderer where Configuration == MarkdownLinkIconRendererConfiguration {
    associatedtype Configuration = MarkdownLinkIconRendererConfiguration
}
