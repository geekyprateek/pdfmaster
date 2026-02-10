import Foundation
import PDFKit

struct PDFSection: Hashable {
    let page: Int
    let text: String
}

struct PDFTextExtractor {
    func extractSections(from url: URL) throws -> [PDFSection] {
        guard let document = PDFDocument(url: url) else {
            throw ExtractionError.failedToLoadDocument
        }

        var sections: [PDFSection] = []

        for index in 0..<document.pageCount {
            guard let page = document.page(at: index),
                  let text = page.string?.trimmingCharacters(in: .whitespacesAndNewlines),
                  !text.isEmpty else {
                continue
            }

            let chunks = splitIntoChunks(text: text, page: index + 1)
            sections.append(contentsOf: chunks)
        }

        return sections
    }

    private func splitIntoChunks(text: String, page: Int) -> [PDFSection] {
        let sentences = text
            .split(whereSeparator: { ["\n", ".", "!", "?"].contains($0) })
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }

        var chunks: [PDFSection] = []
        var buffer: [String] = []
        var length = 0
        let maxChunkLength = 420

        for sentence in sentences {
            if length + sentence.count > maxChunkLength, !buffer.isEmpty {
                chunks.append(PDFSection(page: page, text: buffer.joined(separator: ". ") + "."))
                buffer.removeAll(keepingCapacity: true)
                length = 0
            }

            buffer.append(sentence)
            length += sentence.count
        }

        if !buffer.isEmpty {
            chunks.append(PDFSection(page: page, text: buffer.joined(separator: ". ") + "."))
        }

        return chunks
    }
}

enum ExtractionError: LocalizedError {
    case failedToLoadDocument

    var errorDescription: String? {
        switch self {
        case .failedToLoadDocument:
            return "The PDF could not be opened."
        }
    }
}
