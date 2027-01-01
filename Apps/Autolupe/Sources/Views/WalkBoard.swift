import SwiftUI
import UIKit
import PhotoCore

/// Neue Gestaltung der Garage: alle zwölf Stationen auf einen Blick, so angeordnet wie am Auto. Außen herum acht Kacheln, in der Mitte
/// das Auto mit seinen Fundstellen, darunter Motorraum, Innenraum, Reifen und Kofferraum. Jede Kachel zeigt das eigene Foto der Station.
/// Sie gilt bis zum letzten Foto; danach zeigt die Garage den wichtigsten Schaden groß (`DamageHero`).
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
    /// Feste Höhe; ohne sie richtet sich die Tafel nach dem Bildschirm.
    var height: CGFloat?
    /// Vor dem Rundgang: Die Zeichnungen sind kräftig, denn sie zeigen, was fotografiert wird.
    var isPreview = false
    let photo: (StationID) -> Photo?
    let onTap: (StationTile) -> Void

    private static let gap: CGFloat = 6

    var body: some View {
        Group {
            if let height {
                tiles.frame(height: height)
            } else {
                tiles.containerRelativeFrame(.vertical) { length, _ in BoardSizes.height(screen: length) }
            }
        }
        // Die Kacheln wachsen nicht mit; bei sehr großer Schrift zeigt die Garage stattdessen eine Liste.
        .dynamicTypeSize(...DynamicTypeSize.large)
    }

    private var tiles: some View {
        GeometryReader { proxy in
            board(BoardSizes(area: proxy.size, gap: Self.gap))
        }
    }

    private func board(_ sizes: BoardSizes) -> some View {
        VStack(spacing: Self.gap) {
            row([.fenderFL, .front, .fenderFR], sizes)
            HStack(spacing: Self.gap) {
                tile(.sideL, sizes.size(.sideL))
                ParkedCar(paint: paint, form: form, items: items, height: sizes.car.height)
                    .frame(width: sizes.car.width)
                tile(.sideR, sizes.size(.sideR))
            }
            row([.rearL, .rear, .rearR], sizes)
            row([.engine, .interior, .tires, .trunk], sizes)
        }
    }

    private func row(_ stations: [StationID], _ sizes: BoardSizes) -> some View {
        HStack(spacing: Self.gap) {
            ForEach(stations) { tile($0, sizes.size($0)) }
        }
    }

    private func tile(_ station: StationID, _ size: CGSize) -> some View {
        let tile = StationTile(station, in: inspection)
        return Button {
            Haptics.tick()
            onTap(tile)
        } label: {
            StationTileView(tile: tile, paint: paint, form: form, photo: photo(station), size: size, isPreview: isPreview)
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

    /// Was die Garage sonst zeigt: Kopf, Name, Knopf und die Zeilen darunter.
    private static let rest: CGFloat = 366

    /// Auf niedrigen iPhones ist die Tafel flacher, damit der Knopf ganz über der Leiste steht.
    static func height(screen: CGFloat) -> CGFloat { min(max(screen - rest, 248), 424) }

    /// Größe der Kachel einer Station.
    func size(_ station: StationID) -> CGSize {
        switch station {
        case .fenderFL, .front, .fenderFR, .rearL, .rear, .rearR: return outer
        case .sideL, .sideR: return middle
        case .engine, .interior, .tires, .trunk: return inner
        }
    }

    /// Das Auto in der Mitte.
    var car: CGSize { middle }

    init(area: CGSize, gap: CGFloat) {
        let third: CGFloat = max(1, (area.width - 2 * gap) / 3)
        let quarter: CGFloat = max(1, (area.width - 3 * gap) / 4)
        let low: CGFloat = max(44, area.height * 0.185)
        let ring: CGFloat = max(1, area.height - low - 3 * gap)
        outer = CGSize(width: third, height: ring * 0.285)
        middle = CGSize(width: third, height: ring * 0.43)
        inner = CGSize(width: quarter, height: low)
    }
}

/// Eine Kachel: Foto oder Zeichnung, darauf in einer freien Ecke das Zeichen für den Stand.
private struct StationTileView: View {
    @Environment(\.quietFindings) private var isQuiet
    let tile: StationTile
    let paint: CarPaint?
    let form: CarForm
    let photo: WalkBoard.Photo?
    let size: CGSize
    var isPreview = false

    private static let radius: CGFloat = 12
    /// Freier Streifen links in den Kacheln der unteren Reihe: Dort steht das Zeichen, nicht auf der Zeichnung.
    private static let strip: CGFloat = 29

    /// Untere Reihe: Die Zeichnungen füllen alles, darum rücken sie neben das Zeichen; ein Foto bekommt eine ausgesparte Ecke.
    private var isInside: Bool {
        switch tile.station {
        case .engine, .interior, .tires, .trunk: return true
        case .front, .fenderFR, .sideR, .rearR, .rear, .rearL, .sideL, .fenderFL: return false
        }
    }

    /// Wo über der Zeichnung nichts ist: vor der Motorhaube und hinter dem Heck.
    private var corner: Alignment { tile.station == .fenderFR || tile.station == .rearL ? .topTrailing : .topLeading }

    /// Auf kleinen Bildschirmen kleiner, damit das Zeichen neben dem Dach bleibt.
    private var badge: CGFloat {
        let usual: CGFloat = size.width < 120 && !isInside ? 20 : 24
        guard let strip = uncheckedStrip else { return usual }
        // Zwei Zeilen in einer flachen Kachel: Das Zeichen macht Platz.
        return max(14, min(usual, size.height - strip.height - Self.stripRoom - 2 * inset))
    }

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
                .clipped()
                .padding(.leading, hasStrip ? Self.strip : 0)
                .opacity(tile.mark == .open && !isPreview ? 0.55 : 1)
        }
    }

    private var hasStrip: Bool {
        guard isInside, photo == nil else { return false }
        switch tile.mark {
        case .open, .clear, .unchecked: return true
        case .next, .found: return false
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

    private var inset: CGFloat {
        if uncheckedStrip != nil { return 2 }
        return isInside ? 3 : (size.width < 120 ? 4 : 6)
    }

    private func letter(_ text: String) -> some View {
        Text(text).font(.system(size: badge < 20 ? 11 : 13, weight: .bold).monospacedDigit()).foregroundStyle(Lupe.fg)
    }

    private func disc<Sign: View>(@ViewBuilder _ sign: () -> Sign) -> some View {
        sign()
            .frame(width: badge, height: badge)
            .background(Lupe.bg, in: Circle())
            .padding(inset)
            .background {
                if isInside, !hasStrip {
                    UnevenRoundedRectangle(bottomTrailingRadius: 12, style: .continuous).fill(Lupe.bg)
                }
            }
    }

    // MARK: Schrift. Passt ein Text nicht ins kleine Schild, geht ein Streifen über die ganze Breite (`TileWords`).

    /// Luft über und unter der Schrift im Streifen.
    private static let stripRoom: CGFloat = 4
    private var stripWidth: CGFloat { size.width - 6 }
    private var mostLines: Int { TileWords.mostLines(height: size.height) }
    private var textRoom: CGFloat { TileWords.room(height: size.height) }

    /// „nicht geprüft“ als Streifen: immer in den schmalen Kacheln unten, sonst wenn es nicht ins Schild passt.
    private var uncheckedStrip: TileWords.Fit? {
        guard tile.mark == .unchecked, uncheckedPill == nil else { return nil }
        return TileWords.fit(tile.stateTitle, width: stripWidth, largest: 12, most: mostLines, height: textRoom) ?? Self.last(tile.stateTitle)
    }

    private var uncheckedPill: TileWords.Fit? {
        isInside ? nil : TileWords.fit(tile.stateTitle, width: size.width - 22, largest: 12)
    }

    /// Letzter Ausweg für einen Text, für den es keine Trennstelle gibt.
    private static func last(_ text: String) -> TileWords.Fit { TileWords.Fit(lines: [text], size: TileWords.smallest) }

    /// „Riss, Kratzer“ auf Rot, „nicht geprüft“ ruhig.
    @ViewBuilder
    private var words: some View {
        if case .found(let names) = tile.mark {
            foundLabel(names)
        } else if let strip = uncheckedStrip {
            label(strip)
                .foregroundStyle(Lupe.fg)
                .padding(.vertical, Self.stripRoom / 2)
                .frame(maxWidth: .infinity, minHeight: 18)
                .background(Lupe.bg)
        } else if let pill = uncheckedPill, tile.mark == .unchecked {
            label(pill)
                .foregroundStyle(Lupe.fg)
                .padding(.horizontal, 7)
                .frame(minHeight: 20)
                .background(Lupe.bg, in: Capsule())
                .padding(4)
        }
    }

    private var foundColor: Color { isQuiet ? Lupe.plate : Lupe.warn }

    @ViewBuilder
    private func foundLabel(_ names: [String]) -> some View {
        if let small = TileWords.names(names, width: size.width - 18, largest: 14), small.size >= 12 {
            label(small)
                .foregroundStyle(isQuiet ? Color.white : Lupe.onAc)
                .padding(.horizontal, 9)
                .frame(minHeight: 26)
                .background(foundColor, in: UnevenRoundedRectangle(topTrailingRadius: 12, style: .continuous))
        } else {
            label(TileWords.names(names, width: stripWidth, largest: 14, most: mostLines, height: textRoom) ?? Self.last(names.first ?? ""))
                .foregroundStyle(isQuiet ? Color.white : Lupe.onAc)
                .padding(.vertical, Self.stripRoom / 2)
                .frame(maxWidth: .infinity, minHeight: 22)
                .background(foundColor)
        }
    }

    private func label(_ fit: TileWords.Fit) -> some View {
        VStack(spacing: 0) {
            ForEach(fit.lines.indices, id: \.self) { index in
                Text(fit.lines[index])
                    .font(.system(size: fit.size, weight: .semibold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                    .frame(height: fit.lineHeight)
            }
        }
    }

    private var nextStation: some View {
        let title: String = tile.station.title
        let room: CGFloat = size.height - 6
        let width: CGFloat = size.width - 8
        let largest: CGFloat = isInside ? 12 : 14
        // Der Name geht vor: Nummer und Kamera werden kleiner und fallen erst weg, wenn er in einer flachen Kachel drei Zeilen braucht.
        let fit: TileWords.Fit = TileWords.fit(title, width: width, largest: largest, most: 2, height: room - 16)
            ?? TileWords.fit(title, width: width, largest: largest, most: 3, height: room) ?? Self.last(title)
        let left: CGFloat = room - fit.height
        let sign: CGFloat = min(22, left)
        return VStack(spacing: min(4, max(0, left - 22))) {
            if sign >= 14 {
                HStack(spacing: sign < 22 ? 4 : 6) {
                    Text("\(tile.station.number)")
                        .font(.system(size: sign < 20 ? 10 : 13, weight: .bold).monospacedDigit())
                        .foregroundStyle(Lupe.onAc)
                        .frame(width: sign, height: sign)
                        .background(Lupe.btn, in: Circle())
                    Glyph(kind: .camera, size: sign, lineWidth: 2).foregroundStyle(Lupe.ac)
                }
            }
            label(fit).foregroundStyle(Lupe.fg)
        }
    }

    @ViewBuilder
    private var edge: some View {
        switch tile.mark {
        case .found:
            shape.strokeBorder(foundColor, lineWidth: 3)
        case .next:
            shape.strokeBorder(Lupe.btn, lineWidth: 3)
        case .open:
            shape.strokeBorder(Lupe.openRing, style: StrokeStyle(lineWidth: 1.5, dash: [4, 3]))
        case .clear, .unchecked:
            EmptyView()
        }
    }
}

/// Foto einer Station, füllt die Kachel und hält die Fundstelle im Bild.
struct TilePhoto: View {
    let photo: WalkBoard.Photo
    let size: CGSize

    var body: some View {
        let rect = SpotCrop.imageRect(image: photo.image.size, box: size, spot: photo.spot)
        ZStack(alignment: .topLeading) {
            Lupe.soft
            // Reicht für die höchste Kachel bei dreifacher Auflösung.
            SmallPhoto(image: photo.image, pixels: 450)
                .frame(width: rect.width, height: rect.height)
                .offset(x: rect.minX, y: rect.minY)
        }
        .frame(width: size.width, height: size.height, alignment: .topLeading)
        .clipped()
    }
}
