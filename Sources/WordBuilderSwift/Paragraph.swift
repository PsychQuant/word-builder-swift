import Foundation

/// A paragraph in a Word document.
///
/// Mirrors `docx.js` `Paragraph` / `IParagraphOptions`. Every parameter has a
/// default so `Paragraph()` produces a valid empty paragraph.
///
/// - SeeAlso: `reference/docx-js/src/file/paragraph/paragraph.ts`
public struct Paragraph: Equatable, SectionChild {
    public var heading: HeadingLevel?
    public var alignment: AlignmentType?
    public var style: String?
    public var children: [ParagraphChild]

    public init(
        heading: HeadingLevel? = nil,
        alignment: AlignmentType? = nil,
        style: String? = nil,
        children: [ParagraphChild] = []
    ) {
        self.heading = heading
        self.alignment = alignment
        self.style = style
        self.children = children
    }

    public static func == (lhs: Paragraph, rhs: Paragraph) -> Bool {
        return lhs.heading == rhs.heading
            && lhs.alignment == rhs.alignment
            && lhs.style == rhs.style
            && lhs.children.count == rhs.children.count
    }
}

/// Protocol marker for items that can live inside a `Section.children` array.
public protocol SectionChild {}
