//
//  CTFont++.swift
//  MarkdownView
//
//  Created by Yanan Li on 2026/6/15.
//

import CoreText

extension CTFont {
    func monospaced(_ isMonospaced: Bool = true) -> CTFont {
        guard isMonospaced else {
            return self
        }

        return CTFontCreateCopyWithSymbolicTraits(
            self,
            CTFontGetSize(self),
            nil,
            .traitMonoSpace,
            .traitMonoSpace
        ) ?? self
    }

    /// The bold face of this font's family, keeping its size and other traits.
    ///
    /// Light and thin faces have no bold variant the bold trait reaches, so this asks for the bold weight when the trait finds none.
    func bold() -> CTFont {
        let traits = CTFontGetSymbolicTraits(self)
        if let bold = CTFontCreateCopyWithSymbolicTraits(self, 0, nil, traits.union(.traitBold), .traitBold),
           CTFontGetSymbolicTraits(bold).contains(.traitBold) {
            return bold
        }

        let weightTraits: [CFString: Any] = [
            kCTFontWeightTrait: PlatformFont.Weight.bold.rawValue,
            kCTFontSymbolicTrait: traits.union(.traitBold).rawValue
        ]
        let descriptor = CTFontDescriptorCreateCopyWithAttributes(
            CTFontCopyFontDescriptor(self),
            [kCTFontTraitsAttribute: weightTraits] as CFDictionary
        )
        return CTFontCreateWithFontDescriptor(descriptor, CTFontGetSize(self), nil)
    }
}
