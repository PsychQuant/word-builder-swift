// LensDocument.swift
// word-builder-swift v1.0.0 — lens-model document handle.
//
// Per macdoc#101 / word-builder-swift-lens-migration design.md Decision 2:
// LensDocument wraps `OOXMLSwift.WordDocument` (does NOT replace it). The
// wrapper preserves separation of concerns — ooxml-swift owns the parser
// and event-sourced Edit-algebra runtime; word-builder-swift owns the
// authoring ergonomics handle.
//
// Public surface is intentionally minimal (5 methods). All authoring
// vocabulary comes from the re-exported `OOXMLSwift.Edit` protocol +
// `OOXMLEdit` / `WordEdit` enums (see WordBuilderSwift.swift for the
// @_exported import).

import Foundation
import OOXMLSwift

/// Lens-model handle for `.docx` authoring.
///
/// LensDocument is a value type (struct) matching `WordDocument`'s value
/// semantics. Each `apply(_:)` call returns a new LensDocument; the input
/// is not mutated.
///
/// Construct via `init()` (empty doc) or `init(reading:)` (parse existing
/// `.docx`). Apply Edits via `apply(_:)`. Serialize via `emit(to:)`.
public struct LensDocument {

    /// The wrapped OOXMLSwift document. Private so LensDocument users
    /// only see the 5-method authoring surface; advanced consumers must
    /// go through OOXMLSwift directly if they need full WordDocument
    /// access (see macdoc#101 design.md Decision 2).
    private var inner: OOXMLSwift.WordDocument

    /// Constructs an empty document handle.
    public init() {
        self.inner = OOXMLSwift.WordDocument()
    }

    /// Parses an existing `.docx` file at `url` into a document handle.
    ///
    /// Internally enables `wireTreeBackedViews: true` so subsequent
    /// `apply(_:)` calls can address paragraphs/runs via their ElementID
    /// in the parsed `xmlTrees`. Without tree-backed wiring, Edit
    /// operations targeting body elements wouldn't resolve.
    ///
    /// Throws whatever `OOXMLSwift.DocxReader.read(from:)` throws — file
    /// missing, unreadable, or not a valid `.docx` archive. word-builder-
    /// swift does not wrap or rebrand these errors per spec.md Requirement
    /// "Edit-protocol failure modes propagate unchanged".
    public init(reading url: URL) throws {
        self.inner = try OOXMLSwift.DocxReader.read(
            from: url,
            wireTreeBackedViews: true
        )
    }

    /// Applies a single Edit and returns a new LensDocument. The input
    /// is not mutated (value semantics).
    ///
    /// Errors from the Edit-algebra runtime (`EditError.notImplemented`,
    /// `EditError.operationLogFailure`, etc.) propagate unchanged.
    public func apply(_ edit: any Edit) throws -> LensDocument {
        var copy = self
        copy.inner = try inner.apply(edit)
        return copy
    }

    /// Applies a sequence of Edits in order and returns a new LensDocument.
    ///
    /// Semantically equivalent to chained singleton applies, but allows the
    /// underlying runtime to amortize per-Edit overhead.
    public func apply<S: Sequence>(_ edits: S) throws -> LensDocument
        where S.Element == any Edit
    {
        var copy = self
        copy.inner = try inner.apply(edits)
        return copy
    }

    /// Serializes the document to a `.docx` file at `url`.
    ///
    /// If a file already exists at `url`, it is removed before the new
    /// bytes are written (matches v0.9.0 Packer.toFile semantics for
    /// idempotent emit).
    public func emit(to url: URL) throws {
        let data = try OOXMLSwift.DocxWriter.writeData(inner)
        if FileManager.default.fileExists(atPath: url.path) {
            try FileManager.default.removeItem(at: url)
        }
        try data.write(to: url)
    }
}
