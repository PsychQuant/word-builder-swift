import XCTest
@testable import WordBuilderSwift
import OOXMLSwift

final class ParagraphInitTests: XCTestCase {

    func testHeadingLevelParagraphRendersWithHeading1Style() throws {
        let document = Document(sections: [
            Section(children: [
                Paragraph(heading: .heading1, children: [TextRun("Q1 Report")])
            ])
        ])
        let ooxml = try DocumentConverter.convert(document)
        guard case let .paragraph(p)? = ooxml.body.children.first else {
            return XCTFail("Expected paragraph child")
        }
        XCTAssertEqual(p.properties.style, "Heading1")
    }

    func testEmptyParagraphInitIsValidAndEmittable() throws {
        let document = Document(sections: [
            Section(children: [Paragraph()])
        ])
        // SHALL not throw
        let data = try Packer.toData(document)
        XCTAssertGreaterThan(data.count, 0)
    }
}
