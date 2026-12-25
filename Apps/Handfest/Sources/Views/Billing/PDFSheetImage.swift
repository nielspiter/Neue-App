import SwiftUI
import PDFKit
import PhotoCore

/// Die erste Seite eines echten PDFs als Bild (Senden, Bezahlseite). Immer weiß wie Papier, auch in der dunklen Ansicht.
struct PDFSheetImage: View {
    /// Ändert sich der Inhalt, wird neu gezeichnet.
    let key: AnyHashable
    let size: CGSize
    let data: () -> Data
    @State private var image: UIImage?

    var body: some View {
        ZStack {
            Rectangle().fill(Color.white)
            if let image { Image(uiImage: image).resizable().interpolation(.high).scaledToFit() }
        }
        .frame(width: size.width, height: size.height)
        .task(id: key) { image = Self.render(data(), size: size) }
    }

    /// Bis hierhin zeigt die Vorschau vor dem Senden das Blatt: Briefkopf, Positionen und die ganze Summe.
    static func previewBottom(for doc: BillingDocument, company: Company) -> CGFloat {
        LetterPDF(doc: doc.asIssued, company: company).totalBottom() ?? 560
    }

    static func render(_ data: Data, size: CGSize) -> UIImage? {
        guard let page = PDFDocument(data: data)?.page(at: 0) else { return nil }
        return page.thumbnail(of: CGSize(width: size.width * 3, height: size.height * 3), for: .mediaBox)
    }
}
