import Foundation

/// A table inside a section body.
///
/// Mirrors `docx.js` `Table` / `ITableOptions`. Phase 1 supports only the
/// `rows` field; table-level styling (borders, width, alignment, float) is
/// deferred to Phase 2.
///
/// - SeeAlso: `reference/docx-js/src/file/table/table.ts`
public struct Table: SectionChild {
    public var rows: [TableRow]

    public init(rows: [TableRow] = []) {
        self.rows = rows
    }
}

/// A row in a `Table`. Mirrors `docx.js` `TableRow`.
public struct TableRow {
    public var children: [TableCell]

    public init(children: [TableCell] = []) {
        self.children = children
    }
}

/// A cell in a `TableRow`. Children are paragraphs — Word requires at least
/// one paragraph per cell even if the cell is empty. Mirrors `docx.js` `TableCell`.
public struct TableCell {
    public var children: [Paragraph]

    public init(children: [Paragraph] = []) {
        self.children = children
    }
}
