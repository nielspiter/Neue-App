import SwiftUI

// „Zuhause“ in der neuen Gestaltung (`LookVariant.bold`): die Wohnung als aufgeschnittenes Haus vor blauem Himmel, unten auf festem Boden.
// Möbel, Blickwinkel und Standflächen sind dieselben wie im Grundriss (`RoomModel`).

/// Feste Farben je Aussehen; auch hinter der Uhr, die hier immer hell ist.
enum HouseTone {
    static let sky = pair(0x1F4E8C, 0x17365F)
    static let onSky = Color.white
    static let softOnSky = pair(0xDCE8F7, 0xC5D6EB)
    /// Dach, Wände und Decken.
    static let house = pair(0xFFFFFF, 0x0B0F15)
    static let ground = pair(0xDDE6F1, 0x263649)
    static let groundEdge = pair(0xAFC1D8, 0x3F5673)
    /// Raum ohne Sachen: noch dunkel.
    static let nightWall = pair(0x0F2747, 0x0A1626)
    static let nightFloor = pair(0x163660, 0x101F34)

    private static func pair(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(uiColor: UIColor { traits in
            let hex: UInt32 = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255, blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
        })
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

    /// Höhe vom Dach bis zum Boden.
    static func height(_ kinds: [RoomKind], width: CGFloat) -> CGFloat {
        let inner = width - 2 * (side + wall)
        return roof + PlanLayout.drawing(kinds, width: inner, picture: picture).height
    }
}

/// Das Haus: je Reihe ein Stockwerk, unter jedem Raum Name und Wert. Es steht auf dem Boden, der von Rand zu Rand reicht und die Räume ändern lässt.
struct HouseView: View {
    let rooms: [PlanRoom]
    let onTap: (UUID) -> Void
    let onEdit: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            house.padding(.horizontal, HouseMath.side)
            ground
        }
    }

    private var house: some View {
        VStack(spacing: 0) {
            RoundedRectangle(cornerRadius: 2, style: .continuous).fill(HouseTone.house)
                .frame(height: HouseMath.roof)
                .padding(.horizontal, -HouseMath.overhang)
                .accessibilityHidden(true)
            PlanStack(kinds: rooms.map(\.kind), labels: true, large: false, picture: HouseMath.picture) {
                ForEach(rooms) { room in button(room) }
            }
            .padding(.horizontal, HouseMath.wall)
            .background(HouseTone.house)
        }
    }

    /// Boden mit dem Knopf für das Haus darauf.
    private var ground: some View {
        Button(action: onEdit) {
            HStack(spacing: 8) {
                Image(systemName: "square.split.bottomrightquarter").accessibilityHidden(true)
                Text(T("rooms.edit"))
                Spacer(minLength: 0)
                Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).accessibilityHidden(true)
            }
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(Tone.line)
            .padding(.horizontal, PageGrid.side)
            .frame(maxWidth: .infinity, minHeight: 46)
            .background(HouseTone.ground)
            .overlay(alignment: .top) { HouseTone.groundEdge.frame(height: 2) }
            .contentShape(Rectangle())
        }
        .buttonStyle(PressDim())
        .accessibilityIdentifier("home.rooms")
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
            GeometryReader { proxy in picture(room, size: proxy.size) }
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

    @ViewBuilder private func picture(_ room: PlanRoom, size: CGSize) -> some View {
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
