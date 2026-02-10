import SwiftUI

@main
struct PDFMasterApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView(viewModel: PDFQAViewModel())
        }
        .windowStyle(.titleBar)
    }
}
