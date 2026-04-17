import Foundation

/// The top-level Word document.
///
/// Mirrors `docx.js` `Document` (internally `File`). Accepts an array of
/// `Section`s as in `docx.js`. In Phase 1 the `Packer` emits only the first
/// section; multi-section support is deferred to Phase 2.
///
/// - SeeAlso: `reference/docx-js/src/file/file.ts`
public struct Document {
    public var sections: [Section]

    public init(sections: [Section] = []) {
        self.sections = sections
    }
}

/// A section with its own body children. Phase 1 only honours the first section.
///
/// - SeeAlso: `reference/docx-js/src/file/document/body/section-properties/section-properties.ts`
public struct Section {
    public var children: [SectionChild]

    public init(children: [SectionChild] = []) {
        self.children = children
    }
}

/// Errors surfaced by `Packer.toData` and friends.
public enum WordBuilderError: Error, Equatable {
    /// A `Document` was packed with an empty `sections` array.
    case emptyDocument
    /// Underlying OOXMLSwift writer failed — inspect associated message.
    case writerFailed(String)
}
