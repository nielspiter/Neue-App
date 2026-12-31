import SwiftUI
import UIKit
import PhotoCore

/// Neue Gestaltung der Garage: alle zwölf Stationen auf einen Blick, so angeordnet wie am Auto. Außen herum acht Kacheln, in der Mitte
/// das Auto mit seinen Fundstellen, darunter Motorraum, Innenraum, Reifen und Kofferraum. Jede Kachel zeigt das eigene Foto der Station.
/// Ist der Rundgang fertig, steht die Station mit dem wichtigsten Schaden groß da, mit Name, Ort und Ring um die Stelle.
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
    /// Höhe der roten Warnung unter der Tafel, 0 ohne Warnung.
    var notice: CGFloat = 0
    /// Vor dem Rundgang: Die Zeichnungen sind kräftig, denn sie zeigen, was fotografiert wird.
    var isPreview = false
    let photo: (StationID) -> Photo?
    let onTap: (StationTile) -> Void

    private static let gap: CGFloat = 6
    private var focus: StationID? { StationTile.focus(in: inspection) }

    var body: some View {
        // Mit „Nicht weiterfahren“ zählt der Platz für Warnung und Taste.
        let isStopped: Bool = !inspection.driveStops.isEmpty
        let isComplete: Bool = inspection.isComplete
        GeometryReader { proxy in
            board(BoardSizes(area: proxy.size, gap: Self.gap, focus: focus))
        }
        .containerRelativeFrame(.vertical) { length, _ in
            isStopped ? BoardSizes.height(screen: length, notice: notice) : BoardSizes.height(screen: length, isComplete: isComplete)
        }
        // Die Kacheln wachsen nicht mit; bei sehr großer Schrift zeigt die Garage stattdessen eine Liste.
        .dynamicTypeSize(...DynamicTypeSize.large)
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
            StationTileView(tile: tile, paint: paint, form: form, photo: photo(station), size: size, isFocus: station == focus, isPreview: isPreview)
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
    /// Die große Kachel im fertigen Rundgang.
    private let focus: StationID?
    private let focused: CGSize
    /// Nachbarn der großen Kachel in derselben Reihe.
    private let beside: CGSize
    /// Höhen der vier Reihen von oben nach unten.
    private let rows: [CGFloat]

    /// Was die Garage sonst zeigt: Kopf, Name, Urteil, Betrag, Knopf und eine Zeile darunter.
    private static let rest: CGFloat = 366

    /// Auf niedrigen iPhones ist die Tafel flacher, damit der Knopf ganz über der Leiste steht. Im fertigen Rundgang steht unter dem Knopf
    /// noch „Neuen Rundgang starten“ im ersten Bild.
    static func height(screen: CGFloat, isComplete: Bool = false) -> CGFloat {
        isComplete ? min(max(screen - rest - 14, 276), 410) : min(max(screen - rest, 248), 424)
    }

    /// Mit „Nicht weiterfahren“: Eine lange Warnung nimmt sich ihren Platz von der Tafel, damit die Taste darunter ganz zu sehen ist.
    /// Flacher als 232 geht nicht, sonst wären die Reihen keine 44 Punkt mehr hoch.
    static func height(screen: CGFloat, notice: CGFloat) -> CGFloat {
        let long: CGFloat = max(0, notice - 160)
        return min(max(screen - rest - long, 232), 424)
    }

    /// So hoch ist die große Kachel mindestens: Darin haben Ring und Schild übereinander Platz.
    static let lowestFocus: CGFloat = 80

    /// Größe der Kachel einer Station.
    func size(_ station: StationID) -> CGSize {
        if station == focus { return focused }
        let row = Self.row(station)
        if let focus, Self.row(focus) == row { return beside }
        let width: CGFloat = row == 3 ? inner.width : outer.width
        return CGSize(width: width, height: rows[row])
    }

    /// Das Auto in der Mitte.
    var car: CGSize {
        if let focus, Self.row(focus) == 1 { return beside }
        return CGSize(width: middle.width, height: rows[1])
    }

    private static func row(_ station: StationID) -> Int {
        switch station {
        case .fenderFL, .front, .fenderFR: return 0
        case .sideL, .sideR: return 1
        case .rearL, .rear, .rearR: return 2
        case .engine, .interior, .tires, .trunk: return 3
        }
    }

    init(area: CGSize, gap: CGFloat, focus: StationID? = nil) {
        let third: CGFloat = max(1, (area.width - 2 * gap) / 3)
        let quarter: CGFloat = max(1, (area.width - 3 * gap) / 4)
        let low: CGFloat = max(44, area.height * 0.185)
        let ring: CGFloat = max(1, area.height - low - 3 * gap)
        outer = CGSize(width: third, height: ring * 0.285)
        middle = CGSize(width: third, height: ring * 0.43)
        inner = CGSize(width: quarter, height: low)
        self.focus = focus
        guard let focus else {
            rows = [ring * 0.285, ring * 0.43, ring * 0.285, low]
            focused = .zero
            beside = .zero
            return
        }
        // Die Reihe mit dem Schaden bekommt mehr Höhe, die große Kachel gut die doppelte Breite ihrer Nachbarn.
        let index = Self.row(focus)
        // Tippbar bleibt jede Reihe: mindestens 44 Punkt.
        let flat: CGFloat = max(44, ring * 0.22)
        let middleRow: CGFloat = max(44, min(ring * 0.33, ring - flat - Self.lowestFocus))
        let heights: [CGFloat]
        switch index {
        case 0: heights = [max(1, ring - flat - middleRow), middleRow, flat, low]
        case 1: heights = [flat, max(1, ring - 2 * flat), flat, low]
        case 2: heights = [flat, middleRow, max(1, ring - flat - middleRow), low]
        default:
            let tall: CGFloat = max(Self.lowestFocus, area.height * 0.3)
            let rest: CGFloat = max(1, area.height - tall - 3 * gap)
            let edge: CGFloat = max(44, rest * 0.285)
            heights = [edge, max(1, rest - 2 * edge), edge, tall]
        }
        let others: CGFloat = index == 3 ? 3 : 2
        let small: CGFloat = max(1, (area.width - others * gap) / (others + 2.6))
        rows = heights
        beside = CGSize(width: small, height: heights[index])
        focused = CGSize(width: small * 2.6, height: heights[index])
    }
}

