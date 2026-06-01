// word-builder-swift v1.0.0 — Heading + paragraphs (lens-model).
//
// Demonstrates the apply-sequence pattern: chain three
// applyInsertParagraph calls and set Heading1 style on the first via
// OOXMLEdit.setParagraphStyle.
//
// As with example 01, the ParagraphRef anchors used by applyInsert /
// setParagraphStyle would normally be extracted from the underlying
// tree. v1.0.0 hides that surface, so the runnable portion seeds the
// content through WordDocument and the apply chain is documented as
// the intended v1.0.0 call shape (try?, future-Phase activation).
//
// Run: swift examples/02-heading-and-paragraphs.swift

import Foundation
import WordBuilderSwift

// Seed: a heading paragraph + two body paragraphs (heading styled
// directly via OOXMLSwift since the lens-model address extraction
// isn't public in v1.0.0).
var seed = WordDocument()
var heading = Paragraph(text: "Q1 Report")
heading.properties.style = "Heading1"
seed.appendParagraph(heading)
seed.appendParagraph(Paragraph(text: "Revenue grew 15%."))
seed.appendParagraph(Paragraph(text: "Cost held flat."))

let tempURL = FileManager.default.temporaryDirectory
    .appendingPathComponent("h2-seed-\(UUID().uuidString).docx")
try DocxWriter.writeData(seed).write(to: tempURL)
let doc = try LensDocument(reading: tempURL)
try FileManager.default.removeItem(at: tempURL)

// Intended v1.0.0 apply-sequence call shape:
//
//   let headingRef = /* query for first paragraph in doc.inner */
//   let body1Ref   = /* query for second paragraph */
//   let body2Ref   = /* query for third paragraph */
//   let edited = try doc.apply([
//       OOXMLEdit.setParagraphStyle(target: headingRef.id, styleId: "Heading1"),
//       WordEdit.applyInsertParagraph(after: body1Ref, content: "Revenue grew 15%."),
//       WordEdit.applyInsertParagraph(after: body2Ref, content: "Cost held flat."),
//   ] as [any Edit])
//   try edited.emit(to: url)
//
// Until the addressing surface lands, callers seed content through
// OOXMLSwift's API (above) and let LensDocument(reading:)+emit handle
// the round-trip.

let url = URL(fileURLWithPath: "02-heading-and-paragraphs.docx")
try doc.emit(to: url)
print("Wrote \(url.path)")
