# WordBuilderSwift — Phase 1 examples

Each example is a translation of a `docx.js` README/demo snippet to Swift, demonstrating the 1:1 API mirror.

| Example | Covers | Mirrors |
|---------|--------|---------|
| `01-hello-world.swift` | Minimum doc: one paragraph, one run | docx.js README Hello World |
| `02-heading-and-paragraphs.swift` | `HeadingLevel.HEADING_1` + body paragraphs | docx.js `demo/1-basic.ts` |
| `03-table-3x3.swift` | `Table` / `TableRow` / `TableCell` | docx.js table demos |
| `04-mixed-formatting.swift` | `TextRun` bold/italics/color options | docx.js run-level styling |
| `05-aligned-paragraphs.swift` | `AlignmentType.CENTER/START/END` | docx.js `demo/2-declaritive-styles.ts` |

## Running

Each script is a top-level Swift file that imports `WordBuilderSwift`. To run from the package root:

```bash
swift run --package-path . <example-stem>
```

Or compile and execute directly after adding `@_exported import WordBuilderSwift` to your module:

```bash
swift -I .build/debug -L .build/debug -lWordBuilderSwift examples/01-hello-world.swift
```

## Integration test

`Tests/WordBuilderSwiftTests/ExamplesIntegrationTests.swift` packs each example's `Document` literal in-process and asserts the produced `.docx` re-opens via `OOXMLSwift.DocxReader` without error. This is the programmatic equivalent of `swift run` on each file.
