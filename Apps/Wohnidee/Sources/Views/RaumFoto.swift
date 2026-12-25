import SwiftUI
import UIKit
import SwiftData
import PhotoCore

/// Marke eines Schritts: weiße Scheibe mit Nummer, erledigt blau mit Haken, der gewählte Schritt größer mit blauem Rand.
/// Dieselbe Marke steht im Foto und am Ausschnitt in den Listen.
struct SchrittMarke: View {
    let number: Int
    var isDone = false
    var isSelected = false
    var size: CGFloat = 30

    var body: some View {
        let side = isSelected ? size * 1.27 : size
        ZStack {
            Circle().fill(isDone ? Grundriss.accentFill : Color.white)
            if isDone {
                Image(systemName: "checkmark").font(.system(size: side * 0.42, weight: .bold)).foregroundStyle(Grundriss.onAccent)
            } else {
                Text("\(number)").font(.custom(Grundriss.strongFont, fixedSize: side * 0.5)).foregroundStyle(Color(hex: Grundriss.inkHex))
            }
        }
        .frame(width: side, height: side)
        .overlay(Circle().strokeBorder(isDone ? Color.white : Grundriss.accentFill, lineWidth: isSelected ? 3 : 0))
        .shadow(color: .black.opacity(0.28), radius: 3, y: 1)
    }
}

/// Der Held der App: das eigene Zimmer, darin an der richtigen Stelle die Schritte.
struct RaumFoto: View {
    let image: UIImage
    var changes: [InteriorProposal.Change] = []
    var done: Set<Int> = []
    var selected: Int?
    /// Was das Bild zeigt, wenn es nicht einfach das eigene Foto ist, z. B. „Farbprobe“ oder „Beispiel“.
    var tag: String?
    /// Kleinstes Verhältnis Breite zu Höhe: hohe Fotos werden darauf beschnitten.
    var minRatio: CGFloat = 0.92
    var onSelect: ((Int) -> Void)?
    @Environment(\.dynamicTypeSize) private var typeSize

    private var ratio: CGFloat {
        let own = image.size.width / max(image.size.height, 1)
        // Bei sehr großer Schrift flacher, damit der Text darunter noch auf den ersten Bildschirm passt.
        return min(max(own, typeSize.isAccessibilitySize ? max(minRatio, 1.7) : minRatio), 2.2)
    }
    private var visible: [Int] { changes.indices.filter { changes[$0].spot?.isVisible ?? false } }
    private var pin: CGFloat { typeSize.isAccessibilitySize ? 38 : 30 }

    var body: some View {
        Color.clear
            .aspectRatio(ratio, contentMode: .fit)
            .frame(maxWidth: .infinity)
            .overlay {
                GeometryReader { geo in
                    Image(uiImage: image).resizable().scaledToFill()
                        .frame(width: geo.size.width, height: geo.size.height)
                        .clipped()
                        .accessibilityLabel([T("result.photo"), tag ?? ""].filter { !$0.isEmpty }.joined(separator: ", "))
                    marks(in: geo.size)
                }
            }
            .overlay(alignment: .topLeading) {
                if let tag { FotoSchild(text: tag).padding(12) }
            }
            .clipped()
    }

    private func marks(in frame: CGSize) -> some View {
        let shown = visible
        let raw = shown.map { SpotMap.position(changes[$0].spot ?? PhotoSpot(x: 50, y: 50), image: image.size, frame: frame) }
        let places = SpotMap.spread(raw, distance: pin * 1.25, frame: frame, inset: pin * 0.8)
        return ZStack {
            ForEach(Array(shown.enumerated()), id: \.element) { position, index in
                mark(index).position(places[position])
            }
        }
        .frame(width: frame.width, height: frame.height)
    }

