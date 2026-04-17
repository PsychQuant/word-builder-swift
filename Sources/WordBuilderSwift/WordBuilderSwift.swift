import Foundation
import OOXMLSwift

/// Module marker for `WordBuilderSwift`.
///
/// The concrete public API (`Document`, `Paragraph`, `TextRun`, `Table`, `Packer`, …)
/// lives in sibling files and mirrors the top-level exports of
/// [`docx.js`](https://github.com/dolanmiu/docx) 9.6.x one-for-one.
public enum WordBuilder {
    /// Semantic version string for this release. Tracks `docx.js` minor via the
    /// relation `word-builder-swift 0.(N).y` ↔ `docx.js 9.(N-0).y`.
    public static let version = "0.9.0"
}
