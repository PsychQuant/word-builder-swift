import XCTest
@testable import WordBuilderSwift
import OOXMLSwift

final class AlignmentTypeEnumTests: XCTestCase {

    func testAllCasesMapToExpectedOxmlValue() {
        XCTAssertEqual(AlignmentType.start.oxmlValue, "start")
        XCTAssertEqual(AlignmentType.center.oxmlValue, "center")
        XCTAssertEqual(AlignmentType.end.oxmlValue, "end")
        XCTAssertEqual(AlignmentType.both.oxmlValue, "both")
    }

    func testCenterAlignmentAppliesAlignmentOnParagraph() throws {
        let document = Document(sections: [
            Section(children: [
                Paragraph(alignment: .center, children: [TextRun("Centered")])
            ])
        ])
        let ooxml = try DocumentConverter.convert(document)
        guard case let .paragraph(p)? = ooxml.body.children.first else {
            return XCTFail("Expected paragraph child")
        }
        XCTAssertEqual(p.properties.alignment, .center)
    }
}
