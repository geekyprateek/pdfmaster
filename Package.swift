// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "PDFMaster",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .executable(name: "PDFMaster", targets: ["PDFMasterApp"])
    ],
    targets: [
        .executableTarget(
            name: "PDFMasterApp",
            path: "Sources/PDFMasterApp"
        )
    ]
)
