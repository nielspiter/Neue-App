import SwiftUI
import UIKit
import PhotoCore

/// Neue Gestaltung der Garage: alle zwölf Stationen auf einen Blick, so angeordnet wie am Auto. Außen herum acht Kacheln, in der Mitte
/// das Auto mit seinen Fundstellen, darunter Motorraum, Innenraum, Reifen und Kofferraum. Jede Kachel zeigt das eigene Foto der Station.
struct WalkBoard: View {
    /// Foto einer Station und die Stelle, die zu sehen bleiben soll.
    struct Photo {
        let image: UIImage
        let spot: CGPoint?
    }

    let inspection: Inspection
    let paint: CarPaint?
    let form: CarForm
    let items: [LensItem]
    let photo: (StationID) -> Photo?
    let onTap: (StationTile) -> Void

    private static let gap: CGFloat = 6

    var body: some View {
        GeometryReader { proxy in
            board(BoardSizes(area: proxy.size, gap: Self.gap))
        }
        .containerRelativeFrame(.vertical) { length, _ in BoardSizes.height(screen: length) }
        // Die Kacheln wachsen nicht mit; bei sehr großer Schrift zeigt die Garage stattdessen eine Liste.
        .dynamicTypeSize(...DynamicTypeSize.large)
    }

    private func board(_ sizes: BoardSizes) -> some View {
        VStack(spacing: Self.gap) {
            row([.fenderFL, .front, .fenderFR], sizes.outer)
            HStack(spacing: Self.gap) {
                tile(.sideL, sizes.middle)
                ParkedCar(paint: paint, form: form, items: items, height: sizes.middle.height)
                    .frame(width: sizes.middle.width)
                tile(.sideR, sizes.middle)
            }
            row([.rearL, .rear, .rearR], sizes.outer)
            row([.engine, .interior, .tires, .trunk], sizes.inner)
        }
    }

    private func row(_ stations: [StationID], _ size: CGSize) -> some View {
        HStack(spacing: Self.gap) {
            ForEach(stations) { tile($0, size) }
        }
    }

    private func tile(_ station: StationID, _ size: CGSize) -> some View {
        let tile = StationTile(station, in: inspection)
        return Button {
            Haptics.tick()
            onTap(tile)
        } label: {
            StationTileView(tile: tile, paint: paint, form: form, photo: photo(station), size: size)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(tile.spoken)
        .accessibilityIdentifier("board.\(station.rawValue)")
    }
}

/// Maße der Tafel. Reine Rechnung (getestet).
struct BoardSizes: Equatable {
    let outer: CGSize
    let middle: CGSize
    let inner: CGSize

    /// Was die Garage sonst zeigt: Kopf, Name, Urteil, Betrag, Knopf und eine Zeile darunter.
    private static let rest: CGFloat = 366

    static func height(screen: CGFloat) -> CGFloat { min(max(screen - rest, 288), 424) }

    init(area: CGSize, gap: CGFloat) {
        let third: CGFloat = max(1, (area.width - 2 * gap) / 3)
        let quarter: CGFloat = max(1, (area.width - 3 * gap) / 4)
        let low: CGFloat = max(1, area.height * 0.185)
        let ring: CGFloat = max(1, area.height - low - 3 * gap)
        outer = CGSize(width: third, height: ring * 0.285)
        middle = CGSize(width: third, height: ring * 0.43)
        inner = CGSize(width: quarter, height: low)
    }
}

/// Eine Kachel: Foto oder Zeichnung, darauf in einer freien Ecke das Zeichen für den Stand.
private struct StationTileView: View {
    let tile: StationTile
    let paint: CarPaint?
    let form: CarForm
    let photo: WalkBoard.Photo?
    let size: CGSize

    private static let radius: CGFloat = 12

    /// Untere Reihe: Die Zeichnungen füllen alles, darum bekommt das Zeichen eine ausgesparte Ecke.
    private var isInside: Bool {
        switch tile.station {
        case .engine, .interior, .tires, .trunk: return true
        case .front, .fenderFR, .sideR, .rearR, .rear, .rearL, .sideL, .fenderFL: return false
        }
    }

    /// Wo über der Zeichnung nichts ist: vor der Motorhaube und hinter dem Heck.
    private var corner: Alignment { tile.station == .fenderFR || tile.station == .rearL ? .topTrailing : .topLeading }

    /// Auf kleinen Bildschirmen kleiner, damit das Zeichen neben dem Dach bleibt.
    private var badge: CGFloat { size.width < 120 && !isInside ? 20 : 24 }

    var body: some View {
        ZStack {
            ground
            if tile.mark == .next { nextStation }
        }
        .frame(width: size.width, height: size.height)
        .overlay(alignment: corner) { mark }
        .overlay(alignment: .bottomLeading) { words }
        .clipShape(shape)
        .overlay { edge }
        .contentShape(shape)
    }

    private var shape: RoundedRectangle { RoundedRectangle(cornerRadius: Self.radius, style: .continuous) }

