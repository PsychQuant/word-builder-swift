import XCTest
@testable import WordBuilderSwift
import OOXMLSwift

final class PackerToDataTests: XCTestCase {

    func testPackerToDataReturnsValidZipArchive() throws {
        let document = Document(sections: [
            Section(children: [Paragraph(children: [TextRun("zip-me")])])
        ])
        let data = try Packer.toData(document)

        XCTAssertGreaterThanOrEqual(data.count, 4)
        XCTAssertEqual(data[0], 0x50)
        XCTAssertEqual(data[1], 0x4B)
        XCTAssertEqual(data[2], 0x03)
        XCTAssertEqual(data[3], 0x04)
    }

    func testPackerOutputIsReadableByDocxReader() throws {
        let document = Document(sections: [
            Section(children: [Paragraph(children: [TextRun("roundtrip")])])
        ])
        let data = try Packer.toData(document)

        let tempURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("wbs-packer-roundtrip-\(UUID().uuidString).docx")
        try data.write(to: tempURL)
        defer { try? FileManager.default.removeItem(at: tempURL) }

        let reread = try OOXMLSwift.DocxReader.read(from: tempURL)
        let allText = reread.body.children.compactMap { child -> String? in
            if case .paragraph(let p) = child { return p.getText() }
            return nil
        }.joined()
        XCTAssertTrue(allText.contains("roundtrip"))
    }

    func testPackerToFileWritesEquivalentBytesAsToData() throws {
        let document = Document(sections: [
            Section(children: [Paragraph(children: [TextRun("same-bytes")])])
        ])
        let dataBytes = try Packer.toData(document)

        let tempURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("wbs-packer-tofile-\(UUID().uuidString).docx")
        try Packer.toFile(document, url: tempURL)
        defer { try? FileManager.default.removeItem(at: tempURL) }

        let fileBytes = try Data(contentsOf: tempURL)
        XCTAssertEqual(dataBytes, fileBytes)
    }

    func testPackerToBase64StringDecodesBackToToDataBytes() throws {
        let document = Document(sections: [
            Section(children: [Paragraph(children: [TextRun("b64")])])
        ])
        let dataBytes = try Packer.toData(document)
        let base64 = try Packer.toBase64String(document)

        let decoded = Data(base64Encoded: base64)
        XCTAssertEqual(decoded, dataBytes)
    }
}
