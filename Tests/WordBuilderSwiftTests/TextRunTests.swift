import XCTest
@testable import WordBuilderSwift

final class TextRunTests: XCTestCase {

    func testBareStringInitCompilesAndRendersText() throws {
        let document = Document(sections: [
            Section(children: [Paragraph(children: [TextRun("Hello World")])])
        ])
        let data = try Packer.toData(document)

        let tempURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("wbs-textrun-\(UUID().uuidString).docx")
        try data.write(to: tempURL)
        defer { try? FileManager.default.removeItem(at: tempURL) }

        let reread = try OOXMLSwift.DocxReader.read(from: tempURL)
        let text = reread.body.children.compactMap { child -> String? in
            if case .paragraph(let p) = child { return p.getText() }
            return nil
        }.joined()
        XCTAssertTrue(text.contains("Hello World"))
    }

    func testOptionsStyleInitAppliesBoldFormatting() throws {
        let document = Document(sections: [
            Section(children: [
                Paragraph(children: [
                    TextRun(text: "Bold text", bold: true)
                ])
            ])
        ])
        let data = try Packer.toData(document)

        let ooxml = try DocumentConverter.convert(document)
        let firstRun = ooxml.body.children.first.flatMap { child -> OOXMLSwift.Run? in
            if case .paragraph(let p) = child { return p.runs.first }
            return nil
        }
        XCTAssertEqual(firstRun?.text, "Bold text")
        XCTAssertEqual(firstRun?.properties.bold, true)

        _ = data
    }
}

// Make OOXMLSwift.Run reachable under the qualified name for the test.
import OOXMLSwift
