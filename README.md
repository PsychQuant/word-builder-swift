# WordBuilderSwift

A lens-model authoring surface for `.docx` documents, wrapping `OOXMLSwift.WordDocument` and the foundation `Edit` algebra.

`LensDocument` is a value-type handle over a parsed Word document; authoring happens by `apply`ing `Edit` values from the foundation runtime (`OOXMLEdit` / `WordEdit`) and `emit`ting the result back to disk.

## Quick example

```swift
import Foundation
import WordBuilderSwift  // single import — re-exports OOXMLSwift

// Seed a document via the re-exported OOXMLSwift API, then round-trip
// it into a LensDocument so its content has addressable IDs.
var seed = WordDocument()
seed.appendParagraph(Paragraph(text: "Hello, World!"))

let tempURL = FileManager.default.temporaryDirectory
    .appendingPathComponent("seed-\(UUID().uuidString).docx")
try DocxWriter.writeData(seed).write(to: tempURL)
let doc = try LensDocument(reading: tempURL)
try FileManager.default.removeItem(at: tempURL)

// Emit the final .docx (apply chains documented in examples/).
try doc.emit(to: URL(fileURLWithPath: "out.docx"))
```

See `examples/01-hello-world.swift` through `examples/05-aligned-paragraphs.swift` for the lens-model authoring patterns.

## Migration from 0.9.0

v1.0.0 is a **clean break** — no coexistence cycle. The struct-serialization API (`Document`, `Section`, `Packer`, etc.) is removed wholesale.

| v0.9.0 (removed)                                                | v1.0.0 (replacement)                                                                                     |
|-----------------------------------------------------------------|----------------------------------------------------------------------------------------------------------|
| `Document(sections:) → Packer.toFile(doc, url:)`                | Seed via `WordDocument.appendParagraph(...)`, then `try LensDocument(reading: tempURL).emit(to: url)`    |
| `Paragraph(heading: .heading1, children: [TextRun("X")])`       | `Paragraph(text: "X")` with `properties.style = "Heading1"` (or `OOXMLEdit.setParagraphStyle` on a ref)  |
| `TextRun(text: "X", bold: true)` inside a Paragraph             | `WordEdit.applyBold(range: WordRange(...))` applied to an existing run                                   |

Scout confirmed zero downstream callers of word-builder-swift 0.9.0 across `packages/`, `mcp/`, and `Sources/` at migration time — the clean break carries no migration debt for current consumers. See macdoc#99 ADR-008 and openspec change `word-builder-swift-lens-migration` for the full migration record.

## Architecture

`WordBuilderSwift` is a thin wrapper module over `OOXMLSwift`. Specifically:

- `WordBuilderSwift.swift` is `@_exported import OOXMLSwift` — a single `import WordBuilderSwift` surfaces `Edit`, `OOXMLEdit`, `WordEdit`, `EditError`, `WordRange`, `ParagraphRef`, plus `WordDocument`, `Paragraph`, `DocxReader`, `DocxWriter`, etc.
- `LensDocument` wraps `OOXMLSwift.WordDocument` (private `inner` field) and exposes a five-method surface:
  - `init()` — empty document
  - `init(reading url: URL) throws` — parse an existing `.docx` with `wireTreeBackedViews: true` so Edits can address content by `ElementID`
  - `apply(_ edit: any Edit) throws -> LensDocument` — fold one Edit, return a new value
  - `apply<S: Sequence>(_ edits: S) throws -> LensDocument` — fold a sequence, returning the final state
  - `emit(to url: URL) throws` — serialize via `DocxWriter.writeData`
- No `WordBuilderEdit` protocol exists — the foundation's `Edit` is the single source of truth (Decision 3 in the migration design).
- No other public methods (`bold(range:)`, builder-syntax conveniences, etc.) are added in v1.0.0 — authoring composes from the foundation's Edit cases.

### v1.0.0 addressing gap (Phase 2c-pending)

Most `Edit` cases require an `ElementID` anchor (e.g., the paragraph after which to insert). v1.0.0 deliberately hides `LensDocument`'s `inner: WordDocument` field, so there is no public way to **extract** a fresh `ParagraphRef` from a freshly-read `LensDocument`. The examples document the intended call shape with placeholder refs wrapped in `try?`; a future Phase will land a `LensDocument`-side address-query API.

Edits that ship runtime-functional today (per macdoc#105 + macdoc#110 Phase 2c):

- `OOXMLEdit.setBold`, `setItalic`, `setUnderline` (lowered targets of `WordEdit.applyBold` / `applyItalic` / `applyUnderline`)
- `OOXMLEdit.setParagraphStyle`
- `OOXMLEdit.insertParagraph(after:)` / `removeParagraph`
- `OOXMLEdit.applyLink` (lowered target of `WordEdit.wrapWithHyperlink`)

Table-mutation Edits (`insertTable`, `setCellText`, etc.) are tracked as **ooxml-swift#71** Phase 2c follow-up; example 03 documents the call shape with `try?` so it compiles without a runtime failure.

## Installation

Add to your `Package.swift`:

```swift
.package(url: "https://github.com/PsychQuant/word-builder-swift.git", from: "1.0.0")
```

Then declare the dependency on a target:

```swift
.target(
    name: "MyApp",
    dependencies: [
        .product(name: "WordBuilderSwift", package: "word-builder-swift"),
    ]
)
```

`WordBuilderSwift` itself tracks `ooxml-swift` `main` (not a pinned tag) so it always picks up the latest Edit-algebra runtime + Reducer cases. Consumers don't see this — only the `WordBuilderSwift` API contract.

## License

MIT. See [`LICENSE`](./LICENSE).
