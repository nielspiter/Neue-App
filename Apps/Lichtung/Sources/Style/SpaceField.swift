import SwiftUI
import PhotoCore

/// Ein Bild mit feiner Kante. Screenshots sind oft weiß, darum ist ihre Kante kräftiger.
struct Tile: View {
    let item: LibItem
    var radius: CGFloat = LStyle.thumbRadius
    var corners: RectangleCornerRadii? = nil
    /// Das ganze Bild zeigen statt eines Ausschnitts.
    var whole = false

    var body: some View {
        AssetThumb(item: item, whole: whole)
            .pictureEdge(corners ?? RectangleCornerRadii(topLeading: radius, bottomLeading: radius, bottomTrailing: radius, topTrailing: radius),
                         strong: item.isScreenshot)
    }
}

/// Ein Bereich im Feld.
struct FieldArea: Identifiable {
    let id: String
    let bytes: Int64
    var items: [LibItem] = []

    /// Die Bereiche der großen Zahl mit den Bildern ihrer größten Gruppen, der größte zuerst.
    @MainActor static func all(_ report: LibraryReport) -> [FieldArea] {
        StartView.rows(report).filter { report.bytes($0) > 0 }.map {
            FieldArea(id: $0.rawValue, bytes: report.bytes($0), items: pictures($0, report))
        }
    }

    static func pictures(_ area: AreaKind, _ report: LibraryReport) -> [LibItem] {
        switch area {
        case .series: return report.series.prefix(6).map { $0.members[$0.keepIndex].item }
        case .duplicates: return report.duplicates.prefix(6).compactMap(\.items.first)
        case .expired: return report.expired.filter(\.isSure).prefix(6).map(\.item)
        case .oldScreenshots: return Array(report.candidates(.oldScreenshots).prefix(6))
        case .videos: return Array(report.videos.prefix(6))
        case .blurry: return Array(report.blurry.prefix(6))
        }
    }
}

/// Name und Betrag direkt unter einer Fläche.
struct FieldCaption {
    let title: String
    let value: String
}

/// Das Feld: Fläche ist Speicherplatz. Jeder Bereich ist so groß wie sein Anteil in Megabyte, darin stehen seine eigenen Bilder. Mit
/// Beschriftung ist jeder Bereich ein eigener Block mit Namen und Betrag darunter.
struct SpaceField: View {
    let areas: [FieldArea]
    /// Höhe der Flächen; Beschriftungen kommen dazu.
    let height: CGFloat
    /// Nach Bereich. Leer = zusammenhängendes Feld ohne Text.
    var captions: [String: FieldCaption] = [:]

    @ScaledMetric(relativeTo: .subheadline) private var captionHeight: CGFloat = 44

    /// Platz unter jeder Reihe.
    private var below: CGFloat { captions.isEmpty ? 0 : captionHeight + 2 }

    var body: some View {
        GeometryReader { geo in
            let size = CGSize(width: geo.size.width, height: height)
            let rects = SpaceLayout.areas(areas.map(\.bytes), in: size, gap: captions.isEmpty ? SpaceLayout.gap : 12)
            ZStack(alignment: .topLeading) {
                ForEach(Array(zip(areas, rects).enumerated()), id: \.element.0.id) { index, pair in
                    // Ab der dritten Fläche beginnt die zweite Reihe; sie rückt unter die Beschriftung der ersten.
                    let rect = pair.1.offsetBy(dx: 0, dy: index > 1 ? below : 0)
                    // Was hier zu sehen ist, sagen die Beschriftungen.
                    block(pair.0, rect, in: captions.isEmpty ? CGRect(origin: .zero, size: size) : rect).accessibilityHidden(true)
                    if let caption = captions[pair.0.id] {
                        label(caption, width: rect.width).offset(x: rect.minX, y: rect.maxY + 2)
                    }
                }
            }
            .frame(width: geo.size.width, height: geo.size.height, alignment: .topLeading)
        }
        .frame(height: height + below * (areas.count > 2 ? 2 : 1))
    }

