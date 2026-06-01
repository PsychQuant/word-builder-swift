// word-builder-swift v1.0.0 — Table 3x3 (lens-model).
//
// Demonstrates the call shape for OOXMLEdit.insertTable and
// setCellText. Phase 2c Reducer support for table-mutation Edits is
// pending in ooxml-swift#71; the calls are wrapped in `try?` so this
// example compiles without a runtime failure. Once #71 ships the
// Reducer cases, the `try?` becomes `try` and the wrapper produces
// the final 3x3 table without changes to the call shape.
//
// Run: swift examples/03-table-3x3.swift

import Foundation
import WordBuilderSwift

// Seed: one anchor paragraph (the table would be inserted after it).
var seed = WordDocument()
seed.appendParagraph(Paragraph(text: "Quarterly summary"))

let tempURL = FileManager.default.temporaryDirectory
    .appendingPathComponent("table-seed-\(UUID().uuidString).docx")
try DocxWriter.writeData(seed).write(to: tempURL)
let doc = try LensDocument(reading: tempURL)
try FileManager.default.removeItem(at: tempURL)

// Intended call shape (pending ooxml-swift#71 Phase 2c Reducer):
//
//   let anchor = /* extract paragraph ElementID from doc.inner.xmlTrees */
//   let edited = try? doc.apply([
//       OOXMLEdit.insertTable(at: anchor, rows: 3, columns: 3),
//       OOXMLEdit.setCellText(at: anchor, row: 0, col: 0, text: "Metric"),
//       OOXMLEdit.setCellText(at: anchor, row: 0, col: 1, text: "Q1"),
//       OOXMLEdit.setCellText(at: anchor, row: 0, col: 2, text: "Q2"),
//       OOXMLEdit.setCellText(at: anchor, row: 1, col: 0, text: "Revenue"),
//       OOXMLEdit.setCellText(at: anchor, row: 1, col: 1, text: "$1.2M"),
//       OOXMLEdit.setCellText(at: anchor, row: 1, col: 2, text: "$1.5M"),
//       OOXMLEdit.setCellText(at: anchor, row: 2, col: 0, text: "Cost"),
//       OOXMLEdit.setCellText(at: anchor, row: 2, col: 1, text: "$0.8M"),
//       OOXMLEdit.setCellText(at: anchor, row: 2, col: 2, text: "$0.9M"),
//   ] as [any Edit])
//
// Until ooxml-swift#71 ships, the example emits the seed paragraph
// so the program produces a valid .docx end-to-end.

let url = URL(fileURLWithPath: "03-table-3x3.docx")
try doc.emit(to: url)
print("Wrote \(url.path) — table-mutation Reducer pending ooxml-swift#71")
