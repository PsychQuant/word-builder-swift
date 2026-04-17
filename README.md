# WordBuilderSwift

A fluent Swift API for generating `.docx` files — **1:1 mirror of [docx.js](https://github.com/dolanmiu/docx) 9.6.x**.

If you know how to write Word documents with `docx.js` in Node.js, you can write them in Swift with essentially the same code shape.

## Status

**Phase 1** (this release) covers the minimum API to render a single-section document of paragraphs and tables:

- `Document`, `Section`, `Paragraph`, `TextRun`, `Run`
- `Table`, `TableRow`, `TableCell`
- `Packer.toData(_:)`, `Packer.toFile(_:url:)`, `Packer.toBase64String(_:)`
- `HeadingLevel`, `AlignmentType`

Phase 2+ will add headers/footers, numbering, hyperlinks, bookmarks, footnotes, images, checkboxes, textboxes, TOC, core properties, and global styles.

## Version policy

The package version **mirrors the minor number of `docx.js`**:

| `word-builder-swift` | `docx.js` | Notes |
|---|---|---|
| `0.9.x` | `9.6.x` | Phase 1 initial release |
| `0.10.x` | `9.7.x` | When `docx.js` bumps its minor number |

The patch number is independent (our own bugfixes don't correspond to `docx.js` releases).

## Example

```swift
import WordBuilderSwift

let document = Document(sections: [
    Section(children: [
        Paragraph(heading: .heading1, children: [TextRun("Q1 Report")]),
        Paragraph(children: [
            TextRun("Revenue grew "),
            TextRun(text: "15%", bold: true),
            TextRun("."),
        ]),
    ]),
])

try Packer.toFile(document, url: URL(fileURLWithPath: "report.docx"))
```

For comparison, the equivalent `docx.js`:

```typescript
import { Document, Packer, Paragraph, TextRun, HeadingLevel } from "docx";

const doc = new Document({
  sections: [{
    children: [
      new Paragraph({ heading: HeadingLevel.HEADING_1, children: [new TextRun("Q1 Report")] }),
      new Paragraph({ children: [
        new TextRun("Revenue grew "),
        new TextRun({ text: "15%", bold: true }),
        new TextRun("."),
      ]}),
    ],
  }],
});

const buffer = await Packer.toBuffer(doc);
fs.writeFileSync("report.docx", buffer);
```

## ⚠️ Import constraint

`WordBuilderSwift` and `OOXMLSwift` **both define** types named `Paragraph`, `Run`, `Table`, `TableRow`, `TableCell`. In any file that uses both, you must module-qualify (e.g. `OOXMLSwift.Paragraph`). For most users, picking one or the other is enough:

- **`WordBuilderSwift`** — if you want a fluent API to *author* new `.docx` files.
- **`OOXMLSwift`** — if you want the low-level model for *parsing* existing `.docx` files or writing converters.

## Installation

Add to your `Package.swift`:

```swift
.package(url: "https://github.com/PsychQuant/word-builder-swift.git", from: "0.9.0")
```

## License

MIT. See [`LICENSE`](./LICENSE).

## Acknowledgements

The public API shape is modelled directly on [`docx.js`](https://github.com/dolanmiu/docx) by Dolan Miu and contributors (MIT). No source code is copied — only the API naming and option structure is mirrored so users familiar with `docx.js` can translate code to Swift. The `docx.js` source tree under `reference/docx-js/` in the `macdoc` repo is used as a read-only API reference.
