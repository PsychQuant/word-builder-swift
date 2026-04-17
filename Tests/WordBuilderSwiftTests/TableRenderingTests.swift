import XCTest
@testable import WordBuilderSwift
import OOXMLSwift

final class TableRenderingTests: XCTestCase {

    func testSimpleTwoByTwoTableStructure() throws {
        let cellA = TableCell(children: [Paragraph(children: [TextRun("A")])])
        let cellB = TableCell(children: [Paragraph(children: [TextRun("B")])])
        let cellC = TableCell(children: [Paragraph(children: [TextRun("C")])])
        let cellD = TableCell(children: [Paragraph(children: [TextRun("D")])])

        let row1 = TableRow(children: [cellA, cellB])
        let row2 = TableRow(children: [cellC, cellD])
        let table = Table(rows: [row1, row2])

        let document = Document(sections: [Section(children: [table])])
        let ooxml = try DocumentConverter.convert(document)

        // Verify structural equivalence: 2 rows × 2 cells with correct text.
        let ooxmlTable = ooxml.body.tables.first
            ?? firstTable(from: ooxml.body.children)
        guard let tbl = ooxmlTable else {
            return XCTFail("expected at least one table")
        }
        XCTAssertEqual(tbl.rows.count, 2)
        XCTAssertEqual(tbl.rows[0].cells.count, 2)
        XCTAssertEqual(tbl.rows[1].cells.count, 2)

        let texts = tbl.rows.flatMap { row in
            row.cells.map { cell in
                cell.paragraphs.first?.runs.first?.text ?? ""
            }
        }
        XCTAssertEqual(texts, ["A", "B", "C", "D"])

        // Sanity-check the rendered bytes round-trip through DocxReader.
        let data = try Packer.toData(document)
        let tempURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("wbs-table-\(UUID().uuidString).docx")
        try data.write(to: tempURL)
        defer { try? FileManager.default.removeItem(at: tempURL) }
        let reread = try OOXMLSwift.DocxReader.read(from: tempURL)
        XCTAssertFalse(reread.body.tables.isEmpty, "read-back SHALL contain at least one table")
    }

    private func firstTable(from children: [OOXMLSwift.BodyChild]) -> OOXMLSwift.Table? {
        for child in children {
            if case .table(let t) = child { return t }
        }
        return nil
    }
}