    @ViewBuilder private func mark(_ index: Int) -> some View {
        let face = SchrittMarke(number: index + 1, isDone: done.contains(index), isSelected: selected == index, size: pin)
        if let onSelect {
            Button { onSelect(index) } label: {
                face.frame(width: PremiumMetrics.tapTarget, height: PremiumMetrics.tapTarget).contentShape(Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("\(index + 1), \(changes[index].title)")
            .accessibilityAddTraits(selected == index ? .isSelected : [])
        } else {
            face.accessibilityHidden(true)
        }
    }
}

/// Kleines Schild auf einem Bild.
struct FotoSchild: View {
    let text: String

    var body: some View {
        Text(text)
            .font(Grundriss.noteStrong)
            .foregroundStyle(Color(hex: Grundriss.inkHex))
            .lineLimit(1)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(Capsule().fill(Color.white.opacity(0.94)))
            .dynamicTypeSize(...DynamicTypeSize.xxLarge)
            .allowsHitTesting(false)
    }
}

/// Etappenband: ein Feld je Schritt, breit nach Kosten, am Ende das Nachher-Foto. Erledigtes ist blau.
struct EtappenBand: View {
    let changes: [InteriorProposal.Change]
    var done: Set<Int> = []
    var selected: Int?
    var hasAfter = false
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        if !changes.isEmpty {
            GeometryReader { geo in
                let widths = BandLayout.widths(changes, total: geo.size.width)
                HStack(spacing: 3) {
                    ForEach(changes.indices, id: \.self) { index in
                        field(isDone: done.contains(index), isSelected: selected == index) {
                            if done.contains(index) {
                                Image(systemName: "checkmark").font(.system(size: 12, weight: .bold))
                            } else {
                                Text("\(index + 1)").font(.custom(Grundriss.strongFont, fixedSize: 14))
                            }
                        }
                        .frame(width: widths[index])
                    }
                    field(isDone: hasAfter, isSelected: false) {
                        Image(systemName: hasAfter ? "checkmark" : "camera").font(.system(size: 12, weight: .semibold))
                    }
                    .frame(width: widths[changes.count])
                }
            }
            .frame(height: typeSize.isAccessibilitySize ? 38 : 30)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(T("plan.progress", done.count + (hasAfter ? 1 : 0), changes.count + 1))
        }
    }

    private func field<Content: View>(isDone: Bool, isSelected: Bool, @ViewBuilder content: () -> Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: 7, style: .continuous)
        let color: Color = isDone ? Grundriss.onAccent : (isSelected ? Grundriss.accent : Grundriss.mute)
        let fill: Color = isDone ? Grundriss.accentFill : (isSelected ? Grundriss.tint : Grundriss.card)
        return content()
            .foregroundStyle(color)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(shape.fill(fill))
            .overlay(shape.strokeBorder(isSelected && !isDone ? Grundriss.accent : Color.clear, lineWidth: 2))
    }
}

/// Ausschnitt aus dem eigenen Foto: zeigt in Listen, wo im Zimmer der Schritt passiert.
struct StellenBild: View {
    let image: UIImage?
    let spot: PhotoSpot?
    let number: Int
    var isDone = false
    var side: CGFloat = 64

    var body: some View {
        if let image, let spot, spot.isVisible {
            let area = SpotMap.crop(around: spot, image: image.size)
            let scale = side / max(area.width, 1)
            let shape = RoundedRectangle(cornerRadius: 12, style: .continuous)
            Image(uiImage: image).resizable()
                .frame(width: image.size.width * scale, height: image.size.height * scale)
                .offset(x: -area.minX * scale, y: -area.minY * scale)
                .frame(width: side, height: side, alignment: .topLeading)
                .clipShape(shape)
                .overlay(shape.strokeBorder(Grundriss.line, lineWidth: Grundriss.hairline))
                .overlay(alignment: .bottomTrailing) { SchrittMarke(number: number, isDone: isDone, size: 22).padding(4) }
                .accessibilityHidden(true)
        } else {
            SchrittMarke(number: number, isDone: isDone, size: 26)
                .padding(4)
                .accessibilityHidden(true)
        }
    }
}

/// Bild eines Raums mit seinen Schritten. Ohne Foto ein leerer Sucher statt eines fremden Zimmers.
struct RoomHero: View {
    let room: SavedRoom
    var selected: Int?
    var minRatio: CGFloat = 0.92
    var onSelect: ((Int) -> Void)?

    var body: some View {
        if let photo = room.photoImage {
            RaumFoto(image: room.previewImage ?? photo, changes: room.proposal?.changes ?? [], done: room.done, selected: selected,
                     tag: tag, minRatio: minRatio, onSelect: onSelect)
        } else if let after = room.afterImage {
            RaumFoto(image: after, tag: T("room.after.label"), minRatio: minRatio)
        } else {
            LeererSucher()
        }
    }

    private var tag: String? {
        if room.isExample { return T("ideas.example.label") }
        return room.previewPhoto == nil ? nil : T("paint.tag")
    }
}

/// Noch kein Foto: die vier Ecken eines Suchers, in der Mitte ein Satz.
struct LeererSucher: View {
    var body: some View {
        Color.clear
            .aspectRatio(1.7, contentMode: .fit)
            .frame(maxWidth: .infinity)
            .background(Grundriss.card)
            .overlay { SucherEcken().stroke(Grundriss.mute, style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round)).padding(28) }
            .overlay {
                Text(T("room.nophoto"))
                    .font(Grundriss.strong)
                    .foregroundStyle(Grundriss.mute)
                    .multilineTextAlignment(.center)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                    .padding(44)
            }
            .accessibilityElement(children: .combine)
    }
}

