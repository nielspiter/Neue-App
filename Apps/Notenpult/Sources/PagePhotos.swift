import UIKit

/// Notenfotos eines Stücks: als JPEG im Unterordner „Pages“ des App-Ordners, nur auf diesem iPhone.
/// Gebraucht, um die Abschnitte auf dem eigenen Foto zu zeigen (Auswertung, Üben).
extension PieceStore {
    var pagesFolder: URL { folder.appendingPathComponent("Pages", isDirectory: true) }

    /// Speichert die Fotos und trägt die Dateinamen ins Stück ein. `originals`: dieselben Fotos vor dem Richten.
    /// `false` = eine Seite ließ sich nicht sichern und fehlt im Stück.
    @discardableResult
    func attachPhotos(_ images: [UIImage], originals: [UIImage] = [], to piece: inout Piece) -> Bool {
        guard !images.isEmpty else { return true }
        let pages = images.indices.prefix(Self.maximumPages).map { i in
            PreparedPage(images[i], original: originals.indices.contains(i) && originals[i] !== images[i] ? originals[i] : nil)
        }
        let names = pages.map { writePage($0, piece.id) }
        piece.photoFiles = names.map { $0 ?? "" }
        // Ließ sich eine Seite nicht speichern, rücken die späteren nach, und mit ihnen die Lage der Abschnitte.
        for i in names.indices.reversed() where names[i] == nil { piece.removePage(i) }
        return !names.contains { $0 == nil }
    }

    static let maximumPages = 4

    /// Jede Seite bekommt einen eigenen Dateinamen: Beim Umsortieren und Hinzufügen wird nie eine andere überschrieben.
    /// Wurde sie gerichtet, liegt das Foto davor daneben (`…-original.jpg`); es geht mit der Seite.
    private func writePage(_ page: PreparedPage, _ id: UUID) -> String? {
        try? FileManager.default.createDirectory(at: pagesFolder, withIntermediateDirectories: true)
        let name = "\(id.uuidString)-\(UUID().uuidString.prefix(8)).jpg"
        guard let data = page.page else { return nil }
        let options: Data.WritingOptions = [.atomic, .completeFileProtectionUntilFirstUserAuthentication]
        do {
            try data.write(to: pagesFolder.appendingPathComponent(name), options: options)
            // Fehlt dafür der Platz, bleibt wenigstens die Seite.
            try? page.original?.write(to: originalURL(name), options: options)
            return name
        } catch {
            // Kein Platz: Stück ohne dieses Foto.
            return nil
        }
    }

    private func originalURL(_ name: String) -> URL {
        pagesFolder.appendingPathComponent((name as NSString).deletingPathExtension + "-original.jpg")
    }

    /// Eigene Notenfotos zu einem Stück ohne Auswertung hinzufügen: nur zum Ansehen beim Üben, nichts wird gesendet.
    @discardableResult
    func addPages(_ images: [UIImage], to pieceID: UUID) -> Bool {
        addPages(images.map { PreparedPage.straightened($0) }, to: pieceID)
    }

    /// `false` = eine Seite ließ sich nicht sichern und fehlt im Stück.
    @discardableResult
    func addPages(_ pages: [PreparedPage], to pieceID: UUID) -> Bool {
        guard var piece = self.piece(pieceID) else { return true }
        // Seiten, deren Datei fehlt, halten keinen Platz besetzt. Mit ihnen geht das Foto vor dem Richten, sonst bliebe es für immer liegen.
        var gone: [String] = []
        for (i, name) in (piece.photoFiles ?? []).enumerated().reversed() where !FileManager.default.fileExists(atPath: pagesFolder.appendingPathComponent(name).path) {
            piece.removePage(i)
            gone.append(name)
        }
        let old = piece.photoFiles ?? []
        let wanted = pages.prefix(max(0, Self.maximumPages - old.count))
        let new = wanted.compactMap { writePage($0, pieceID) }
        let isComplete = new.count == wanted.count
        guard !new.isEmpty else { return isComplete }
        for name in gone { removeFiles(name) }
        piece.photoFiles = old + new
        // Auf der neuen Seite kann stehen, dass zurückgesprungen wird.
        piece.isStraight = nil
        update(piece)
        return isComplete
    }

    func removePage(_ index: Int, of pieceID: UUID) {
        guard var piece = self.piece(pieceID), let files = piece.photoFiles, files.indices.contains(index) else { return }
        removeFiles(files[index])
        piece.removePage(index)
        update(piece)
    }

    func swapPages(_ a: Int, _ b: Int, of pieceID: UUID) {
        guard var piece = self.piece(pieceID) else { return }
        piece.swapPages(a, b)
        update(piece)
    }

