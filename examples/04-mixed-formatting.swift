// Source: https://github.com/dolanmiu/docx/blob/master/demo/3-custom-properties.ts
//         (run-level formatting)
//
// docx.js equivalent:
//   new Paragraph({ children: [
//     new TextRun("Plain, "),
//     new TextRun({ text: "bold", bold: true }),
//     new TextRun(", "),
//     new TextRun({ text: "italic", italics: true }),
//   ] })
//
// Run: swift examples/04-mixed-formatting.swift
import Foundation
import WordBuilderSwift

let document = Document(sections: [
    Section(children: [
        Paragraph(children: [
            TextRun("Plain, "),
            TextRun(text: "bold", bold: true),
            TextRun(", "),
            TextRun(text: "italic", italics: true),
            TextRun(", "),
            TextRun(text: "coloured", color: "FF3366"),
            TextRun("."),
        ]),
    ]),
])

let url = URL(fileURLWithPath: "04-mixed-formatting.docx")
try Packer.toFile(document, url: url)
print("Wrote \(url.path)")
