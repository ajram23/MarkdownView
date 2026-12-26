//
//  MarkdownQuoteAlertStyle.swift
//  MarkdownView
//
//  Created by Phineas Guo on 2026/7/15.
//

import SwiftUI

extension MarkdownQuoteAlertType {
    /// GitHub's title color for the alert type: Primer's `fgColor-accent`, `-success`,
    /// `-done`, `-attention` and `-danger` tokens, as the light and dark themes define them.
    func color(for colorScheme: ColorScheme) -> Color {
        switch (self, colorScheme) {
        case (.note, .dark): rgb(68, 147, 248)
        case (.note, _): rgb(9, 105, 218)
        case (.tip, .dark): rgb(63, 185, 80)
        case (.tip, _): rgb(26, 127, 55)
        case (.important, .dark): rgb(171, 125, 248)
        case (.important, _): rgb(130, 80, 223)
        case (.warning, .dark): rgb(210, 153, 34)
        case (.warning, _): rgb(154, 103, 0)
        case (.caution, .dark): rgb(248, 81, 73)
        case (.caution, _): rgb(209, 36, 47)
        }
    }

    private func rgb(_ red: Double, _ green: Double, _ blue: Double) -> Color {
        Color(red: red / 255, green: green / 255, blue: blue / 255)
    }
}

struct MarkdownQuoteAlert: View {
    var alertType: MarkdownQuoteAlertType
    var title: String
    var content: AnyView

    @Environment(\.colorScheme) private var colorScheme

    private var color: Color {
        alertType.color(for: colorScheme)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 6) {
                Image(systemName: alertType.systemImage)
                    .imageScale(.small)
                    .foregroundStyle(color)
                Text(title)
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundStyle(color)
            }
            content
                .foregroundStyle(.primary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        // A 4% tint keeps every title above WCAG's 4.5:1 against light and dark window backgrounds.
        .background(
            color.opacity(0.04),
            in: RoundedRectangle(cornerRadius: 10)
        )
        .overlay(alignment: .leading) {
            RoundedRectangle(cornerRadius: 2)
                .fill(color)
                .frame(width: 4)
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    MarkdownQuoteAlert(
        alertType: .warning,
        title: "Warning",
        content: AnyView(Text("Text"))
    )
}
