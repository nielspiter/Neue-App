import SwiftUI
import PhotoCore

/// Kleine Kachel vor Kunde und Auftrag: das eigene Foto, die gemessene Wand in Limette oder die Menge der Arbeit. Was die Kachel
/// zeigt, steht auch als Text in der Zeile oder auf der nächsten Seite, darum liest VoiceOver sie nicht vor.
struct WorkTile: View {
    let picture: WorkPicture
    var size: CGFloat = WorkTile.small

    static let small: CGFloat = 52
    /// Abstand zur Schrift daneben.
    static let gap: CGFloat = 14

    var body: some View {
        content
            .frame(width: size, height: size)
            .background(Palette.soft)
            .clipShape(RoundedRectangle(cornerRadius: 10))
            .accessibilityHidden(true)
    }

    @ViewBuilder
    private var content: some View {
        switch picture {
        case .photo(let name): WorkPhoto(name: name, size: size)
        case .sketch(let measurement): WallShape(measurement: measurement)
        case .amount(let number, let unit):
            VStack(spacing: 0) {
                Text(number).font(.appFixed(20)).monospacedDigit().foregroundStyle(Palette.ink)
                Text(unit).font(.appFixed(13)).foregroundStyle(Palette.muted)
            }
            .lineLimit(1)
            .minimumScaleFactor(0.5)
            .padding(.horizontal, 5)
        case .none: WorkSymbol()
        }
    }
}

/// Nur Pauschalen und kein Foto: ein ruhiges Werkzeug.
private struct WorkSymbol: View {
    var body: some View {
        Image(systemName: "wrench.adjustable").font(.system(size: 19)).foregroundStyle(Palette.muted)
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
            } else if isMissing {
                WorkSymbol()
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

/// Die gemessenen Wände in ihrem Verhältnis, Abzüge ausgespart. Ohne Striche: In dieser Größe liest niemand ein Maß ab.
private struct WallShape: View {
    let measurement: SiteMeasurement

    var body: some View {
        Canvas { context, size in
            let walls = measurement.sizes(measurement.walls)
            let total = walls.reduce(CGFloat(0)) { $0 + $1.width }
            let tallest = walls.map(\.height).max() ?? 0
            let gaps = CGFloat(walls.count - 1) * 2
            let side = size.width - 12
            guard total > 0, tallest > 0, side > gaps else { return }
            let scale = min((side - gaps) / total, side / tallest)
            let floor = (size.height + tallest * scale) / 2
            var x = (size.width - total * scale - gaps) / 2
            var rects: [CGRect] = []
            for wall in walls {
                let rect = CGRect(x: x, y: floor - wall.height * scale, width: wall.width * scale, height: wall.height * scale)
                context.fill(Path(rect), with: .color(Palette.lime))
                rects.append(rect)
                x = rect.maxX + 2
            }
            for (number, opening) in measurement.sizes(measurement.deductions).enumerated() {
                let wall = rects[number % rects.count]
                let width = min(opening.width * scale, wall.width), height = min(opening.height * scale, wall.height)
                let shift = CGFloat(number / rects.count) * (width + 2)
                let hole = CGRect(x: max(wall.minX, wall.maxX - 0.45 * scale - width - shift), y: floor - height, width: width, height: height)
                context.fill(Path(hole), with: .color(Palette.soft))
            }
        }
    }
}