private struct SucherEcken: Shape {
    func path(in rect: CGRect) -> Path {
        let arm = min(rect.width, rect.height) * 0.2
        var path = Path()
        let corners: [(CGPoint, CGFloat, CGFloat)] = [
            (CGPoint(x: rect.minX, y: rect.minY), 1, 1), (CGPoint(x: rect.maxX, y: rect.minY), -1, 1),
            (CGPoint(x: rect.maxX, y: rect.maxY), -1, -1), (CGPoint(x: rect.minX, y: rect.maxY), 1, -1)
        ]
        for (corner, right, down) in corners {
            path.move(to: CGPoint(x: corner.x + arm * right, y: corner.y))
            path.addLine(to: corner)
            path.addLine(to: CGPoint(x: corner.x, y: corner.y + arm * down))
        }
        return path
    }
}

/// Gezeichnetes Beispielzimmer mit zwei erledigten Schritten (Begrüßung, erster Start, Bezahlseite ohne eigenen Raum).
struct BeispielZimmer: View {
    var minRatio: CGFloat = 0.92

    var body: some View {
        if let image = UIImage(named: "DemoBefore") {
            let changes = DemoProposal.proposal?.changes ?? []
            VStack(spacing: 12) {
                RaumFoto(image: image, changes: changes, done: [0, 1], selected: 2, tag: T("ideas.example.label"), minRatio: minRatio)
                    .clipShape(RoundedRectangle(cornerRadius: Grundriss.radius, style: .continuous))
                EtappenBand(changes: changes, done: [0, 1], selected: 2)
            }
        }
    }
}

/// Kopf der Bezahlseite: das zuletzt bearbeitete eigene Zimmer, sonst das beschriftete Beispiel.
struct BezahlZimmer: View {
    @Query(sort: \SavedRoom.createdAt, order: .reverse) private var rooms: [SavedRoom]

    var body: some View {
        if let room = rooms.filter({ $0.photo != nil }).max(by: { $0.lastWorkedAt < $1.lastWorkedAt }) {
            VStack(spacing: 12) {
                RoomHero(room: room, selected: room.nextIndex, minRatio: 1.6)
                    .overlay(alignment: .bottomLeading) { FotoSchild(text: room.name).padding(12) }
                    .clipShape(RoundedRectangle(cornerRadius: Grundriss.radius, style: .continuous))
                EtappenBand(changes: room.proposal?.changes ?? [], done: room.done, selected: room.nextIndex, hasAfter: room.afterPhoto != nil)
            }
        } else {
            BeispielZimmer(minRatio: 1.6)
        }
    }
}

/// Der schönste Moment: Raum fertig. Groß, ruhig, mit dem eigenen Vorher und Nachher.
struct Geschafft: View {
    let room: SavedRoom
    @State private var shared: SharedImage?

    private struct SharedImage: Identifiable {
        let id = UUID()
        let image: UIImage
    }

    private var facts: String {
        let steps = room.proposal?.changes.count ?? 0
        var parts = [room.name]
        if steps > 0 { parts.append(steps == 1 ? T("done.steps.one") : T("done.steps", steps)) }
        if room.paidTotal > 0 {
            parts.append(room.budget > 0 ? T("start.money", room.paidTotal.euro, room.budget.euro) : T("step.paid.v", room.paidTotal.euro))
        }
        return parts.joined(separator: " · ")
    }

    var body: some View {
        VStack(alignment: .leading, spacing: PremiumMetrics.section) {
            VStack(alignment: .leading, spacing: 6) {
                Text(T("done.title"))
                    .font(.custom(Grundriss.strongFont, size: 46, relativeTo: .largeTitle))
                    .minimumScaleFactor(0.6)
                    .lineLimit(1)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                    .accessibilityAddTraits(.isHeader)
                Text(facts).font(Grundriss.body).foregroundStyle(Grundriss.mute).fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, Grundriss.gutter)
            if let before = room.photoImage, let after = room.afterImage {
                Vorhang(before: before, after: after, height: 400, share: 0.62)
                Button(T("room.share.image")) {
                    shared = SharedImage(image: BeforeAfterImage.make(before: before, after: after))
                }
                .buttonStyle(.grundriss)
                .padding(.horizontal, Grundriss.gutter)
            } else if let after = room.afterImage {
                RaumFoto(image: after)
            }
        }
        .sheet(item: $shared) { ShareSheet(items: [$0.image]) }
    }
}

extension View {
    /// Inhalt läuft über einer festen Unterkante weich aus, statt hart abgeschnitten zu werden.
    func softBottom() -> some View {
        overlay(alignment: .bottom) {
            VStack(spacing: 0) {
                LinearGradient(colors: [Grundriss.bg.opacity(0), Grundriss.bg], startPoint: .top, endPoint: .bottom).frame(height: 22)
                // Darunter bleibt es deckend, auch hinter der Leiste.
                Color.clear.frame(height: 1).background(Grundriss.bg, ignoresSafeAreaEdges: .bottom)
            }
                .allowsHitTesting(false)
                .accessibilityHidden(true)
        }
    }
}
