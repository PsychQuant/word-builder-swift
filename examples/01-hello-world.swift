// word-builder-swift v1.0.0 — Hello World (lens-model).
//
// Demonstrates the minimum end-to-end flow:
//   1. Seed a WordDocument via the re-exported OOXMLSwift API.
//   2. Round-trip through a temp file into a LensDocument.
//   3. Demonstrate the WordEdit.applyInsertParagraph call shape.
//   4. emit(to:) the final .docx.
//
// Note: extracting a ParagraphRef from a freshly-read LensDocument
// requires reaching into its private `inner` field, which v1.0.0
// deliberately hides. The applyInsertParagraph block is therefore
// wrapped in `try?` to document the call shape without compiling a
// runtime failure into the example. See README "Architecture" for
// the v1.0.0 addressing-gap status.
//
// Run: swift examples/01-hello-world.swift

import Foundation
import WordBuilderSwift  // single import — re-exports OOXMLSwift

// 1. Seed a one-paragraph document.
var seed = WordDocument()
seed.appendParagraph(Paragraph(text: "Hello, World!"))

// 2. Round-trip to produce a LensDocument with addressable state.
let tempURL = FileManager.default.temporaryDirectory
    .appendingPathComponent("hello-seed-\(UUID().uuidString).docx")
try DocxWriter.writeData(seed).write(to: tempURL)
let doc = try LensDocument(reading: tempURL)
try FileManager.default.removeItem(at: tempURL)

// 3. Intended call shape (lens-model applyInsertParagraph). The
//    ParagraphRef would normally come from a doc query against the
//    underlying tree; v1.0.0 does not expose such a query, so the
//    placeholder ref is unresolvable and `try?` yields nil. Shown
//    here as the documented call shape for future-Phase usage.
let placeholderRef = ParagraphRef(ElementID(libraryUUID: UUID()))
let withGreeting = try? doc.apply(
    WordEdit.applyInsertParagraph(after: placeholderRef, content: "Hello, World!")
)
let final = withGreeting ?? doc

// 4. Emit.
let url = URL(fileURLWithPath: "01-hello-world.docx")
try final.emit(to: url)
print("Wrote \(url.path)")