    /// Ausschnitt eines Abschnitts für die Übe-Seite. Die Seite wird vor dem Öffnen gerechnet und kurz gemerkt, damit beim Hochfahren nichts stockt.
    func cropPicture(_ piece: Piece, _ section: PieceSection) -> SheetPicture? {
        guard let area = section.area, let key = cropKey(piece, section) else { return nil }
        if let known = crops[key] { return known }
        guard let image = photo(of: piece, page: area.pageIndex), let picture = SectionCrop.crop(image, area).map({ SheetPicture($0) }) else { return nil }
        if crops.count > 5 { crops = [:] }
        crops[key] = picture
        return picture
    }

    /// Dasselbe für das Pult, neben der Anzeige gerechnet: Beim Wählen einer Säule stockt nichts.
    func loadCrop(_ piece: Piece, _ section: PieceSection) async -> SheetPicture? {
        guard let area = section.area, let key = cropKey(piece, section) else { return nil }
        if let known = crops[key] { return known }
        guard let image = photo(of: piece, page: area.pageIndex) else { return nil }
        let picture: SheetPicture? = await Task.detached(priority: .userInitiated) {
            SectionCrop.crop(image, area).map { SheetPicture($0) }
        }.value
        guard let picture else { return nil }
        if crops.count > 5 { crops = [:] }
        crops[key] = picture
        return picture
    }

    /// Unter welchem Namen ein Ausschnitt gemerkt ist; `nil` = dazu gibt es kein Foto.
    func cropKey(_ piece: Piece, _ section: PieceSection) -> String? {
        guard let area = section.area, let files = piece.photoFiles, files.indices.contains(area.pageIndex) else { return nil }
        return "\(files[area.pageIndex])|\(area.top)|\(area.bottom)"
    }

    /// Foto einer Seite (Index ab 0), nil wenn keins gespeichert ist.
    func photo(of piece: Piece, page: Int) -> UIImage? {
        guard let files = piece.photoFiles, files.indices.contains(page) else { return nil }
        return UIImage(contentsOfFile: pagesFolder.appendingPathComponent(files[page]).path)
    }

    /// Alle Seiten in Reihenfolge, deren Foto da ist, je mit ihrer Nummer im Stück (ab 0). Fehlt eine Datei, ist die Stelle in dieser Liste
    /// eine andere als die Nummer der Seite.
    func storedPages(of piece: Piece) -> [(number: Int, photo: UIImage)] {
        (0..<(piece.photoFiles?.count ?? 0)).compactMap { number in photo(of: piece, page: number).map { (number: number, photo: $0) } }
    }

    /// Gibt es zu dieser Seite das Foto vor dem Richten? Ältere Seiten haben keins.
    func hasOriginal(of piece: Piece, page: Int) -> Bool {
        guard let files = piece.photoFiles, files.indices.contains(page) else { return false }
        return FileManager.default.fileExists(atPath: originalURL(files[page]).path)
    }

    /// Das Foto, wie es aufgenommen wurde.
    func original(of piece: Piece, page: Int) -> UIImage? {
        guard let files = piece.photoFiles, files.indices.contains(page) else { return nil }
        return UIImage(contentsOfFile: originalURL(files[page]).path)
    }

    func removePhotos(of piece: Piece) {
        for name in piece.photoFiles ?? [] { removeFiles(name) }
    }

    private func removeFiles(_ name: String) {
        discard([pagesFolder.appendingPathComponent(name), originalURL(name)])
    }

    /// Verkleinert und dreht aufrecht (danach passt `cgImage` zur Anzeige, wichtig für den Ausschnitt beim Üben).
    nonisolated static func scaled(_ image: UIImage, maxSide: CGFloat) -> UIImage {
        let side = max(image.size.width, image.size.height)
        guard side > 0 else { return image }
        let factor = min(1, maxSide / side)
        let size = CGSize(width: image.size.width * factor, height: image.size.height * factor)
        let format = UIGraphicsImageRendererFormat.default()
        format.scale = 1
        return UIGraphicsImageRenderer(size: size, format: format).image { _ in
            image.draw(in: CGRect(origin: .zero, size: size))
        }
    }
}

/// Eine Seite, fertig zum Speichern: verkleinert und als JPEG. Wurde sie gerichtet, dazu das Foto davor.
struct PreparedPage: Sendable {
    let page: Data?
    let original: Data?

    init(_ image: UIImage, original: UIImage? = nil) {
        page = PieceStore.scaled(image, maxSide: 2000).jpegData(compressionQuality: 0.8)
        self.original = original.flatMap { PieceStore.scaled($0, maxSide: 2000).jpegData(compressionQuality: 0.7) }
    }

    static func straightened(_ photo: UIImage) -> PreparedPage {
        guard let straight = SheetStraightener.straighten(photo)?.image else { return PreparedPage(photo) }
        return PreparedPage(straight, original: photo)
    }
}
