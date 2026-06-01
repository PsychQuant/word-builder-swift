// WordBuilderSwift.swift
// word-builder-swift v1.0.0 — module umbrella + Edit-algebra re-export.
//
// Per macdoc#101 / word-builder-swift-lens-migration design.md Decision 3:
// reuse ooxml-swift's `Edit` protocol; no separate `WordBuilderEdit`.
// `@_exported import OOXMLSwift` re-exports the foundation's authoring
// vocabulary (`Edit`, `OOXMLEdit`, `WordEdit`, `EditError`, `WordRange`,
// `ParagraphRef`, etc.) so callers only need `import WordBuilderSwift`.
//
// Per macdoc#99 ADR-009's downstream-rerouting framework, word-builder-
// swift is a Layer 3 front-end to the foundation; the Edit protocol IS
// the authoring contract. Duplicating it as a `WordBuilderEdit` would
// violate single-source-of-truth.

@_exported import OOXMLSwift

/// Module marker for `WordBuilderSwift` v1.0.0.
///
/// Concrete public API: `LensDocument` (this module) + `Edit` /
/// `OOXMLEdit` / `WordEdit` (re-exported from OOXMLSwift).
public enum WordBuilder {
    /// Semantic version string for this release.
    public static let version = "1.0.0"
}