    private func label(_ caption: FieldCaption, width: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(caption.title).lFont(.smallStrong).foregroundStyle(LStyle.fg)
            Text(caption.value).lFont(.small).foregroundStyle(LStyle.mute)
        }
        .lineLimit(1).minimumScaleFactor(0.7)
        .frame(width: width, height: captionHeight, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    /// Außen 16 Punkt Rundung, innen 5. `outer` = das ganze Feld oder der eigene Block.
    private func corners(_ rect: CGRect, in outer: CGRect) -> RectangleCornerRadii {
        let left = rect.minX < outer.minX + 1, right = rect.maxX > outer.maxX - 1
        let top = rect.minY < outer.minY + 1, bottom = rect.maxY > outer.maxY - 1
        func radius(_ isOuter: Bool) -> CGFloat { min(isOuter ? LStyle.fieldRadius : LStyle.tileRadius, min(rect.width, rect.height) / 2) }
        return RectangleCornerRadii(topLeading: radius(left && top), bottomLeading: radius(left && bottom),
                                    bottomTrailing: radius(right && bottom), topTrailing: radius(right && top))
    }

    @ViewBuilder private func block(_ area: FieldArea, _ rect: CGRect, in outer: CGRect) -> some View {
        if area.items.isEmpty { plain(rect, LStyle.line, in: outer) } else { photos(area, rect, in: outer) }
    }

    private func plain(_ rect: CGRect, _ color: Color, in outer: CGRect) -> some View {
        UnevenRoundedRectangle(cornerRadii: corners(rect, in: outer), style: .continuous).fill(color)
            .frame(width: rect.width, height: rect.height)
            .offset(x: rect.minX, y: rect.minY)
    }

    private func photos(_ area: FieldArea, _ rect: CGRect, in outer: CGRect) -> some View {
        let count = min(area.items.count, SpaceLayout.tileCount(in: rect))
        let tiles = Array(zip(area.items, SpaceLayout.tiles(count, in: rect)))
        return ForEach(tiles, id: \.0.id) { item, tile in
            Tile(item: item, corners: corners(tile, in: outer))
                .frame(width: tile.width, height: tile.height)
                .offset(x: tile.minX, y: tile.minY)
        }
    }
}

/// Die eine große Bildfläche auf dem Start: worum es beim nächsten Schritt geht, mit denselben Zeichen wie dort. Screenshots stehen gleich groß
/// und ganz nebeneinander, Fotos und Videos als ein großes mit zwei kleinen.
struct NextPicture: View {
    struct Part: Identifiable {
        let item: LibItem
        var sign: Sign.Kind? = nil
        var id: String { item.id }
    }

    let parts: [Part]
    let height: CGFloat
    /// Screenshots füllen ihren Rahmen und zeigen den oberen Teil, statt klein und ganz darin zu stehen (neue Gestaltung, nicht für Tickets).
    var fillsFrame = false
    /// „bleibt“ und „kann weg“ als Wort statt Haken und Papierkorb (neue Gestaltung).
    var hasWords = false

    static func parts(_ area: AreaKind, _ report: LibraryReport) -> [Part] {
        switch area {
        case .series:
            guard let s = report.series.first else { return [] }
            return [Part(item: s.members[s.keepIndex].item, sign: .stays)] + s.deletable().prefix(2).map { Part(item: $0.item, sign: .goes) }
        case .duplicates:
            guard let g = report.duplicates.first, let original = g.items.first else { return [] }
            return [Part(item: original, sign: .stays)] + g.extras.prefix(2).map { Part(item: $0, sign: .goes) }
        case .expired:
            return report.expired.filter(\.isSure).prefix(3).map { Part(item: $0.item, sign: .goes) }
        case .oldScreenshots, .videos, .blurry:
            return FieldArea.pictures(area, report).prefix(3).map { Part(item: $0) }
        }
    }

    /// Neue Gestaltung: Gehen beide kleinen Fotos, tragen sie ein gemeinsames Schild statt zweier, die sie zudecken.
    static func sharesSign(_ parts: [Part]) -> Bool {
        parts.count == 3 && !parts.allSatisfy { $0.item.isScreenshot } && parts.dropFirst().allSatisfy { $0.sign == .goes }
    }

