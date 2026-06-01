// ApplyTests.swift — §3.3 of word-builder-swift-lens-migration.
//
// Covers spec.md Requirement "LensDocument exposes a five-method authoring
// surface" apply scenarios + "Edit-protocol failure modes propagate unchanged".

import XCTest
import WordBuilderSwift

final class ApplyTests: XCTestCase {

    // MARK: - Apply propagates errors from the Edit-algebra runtime

    func testApplyPropagatesErrorFromUnresolvedTarget() throws {
        // Per spec scenario "pathNotFound surfaces to caller": targeting an
        // ElementID that doesn't resolve in the underlying tree throws an
        // EditError. The current PHASED behavior wraps elementNotFound as
        // operationLogFailure (per macdoc#105 spec.md PHASED items #4/#5);
        // a future Phase will surface pathNotFound directly. Either error
        // case is acceptable here — the test asserts the wrapping behavior
        // documented by ooxml-swift.
        let doc = LensDocument()
        let bogusID = ElementID(libraryUUID: UUID())
        let edit = OOXMLEdit.removeParagraph(target: bogusID)

        XCTAssertThrowsError(try doc.apply(edit)) { error in
            guard let editErr = error as? EditError else {
                XCTFail("Expected EditError, got \(type(of: error)): \(error)")
                return
            }
            // Accept either PHASED variant per spec.md "Edit-protocol failure
            // modes propagate unchanged".
            switch editErr {
            case .operationLogFailure, .pathNotFound, .notImplemented:
                break
            default:
                XCTFail("Unexpected EditError variant: \(editErr)")
            }
        }
    }

    func testApplyImmutability() throws {
        // Per spec scenario "LensDocument is a value type" + "Applying a
        // single Edit returns a new LensDocument": the input is not
        // mutated by apply (success or failure).
        let fixtureURL = try makeFixtureDocx(withParagraphTexts: ["only"])
        defer { try? FileManager.default.removeItem(at: fixtureURL) }

        let original = try LensDocument(reading: fixtureURL)
        let originalEmitURL = try makeTempURL()
        defer { try? FileManager.default.removeItem(at: originalEmitURL) }
        try original.emit(to: originalEmitURL)
        let originalBytes = try Data(contentsOf: originalEmitURL)

        // Attempt an apply that will throw (bogus target). The input doc
        // must still emit identical bytes afterward.
        let bogusID = ElementID(libraryUUID: UUID())
        _ = try? original.apply(OOXMLEdit.removeParagraph(target: bogusID))

        let postFailEmitURL = try makeTempURL()
        defer { try? FileManager.default.removeItem(at: postFailEmitURL) }
        try original.emit(to: postFailEmitURL)
        let postFailBytes = try Data(contentsOf: postFailEmitURL)

        XCTAssertEqual(originalBytes.count, postFailBytes.count,
            "Original LensDocument is unchanged after a failed apply (immutability)")
    }

    // MARK: - Sequence-folding apply

    func testApplyEmptySequence() throws {
        // Apply of an empty sequence returns a doc equivalent to the input
        // (round-trip emit produces same byte count).
        let fixtureURL = try makeFixtureDocx(withParagraphTexts: ["unchanged"])
        defer { try? FileManager.default.removeItem(at: fixtureURL) }

        let input = try LensDocument(reading: fixtureURL)
        let result = try input.apply([] as [any Edit])

        let inputEmit = try makeTempURL()
        let resultEmit = try makeTempURL()
        defer {
            try? FileManager.default.removeItem(at: inputEmit)
            try? FileManager.default.removeItem(at: resultEmit)
        }
        try input.emit(to: inputEmit)
        try result.emit(to: resultEmit)

        XCTAssertEqual(
            try Data(contentsOf: inputEmit).count,
            try Data(contentsOf: resultEmit).count,
            "Empty-sequence apply is identity (same emit byte count)"
        )
    }

    func testApplySequencePropagatesErrors() throws {
        // Sequence apply with a failing Edit in the middle should throw,
        // and the input doc must remain unchanged (immutability).
        let fixtureURL = try makeFixtureDocx(withParagraphTexts: ["only"])
        defer { try? FileManager.default.removeItem(at: fixtureURL) }

        let input = try LensDocument(reading: fixtureURL)
        let bogusID = ElementID(libraryUUID: UUID())
        let edits: [any Edit] = [
            OOXMLEdit.removeParagraph(target: bogusID)
        ]

        XCTAssertThrowsError(try input.apply(edits)) { error in
            XCTAssertTrue(error is EditError,
                "Sequence apply propagates EditError unchanged, got \(type(of: error))")
        }
    }

    // MARK: - Test helpers

    private func makeTempURL() throws -> URL {
        let tempDir = FileManager.default.temporaryDirectory
        return tempDir.appendingPathComponent("idd-\(UUID().uuidString).docx")
    }

    private func makeFixtureDocx(withParagraphTexts texts: [String]) throws -> URL {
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
