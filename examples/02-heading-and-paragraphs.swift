// Source: https://github.com/dolanmiu/docx/blob/master/demo/1-basic.ts
//
// docx.js equivalent:
//   new Document({
//     sections: [{
//       children: [
//         new Paragraph({ heading: HeadingLevel.HEADING_1, children: [new TextRun("Q1 Report")] }),
//         new Paragraph({ children: [new TextRun("Revenue grew 15%.")] }),
//       ],
//     }],
//   });
//
// Run: swift examples/02-heading-and-paragraphs.swift
import Foundation
import WordBuilderSwift

let document = Document(sections: [
    Section(children: [
        Paragraph(heading: .heading1, children: [TextRun("Q1 Report")]),
        Paragraph(children: [TextRun("Revenue grew 15%.")]),
    ]),
])

let url = URL(fileURLWithPath: "02-heading-and-paragraphs.docx")
try Packer.toFile(document, url: url)
print("Wrote \(url.path)")
