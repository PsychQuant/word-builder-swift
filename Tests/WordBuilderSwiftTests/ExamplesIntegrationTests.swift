import XCTest
@testable import WordBuilderSwift
import OOXMLSwift

/// Task 9.4 — each Phase 1 example's `Document` literal SHALL pack into a
/// valid `.docx` readable by `OOXMLSwift.DocxReader`. We in-line the same
/// literals as `examples/*.swift` so the CI run exercises them without
/// spawning separate swift-script processes.
final class ExamplesIntegrationTests: XCTestCase {

    private func verifyRoundTrip(_ document: Document, label: String) throws {
        let data = try Packer.toData(document)
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("wbs-\(label)-\(UUID().uuidString).docx")
        try data.write(to: url)
        defer { try? FileManager.default.removeItem(at: url) }

        let reread = try OOXMLSwift.DocxReader.read(from: url)
        XCTAssertFalse(reread.body.children.isEmpty,
                       "example '\(label)' SHALL produce a non-empty document")
    }

    func testExample01HelloWorld() throws {
        let doc = Document(sections: [
            Section(children: [Paragraph(children: [TextRun("Hello World")])]),
        ])
        try verifyRoundTrip(doc, label: "01-hello-world")
    }

    func testExample02HeadingAndParagraphs() throws {
        let doc = Document(sections: [
            Section(children: [
                Paragraph(heading: .heading1, children: [TextRun("Q1 Report")]),
                Paragraph(children: [TextRun("Revenue grew 15%.")]),
            ]),
        ])
        try verifyRoundTrip(doc, label: "02-heading-and-paragraphs")
    }

    func testExample03Table3x3() throws {
        func cell(_ text: String) -> WordBuilderSwift.TableCell {
            return WordBuilderSwift.TableCell(children: [Paragraph(children: [TextRun(text)])])
        }
        let header = WordBuilderSwift.TableRow(children: [cell("Metric"), cell("Q1"), cell("Q2")])
        let row1 = WordBuilderSwift.TableRow(children: [cell("Revenue"), cell("$1.2M"), cell("$1.5M")])
        let row2 = WordBuilderSwift.TableRow(children: [cell("Cost"), cell("$0.8M"), cell("$0.9M")])
        let doc = Document(sections: [
            Section(children: [
                Paragraph(heading: .heading1, children: [TextRun("Quarterly summary")]),
                WordBuilderSwift.Table(rows: [header, row1, row2]),
            ]),
        ])
        try verifyRoundTrip(doc, label: "03-table-3x3")
    }

    func testExample04MixedFormatting() throws {
        let doc = Document(sections: [
            Section(children: [
                Paragraph(children: [
                    TextRun("Plain, "),
                    TextRun(text: "bold", bold: true),
                    TextRun(", "),
                    TextRun(text: "italic", italics: true),
                    TextRun(", "),
                    TextRun(text: "coloured", color: "FF3366"),
                    TextRun("."),
                ]),
            ]),
        ])
        try verifyRoundTrip(doc, label: "04-mixed-formatting")
    }

    func testExample05AlignedParagraphs() throws {
        let doc = Document(sections: [
            Section(children: [
                Paragraph(heading: .heading1, alignment: .center,
                          children: [TextRun("Centered heading")]),
                Paragraph(alignment: .start,
                          children: [TextRun("Left-aligned body paragraph.")]),
                Paragraph(alignment: .end,
                          children: [TextRun("Right-aligned footnote.")]),
            ]),
        ])
        try verifyRoundTrip(doc, label: "05-aligned-paragraphs")
    }
}