/// Eine Kachel: Foto oder Zeichnung, darauf in einer freien Ecke das Zeichen für den Stand.
private struct StationTileView: View {
    let tile: StationTile
    let paint: CarPaint?
    let form: CarForm
    let photo: WalkBoard.Photo?
    let size: CGSize
    var isFocus = false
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
            TilePhoto(photo: photo, size: size, isFocus: isFocus).id(isFocus)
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
            if isFocus { focusLabel(names) } else { foundLabel(names) }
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

    private func focusLabel(_ names: [String]) -> some View {
        let height: CGFloat = TilePhoto.tag(size.height)
        // In einer flachen Kachel nur der Schaden: Zweizeilig läge das Schild auf dem Ring.
        let isFlat: Bool = height < TilePhoto.tag
        let width: CGFloat = size.width - 20
        let title: String = tile.station.title
        let place: TileWords.Fit = TileWords.fit(title, width: width, largest: 13) ?? TileWords.fit(title, width: width, largest: 10, most: 2) ?? Self.last(title)
        let largest: CGFloat = isFlat ? 15 : (place.lines.count > 1 ? 14 : 17)
        return VStack(alignment: .leading, spacing: 0) {
            label(TileWords.names(names, width: width, largest: largest) ?? Self.last(names.first ?? ""), alignment: .leading)
            if !isFlat { label(place, alignment: .leading) }
        }
        .foregroundStyle(Lupe.onAc)
        .padding(.horizontal, 10)
        .frame(height: height)
        .background(Lupe.warn, in: UnevenRoundedRectangle(topTrailingRadius: 12, style: .continuous))
    }

    @ViewBuilder
    private func foundLabel(_ names: [String]) -> some View {
        if let small = TileWords.names(names, width: size.width - 18, largest: 14), small.size >= 12 {
            label(small)
                .foregroundStyle(Lupe.onAc)
                .padding(.horizontal, 9)
                .frame(minHeight: 26)
                .background(Lupe.warn, in: UnevenRoundedRectangle(topTrailingRadius: 12, style: .continuous))
        } else {
            label(TileWords.names(names, width: stripWidth, largest: 14, most: mostLines, height: textRoom) ?? Self.last(names.first ?? ""))
                .foregroundStyle(Lupe.onAc)
                .padding(.vertical, Self.stripRoom / 2)
                .frame(maxWidth: .infinity, minHeight: 22)
                .background(Lupe.warn)
        }
    }

    private func label(_ fit: TileWords.Fit, alignment: HorizontalAlignment = .center) -> some View {
        VStack(alignment: alignment, spacing: 0) {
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
struct TilePhoto: View {
    let photo: WalkBoard.Photo
    let size: CGSize
    /// Große Kachel: näher heran und mit Ring um die Stelle.
    let isFocus: Bool
    @State private var small: UIImage?

    /// Kürzere Seite in Bildpunkten; reicht für die höchste Kachel bei dreifacher Auflösung.
    private var pixels: CGFloat { isFocus ? 900 : 450 }
    /// Höhe des Schilds unten in der großen Kachel; die Stelle steht mittig darüber.
    static let tag: CGFloat = 44
    static let ring: CGFloat = 46

    /// Flache Kachel: niedrigeres Schild, damit der Ring darüber frei bleibt.
    static func tag(_ height: CGFloat) -> CGFloat { height < tag + ring + 8 ? 26 : tag }

    var body: some View {
        let tag: CGFloat = Self.tag(size.height)
        let rect = SpotCrop.imageRect(image: photo.image.size, box: size, spot: photo.spot, zoom: isFocus ? 1.5 : 1, lift: isFocus ? tag / 2 : 0)
        ZStack(alignment: .topLeading) {
            Lupe.soft
            if let small {
                Image(uiImage: small)
                    .resizable()
                    .frame(width: rect.width, height: rect.height)
                    .offset(x: rect.minX, y: rect.minY)
            }
            if isFocus, let spot = photo.spot {
                let free = CGSize(width: size.width, height: max(1, size.height - tag))
                Circle().strokeBorder(Lupe.pin, lineWidth: 3)
                    .padding(1.5)
                    .overlay { Circle().strokeBorder(Color.white, lineWidth: 1.5) }
                    .frame(width: Self.ring, height: Self.ring)
                    .position(SpotCrop.ringCenter(imageRect: rect, box: free, spot: spot, ring: Self.ring))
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
        guard short > pixels else {
            small = photo.image
            return
        }
        let factor: CGFloat = pixels / short
        let target = CGSize(width: full.width * factor, height: full.height * factor)
        let made = await photo.image.byPreparingThumbnail(ofSize: target)
        small = made ?? photo.image
    }
}
