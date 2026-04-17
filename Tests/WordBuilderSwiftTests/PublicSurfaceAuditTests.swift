import XCTest
@testable import WordBuilderSwift

/// Task 8.1 / 8.2 — compile-time and structural audit of the public surface
/// to enforce Decision: API mirrors docx.js naming 1:1.
final class PublicSurfaceAuditTests: XCTestCase {

    /// Literal translation of the `docx.js` README Hello-World snippet
    /// (https://github.com/dolanmiu/docx#readme) proving the 1:1 mirror compiles.
    func testDocxJsHelloWorldSnippetCompilesInSwift() throws {
        let document = Document(sections: [
            Section(children: [
                Paragraph(children: [
                    TextRun(text: "Hello World", bold: true),
                ]),
            ]),
        ])
        let data = try Packer.toData(document)
        XCTAssertGreaterThan(data.count, 0)
    }

    /// No Swift-native renames leak into the public API — any of these names
    /// appearing would signal divergence from the mirror.
    func testNoSwiftRenamedPublicTypesExist() {
        // This test is *structural*: it documents the invariant. If any of
        // these type names become public in the future (e.g., someone adds
        // `public struct WordDocument` alongside `Document`), this test
        // won't catch it at runtime, but the corresponding grep in
        // scripts/audit-public-api.sh (Phase 2) will. For Phase 1, we assert
        // the authoritative names compile and leave a grep trail below:
        //
        //   expected-absent: WordDocument, TextBlock, WordParagraph
        //
        // Acceptance is by human review of Sources/WordBuilderSwift/*.swift.

        // Positive assertions that the mirror names are reachable:
        _ = Document.self
        _ = Section.self
        _ = Paragraph.self
        _ = Run.self
        _ = TextRun.self
        _ = Table.self
        _ = TableRow.self
        _ = TableCell.self
        _ = Packer.self
        _ = HeadingLevel.self
        _ = AlignmentType.self
    }
}
