import Foundation

/// Heading level applied via `Paragraph(heading: ...)`.
///
/// Mirrors `docx.js` `HeadingLevel.HEADING_1` through `HEADING_6`. The
/// associated `oxmlStyleId` values resolve to the style names Word expects
/// (`Heading1` through `Heading6`).
public enum HeadingLevel: Equatable {
    case heading1
    case heading2
    case heading3
    case heading4
    case heading5
    case heading6

    /// OOXML `w:pStyle w:val="..."` identifier.
    public var oxmlStyleId: String {
        switch self {
        case .heading1: return "Heading1"
        case .heading2: return "Heading2"
        case .heading3: return "Heading3"
        case .heading4: return "Heading4"
        case .heading5: return "Heading5"
        case .heading6: return "Heading6"
        }
    }
}

/// Paragraph alignment.
///
/// Mirrors `docx.js` `AlignmentType.{START,CENTER,END,BOTH}` plus
/// the common rename-friendly aliases (`.left`, `.right`, `.justified`).
public enum AlignmentType: String, Equatable {
    case start
    case center
    case end
    case both
    case left
    case right
    case justified
    case distribute

    /// OOXML `w:jc w:val="..."` value.
    public var oxmlValue: String {
        switch self {
        case .start, .left: return "start"
        case .center: return "center"
        case .end, .right: return "end"
        case .both, .justified: return "both"
        case .distribute: return "distribute"
        }
    }
}
