// word-builder-swift v1.0.0 — Aligned paragraphs via style (lens-model).
//
// Demonstrates style-via-Edit using OOXMLEdit.setParagraphStyle.
// Dedicated alignment Edit cases (centered / right / justified) are
// tracked as ooxml-swift#71 follow-ups; in v1.0.0 alignment is
// expressed as a paragraph style ID applied to an existing paragraph
// (which the styles.xml of the seed document must define).
//
// Run: swift examples/05-aligned-paragraphs.swift

import Foundation
import WordBuilderSwift

// Seed: three paragraphs to be styled.
var seed = WordDocument()
seed.appendParagraph(Paragraph(text: "Centered heading"))
seed.appendParagraph(Paragraph(text: "Left-aligned body paragraph."))
seed.appendParagraph(Paragraph(text: "Right-aligned footnote."))

let tempURL = FileManager.default.temporaryDirectory
    .appendingPathComponent("align-seed-\(UUID().uuidString).docx")
try DocxWriter.writeData(seed).write(to: tempURL)
let doc = try LensDocument(reading: tempURL)
try FileManager.default.removeItem(at: tempURL)

// Intended apply-via-style call shape (placeholder refs — see other
// examples for the addressing-gap discussion):
//
//   let headingRef    = /* first paragraph in doc */
//   let leftBodyRef   = /* second paragraph */
//   let rightBodyRef  = /* third paragraph */
//   let styled = try doc.apply([
//       OOXMLEdit.setParagraphStyle(target: headingRef.id,   styleId: "Heading1Centered"),
//       OOXMLEdit.setParagraphStyle(target: leftBodyRef.id,  styleId: "BodyLeft"),
//       OOXMLEdit.setParagraphStyle(target: rightBodyRef.id, styleId: "BodyRight"),
//   ] as [any Edit])
//   try styled.emit(to: url)
//
// Dedicated alignment Edit cases (e.g., setParagraphAlignment) land
// once ooxml-swift#71 is closed; until then, alignment composes
// through the seed document's styles.xml + setParagraphStyle.

let url = URL(fileURLWithPath: "05-aligned-paragraphs.docx")
try doc.emit(to: url)
print("Wrote \(url.path)")
