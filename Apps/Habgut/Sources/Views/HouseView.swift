import SwiftUI

// „Zuhause“ in der neuen Gestaltung (`LookVariant.bold`): die Wohnung als aufgeschnittenes Haus vor blauem Himmel. Es steht auf einem Sockel;
// am Boden darunter endet das Blau.
// Möbel, Blickwinkel und Standflächen sind dieselben wie im Grundriss (`RoomModel`).

/// Feste Farben je Aussehen; auch hinter der Uhr, die hier immer hell ist.
enum HouseTone {
    private static let skyLight: UInt32 = 0x1F4E8C
    private static let skyDark: UInt32 = 0x17365F
    static let sky = pair(skyLight, skyDark)
    static let onSky = Color.white
    static let softOnSky = pair(0xDCE8F7, 0xC5D6EB)
    /// Dach, Wände und Decken.
    static let house = pair(0xFFFFFF, 0x0B0F15)
    /// Sockel und Boden, auf dem das Haus steht.
    static let base = pair(0xA9BBD2, 0x3A4F69)
    /// Raum ohne Sachen: noch dunkel.
    static let nightWall = pair(0x0F2747, 0x0A1626)
    static let nightFloor = pair(0x163660, 0x101F34)

    /// Himmel hinter der Uhr. Die Kopfzeile steht immer auf „dunkel“, damit die Uhr hell ist; eine Farbe mit zwei Fassungen nähme dort
    /// auch am hellen Tag die dunkle und ergäbe einen Streifen über dem Himmel.
    static func barSky(isDark: Bool) -> Color { Color(uiColor: ui(isDark ? skyDark : skyLight)) }

    private static func pair(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(uiColor: UIColor { traits in
            ui(traits.userInterfaceStyle == .dark ? dark : light)
        })
    }

    private static func ui(_ hex: UInt32) -> UIColor {
        let red: CGFloat = CGFloat((hex >> 16) & 0xFF) / 255
        let green: CGFloat = CGFloat((hex >> 8) & 0xFF) / 255
        let blue: CGFloat = CGFloat(hex & 0xFF) / 255
        return UIColor(red: red, green: green, blue: blue, alpha: 1)
    }
}

/// Maße des Hauses. Reine Rechnung, getestet.
enum HouseMath {
    /// Luft links und rechts neben der Hauswand.
    static let side: CGFloat = 16
    /// Stärke der Außenwand.
    static let wall: CGFloat = 4
    static let roof: CGFloat = 9
    /// So weit ragt das Dach über die Wand.
    static let overhang: CGFloat = 9
    /// Etwas flachere Räume als im Grundriss, damit das ganze Haus über den Knopf passt.
    static let picture: CGFloat = Projection.pictureHeight(wall: Projection.frameWall, depth: Projection.frameDepth)

    /// Luft unter den Preisen der untersten Räume.
    static let foot: CGFloat = 6
    /// Sockel, so breit wie das Haus.
    static let base: CGFloat = 8
    /// Boden über die ganze Breite. An seiner Unterkante endet das Blau.
    static let ground: CGFloat = 3
    /// So weit darf das Haus höchstens flacher werden, damit auch die Zeilen darunter ins erste Bild passen; die Möbel werden im
    /// selben Maß kleiner, angeschnitten wird nichts.
    static let lowest: CGFloat = 0.7
    /// Dasselbe, wenn sonst die Preise der unteren Räume hinter dem Knopf lägen.
    static let lowestAlone: CGFloat = 0.6
    /// Passt das Haus ohnehin nicht ins erste Bild.
    static let usual: CGFloat = 0.88

    /// Höhe vom Dach bis zum Boden.
    static func height(_ kinds: [RoomKind], width: CGFloat, picture: CGFloat = HouseMath.picture) -> CGFloat {
        let inner = width - 2 * (side + wall)
        return roof + PlanLayout.drawing(kinds, width: inner, picture: picture).height + foot + base + ground
    }

