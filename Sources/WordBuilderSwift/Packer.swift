import Foundation
import OOXMLSwift

/// Namespace for packing a `Document` into `.docx` bytes, a file, or a
/// base64 string.
///
/// Mirrors `docx.js` `Packer.toBuffer(doc)` / `Packer.toBase64String(doc)`.
/// Declared as an uninhabited `enum` so instantiation (`Packer()`) is a
/// compile error — it's a static namespace, not a value.
///
/// - SeeAlso: `reference/docx-js/src/export/packer.ts`
public enum Packer {
    /// Returns the in-memory `.docx` bytes without touching disk.
    public static func toData(_ document: Document) throws -> Data {
        let ooxml = try DocumentConverter.convert(document)
        do {
            return try OOXMLSwift.DocxWriter.writeData(ooxml)
        } catch {
            throw WordBuilderError.writerFailed(String(describing: error))
        }
    }

    /// Packs the document and writes the bytes to `url`.
    public static func toFile(_ document: Document, url: URL) throws {
        let data = try toData(document)

        if FileManager.default.fileExists(atPath: url.path) {
            try FileManager.default.removeItem(at: url)
        }
        try data.write(to: url)
    }

    /// Returns a base64 encoding of the packed `.docx` bytes.
    public static func toBase64String(_ document: Document) throws -> String {
        return try toData(document).base64EncodedString()
    }
}
