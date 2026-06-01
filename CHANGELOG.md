# Changelog

All notable changes to `word-builder-swift` are recorded here.

## 1.0.0 — 2026-06-01

### BREAKING — full lens-model migration

Replaces the v0.9.0 struct-serialization API (`Document`, `Section`, `Paragraph`, `TextRun`, `Run`, `Table`, `TableRow`, `TableCell`, `HeadingLevel`, `AlignmentType`, `Packer`, `DocumentConverter`) with a single value-type `LensDocument` that wraps `OOXMLSwift.WordDocument` and composes with the foundation `Edit` algebra (`OOXMLEdit` / `WordEdit`).

Scout confirmed zero downstream callers of the v0.9.0 surface at migration time across `packages/`, `mcp/`, and `Sources/` — the cutover ships in a single PR with no coexistence cycle and no deprecation shim.

### Added

- `public struct LensDocument` with five-method surface:
  - `init()` — empty document (delegates to `OOXMLSwift.WordDocument()`).
  - `init(reading url: URL) throws` — parse an existing `.docx` with `wireTreeBackedViews: true` so Edits can address content by `ElementID`.
  - `func apply(_ edit: any Edit) throws -> LensDocument` — fold one Edit, return a new value.
  - `func apply<S: Sequence>(_ edits: S) throws -> LensDocument where S.Element == any Edit` — fold a sequence, returning the final state.
  - `func emit(to url: URL) throws` — serialize via `OOXMLSwift.DocxWriter.writeData(_:)`.
- `@_exported import OOXMLSwift` in `WordBuilderSwift.swift` — a single `import WordBuilderSwift` surfaces `Edit`, `OOXMLEdit`, `WordEdit`, `EditError`, `WordRange`, `ParagraphRef`, plus `WordDocument`, `Paragraph`, `DocxReader`, `DocxWriter`, etc., without a second import.
- Tests covering construction, value-type immutability, sequence-folding apply, error propagation from the Edit-algebra runtime (`EditError.pathNotFound` / `.operationLogFailure`), and emit-overwrite + PK ZIP signature.

### Removed

- `Document`, `Section`, `Paragraph`, `Run`, `TextRun`, `Table`, `TableRow`, `TableCell` types and their initialisers (all v0.9.0 `Sources/WordBuilderSwift/Document.swift`, `Paragraph.swift`, `Run.swift`, `Table.swift`).
- `Packer` enum (`toData`, `toFile`, `toBase64String` static methods).
- `DocumentConverter` (v0.9.0 → ooxml-swift bridge — no longer needed because `LensDocument` IS the ooxml-swift wrapper).
- `HeadingLevel`, `AlignmentType` enums (mirror types — replaced by direct `OOXMLEdit.setParagraphStyle(target:, styleId:)` against existing paragraphs).
- The 10 v0.9.0 test files asserting the removed Requirements (`AlignmentTypeEnumTests`, `DocumentSectionsTests`, `ExamplesIntegrationTests`, `HeadingLevelEnumTests`, `PackerToDataTests`, `ParagraphInitTests`, `PublicSurfaceAuditTests`, `TableRenderingTests`, `TextRunTests`, `WordBuilderSwiftTests`).

### Changed

- `Package.swift` branch-tracks `ooxml-swift` `main` (instead of pinning to a tag) so word-builder-swift always picks up the latest Edit-algebra runtime + Phase 2c Reducer cases — preserving git-download deployment semantics.
- `examples/01-hello-world.swift` through `examples/05-aligned-paragraphs.swift` rewritten to demonstrate the seed → `LensDocument(reading:)` → apply → `emit(to:)` flow. Examples requiring address-extraction (no public API in v1.0.0) document the intended call shape with `try?` placeholders.
- `README.md` rewritten with the lens-model overview, a 3-row migration table from v0.9.0, and the Architecture section citing `OOXMLSwift.WordDocument`, the Edit protocol, and ooxml-swift#71 as the Phase 2c Reducer-gap tracker.

### v1.0.0 known gaps (Phase 2c-pending)

- No public `LensDocument`-side API for extracting `ParagraphRef` / `ElementID` from a freshly-read document. Examples document the intended call shape with `try?`; a future Phase lands the address-query surface.
- Table-mutation Reducer cases (`OOXMLEdit.insertTable`, `setCellText`, etc.) are tracked as **ooxml-swift#71** follow-up. Example 03 wraps the call shape in `try?` and references the issue.

### References

- macdoc#101 — issue driving this migration.
- macdoc#99 ADR-008 — original deferral of the lens-model migration.
- openspec/changes/archive/2026-06-01-ooxml-edit-algebra-implementation — Phase 2 runtime archive (macdoc#105 + macdoc#110).
- ooxml-swift PRs #72, #81, #82 — Phase 2c Reducer cases backing the runtime.
- openspec change `word-builder-swift-lens-migration` (this change; archived after merge).
