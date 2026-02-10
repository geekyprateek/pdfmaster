# PDFMaster (macOS)

PDFMaster is a native macOS SwiftUI app that:

1. Loads a PDF with `PDFKit`.
2. Extracts readable text into chunks.
3. Uses Apple's on-device `NaturalLanguage` sentence embedding model to find the most relevant passages for a question.
4. Returns an answer with supporting excerpts and page citations.

## Run

```bash
swift run PDFMaster
```

## Notes

- This uses local/on-device models from Apple's frameworks (no cloud API calls).
- For best results, use text PDFs (not scanned image-only PDFs unless OCR text is embedded).