    /// Höhe eines Raums, mit der das Haus in den freien Platz passt.
    /// - Parameters:
    ///   - room: Platz für Haus und die Zeilen darunter.
    ///   - rows: Höhe dieser Zeilen. Haben sie keinen Platz, füllt das Haus das erste Bild allein.
    static func fitted(_ kinds: [RoomKind], width: CGFloat, room: CGFloat, rows: CGFloat) -> CGFloat {
        if let withRows = fitted(kinds, width: width, free: room - rows, least: lowest) { return withRows }
        if let alone = fitted(kinds, width: width, free: room, least: lowestAlone) { return alone }
        // Mehr Stockwerke als Platz: Der Rand des ersten Bilds liegt dann in einem Raum, nie auf Namen und Preisen.
        for step in 0...20 {
            let share: CGFloat = 1 - CGFloat(step) * 0.02
            if !cutsLabels(kinds, width: width, picture: picture * share, room: room) { return picture * share }
        }
        return picture * usual
    }

    /// Größte Raumhöhe, mit der das ganze Haus in `free` passt; `nil`, wenn es dafür zu flach würde.
    private static func fitted(_ kinds: [RoomKind], width: CGFloat, free: CGFloat, least: CGFloat) -> CGFloat? {
        let full: CGFloat = height(kinds, width: width)
        if full <= free { return picture }
        let low: CGFloat = height(kinds, width: width, picture: picture * least)
        guard low <= free, full > low else { return nil }
        // Die Höhe wächst gleichmäßig mit der Raumhöhe.
        let share: CGFloat = (free - low) / (full - low)
        return picture * (least + (1 - least) * share)
    }

    /// Liegen Name und Preis eines Stockwerks ganz oder halb hinter dem Rand über dem Knopf?
    static func cutsLabels(_ kinds: [RoomKind], width: CGFloat, picture: CGFloat, room: CGFloat) -> Bool {
        let inner: CGFloat = width - 2 * (side + wall)
        let rows: [CGRect] = PlanLayout.drawing(kinds, width: inner, picture: picture).rows
        return rows.contains { row in
            let top: CGFloat = roof + row.maxY
            return top < room + softEdge && top + PlanLayout.label > room
        }
    }

    /// Weicher Rand über dem festen Knopf.
    static let softEdge: CGFloat = 24
    /// So viel größer stehen die Möbel höchstens da, wenn ein Raum erst wenige Sachen hat.
    static let mostZoom: CGFloat = 1.4

    /// Möbel eines Raums und ihre Vergrößerung: Stehen nur wenige Sachen da, rückt der Blick näher heran, solange jedes Stück ganz im Bild
    /// bleibt und keines dafür schrumpft oder wegfällt.
    /// - Parameter metres: Breite des Raums in Metern bei normaler Größe.
    static func furnished(_ pieces: [RoomPiece], metres: CGFloat) -> (placed: [PlacedPiece], zoom: CGFloat) {
        let usualPlaces: [PlacedPiece] = RoomPlacement.place(pieces, width: metres)
        for step in 0..<8 {
            let zoom: CGFloat = mostZoom - CGFloat(step) * 0.05
            let near: [PlacedPiece] = RoomPlacement.place(pieces, width: metres / zoom)
            if fits(near, like: usualPlaces, metres: metres, zoom: zoom) { return (near, zoom) }
        }
        return (usualPlaces, 1)
    }

    private static func fits(_ near: [PlacedPiece], like usualPlaces: [PlacedPiece], metres: CGFloat, zoom: CGFloat) -> Bool {
        guard near.count == usualPlaces.count else { return false }
        let bottom: CGFloat = picture / zoom - 0.04
        let floorLine: CGFloat = Projection.frameWall * Projection.height / zoom
        for piece in near {
            guard let before = usualPlaces.first(where: { $0.id == piece.id }) else { return false }
            let body: Furniture.Box = piece.piece.kind.body
            let foot: CGFloat = floorLine + piece.depth * Projection.depth - piece.height * Projection.height
            let top: CGFloat = foot + body.top * piece.scale
            let isInside: Bool = piece.left >= 0 && piece.right <= metres / zoom
            guard isInside, top >= 0.03, top + body.height * piece.scale <= bottom else { return false }
            guard piece.scale >= before.scale * 0.98 else { return false }
        }
        return true
    }
}

