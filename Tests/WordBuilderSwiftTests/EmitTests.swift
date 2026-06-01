// EmitTests.swift — §3.4 of word-builder-swift-lens-migration.
//
// Covers spec.md Requirement "LensDocument exposes a five-method authoring
// surface" emit scenarios: emit to fresh URL writes a valid .docx; emit
// overwrites an existing file at the URL.

import XCTest
import WordBuilderSwift

final class EmitTests: XCTestCase {

    func testEmitToFreshURL() throws {
        // Per spec scenario "Emitting to disk writes a .docx file": writing
        // to a non-existent path with a writable parent directory succeeds.
        let doc = LensDocument()
        let url = try makeTempURL()
        defer { try? FileManager.default.removeItem(at: url) }

        XCTAssertFalse(FileManager.default.fileExists(atPath: url.path),
            "Sanity: fixture URL doesn't exist pre-emit")

        try doc.emit(to: url)

        XCTAssertTrue(FileManager.default.fileExists(atPath: url.path),
            "Emit produces a file at the target URL")
        XCTAssertGreaterThan(try Data(contentsOf: url).count, 0,
            "Emitted file is non-empty")
    }

    func testEmitOverwritesExistingFile() throws {
        // Per spec scenario "Emit overwrites an existing file at the URL":
        // pre-existing file is removed; new bytes take its place.
        let url = try makeTempURL()
        defer { try? FileManager.default.removeItem(at: url) }

        // Plant a sentinel file with a known signature
        try Data("not-a-docx".utf8).write(to: url)
        let preEmitBytes = try Data(contentsOf: url)
        XCTAssertEqual(preEmitBytes, Data("not-a-docx".utf8),
            "Sanity: sentinel file pre-emit has the planted bytes")

        let doc = LensDocument()
        try doc.emit(to: url)

        let postEmitBytes = try Data(contentsOf: url)
        XCTAssertNotEqual(postEmitBytes, preEmitBytes,
            "Emit overwrites the existing file (bytes differ)")
        // PK zip signature for .docx (any OOXML archive)
        XCTAssertGreaterThanOrEqual(postEmitBytes.count, 4,
            "Post-emit file has at least a ZIP header")
        let first4 = postEmitBytes.prefix(4)
        XCTAssertEqual(Array(first4), [0x50, 0x4B, 0x03, 0x04],
            "Post-emit file starts with PK\\003\\004 (ZIP/OOXML signature)")
    }

    private func makeTempURL() throws -> URL {
        let tempDir = FileManager.default.temporaryDirectory
        return tempDir.appendingPathComponent("idd-\(UUID().uuidString).docx")
    }
}