    @ViewBuilder
    private var ground: some View {
        if tile.mark == .next {
            Lupe.ac.opacity(0.12)
        } else if let photo {
            TilePhoto(photo: photo, size: size)
        } else {
            Lupe.soft
            StationSketch(station: tile.station, paint: paint, form: form)
                .opacity(tile.mark == .open ? 0.55 : 1)
        }
    }

    @ViewBuilder
    private var mark: some View {
        switch tile.mark {
        case .clear:
            disc { Glyph(kind: .check, size: 14, lineWidth: 2.4).foregroundStyle(Lupe.ac) }
        case .unchecked:
            disc { letter("?") }
        case .open:
            disc { letter("\(tile.station.number)") }
                .overlay(alignment: corner) {
                    Circle().strokeBorder(Lupe.openRing, lineWidth: 1.5)
                        .frame(width: badge, height: badge)
                        .padding(inset)
                }
        case .next, .found:
            EmptyView()
        }
    }

    private var inset: CGFloat { isInside ? 3 : (badge < 24 ? 4 : 6) }

    private func letter(_ text: String) -> some View {
        Text(text).font(.system(size: 13, weight: .bold).monospacedDigit()).foregroundStyle(Lupe.fg)
    }

    private func disc<Sign: View>(@ViewBuilder _ sign: () -> Sign) -> some View {
        sign()
            .frame(width: badge, height: badge)
            .background(Lupe.bg, in: Circle())
            .padding(inset)
            .background {
                if isInside {
                    UnevenRoundedRectangle(bottomTrailingRadius: 12, style: .continuous).fill(Lupe.bg)
                }
            }
    }

    /// „Riss, Kratzer“ auf Rot, „nicht geprüft“ ruhig.
    @ViewBuilder
    private var words: some View {
        if let tag = tile.tag {
            label(tag, size: 14)
                .foregroundStyle(Lupe.onAc)
                .padding(.horizontal, 9)
                .frame(minHeight: 26)
                .background(Lupe.warn, in: UnevenRoundedRectangle(topTrailingRadius: 12, style: .continuous))
        } else if tile.mark == .unchecked {
            label(tile.stateTitle, size: 12)
                .foregroundStyle(Lupe.fg)
                .padding(.horizontal, 7)
                .frame(minHeight: 20)
                .background(Lupe.bg, in: Capsule())
                .padding(4)
        }
    }

    private func label(_ text: String, size: CGFloat) -> some View {
        Text(text).font(.system(size: size, weight: .semibold))
            .lineLimit(1)
            .minimumScaleFactor(0.65)
    }

    private var nextStation: some View {
        VStack(spacing: isInside ? 1 : 4) {
            HStack(spacing: 6) {
                Text("\(tile.station.number)")
                    .font(.system(size: 13, weight: .bold).monospacedDigit())
                    .foregroundStyle(Lupe.onAc)
                    .frame(width: 22, height: 22)
                    .background(Lupe.btn, in: Circle())
                Glyph(kind: .camera, size: 22, lineWidth: 2).foregroundStyle(Lupe.ac)
            }
            Text(tile.station.title)
                .font(.system(size: isInside ? 12 : 14, weight: .semibold))
                .foregroundStyle(Lupe.fg)
                .multilineTextAlignment(.center)
                .lineLimit(isInside ? 1 : 2)
                .minimumScaleFactor(0.65)
        }
        .padding(.horizontal, 6)
        .padding(.vertical, 4)
    }

    @ViewBuilder
    private var edge: some View {
        switch tile.mark {
        case .found:
            shape.strokeBorder(Lupe.warn, lineWidth: 3)
        case .next:
            shape.strokeBorder(Lupe.btn, lineWidth: 3)
        case .open:
            shape.strokeBorder(Lupe.openRing, style: StrokeStyle(lineWidth: 1.5, dash: [4, 3]))
        case .clear, .unchecked:
            EmptyView()
        }
    }
}

/// Foto einer Station, verkleinert geladen: Zwölf Fotos in voller Größe wären für kleine Kacheln zu viel.
private struct TilePhoto: View {
    let photo: WalkBoard.Photo
    let size: CGSize
    @State private var small: UIImage?

    /// Kürzere Seite in Bildpunkten; reicht für die höchste Kachel bei dreifacher Auflösung.
    private static let pixels: CGFloat = 450

    var body: some View {
        let rect = SpotCrop.imageRect(image: photo.image.size, box: size, spot: photo.spot)
        ZStack(alignment: .topLeading) {
            Lupe.soft
            if let small {
                Image(uiImage: small)
                    .resizable()
                    .frame(width: rect.width, height: rect.height)
                    .offset(x: rect.minX, y: rect.minY)
            }
        }
        .frame(width: size.width, height: size.height, alignment: .topLeading)
        .clipped()
        .accessibilityHidden(true)
        .task(id: ObjectIdentifier(photo.image)) { await load() }
    }

    private func load() async {
        let full = photo.image.size
        let short: CGFloat = min(full.width, full.height)
        guard short > Self.pixels else {
            small = photo.image
            return
        }
        let factor: CGFloat = Self.pixels / short
        let target = CGSize(width: full.width * factor, height: full.height * factor)
        let made = await photo.image.byPreparingThumbnail(ofSize: target)
        small = made ?? photo.image
    }
}
