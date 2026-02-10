import Foundation
import NaturalLanguage

struct Citation: Hashable {
    let page: Int
    let text: String
}

struct QAResponse {
    let answer: String
    let citations: [Citation]
}

struct LocalSemanticQAEngine {
    private let embedding = NLEmbedding.sentenceEmbedding(for: .english)

    func answer(question: String, from sections: [PDFSection]) throws -> QAResponse {
        guard !sections.isEmpty else {
            throw QAError.noTextToSearch
        }

        let normalizedQuestion = question.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !normalizedQuestion.isEmpty else {
            throw QAError.emptyQuestion
        }

        let ranked = rankSections(question: normalizedQuestion, sections: sections)
        let top = Array(ranked.prefix(3))

        guard !top.isEmpty else {
            throw QAError.noRelevantInformation
        }

        let summary = top
            .map { $0.section.text }
            .joined(separator: " ")
            .prefix(1200)

        let answer = "Based on the most relevant parts of the PDF: \n\n\(summary)"
        let citations = top.map { Citation(page: $0.section.page, text: $0.section.text) }

        return QAResponse(answer: answer, citations: citations)
    }

    private func rankSections(question: String, sections: [PDFSection]) -> [(section: PDFSection, score: Double)] {
        let questionTokens = Set(question.lowercased().split(whereSeparator: { !$0.isLetter && !$0.isNumber }).map(String.init))

        return sections.map { section in
            let lexical = lexicalScore(questionTokens: questionTokens, section: section.text)
            let semantic = semanticScore(question: question, section: section.text)
            let score = (lexical * 0.45) + (semantic * 0.55)
            return (section, score)
        }
        .sorted { $0.score > $1.score }
    }

    private func lexicalScore(questionTokens: Set<String>, section: String) -> Double {
        guard !questionTokens.isEmpty else { return 0 }
        let sectionTokens = Set(section.lowercased().split(whereSeparator: { !$0.isLetter && !$0.isNumber }).map(String.init))
        let overlap = questionTokens.intersection(sectionTokens).count
        return Double(overlap) / Double(questionTokens.count)
    }

    private func semanticScore(question: String, section: String) -> Double {
        guard let embedding else {
            return 0
        }

        let distance = embedding.distance(between: question, and: section)
        if distance.isNaN || distance.isInfinite {
            return 0
        }

        return max(0, 1 - distance)
    }
}

enum QAError: LocalizedError {
    case emptyQuestion
    case noTextToSearch
    case noRelevantInformation

    var errorDescription: String? {
        switch self {
        case .emptyQuestion:
            return "Please enter a question."
        case .noTextToSearch:
            return "Load a PDF before asking questions."
        case .noRelevantInformation:
            return "I couldn't find anything relevant in this PDF."
        }
    }
}
