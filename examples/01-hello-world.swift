// Source: https://github.com/dolanmiu/docx#readme (Hello World snippet)
//
// docx.js equivalent:
//   const doc = new Document({
//     sections: [{ children: [new Paragraph({ children: [new TextRun("Hello World")] })] }]
//   });
//   const buffer = await Packer.toBuffer(doc);
//
// Run: swift examples/01-hello-world.swift
import Foundation
import WordBuilderSwift

let document = Document(sections: [
    Section(children: [
        Paragraph(children: [TextRun("Hello World")]),
    ]),
])

let url = URL(fileURLWithPath: "01-hello-world.docx")
try Packer.toFile(document, url: url)
print("Wrote \(url.path)")
