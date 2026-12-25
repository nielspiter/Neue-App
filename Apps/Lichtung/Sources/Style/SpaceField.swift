import SwiftUI
import PhotoCore

/// Ein Bild mit feiner Kante. Screenshots sind oft weiß, darum ist ihre Kante kräftiger.
struct Tile: View {
    let item: LibItem
    var radius: CGFloat = LStyle.thumbRadius
    var corners: RectangleCornerRadii? = nil
    /// Geht weg: etwas zurückgenommen (nur in Übersichten).
    var faded = false

    var body: some View {
        AssetThumb(item: item)
            .goesAway(faded)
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
        }
    }
}

/// Name und Betrag direkt unter einer Fläche.
struct FieldCaption {
    let title: String
    let value: String
    var hint = ""
}

/// Das Feld: Fläche ist Speicherplatz. Jeder Bereich ist so groß wie sein Anteil in Megabyte, darin stehen seine eigenen Bilder. Mit
/// Beschriftung ist jeder Bereich ein eigener Block mit Namen und Betrag darunter.
struct SpaceField: View {
    let areas: [FieldArea]
    /// Höhe der Flächen; Beschriftungen kommen dazu.
    let height: CGFloat
    /// Nach Bereich. Leer = zusammenhängendes Feld ohne Text.
    var captions: [String: FieldCaption] = [:]
    var onTap: ((String) -> Void)? = nil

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
                    // Was hier zu sehen ist, sagen die Beschriftungen; sie führen auch zum selben Ziel.
                    block(pair.0, rect, in: captions.isEmpty ? CGRect(origin: .zero, size: size) : rect).accessibilityHidden(true)
                    if let caption = captions[pair.0.id] {
                        label(caption, pair.0.id, width: rect.width).offset(x: rect.minX, y: rect.maxY + 2)
                    }
                }
            }
            .frame(width: geo.size.width, height: geo.size.height, alignment: .topLeading)
        }
        .frame(height: height + below * (areas.count > 2 ? 2 : 1))
    }

    @ViewBuilder private func label(_ caption: FieldCaption, _ id: String, width: CGFloat) -> some View {
        let text = VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 4) {
                Text(caption.title).lFont(.smallStrong).foregroundStyle(LStyle.fg)
                if onTap != nil {
                    Image(systemName: "chevron.right").font(.system(size: 11, weight: .semibold)).foregroundStyle(LStyle.ring)
                }
            }
            Text(caption.value).lFont(.small).foregroundStyle(LStyle.mute)
        }
        .lineLimit(1).minimumScaleFactor(0.7)
        .frame(width: width, height: captionHeight, alignment: .leading)
        .contentShape(Rectangle())
        if let onTap {
            Button { onTap(id) } label: { text }
                .buttonStyle(.plain)
                .accessibilityElement(children: .combine)
                .accessibilityHint(caption.hint)
                .accessibilityIdentifier("start.area.\(id)")
        } else {
            text.accessibilityElement(children: .combine)
        }
    }

    /// Außen 16 Punkt Rundung, innen 5. `outer` = das ganze Feld oder der eigene Block.
    private func corners(_ rect: CGRect, in outer: CGRect) -> RectangleCornerRadii {
        let left = rect.minX < outer.minX + 1, right = rect.maxX > outer.maxX - 1
        let top = rect.minY < outer.minY + 1, bottom = rect.maxY > outer.maxY - 1
        func radius(_ isOuter: Bool) -> CGFloat { min(isOuter ? LStyle.fieldRadius : LStyle.tileRadius, min(rect.width, rect.height) / 2) }
        return RectangleCornerRadii(topLeading: radius(left && top), bottomLeading: radius(left && bottom),
                                    bottomTrailing: radius(right && bottom), topTrailing: radius(right && top))
    }

    private func block(_ area: FieldArea, _ rect: CGRect, in outer: CGRect) -> some View {
        ZStack(alignment: .topLeading) {
            if area.items.isEmpty { plain(rect, LStyle.line, in: outer) } else { photos(area, rect, in: outer) }
            if let onTap {
                Color.clear.contentShape(Rectangle())
                    .frame(width: rect.width, height: rect.height)
                    .onTapGesture { onTap(area.id) }
                    .offset(x: rect.minX, y: rect.minY)
            }
        }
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
