import SwiftUI
import PhotoCore

/// Foto-Ablauf des Kerns mit einem zweiten Eingang: „PDF aus Dateien“ unten an der Kamera. Die Seiten der PDF beginnen einen neuen Ablauf
/// mit vorgegebenen Bildern; Zustimmung, Foto-Prüfung und Zählung bleiben die des Kerns.
struct ScanScreen: View {
    let countsAsScan: (HandwritingReading) -> Bool
    let onClose: () -> Void
    let result: (ScanResult<HandwritingReading>) -> AnyView
    @State private var pages: [UIImage] = []
    /// Jede gewählte PDF bekommt einen eigenen Ablauf.
    @State private var round = 0
    @State private var picksPDF = false
    @State private var picked: PDFPages.Picked?
    @State private var asksToRead = false
    @State private var isUnreadable = false
    /// Die Datei war da, kam aber nicht an (etwa noch in iCloud, ohne Netz).
    @State private var isMissing = false

    var body: some View {
        ScanFlowView<HandwritingReading, AnyView>(
            config: AppRecipe.scanConfig(onPDF: { picksPDF = true }),
            presetImages: pages,
            countsAsScan: countsAsScan,
            rejection: { output in AppRecipe.rejection(of: output) },
            onClose: onClose
        ) { scan in
            result(scan)
        }
        .id(round)
        .fileImporter(isPresented: $picksPDF, allowedContentTypes: [.pdf]) { answer in
            switch answer {
            case .success(let url): open(url)
            case .failure: showMissing()
            }
        }
        // Wie „Auswerten“ nach einem Foto: Erst dieser Tipp gibt die Seiten in die Lesung.
        .alert(T("scan.pdf.title"), isPresented: $asksToRead, presenting: picked) { found in
            Button(T("scan.pdf.read")) { pages = found.images; round += 1 }
            Button(T("common.cancel"), role: .cancel) {}
        } message: { found in
            Text(Self.message(for: found))
        }
        .background {
            Color.clear.alert(T("scan.pdf.broken.title"), isPresented: $isUnreadable) {
                Button(T("common.close"), role: .cancel) {}
            } message: {
                Text(T("scan.pdf.broken.text"))
            }
        }
        .background {
            Color.clear.alert(T("scan.pdf.broken.title"), isPresented: $isMissing) {
                Button(T("common.close"), role: .cancel) {}
            } message: {
                Text(T("scan.pdf.missing.text"))
            }
        }
    }

    /// Wie viele Seiten gelesen werden, bei langen PDFs auch, dass der Rest wegbleibt.
    static func message(for found: PDFPages.Picked) -> String {
        let count = found.total == 1 ? T("folder.pages.one") : T("folder.pages", found.total)
        return [count, found.isCut ? T("scan.pdf.first", found.images.count) : "", T("scan.pdf.sent")].filter { !$0.isEmpty }.joined(separator: "\n")
    }

    private func showMissing() {
        Task {
            // Erst muss die Dateiauswahl zu sein, sonst kann iOS den Hinweis nicht zeigen.
            try? await Task.sleep(for: .milliseconds(500))
            isMissing = true
        }
    }

    private func open(_ url: URL) {
        Task {
            let found = await Task.detached(priority: .userInitiated) { PDFPages.read(url) }.value
            // Erst muss die Dateiauswahl zu sein, sonst kann iOS die Rückfrage nicht zeigen.
            try? await Task.sleep(for: .milliseconds(500))
            picked = found
            if found == nil { isUnreadable = true } else { asksToRead = true }
        }
    }
}
