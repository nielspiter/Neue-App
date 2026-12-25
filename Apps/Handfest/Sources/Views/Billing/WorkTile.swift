import SwiftUI
import PhotoCore

/// Neben dem Titel eines Auftrags: das eigene Foto oder die gemessene Wand mit ihrer Fläche. Eine bloße Menge sagt dort nichts Neues.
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
                if let milli = measurement.quantityMilli {
                    Text((SiteMeasurement.metres(milli) + " " + DocumentPDF.unitText(measurement.mode.unit)).unbroken)
                        .font(.app(.subheadline))
                        .monospacedDigit()
                        .foregroundStyle(Palette.muted)
                }
            }
            .fixedSize()
            .accessibilityHidden(true)
        case .amount, .none: EmptyView()
        }
    }
}

/// Vor jedem Kunden: die Arbeit, um die es gerade geht, gezeichnet nach ihrem Aufmaß. Ohne Aufmaß das Foto, sonst ihre Menge auf
/// ruhigem Grau. Alles steht auch in den Dokumenten, darum liest VoiceOver es nicht vor.
struct WorkFigure: View {
    let picture: WorkPicture
    var size = CGSize(width: 72, height: 48)

    var body: some View {
        content.frame(width: size.width, height: size.height).accessibilityHidden(true)
    }

    @ViewBuilder
    private var content: some View {
        switch picture {
        case .sketch(let measurement): WallMini(measurement: measurement, size: size)
        case .photo(let name): WorkPhoto(name: name, width: size.width, height: size.height).clipShape(RoundedRectangle(cornerRadius: 6))
        case .amount(let number, let unit):
            field {
                Text((number + " " + unit).unbroken)
                    .font(.appFixed(17))
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                    .padding(.horizontal, 6)
            }
        case .none: field { Image(systemName: "doc.text").font(.system(size: 17)) }
        }
    }

    private func field<Label: View>(@ViewBuilder _ label: () -> Label) -> some View {
        RoundedRectangle(cornerRadius: 6).fill(Palette.band).overlay { label().foregroundStyle(Palette.muted) }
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
        case .amount, .none: EmptyView()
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
            return
        }
        image = nil
        let file = name
        let small = await Task.detached(priority: .userInitiated) { ImageStore.load(file)?.scaledDown(maxSide: side) }.value
        guard !Task.isCancelled else { return }
        if let small { Self.cache.setObject(small, forKey: key) }
        image = small
        isMissing = small == nil
    }
}
