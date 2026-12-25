import SwiftUI
import PhotoCore

/// Ein Bild mit feiner Kante. Screenshots sind oft weiß, darum ist ihre Kante kräftiger.
struct Tile: View {
    let item: LibItem
    var radius: CGFloat = LStyle.thumbRadius
    var corners: RectangleCornerRadii? = nil
    /// Geht weg: blass und fast ohne Farbe (nur in Übersichten, wo ein Zeichen zu groß wäre).
    var faded = false

    var body: some View {
        AssetThumb(item: item)
            .saturation(faded ? 0.35 : 1)
            .opacity(faded ? 0.38 : 1)
            .pictureEdge(corners ?? RectangleCornerRadii(topLeading: radius, bottomLeading: radius, bottomTrailing: radius, topTrailing: radius),
                         strong: item.isScreenshot)
    }
}

/// Ein Bereich im Feld.
struct FieldArea: Identifiable {
    let id: String
    let bytes: Int64
    var items: [LibItem] = []
    /// Anteil, der schon gelöscht ist (0 bis 1): Er ist hellblau.
    var freed: Double = 0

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
        }
    }
}

/// Das Feld: Fläche ist Speicherplatz. Jeder Bereich ist so groß wie sein Anteil in Megabyte, darin stehen seine eigenen Bilder. Was
/// gelöscht ist, lässt helles Blau zurück.
struct SpaceField: View {
    let areas: [FieldArea]
    let height: CGFloat
    /// Ohne Bilder (geteiltes Ergebnis): nur blaue und graue Flächen.
    var showsPhotos = true
    /// Bilder, die geblieben sind; stehen in der blauen Fläche der Serien.
    var kept: [LibItem] = []
    /// Beim Öffnen von „Gelöscht“: Die grauen Kacheln über dem Blau verschwinden nacheinander.
    var isRevealed = true
    var onTap: ((String) -> Void)? = nil

    var body: some View {
        GeometryReader { geo in
            let rects = SpaceLayout.areas(areas.map(\.bytes), in: geo.size)
            ZStack(alignment: .topLeading) {
                ForEach(Array(zip(areas, rects).enumerated()), id: \.element.0.id) { _, pair in
                    block(pair.0, pair.1, in: geo.size)
                }
            }
            .frame(width: geo.size.width, height: geo.size.height, alignment: .topLeading)
        }
        .frame(height: height)
        // Was hier zu sehen ist, sagen die Beschriftungen daneben; sie führen auch zum selben Ziel.
        .accessibilityHidden(true)
    }

    /// Außen im Feld 16 Punkt Rundung, innen 5.
    private func corners(_ rect: CGRect, in size: CGSize) -> RectangleCornerRadii {
        let left = rect.minX < 1, right = rect.maxX > size.width - 1, top = rect.minY < 1, bottom = rect.maxY > size.height - 1
        func radius(_ outer: Bool) -> CGFloat { min(outer ? LStyle.fieldRadius : LStyle.tileRadius, min(rect.width, rect.height) / 2) }
        return RectangleCornerRadii(topLeading: radius(left && top), bottomLeading: radius(left && bottom),
                                    bottomTrailing: radius(right && bottom), topTrailing: radius(right && top))
    }

    private func block(_ area: FieldArea, _ rect: CGRect, in size: CGSize) -> some View {
        let parts = split(area, rect)
        return ZStack(alignment: .topLeading) {
            if let free = parts.free { freeArea(area, free, in: size) }
            if let left = parts.left {
                if showsPhotos, !area.items.isEmpty {
                    photos(area, left, in: size)
                } else {
                    plain(left, LStyle.line, in: size)
                }
            }
        }
        .contentShape(Path(rect))
        .onTapGesture { onTap?(area.id) }
        .allowsHitTesting(onTap != nil)
    }

