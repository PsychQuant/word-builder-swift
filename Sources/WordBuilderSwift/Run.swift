import Foundation

/// A run of text with uniform formatting inside a `Paragraph`.
///
/// Mirrors `docx.js` `Run` / `IRunOptions`. Fields are optional so callers only
/// supply what they care about; the rest pick up Word's defaults.
///
/// - SeeAlso: `reference/docx-js/src/file/paragraph/run/run.ts`
public struct Run: Equatable, ParagraphChild {
    public var text: String
    public var bold: Bool?
    public var italics: Bool?
    public var underline: UnderlineOptions?
    public var strike: Bool?
    public var doubleStrike: Bool?
    public var color: String?
    public var size: Int?
    public var font: String?
    public var highlight: String?
    public var allCaps: Bool?
    public var smallCaps: Bool?
    public var superScript: Bool?
    public var subScript: Bool?
    public var style: String?

    public init(
        text: String = "",
        bold: Bool? = nil,
        italics: Bool? = nil,
        underline: UnderlineOptions? = nil,
        strike: Bool? = nil,
        doubleStrike: Bool? = nil,
        color: String? = nil,
        size: Int? = nil,
        font: String? = nil,
        highlight: String? = nil,
        allCaps: Bool? = nil,
        smallCaps: Bool? = nil,
        superScript: Bool? = nil,
        subScript: Bool? = nil,
        style: String? = nil
    ) {
        self.text = text
        self.bold = bold
        self.italics = italics
        self.underline = underline
        self.strike = strike
        self.doubleStrike = doubleStrike
        self.color = color
        self.size = size
        self.font = font
        self.highlight = highlight
        self.allCaps = allCaps
        self.smallCaps = smallCaps
        self.superScript = superScript
        self.subScript = subScript
        self.style = style
    }
}

/// Convenience subtype accepting a bare `String` as the most common form.
/// Mirrors `docx.js` `TextRun`.
///
/// - SeeAlso: `reference/docx-js/src/file/paragraph/run/text-run.ts`
public struct TextRun: Equatable, ParagraphChild {
    public var run: Run

    public init(_ text: String) {
        self.run = Run(text: text)
    }

    public init(
        text: String,
        bold: Bool? = nil,
        italics: Bool? = nil,
        underline: UnderlineOptions? = nil,
        strike: Bool? = nil,
        doubleStrike: Bool? = nil,
        color: String? = nil,
        size: Int? = nil,
        font: String? = nil,
        highlight: String? = nil,
        allCaps: Bool? = nil,
        smallCaps: Bool? = nil,
        superScript: Bool? = nil,
        subScript: Bool? = nil,
        style: String? = nil
    ) {
        self.run = Run(
            text: text, bold: bold, italics: italics, underline: underline,
            strike: strike, doubleStrike: doubleStrike, color: color, size: size,
            font: font, highlight: highlight, allCaps: allCaps, smallCaps: smallCaps,
            superScript: superScript, subScript: subScript, style: style
        )
    }
}

public struct UnderlineOptions: Equatable {
    public var type: UnderlineType?
    public var color: String?

    public init(type: UnderlineType? = nil, color: String? = nil) {
        self.type = type
        self.color = color
    }
}

public enum UnderlineType: String, Equatable {
    case single
    case double
    case thick
    case dotted
    case dashed
    case wavy
    case none
}

/// Protocol marker for anything that can live inside a `Paragraph.children` array.
public protocol ParagraphChild {}
