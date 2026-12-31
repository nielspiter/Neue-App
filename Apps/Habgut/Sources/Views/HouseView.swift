import SwiftUI

// „Zuhause“ in der neuen Gestaltung (`LookVariant.bold`): die Wohnung als aufgeschnittenes Haus vor blauem Himmel; unten geht es in die Seite über.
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
    static let foot: CGFloat = 8
    /// So weit darf das Haus höchstens flacher werden; die Möbel werden im selben Maß kleiner, angeschnitten wird nichts.
    static let lowest: CGFloat = 0.7
    /// Passt das Haus ohnehin nicht ins erste Bild.
    static let usual: CGFloat = 0.88

    /// Höhe vom Dach bis zur Unterkante.
    static func height(_ kinds: [RoomKind], width: CGFloat, picture: CGFloat = HouseMath.picture) -> CGFloat {
        let inner = width - 2 * (side + wall)
        return roof + PlanLayout.drawing(kinds, width: inner, picture: picture).height + foot
    }

    /// Höhe eines Raums, mit der das Haus in den freien Platz passt.
    /// - Parameters:
    ///   - room: Platz für Haus und die Zeilen darunter.
    ///   - rows: Höhe dieser Zeilen. Haben sie keinen Platz, füllt das Haus das erste Bild allein.
    static func fitted(_ kinds: [RoomKind], width: CGFloat, room: CGFloat, rows: CGFloat) -> CGFloat {
        let full: CGFloat = height(kinds, width: width)
        let low: CGFloat = height(kinds, width: width, picture: picture * lowest)
        for free in [room - rows, room] {
            if full <= free { return picture }
            // Die Höhe wächst gleichmäßig mit der Raumhöhe.
            if low <= free, full > low {
                let share: CGFloat = (free - low) / (full - low)
                return picture * (lowest + (1 - lowest) * share)
            }
        }
        return picture * usual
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
        }
        .padding(.horizontal, HouseMath.side)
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
            RoomModel(pieces: RoomPlacement.place(room.pieces, width: size.width / scale), scale: scale, wallHeight: Projection.frameWall)
        }
    }
}
