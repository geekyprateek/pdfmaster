import Foundation
import SwiftUI

@MainActor
final class PDFQAViewModel: ObservableObject {
    @Published var showImporter = false
    @Published var loadedPDFName: String?
    @Published var question = ""
    @Published var answer: String?
    @Published var citations: [Citation] = []
    @Published var errorMessage: String?
    @Published var isAnswering = false

    private let textExtractor = PDFTextExtractor()
    private let qaEngine = LocalSemanticQAEngine()
    private var extractedSections: [PDFSection] = []

    var canAsk: Bool {
        !question.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !extractedSections.isEmpty && !isAnswering
    }

    func handleImporter(result: Result<URL, Error>) {
        switch result {
        case .success(let url):
            loadPDF(from: url)
        case .failure(let error):
            errorMessage = "Unable to open PDF: \(error.localizedDescription)"
        }
    }

    func askQuestion() async {
        guard canAsk else { return }
        isAnswering = true
        defer { isAnswering = false }

        do {
            let response = try qaEngine.answer(question: question, from: extractedSections)
            answer = response.answer
            citations = response.citations
            errorMessage = nil
        } catch {
            answer = nil
            citations = []
            errorMessage = "Failed to answer question: \(error.localizedDescription)"
        }
    }

    private func loadPDF(from url: URL) {
        do {
            extractedSections = try textExtractor.extractSections(from: url)
            loadedPDFName = url.lastPathComponent
            answer = nil
            citations = []
            errorMessage = extractedSections.isEmpty ? "No readable text found in PDF." : nil
        } catch {
            loadedPDFName = nil
            answer = nil
            citations = []
            errorMessage = "Could not read PDF: \(error.localizedDescription)"
        }
    }
}
