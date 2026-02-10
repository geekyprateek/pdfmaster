import UniformTypeIdentifiers
import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel: PDFQAViewModel

    init(viewModel: PDFQAViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Button("Open PDF") {
                    viewModel.showImporter = true
                }
                .keyboardShortcut("o", modifiers: .command)

                if let fileName = viewModel.loadedPDFName {
                    Text(fileName)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("Question")
                    .font(.headline)
                TextField("Ask a question about the loaded PDF", text: $viewModel.question)
                    .textFieldStyle(.roundedBorder)
            }

            Button {
                Task {
                    await viewModel.askQuestion()
                }
            } label: {
                if viewModel.isAnswering {
                    ProgressView()
                        .controlSize(.small)
                        .frame(width: 18, height: 18)
                } else {
                    Text("Answer with Local Model")
                }
            }
            .disabled(!viewModel.canAsk)

            Divider()

            ScrollView {
                VStack(alignment: .leading, spacing: 10) {
                    if let answer = viewModel.answer {
                        Text("Answer")
                            .font(.headline)
                        Text(answer)
                            .textSelection(.enabled)
                    }

                    if !viewModel.citations.isEmpty {
                        Text("Supporting Excerpts")
                            .font(.headline)
                            .padding(.top, 8)
                        ForEach(Array(viewModel.citations.enumerated()), id: \.offset) { index, citation in
                            VStack(alignment: .leading, spacing: 4) {
                                Text("\(index + 1). Page \(citation.page)")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                Text(citation.text)
                                    .font(.body)
                                    .textSelection(.enabled)
                            }
                        }
                    }

                    if let error = viewModel.errorMessage {
                        Text(error)
                            .foregroundStyle(.red)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .padding(20)
        .frame(minWidth: 760, minHeight: 520)
        .fileImporter(
            isPresented: $viewModel.showImporter,
            allowedContentTypes: [.pdf]
        ) { result in
            viewModel.handleImporter(result: result)
        }
    }
}
