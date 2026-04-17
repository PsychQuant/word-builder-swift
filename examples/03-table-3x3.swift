// Source: https://github.com/dolanmiu/docx/blob/master/demo/5-images-media.ts
//         (tables section)
//
// docx.js equivalent uses `new Table({ rows: [ new TableRow({ children: [...] }) ] })`
//
// Run: swift examples/03-table-3x3.swift
import Foundation
import WordBuilderSwift

func cell(_ text: String) -> TableCell {
    return TableCell(children: [Paragraph(children: [TextRun(text)])])
}

let header = TableRow(children: [cell("Metric"), cell("Q1"), cell("Q2")])
let row1 = TableRow(children: [cell("Revenue"), cell("$1.2M"), cell("$1.5M")])
let row2 = TableRow(children: [cell("Cost"),    cell("$0.8M"), cell("$0.9M")])

let table = Table(rows: [header, row1, row2])

let document = Document(sections: [
    Section(children: [
        Paragraph(heading: .heading1, children: [TextRun("Quarterly summary")]),
        table,
    ]),
])

let url = URL(fileURLWithPath: "03-table-3x3.docx")
try Packer.toFile(document, url: url)
print("Wrote \(url.path)")
