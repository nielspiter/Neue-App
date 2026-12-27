import UIKit

/// Ein Blatt, dessen Notenzeilen nicht sicher erkannt sind: gerade gedreht und ohne Tisch, wenn das sicher geht (`SheetCut`), und als
/// Druckseite in den Farben der App, wenn dabei keine Linie verloren geht (`SheetPaper`). Sonst das Foto, wie es ist; dunkel gedämpft.
struct PlainSheet {
    let light: UIImage
    let dark: UIImage
    /// Druckseite auf dem Grund der App; sonst ist es das Foto selbst.
    let isPrint: Bool
    private let cut: SheetCut?

    init(_ photo: UIImage) {
        cut = photo.cgImage.flatMap { GrayMap($0, width: 1200) }.flatMap { SheetCut($0) }
        let sheet = cut.map { Self.draw(photo, $0) } ?? photo
        let page = SheetPaper.page(sheet)
        isPrint = page != nil
        light = page?.light ?? sheet
        dark = page?.dark ?? SheetPaper.dimmed(sheet) ?? sheet
    }

    /// Nur das Foto, wie es ist, dunkel gedämpft: steht da, bis das Blatt gerechnet ist.
    init(waiting photo: UIImage) {
        cut = nil
        isPrint = false
        light = photo
        dark = SheetPaper.dimmed(photo) ?? photo
    }

    static func waiting(_ photos: [UIImage]) async -> [PlainSheet] {
        await Task.detached(priority: .userInitiated) { photos.map { PlainSheet(waiting: $0) } }.value
    }

    /// Wo ein Abschnitt beginnt, dessen obere Kante auf dem Foto bei `top` liegt.
    func start(_ top: Double) -> Double { cut?.start(top) ?? top }

    private static func draw(_ photo: UIImage, _ cut: SheetCut) -> UIImage {
        let scale = photo.size.width / max(cut.map.width, 1)
        let size = CGSize(width: (cut.frame.width * scale).rounded(.down), height: (cut.frame.height * scale).rounded(.down))
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true
        return UIGraphicsImageRenderer(size: size, format: format).image { context in
            let cg = context.cgContext
            cg.interpolationQuality = .high
            cg.translateBy(x: -cut.frame.minX * scale, y: -cut.frame.minY * scale)
            cg.rotate(by: -CGFloat(cut.angle))
            photo.draw(in: CGRect(x: -photo.size.width / 2, y: -photo.size.height / 2, width: photo.size.width, height: photo.size.height))
        }
    }
}

extension PieceStore {
    /// Fertig gerechnete Blätter zu diesen Seiten; `nil`, solange eines noch fehlt.
    func plainSheets(of piece: Piece, pages: [Int]) -> [PlainSheet]? {
        let files = piece.photoFiles ?? []
        let known = pages.compactMap { files.indices.contains($0) ? plain[files[$0]] : nil }
        return known.count == pages.count ? known : nil
    }

    /// Was jetzt zu sehen ist: die fertigen Blätter oder, solange eines fehlt, die Fotos selbst. Nie eine leere Fläche.
    func sheetsToShow(of piece: Piece, pages: [Int], waiting: () -> [PlainSheet]) -> (sheets: [PlainSheet], isReady: Bool) {
        if let ready = plainSheets(of: piece, pages: pages) { return (ready, true) }
        return (waiting(), false)
    }

    /// Rechnet im Hintergrund, was fehlt.
    func preparePlainSheets(of piece: Piece, pages: [Int]) async {
        for page in pages {
            guard let files = piece.photoFiles, files.indices.contains(page), plain[files[page]] == nil, let photo = self.photo(of: piece, page: page) else { continue }
            let sheet = await Task.detached(priority: .userInitiated) { PlainSheet(photo) }.value
            keep(sheet, files[page], files)
        }
    }

    /// Dasselbe ohne Warten, nur für Bildschirmfotos.
    func preparePlainSheetsNow(of piece: Piece, pages: [Int]) {
        for page in pages {
            guard let files = piece.photoFiles, files.indices.contains(page), plain[files[page]] == nil, let photo = self.photo(of: piece, page: page) else { continue }
            keep(PlainSheet(photo), files[page], files)
        }
    }

    /// Gemerkt werden nur die Seiten dieses einen Stücks.
    private func keep(_ sheet: PlainSheet, _ name: String, _ files: [String]) {
        plain = plain.filter { files.contains($0.key) }
        plain[name] = sheet
    }
}