    /// Teilt eine Fläche in den gelöschten (links) und den übrigen Teil.
    private func split(_ area: FieldArea, _ rect: CGRect) -> (free: CGRect?, left: CGRect?) {
        if area.freed <= 0 { return (nil, rect) }
        if area.freed >= 0.995 { return (rect, nil) }
        let width = max(6, min(rect.width - 6 - SpaceLayout.gap, rect.width * CGFloat(area.freed)))
        let free = CGRect(x: rect.minX, y: rect.minY, width: width, height: rect.height)
        let x = free.maxX + SpaceLayout.gap
        return (free, CGRect(x: x, y: rect.minY, width: max(1, rect.maxX - x), height: rect.height))
    }

    private func plain(_ rect: CGRect, _ color: Color, in size: CGSize) -> some View {
        UnevenRoundedRectangle(cornerRadii: corners(rect, in: size), style: .continuous).fill(color)
            .frame(width: rect.width, height: rect.height)
            .offset(x: rect.minX, y: rect.minY)
    }

    private func photos(_ area: FieldArea, _ rect: CGRect, in size: CGSize) -> some View {
        let count = min(area.items.count, SpaceLayout.tileCount(in: rect))
        let tiles = Array(zip(area.items, SpaceLayout.tiles(count, in: rect)))
        return ForEach(tiles, id: \.0.id) { item, tile in
            Tile(item: item, corners: corners(tile, in: size))
                .frame(width: tile.width, height: tile.height)
                .offset(x: tile.minX, y: tile.minY)
        }
    }

    @ViewBuilder private func freeArea(_ area: FieldArea, _ rect: CGRect, in size: CGSize) -> some View {
        plain(rect, LStyle.tint, in: size)
        let covers = SpaceLayout.tiles(4, in: rect)
        ForEach(covers.indices, id: \.self) { i in
            plain(covers[i], LStyle.line, in: size)
                .opacity(isRevealed ? 0 : 1)
                .animation(.easeOut(duration: 0.3).delay(0.06 * Double(i)), value: isRevealed)
        }
        if area.id == AreaKind.series.rawValue, !kept.isEmpty, rect.width > 120, rect.height > 100 {
            keptPhotos(rect).opacity(isRevealed ? 1 : 0).animation(.easeOut(duration: 0.3).delay(0.35), value: isRevealed)
        }
    }

    /// „41 beste Bilder bleiben dir“, darunter einige davon.
    private func keptPhotos(_ rect: CGRect) -> some View {
        let inner = rect.width - 28
        let side = min(56, (inner - 6) / 2)
        let rows = max(0, min(2, Int((rect.height - 118) / (side + 6))))
        let columns = max(1, Int((inner + 6) / (side + 6)))
        let shown = Array(kept.prefix(rows * columns))
        return VStack(alignment: .leading, spacing: 0) {
            Text("\(kept.count)").font(.custom(LType.light, fixedSize: 44)).tracking(-1.5).lineLimit(1).minimumScaleFactor(0.6)
            Text(KeptText.label(kept.count)).font(.custom(LType.regular, fixedSize: 15)).lineLimit(2).minimumScaleFactor(0.7)
            Spacer(minLength: 6)
            VStack(alignment: .leading, spacing: 6) {
                ForEach(0..<rows, id: \.self) { row in
                    HStack(spacing: 6) {
                        ForEach(shown.dropFirst(row * columns).prefix(columns)) { item in
                            Tile(item: item, radius: 7).frame(width: side, height: side)
                        }
                    }
                }
            }
        }
        .foregroundStyle(LStyle.fg)
        .padding(14)
        .frame(width: rect.width, height: rect.height, alignment: .topLeading)
        .offset(x: rect.minX, y: rect.minY)
    }
}

enum KeptText {
    /// „beste Bilder bleiben dir“, die Zahl steht groß darüber.
    static func label(_ count: Int) -> String { T(count == 1 ? "gone.kept.label.one" : "gone.kept.label") }
}

/// Reihe „9 vorgemerkt, 29 MB, Ansehen“: führt überall zum selben Stapel.
struct MarkedRow: View {
    let items: [LibItem]
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                if let last = items.last { Tile(item: last, radius: 8).frame(width: 46, height: 40) }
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
