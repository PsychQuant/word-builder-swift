import XCTest
@testable import WordBuilderSwift
import OOXMLSwift

final class DocumentSectionsTests: XCTestCase {

    func testSingleSectionRenders() throws {
        let document = Document(sections: [
            Section(children: [
                Paragraph(children: [TextRun("Body")])
            ])
        ])
        let data = try Packer.toData(document)
        XCTAssertGreaterThan(data.count, 0)
    }

    func testMultiSectionEmitsOnlyFirstSectionInPhase1() throws {
        let document = Document(sections: [
            Section(children: [Paragraph(children: [TextRun("First")])]),
            Section(children: [Paragraph(children: [TextRun("Second")])]),
        ])
        let data = try Packer.toData(document)

        let tempURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("wbs-multisection-\(UUID().uuidString).docx")
        try data.write(to: tempURL)
        defer { try? FileManager.default.removeItem(at: tempURL) }

        let reread = try OOXMLSwift.DocxReader.read(from: tempURL)
        let text = reread.body.children.compactMap { child -> String? in
            if case .paragraph(let p) = child { return p.getText() }
            return nil
        }.joined()
        XCTAssertTrue(text.contains("First"), "Phase 1 SHALL emit section[0]")
        XCTAssertFalse(text.contains("Second"), "Phase 1 SHALL NOT emit section[1]+")
    }

    func testEmptyDocumentSectionsThrowsEmptyDocument() {
        let document = Document(sections: [])
        XCTAssertThrowsError(try Packer.toData(document)) { error in
            XCTAssertEqual(error as? WordBuilderError, .emptyDocument)
        }
    }
}
