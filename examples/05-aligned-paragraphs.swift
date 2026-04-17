// Source: https://github.com/dolanmiu/docx/blob/master/demo/2-declaritive-styles.ts
//         (paragraph alignment)
//
// docx.js equivalent:
//   new Paragraph({ heading: HeadingLevel.HEADING_1, alignment: AlignmentType.CENTER, ... })
//   new Paragraph({ alignment: AlignmentType.START, ... })
//
// Run: swift examples/05-aligned-paragraphs.swift
import Foundation
import WordBuilderSwift

let document = Document(sections: [
    Section(children: [
        Paragraph(heading: .heading1, alignment: .center,
                  children: [TextRun("Centered heading")]),
        Paragraph(alignment: .start,
                  children: [TextRun("Left-aligned body paragraph.")]),
        Paragraph(alignment: .end,
                  children: [TextRun("Right-aligned footnote.")]),
    ]),
])

let url = URL(fileURLWithPath: "05-aligned-paragraphs.docx")
try Packer.toFile(document, url: url)
print("Wrote \(url.path)")
