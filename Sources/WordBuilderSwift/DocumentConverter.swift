import Foundation
import OOXMLSwift

/// Converts a `WordBuilderSwift.Document` into an `OOXMLSwift.WordDocument`
/// for handoff to `OOXMLSwift.DocxWriter`.
///
/// Phase 1 takes `document.sections.first` and flattens its children into the
/// body. The `Section` object is preserved in the public API so multi-section
/// support can land in Phase 2 without breaking callers.
enum DocumentConverter {

    static func convert(_ document: Document) throws -> OOXMLSwift.WordDocument {
        guard let section = document.sections.first else {
            throw WordBuilderError.emptyDocument
        }

        var ooxml = OOXMLSwift.WordDocument()
        for child in section.children {
            if let paragraph = child as? Paragraph {
                ooxml.appendParagraph(convert(paragraph))
            } else if let table = child as? Table {
                ooxml.appendTable(convert(table))
            }
        }
        return ooxml
    }

    // MARK: - Paragraph

    static func convert(_ paragraph: Paragraph) -> OOXMLSwift.Paragraph {
        var properties = OOXMLSwift.ParagraphProperties()
        if let heading = paragraph.heading {
            properties.style = heading.oxmlStyleId
        } else if let style = paragraph.style {
            properties.style = style
        }
        if let alignment = paragraph.alignment {
            properties.alignment = mapAlignment(alignment)
        }

        let runs: [OOXMLSwift.Run] = paragraph.children.compactMap { child in
            if let textRun = child as? TextRun {
                return convert(textRun.run)
            }
            if let run = child as? Run {
                return convert(run)
            }
            return nil
        }

        return OOXMLSwift.Paragraph(runs: runs, properties: properties)
    }

    // MARK: - Run

    static func convert(_ run: Run) -> OOXMLSwift.Run {
        var properties = OOXMLSwift.RunProperties()
        if run.bold == true { properties.bold = true }
        if run.italics == true { properties.italic = true }
        if let underline = run.underline, underline.type != UnderlineType.none {
            properties.underline = mapUnderline(underline.type ?? .single)
        }
        if run.strike == true { properties.strikethrough = true }
        if let color = run.color { properties.color = color }
        if let size = run.size { properties.fontSize = size }
        if let font = run.font { properties.fontName = font }
        if let highlight = run.highlight {
            properties.highlight = OOXMLSwift.HighlightColor(rawValue: highlight)
        }
        if run.superScript == true { properties.verticalAlign = .superscript }
        if run.subScript == true { properties.verticalAlign = .subscript }

        return OOXMLSwift.Run(text: run.text, properties: properties)
    }

    // MARK: - Table

    static func convert(_ table: Table) -> OOXMLSwift.Table {
        let rows: [OOXMLSwift.TableRow] = table.rows.map { row in
            let cells: [OOXMLSwift.TableCell] = row.children.map { cell in
                let paragraphs = cell.children.map { convert($0) }
                return OOXMLSwift.TableCell(paragraphs: paragraphs,
                                             properties: OOXMLSwift.TableCellProperties())
            }
            return OOXMLSwift.TableRow(cells: cells,
                                        properties: OOXMLSwift.TableRowProperties())
        }
        return OOXMLSwift.Table(rows: rows, properties: OOXMLSwift.TableProperties())
    }

    // MARK: - Enum mapping

    private static func mapAlignment(_ alignment: AlignmentType) -> OOXMLSwift.Alignment {
        switch alignment {
        case .start, .left: return .left
        case .center: return .center
        case .end, .right: return .right
        case .both, .justified: return .both
        case .distribute: return .distribute
        }
    }

    private static func mapUnderline(_ type: UnderlineType) -> OOXMLSwift.UnderlineType {
        switch type {
        case .single: return .single
        case .double: return .double
        case .thick: return .thick
        case .dotted: return .dotted
        case .dashed: return .dashed
        case .wavy: return .wave
        case .none: return .single
        }
    }
}
