import SwiftUI
import SwiftData
import PhotoCore

/// „Heute“ ohne Kombi, obwohl etwas im Schrank liegt (neue Gestaltung): was genau fehlt, die eigenen Teile wartend am Faden und
/// Grundteile zum Antippen. Ein Tipp legt das Teil in den Schrank, und an derselben Stelle steht die Kombi.
struct MissingPieceView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(BadgeStore.self) private var badges
    let missing: MissingPiece
    let garments: [Garment]
    let weather: Weather
    /// Genug Höhe für große Bilder (nicht auf dem kleinsten iPhone).
    let isTall: Bool
    let changeWeather: () -> Void
    /// Schon angetippt: Zwei schnelle Tipps legen nichts doppelt an.
    @State private var added: Set<String> = []

    private var closet: [PlannerPiece] { garments.map(\.piece) }

    private var waiting: [Garment] {
        let ids: [UUID] = MissingPiece.waiting(closet, weather: weather)
        return ids.compactMap { id in garments.first { $0.uid == id } }
    }

    var body: some View {
        let isWeather: Bool = missing.isWeather(closet, weather: weather)
        VStack(alignment: .leading, spacing: 0) {
            Text(T(missing.titleKey)).font(.system(.title2, weight: .semibold)).tracking(-0.4).foregroundStyle(Tone.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            Text(isWeather ? T("gap.weather", weather.title) : T("gap.then")).font(Face.body).foregroundStyle(Tone.muted)
                .fixedSize(horizontal: false, vertical: true).padding(.top, 6)
            if isWeather {
                Button(T("weather.ask.change"), action: changeWeather).buttonStyle(PillButtonStyle(fill: Tone.soft)).padding(.top, 8)
            }
            WaitingPieces(pieces: waiting, height: isTall ? 142 : 84)
                // Der Faden kommt vom Rand der Seite.
                .padding(.horizontal, -24)
                .padding(.vertical, isTall ? 24 : 12)
            Text(T("gap.ask")).font(Face.strong).foregroundStyle(Tone.ink)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.bottom, 10)
                .accessibilityAddTraits(.isHeader)
            LazyVGrid(columns: columns, alignment: .leading, spacing: 14) {
                ForEach(missing.starters(weather: weather)) { piece in tile(piece) }
            }
        }
        .padding(.top, 16).padding(.bottom, 24)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var columns: [GridItem] { typeSize >= .xxxLarge ? ClosetGrid.columns(typeSize) : ClosetGrid.equal(3, spacing: 10) }

    private func tile(_ piece: StarterPiece) -> some View {
        let form = RoundedRectangle(cornerRadius: 14, style: .continuous)
        return Button { add(piece) } label: {
            VStack(spacing: 6) {
                GarmentFigure(cut: piece.cut, hex: piece.hex)
                    .padding(12)
                    .frame(maxWidth: .infinity).frame(height: isTall ? 150 : 104)
                    .overlay { form.strokeBorder(Tone.line, lineWidth: 1) }
                Text(T(piece.key)).font(Face.small).foregroundStyle(Tone.ink).multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T(piece.key))
        .accessibilityHint(T("gap.hint"))
    }

    private func add(_ piece: StarterPiece) {
        guard added.insert(piece.key).inserted else { return }
        let known: Set<UUID> = Set(garments.map(\.uid))
        guard StarterChoice.add([piece], context: context, badges: badges) else {
            added.remove(piece.key)
            return
        }
        let all: [Garment] = (try? context.fetch(FetchDescriptor<Garment>())) ?? []
        guard let id = all.first(where: { !known.contains($0.uid) })?.uid else { return }
        // Aus Versehen angetippt: unten steht „Zurücknehmen“.
        let store = context
        UndoCenter.shared.propose(T("gap.added", T(piece.key))) {
            let now: [Garment] = (try? store.fetch(FetchDescriptor<Garment>())) ?? []
            guard let garment = now.first(where: { $0.uid == id }) else { return true }
            guard Wardrobe.remove(garment, context: store) != nil else { return false }
            added.remove(piece.key)
            return true
        }
    }
}

/// Eigene Teile nebeneinander auf dem Faden, dahinter wartet die Nadel auf das fehlende.
struct WaitingPieces: View {
    let pieces: [Garment]
    let height: CGFloat

    var body: some View {
        GeometryReader { geo in
            let count = CGFloat(max(pieces.count, 1))
            let long: CGFloat = height > 100 ? 84 : 62
            let step: CGFloat = max(min(height * 0.96, (geo.size.width - 24 - long - 16) / count), 40)
            let needle = CGPoint(x: 24 + step * count + 8, y: height * 0.55)
            ZStack(alignment: .topLeading) {
                ForEach(Array(pieces.enumerated()), id: \.element.uid) { index, garment in
                    GarmentPiece(garment: garment).frame(width: step * 0.94, height: height)
                        .offset(x: 24 + step * CGFloat(index))
                }
                if !pieces.isEmpty {
                    Twine(line: ThreadPath(line: thread(step: step)), width: 3.4, ends: .both)
                    Twine(line: ThreadPath(line: tail(step: step, needle: needle)), width: 3.4, ends: .start)
                    Needle(x: needle.x, y: needle.y, angle: -8, length: long, width: height > 100 ? 5 : 4.4)
                }
            }
        }
        .frame(height: height)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(pieces.map(\.name).joined(separator: ", "))
    }

    private func middle(_ index: Int, step: CGFloat) -> CGPoint { CGPoint(x: 24 + step * (CGFloat(index) + 0.47), y: height * 0.55) }

    /// Vom Rand der Seite durch jedes Teil.
    private func thread(step: CGFloat) -> Path {
        let spots: [CGPoint] = pieces.indices.map { middle($0, step: step) }
        return ThreadRow.path(spots, reach: spots.map { _ in step * 0.24 }, left: -14, right: nil)
    }

    /// Aus dem letzten Teil bis ins Öhr.
    private func tail(step: CGFloat, needle: CGPoint) -> Path {
        let last: CGPoint = middle(max(pieces.count - 1, 0), step: step)
        let start = CGPoint(x: last.x + step * 0.24, y: last.y)
        let long: CGFloat = max(needle.x - start.x, 0)
        var path = Path()
        path.move(to: start)
        path.addCurve(to: needle, control1: CGPoint(x: start.x + long * 0.3, y: start.y + 14),
                      control2: Needle.before(needle, angle: -8, by: long * 0.35))
        return path
    }
}