/// Das Haus: je Reihe ein Stockwerk, unter jedem Raum Name und Wert.
struct HouseView: View {
    let rooms: [PlanRoom]
    /// Höhe eines Raums in Metern seiner Breite (`HouseMath.fitted`).
    var picture: CGFloat = HouseMath.picture
    let onTap: (UUID) -> Void

    var body: some View {
        VStack(spacing: 0) {
            RoundedRectangle(cornerRadius: 2, style: .continuous).fill(HouseTone.house)
                .frame(height: HouseMath.roof)
                .padding(.horizontal, -HouseMath.overhang)
                .accessibilityHidden(true)
            PlanStack(kinds: rooms.map(\.kind), labels: true, large: false, picture: picture) {
                ForEach(rooms) { room in button(room) }
            }
            .padding(.horizontal, HouseMath.wall)
            .padding(.bottom, HouseMath.foot)
            .background(HouseTone.house)
            HouseTone.base.frame(height: HouseMath.base).accessibilityHidden(true)
        }
        .padding(.horizontal, HouseMath.side)
        .padding(.bottom, HouseMath.ground)
        .background(alignment: .bottom) { HouseTone.base.frame(height: HouseMath.ground).accessibilityHidden(true) }
    }

    private func button(_ room: PlanRoom) -> some View {
        Button { onTap(room.id) } label: { cell(room).contentShape(Rectangle()) }
            .buttonStyle(PressDim())
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(room.isEmpty ? T("plan.a11y.empty", room.name) : "\(room.name), \(room.value)")
            .accessibilityAddTraits(.isButton)
            .accessibilityIdentifier("plan.\(room.kind.rawValue)")
    }

    private func cell(_ room: PlanRoom) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            GeometryReader { proxy in scene(room, size: proxy.size) }
                .padding(.leading, PlanLayout.wall)
                .padding(.top, PlanLayout.wall)
                .clipped()
            VStack(alignment: .leading, spacing: 1) {
                Text(room.name).font(.subheadline.weight(.semibold)).foregroundStyle(Tone.ink)
                Text(room.value).font(.footnote).foregroundStyle(Tone.mute)
            }
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .dynamicTypeSize(...DynamicTypeSize.xLarge)
            .padding(.leading, 6)
            .padding(.trailing, 4)
            .frame(maxWidth: .infinity, minHeight: PlanLayout.label, maxHeight: PlanLayout.label, alignment: .leading)
        }
    }

    @ViewBuilder private func scene(_ room: PlanRoom, size: CGSize) -> some View {
        let scale: CGFloat = max(size.height / HouseMath.picture, 1)
        if room.isEmpty {
            let wall: CGFloat = Projection.frameWall * Projection.height * scale
            ZStack {
                VStack(spacing: 0) {
                    HouseTone.nightWall.frame(height: wall)
                    HouseTone.nightFloor
                }
                Image(systemName: "plus").font(.system(size: 20, weight: .medium)).foregroundStyle(HouseTone.sky)
                    .frame(width: 44, height: 44)
                    .background(Color.white, in: Circle())
            }
            .accessibilityHidden(true)
        } else {
            let view = HouseMath.furnished(room.pieces, metres: size.width / scale)
            // Die Bodenlinie bleibt, wo sie ist: Alle Räume eines Stockwerks haben dieselbe.
            RoomModel(pieces: view.placed, scale: scale * view.zoom, wallHeight: Projection.frameWall / view.zoom)
        }
    }
}
