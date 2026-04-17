import XCTest
@testable import WordBuilderSwift
import OOXMLSwift

final class HeadingLevelEnumTests: XCTestCase {

    func testAllCasesMapToExpectedOxmlStyleId() {
        XCTAssertEqual(HeadingLevel.heading1.oxmlStyleId, "Heading1")
        XCTAssertEqual(HeadingLevel.heading2.oxmlStyleId, "Heading2")
        XCTAssertEqual(HeadingLevel.heading3.oxmlStyleId, "Heading3")
        XCTAssertEqual(HeadingLevel.heading4.oxmlStyleId, "Heading4")
        XCTAssertEqual(HeadingLevel.heading5.oxmlStyleId, "Heading5")
        XCTAssertEqual(HeadingLevel.heading6.oxmlStyleId, "Heading6")
    }

    func testHeading1ParagraphEmitsHeading1Style() throws {
        let document = Document(sections: [
            Section(children: [
                Paragraph(heading: .heading1, children: [TextRun("T")])
            ])
        ])
        let data = try Packer.toData(document)

        let tempURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("wbs-heading1-\(UUID().uuidString).docx")
        try data.write(to: tempURL)
        defer { try? FileManager.default.removeItem(at: tempURL) }

        let reread = try OOXMLSwift.DocxReader.read(from: tempURL)
        guard case let .paragraph(p)? = reread.body.children.first else {
            return XCTFail("expected one paragraph child")
        }
        XCTAssertEqual(p.properties.style, "Heading1",
                       "rendered .docx SHALL reference Heading1 style")
    }
}