    /// Bis zu dieser Höhe stehen die beiden kleinen Fotos nebeneinander, jedes so hoch wie das große; übereinander wären es flache Streifen.
    /// Darüber ist Platz für zwei übereinander.
    static func isSideBySide(_ height: CGFloat) -> Bool { height <= 200 }

    /// Anteil des großen Fotos an der Breite.
    static func largeShare(sideBySide: Bool) -> CGFloat { sideBySide ? 0.5 : 0.6 }

    private var isScreenshots: Bool { !parts.isEmpty && parts.allSatisfy { $0.item.isScreenshot } }

    var body: some View {
        if isScreenshots { screenshots } else if hasWords, Self.sharesSign(parts) { keptAndGoing } else { photos }
    }

    private var screenshots: some View {
        HStack(spacing: 8) {
            ForEach(parts) { tile($0, radius: 12, sign: 26, whole: !fillsFrame) }
        }
        .frame(height: height)
    }

    /// Das bleibende Foto groß, die beiden anderen mit einem Schild über beiden.
    private var keptAndGoing: some View {
        let isSide: Bool = Self.isSideBySide(height)
        let layout = isSide ? AnyLayout(HStackLayout(spacing: SpaceLayout.gap)) : AnyLayout(VStackLayout(spacing: SpaceLayout.gap))
        return GeometryReader { geo in
            HStack(spacing: SpaceLayout.gap) {
                if let first = parts.first {
                    Tile(item: first.item, radius: LStyle.fieldRadius)
                        .proposal(first.sign)
                        .frame(width: max(0, geo.size.width - SpaceLayout.gap) * Self.largeShare(sideBySide: isSide))
                }
                layout {
                    ForEach(parts.dropFirst()) { part in Tile(item: part.item, radius: 12) }
                }
                .overlay(alignment: isSide ? .bottom : .center) { GoesBanner(isWide: isSide) }
            }
        }
        .frame(height: height)
    }

    private var photos: some View {
        GeometryReader { geo in
            HStack(spacing: SpaceLayout.gap) {
                if let first = parts.first {
                    tile(first, radius: LStyle.fieldRadius, sign: 30)
                        .frame(width: parts.count == 1 ? geo.size.width : (geo.size.width - SpaceLayout.gap) * (parts.count == 2 ? 0.5 : 0.63))
                }
                if parts.count > 1 {
                    VStack(spacing: SpaceLayout.gap) {
                        ForEach(parts.dropFirst().prefix(2)) { tile($0, radius: parts.count == 2 ? LStyle.fieldRadius : 12, sign: 26) }
                    }
                }
            }
        }
        .frame(height: height)
    }

    @ViewBuilder
    private func tile(_ part: Part, radius: CGFloat, sign: CGFloat, whole: Bool = false) -> some View {
        let picture = Tile(item: part.item, radius: radius, whole: whole)
            .overlay { if part.item.isVideo { PlayMark(size: 22) } }
        if hasWords { picture.proposal(part.sign) } else { picture.verdict(part.sign, size: sign) }
    }
}

enum KeptText {
    /// „beste Bilder bleiben dir“, die Zahl steht davor.
    static func label(_ count: Int) -> String { T(count == 1 ? "gone.kept.label.one" : "gone.kept.label") }
}

/// Reihe „9 vorgemerkt, 29 MB, Ansehen“: führt überall zum selben Stapel.
struct MarkedRow: View {
    let items: [LibItem]
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                if let last = items.last { Tile(item: last, radius: 8).frame(width: 46, height: 40).verdict(.goes, size: 20) }
                VStack(alignment: .leading, spacing: 0) {
                    Text(T("pass.marked", items.count)).lFont(.body).foregroundStyle(LStyle.fg)
                    Text(Fmt.size(items)).lFont(.small).foregroundStyle(LStyle.mute)
                }
                .lineLimit(1).minimumScaleFactor(0.7)
                Spacer(minLength: 8)
                Text(T("marked.open")).lFont(.strong).foregroundStyle(LStyle.link).lineLimit(1).minimumScaleFactor(0.7)
            }
            .frame(minHeight: 56)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("marked.open")
    }
}
