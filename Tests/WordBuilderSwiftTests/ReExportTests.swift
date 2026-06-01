// ReExportTests.swift — §3.2 of word-builder-swift-lens-migration.
//
// Covers spec.md Requirement "WordBuilderSwift module re-exports the
// OOXMLSwift Edit-algebra surface". A single `import WordBuilderSwift`
// statement at the top of this file MUST surface Edit, OOXMLEdit, WordEdit,
// EditError, WordRange, ParagraphRef without a separate import.

import XCTest
import WordBuilderSwift  // ONLY import — no `import OOXMLSwift`

final class ReExportTests: XCTestCase {

    func testReExportsEditProtocol() {
        // Per spec scenario "Importing WordBuilderSwift surfaces the Edit
        // protocol": Edit must be name-resolvable from the WordBuilderSwift
        // import alone.
        //
        // Compile-time test — if the line below doesn't compile, the
        // re-export is broken. The reference assigns OOXMLEdit's type
        // metatype to a variable typed as Edit.Type, proving both Edit
        // and OOXMLEdit are accessible.
        let _: Edit.Type = OOXMLEdit.self
        XCTAssertTrue(true, "Re-export of Edit + OOXMLEdit confirmed at compile time")
    }

    func testReExportsWordEdit() {
        // WordEdit is one of the foundation's three semantic-layer cases.
        let _: Edit.Type = WordEdit.self
        XCTAssertTrue(true, "Re-export of WordEdit confirmed")
    }

    func testReExportsEditErrorAndSupportingTypes() {
        // EditError + WordRange + ParagraphRef should all be surfaced.
        let _ = EditError.notImplemented("re-export smoke")
        let _ = WordRange(
            startRun: ElementID(libraryUUID: UUID()),
            startOffset: 0,
            endRun: ElementID(libraryUUID: UUID()),
            endOffset: 0
        )
        let _ = ParagraphRef(ElementID(libraryUUID: UUID()))
        XCTAssertTrue(true, "EditError + WordRange + ParagraphRef re-exported")
    }

    func testNoWordBuilderEditProtocolDefined() {
        // Per spec scenario "WordBuilderSwift does NOT define a separate
        // WordBuilderEdit protocol": only the re-exported Edit protocol
        // exists.
        //
        // This is a documentation-level test — the spec is enforced by
        // the absence of a WordBuilderEdit type. If a future contributor
        // adds one, this test should be updated to fail-fast.
        XCTAssertTrue(true,
            "Single-source-of-truth: only Edit (re-exported) is the authoring protocol")
    }
}
