import SwiftUI
import PhotoCore

/// Neben dem Titel eines Auftrags: das eigene Foto oder die gemessene Wand mit ihrer Fläche; ein bloßes Zeichen sagt dort nichts Neues.
/// Alles steht auch in den Dokumenten des Auftrags, darum liest VoiceOver es nicht vor.
struct WorkTile: View {
    let picture: WorkPicture

    var body: some View {
        switch picture {
        case .photo(let name):
            WorkPhoto(name: name, width: 72, height: 72)
                .clipShape(RoundedRectangle(cornerRadius: 10))
                .accessibilityHidden(true)
        case .sketch(let measurement):
            VStack(alignment: .trailing, spacing: 0) {
                WallMini(measurement: measurement, size: CGSize(width: 84, height: 55))
                if let area = measurement.areaText {
                    Text(area).font(.app(.subheadline)).monospacedDigit().foregroundStyle(Palette.muted)
                }
            }
            .fixedSize()
            .accessibilityHidden(true)
        case .drawing, .none: EmptyView()
        }
    }
}

/// Vor jedem Kunden die Arbeit, um die es gerade geht: das Foto vom Auftrag, ohne Foto die gemessene Wand mit ihrer Fläche, sonst
/// ein Zeichen der Leistung. Alles steht auch in den Dokumenten, darum liest VoiceOver es nicht vor.
struct WorkFigure: View {
    let picture: WorkPicture
    var size = CGSize(width: 72, height: 56)
    var radius: CGFloat = 6

    var body: some View {
        content.frame(width: size.width, height: size.height).accessibilityHidden(true)
    }

    @ViewBuilder
    private var content: some View {
        switch picture {
        case .sketch(let measurement):
            // Auf derselben Fläche wie die Fotos der Zeilen daneben.
            VStack(spacing: 0) {
                WallMini(measurement: measurement, background: Palette.band, size: CGSize(width: size.width - 14, height: size.height - 18))
                if let area = measurement.areaText {
                    Text(area).font(.appFixed(13)).monospacedDigit().lineLimit(1).minimumScaleFactor(0.7).foregroundStyle(Palette.muted)
                }
            }
            .frame(width: size.width, height: size.height)
            .background(Palette.band, in: RoundedRectangle(cornerRadius: radius))
        case .photo(let name): WorkPhoto(name: name, width: size.width, height: size.height).clipShape(RoundedRectangle(cornerRadius: radius))
        case .drawing(let drawing): field(drawing.symbol)
        case .none: field("doc.text")
        }
    }

    private func field(_ symbol: String) -> some View {
        RoundedRectangle(cornerRadius: radius)
            .fill(Palette.band)
            .overlay { Image(systemName: symbol).font(.system(size: 24)).foregroundStyle(Palette.ink) }
    }
}

extension SiteMeasurement {
    /// Was gemessen ist: „Aufmaß: Wand“. Einen Namen für den Raum kennt das Aufmaß nicht.
    var caption: String { T("measure.detail", mode.title) }

    /// „12,00 m²“
    var areaText: String? {
        quantityMilli.map { (Self.metres($0) + " " + DocumentPDF.unitText(mode.unit)).unbroken }
    }
}

extension SiteMeasurement.Mode {
    var title: String {
        switch self {
        case .wall: return T("measure.wall")
        case .floor: return T("measure.floor")
        case .length: return T("measure.strip")
        }
    }
}

/// Oben auf der Seite eines Kunden: das Foto vom Auftrag über die ganze Breite, sonst die gemessene Wand im Maß. Ohne beides nichts.
struct WorkBanner: View {
    let picture: WorkPicture

    var body: some View {
        switch picture {
        case .photo(let name):
            WorkPhoto(name: name, height: 176, maxSide: 1200)
                .clipShape(RoundedRectangle(cornerRadius: 14))
                .padding(.horizontal, 20)
                .accessibilityHidden(true)
        case .sketch(let measurement):
            WallSketch(measurement).frame(height: 200)
        case .drawing, .none: EmptyView()
        }
    }
}

/// Das Foto des Nutzers, verkleinert geladen und gemerkt, damit lange Listen ruhig rollen. Ohne `width` so breit wie die Seite; fehlt
/// die Datei, bleibt kein leerer Kasten stehen.
struct WorkPhoto: View {
    let name: String
    var width: CGFloat?
    let height: CGFloat
    var maxSide: CGFloat = 400
    /// Meldet, ob das Foto jetzt zu sehen ist oder seine Datei fehlt.
    var onLoad: ((Bool) -> Void)?
    @State private var image: UIImage?
    @State private var isMissing = false

    private static let cache = NSCache<NSString, UIImage>()

    var body: some View {
        Color.clear
            .frame(width: width, height: isMissing ? 0 : height)
            .overlay {
                if let image {
                    Image(uiImage: image).resizable().scaledToFill()
                } else if !isMissing {
                    Palette.soft
                }
            }
            .clipped()
            .task(id: name) { await load() }
    }

    private func load() async {
        isMissing = false
        let side = maxSide
        let key = (name + "@\(Int(side))") as NSString
        if let known = Self.cache.object(forKey: key) {
            image = known
            onLoad?(true)
            return
        }
        image = nil
        let file = name
        let small = await Task.detached(priority: .userInitiated) { ImageStore.load(file)?.scaledDown(maxSide: side) }.value
        guard !Task.isCancelled else { return }
        if let small { Self.cache.setObject(small, forKey: key) }
        image = small
        isMissing = small == nil
        onLoad?(small != nil)
    }
}
