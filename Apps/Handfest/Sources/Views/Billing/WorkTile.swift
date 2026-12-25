import SwiftUI
import PhotoCore

/// Neben dem Titel eines Auftrags: das eigene Foto oder die gemessene Wand mit ihrer Fläche. Eine bloße Menge sagt dort nichts Neues.
/// Alles steht auch in den Dokumenten des Auftrags, darum liest VoiceOver es nicht vor.
struct WorkTile: View {
    let picture: WorkPicture

    var body: some View {
        switch picture {
        case .photo(let name):
            WorkPhoto(name: name, size: 72)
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

/// Das Foto des Nutzers, verkleinert geladen und gemerkt, damit lange Listen ruhig rollen.
private struct WorkPhoto: View {
    let name: String
    let size: CGFloat
    @State private var image: UIImage?
    @State private var isMissing = false

    private static let cache = NSCache<NSString, UIImage>()

    var body: some View {
        ZStack {
            if let image {
                Image(uiImage: image).resizable().scaledToFill()
            } else if !isMissing {
                Palette.soft
            }
        }
        .frame(width: size, height: size)
        .task(id: name) { await load() }
    }

    private func load() async {
        isMissing = false
        if let known = Self.cache.object(forKey: name as NSString) {
            image = known
            return
        }
        image = nil
        let file = name
        let small = await Task.detached(priority: .userInitiated) { ImageStore.load(file)?.scaledDown(maxSide: 400) }.value
        guard !Task.isCancelled else { return }
        if let small { Self.cache.setObject(small, forKey: file as NSString) }
        image = small
        isMissing = small == nil
    }
}
