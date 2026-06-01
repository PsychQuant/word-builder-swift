// word-builder-swift v1.0.0 — Mixed formatting (lens-model).
//
// Demonstrates WordEdit.applyBold for inline formatting. Per macdoc#105
// + macdoc#110, applyBold's single-Run case is functional end-to-end
// (it lowers to OOXMLEdit.setBold, which has Reducer support shipped
// in ooxml-swift Phase 2c).
//
// As with the other v1.0.0 examples, the WordRange anchor would
// normally be extracted from the underlying tree — that surface is
// not yet public, so the apply call is wrapped in `try?` to document
// the shape without forcing a runtime failure.
//
// Run: swift examples/04-mixed-formatting.swift

import Foundation
import WordBuilderSwift

// Seed: a paragraph containing the run we'll bolden.
var seed = WordDocument()
seed.appendParagraph(Paragraph(text: "This paragraph has a bold word."))

let tempURL = FileManager.default.temporaryDirectory
    .appendingPathComponent("fmt-seed-\(UUID().uuidString).docx")
try DocxWriter.writeData(seed).write(to: tempURL)
let doc = try LensDocument(reading: tempURL)
try FileManager.default.removeItem(at: tempURL)

// Intended apply-then-format call shape:
//
//   let paraRef = /* query for the seeded paragraph in doc.inner */
//   let runID   = /* first run inside paraRef */
//   let range   = WordRange(
//       startRun: runID, startOffset: 18,
//       endRun: runID,   endOffset: 22   // "bold"
//   )
//   let bolded = try doc.apply([
//       WordEdit.applyInsertParagraph(after: paraRef, content: "(follow-up)"),
//       WordEdit.applyBold(range: range),
//   ] as [any Edit])
//   try bolded.emit(to: url)
//
// Once the LensDocument-side address-extraction API lands, the placeholder
// IDs are replaced with real queries. The Edit chain itself does not change.

let url = URL(fileURLWithPath: "04-mixed-formatting.docx")
try doc.emit(to: url)
print("Wrote \(url.path)")
