import SwiftUI
import PhotoCore

/// „Ebenen“: Karte oder Luftbild als Bild vom eigenen Revier zum Antippen, darunter, was auf der Karte steht. Anfangs nur die Sitze.
struct LayersSheet: View {
    /// Grenze des gewählten Reviers, leer = noch keines.
    let boundary: [Coord]
    /// Kirrung, Suhle, Kamera …: bei sehr großer Schrift hier zu öffnen, auf der Karte stehen ihre Namen dann oft nicht.
    let others: [Facility]
    let onOpen: (UUID) -> Void

    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize
    @AppStorage("map.kind") private var kindRaw = MapKind.standard.rawValue
    @AppStorage("map.facilities") private var showSeats = true
    @AppStorage("map.others.on") private var showOthers = false
    @AppStorage("map.harvests.on") private var showHarvests = false
    @AppStorage("map.sightings.on") private var showSightings = false

    private static let picture = CGSize(width: 96, height: 84)
    private static let kinds: [MapKind] = [.standard, .imagery, .hybrid]
    private var big: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                PageHead(title: T("map.layers")) {
                    Button { dismiss() } label: { RoundIcon(symbol: "xmark") }
                        .buttonStyle(.plain)
                        .accessibilityLabel(T("common.close"))
                }
                let layout = big ? AnyLayout(VStackLayout(alignment: .leading, spacing: 14)) : AnyLayout(HStackLayout(alignment: .top, spacing: 8))
                layout { ForEach(Self.kinds) { tile($0) } }
                    .padding(.top, 14)
                    .accessibilityElement(children: .contain)
                    .accessibilityLabel(T("map.kind"))
                MapCredit().padding(.top, 10).padding(.bottom, 10)
                row("map.layer.seats", $showSeats)
                JKLine()
                row("map.others", $showOthers)
                JKLine()
                row("map.layer.sightings", $showSightings)
                JKLine()
                row("map.layer.harvests", $showHarvests)
                if big {
                    ForEach(others) { f in
                        JKLine()
                        Button { onOpen(f.id) } label: { JKRow(title: f.name) }.buttonStyle(.plain)
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 14)
            .padding(.bottom, 20)
        }
        .background(AppRecipe.page.ignoresSafeArea())
        .tint(AppRecipe.ink)
        .presentationBackground(AppRecipe.page)
        .presentationDetents(big ? [.large] : [.height(510), .large])
    }

    private func row(_ key: String, _ isOn: Binding<Bool>) -> some View {
        Toggle(isOn: isOn) { Text(T(key)).jk(17).foregroundStyle(AppRecipe.ink) }
            .tint(AppRecipe.flagGood)
            // Der Schalter bleibt innerhalb der Trennlinie.
            .padding(.trailing, 2)
            .frame(minHeight: 54)
    }

    private func tile(_ kind: MapKind) -> some View {
        let isOn = kindRaw == kind.rawValue, shape = RoundedRectangle(cornerRadius: 18, style: .continuous)
        let layout = big ? AnyLayout(HStackLayout(spacing: 16)) : AnyLayout(VStackLayout(spacing: 6))
        return Button { Haptics.tick(); kindRaw = kind.rawValue } label: {
            layout {
                picture(kind)
                    .clipShape(shape)
                    .padding(4)
                    .overlay { RoundedRectangle(cornerRadius: 22, style: .continuous).strokeBorder(isOn ? AppRecipe.ink : .clear, lineWidth: 2.5) }
                Text(kind.title).jk(14, isOn ? .semibold : .regular).foregroundStyle(AppRecipe.ink)
                    .multilineTextAlignment(big ? .leading : .center)
                    .minimumScaleFactor(0.8)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: big ? .leading : .center)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(kind.title)
        .accessibilityAddTraits(isOn ? [.isButton, .isSelected] : .isButton)
    }

    private func outside(_ ground: Path, _ size: CGSize) -> Path {
        var path = Path(CGRect(origin: .zero, size: size))
        path.addPath(ground)
        return path
    }

    /// Dasselbe Stück Revier in jeder Kartenart; ohne Revier die Gegend des Beispiels.
    private func picture(_ kind: MapKind) -> some View {
        let size = Self.picture, mid = CGPoint(x: size.width / 2, y: size.height / 2)
        let fit = RevierFit(boundary, size: size, padding: 6) ?? RevierFit(around: DemoData.center, meters: 700, radius: size.height / 2, mid: mid)
        let veil: Color = kind == .standard ? AppRecipe.page.opacity(0.82) : Color.black.opacity(0.45)
        return ZStack {
            MapImage(fit: fit, size: size, kind: kind)
            if boundary.count >= 3 {
                // Wie auf der Karte tritt alles außerhalb zurück, dazu die Namen, die Apple am Bildrand abschneidet.
                outside(fit.path(boundary), size).fill(veil, style: FillStyle(eoFill: true))
                fit.path(boundary).stroke(kind == .standard ? AppRecipe.ink : .white, style: StrokeStyle(lineWidth: 1.8, lineJoin: .round))
            }
        }
        .frame(width: size.width, height: size.height)
    }
}
