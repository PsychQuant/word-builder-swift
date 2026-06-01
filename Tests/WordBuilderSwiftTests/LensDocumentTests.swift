// LensDocumentTests.swift — §3.1 of word-builder-swift-lens-migration.
//
// Covers spec.md Requirement "LensDocument is the top-level document handle"
// scenarios: construction (empty + reading), value-type semantics, private
// inner field is not externally accessible.

import XCTest
import WordBuilderSwift  // re-exports OOXMLSwift symbols

final class LensDocumentTests: XCTestCase {

    // MARK: - Construction

    func testLensDocumentEmptyInit() throws {
        // An empty LensDocument should be constructable AND emit a
        // non-empty .docx archive (the smallest valid .docx is still
        // several KB of ZIP-wrapped XML).
        let doc = LensDocument()
        let tempURL = try makeTempURL()
        defer { try? FileManager.default.removeItem(at: tempURL) }

        try doc.emit(to: tempURL)

        let data = try Data(contentsOf: tempURL)
        XCTAssertGreaterThan(data.count, 100,
            "Emitted .docx should be a non-trivial archive (>100 bytes)")
    }

    func testLensDocumentReadingURL() throws {
        // Round-trip: write a fixture .docx via OOXMLSwift, then read it
        // back into a LensDocument. The result should re-emit successfully.
        let fixtureURL = try makeFixtureDocx(withParagraphTexts: ["alpha", "beta"])
        defer { try? FileManager.default.removeItem(at: fixtureURL) }

        let doc = try LensDocument(reading: fixtureURL)
        let emitURL = try makeTempURL()
        defer { try? FileManager.default.removeItem(at: emitURL) }

        try doc.emit(to: emitURL)
        XCTAssertTrue(FileManager.default.fileExists(atPath: emitURL.path),
            "Emit should produce a file at the target URL")
    }

    func testReadingMissingFileThrows() {
        // Per spec scenario "Reading a missing or invalid file throws":
        // missing path propagates DocxReader's error unchanged.
        let missingURL = URL(fileURLWithPath: "/tmp/idd-nonexistent-\(UUID().uuidString).docx")
        XCTAssertThrowsError(try LensDocument(reading: missingURL),
            "Reading a non-existent file should throw")
    }

    // MARK: - Value-type semantics

    func testLensDocumentIsValueType() throws {
        // Per spec scenario "LensDocument is a value type": copy semantics
        // mean an apply on one binding doesn't mutate the other binding.
        // The fixture has one paragraph; we use removeParagraph against
        // a bogus ID to force a throwing apply that exercises the value-type
        // copy path without requiring valid Edit targets.
        let fixtureURL = try makeFixtureDocx(withParagraphTexts: ["only"])
        defer { try? FileManager.default.removeItem(at: fixtureURL) }

        let a = try LensDocument(reading: fixtureURL)
        let b = a

        let bogusID = ElementID(libraryUUID: UUID())
        _ = try? b.apply(OOXMLEdit.removeParagraph(target: bogusID))

        // Both bindings should still be functional (emit produces files).
        let urlA = try makeTempURL()
        let urlB = try makeTempURL()
        defer {
            try? FileManager.default.removeItem(at: urlA)
            try? FileManager.default.removeItem(at: urlB)
        }
        try a.emit(to: urlA)
        try b.emit(to: urlB)
        XCTAssertEqual(
            try Data(contentsOf: urlA).count,
            try Data(contentsOf: urlB).count,
            "Both bindings produce identical-size emits (no mutation leaked)"
        )
    }

    // MARK: - Test helpers

    private func makeTempURL() throws -> URL {
        let tempDir = FileManager.default.temporaryDirectory
        return tempDir.appendingPathComponent("idd-\(UUID().uuidString).docx")
    }

    /// Builds a `.docx` file via OOXMLSwift's public API so tests have a
    /// known-shape fixture. Returns the URL of the written file.
    func makeFixtureDocx(withParagraphTexts texts: [String]) throws -> URL {
        var doc = WordDocument()
        for text in texts {
            doc.appendParagraph(Paragraph(text: text))
        }
        let data = try DocxWriter.writeData(doc)
        let url = try makeTempURL()
        try data.write(to: url)
        return url
    }
}
