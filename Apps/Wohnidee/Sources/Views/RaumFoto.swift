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
            Circle().fill(isDone ? Color(hex: Grundriss.accentHex) : Color.white)
            if isDone {
                Image(systemName: "checkmark").font(.system(size: side * 0.42, weight: .bold)).foregroundStyle(Grundriss.onAccent)
            } else {
                Text("\(number)").font(.custom(Grundriss.strongFont, fixedSize: side * 0.5)).foregroundStyle(Color(hex: Grundriss.inkHex))
            }
        }
        .frame(width: side, height: side)
        .overlay(Circle().strokeBorder(isDone ? Color.white : Color(hex: Grundriss.accentHex), lineWidth: isSelected ? 3.5 : (isDone ? 1.5 : 0)))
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
        return min(max(own, typeSize.isAccessibilitySize ? max(minRatio, RaumFoto.flat) : minRatio), 2.2)
    }
    /// Flacher Ausschnitt für Karten: gerade so hoch, dass Deckenlampe und Teppich im Bild bleiben.
    static let flat: CGFloat = 1.6
    /// Flache Ausschnitte verlieren unten mehr als oben: Sonst wäre die Deckenlampe angeschnitten.
    private var anchor: CGFloat { ratio > 1.4 ? 0.2 : 0.5 }
    private var visible: [Int] { changes.indices.filter { changes[$0].spot?.isVisible ?? false } }
    private var pin: CGFloat { typeSize.isAccessibilitySize ? 36 : 30 }

    var body: some View {
        Color.clear
            .aspectRatio(ratio, contentMode: .fit)
            .frame(maxWidth: .infinity)
            .overlay {
                GeometryReader { geo in
                    Image(uiImage: image).resizable()
                        .frame(width: filled(geo.size).width, height: filled(geo.size).height)
                        .position(x: geo.size.width / 2, y: geo.size.height * 0.5 + (filled(geo.size).height - geo.size.height) * (0.5 - anchor))
                        .allowsHitTesting(false)
                        .accessibilityLabel([T("result.photo"), tag ?? ""].filter { !$0.isEmpty }.joined(separator: ", "))
                    marks(in: geo.size)
                }
            }
            .overlay(alignment: .bottomLeading) {
                if let tag { FotoSchild(text: tag).padding(12) }
            }
            .clipped()
    }

    /// Größe des ganzen Bildes, wenn es den Rahmen füllt.
    private func filled(_ frame: CGSize) -> CGSize {
        let scale = max(frame.width / max(image.size.width, 1), frame.height / max(image.size.height, 1))
        return CGSize(width: image.size.width * scale, height: image.size.height * scale)
    }

    private func marks(in frame: CGSize) -> some View {
        let shown = visible
        let raw = shown.map { SpotMap.position(changes[$0].spot ?? PhotoSpot(x: 50, y: 50), image: image.size, frame: frame, anchor: anchor) }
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
    /// 12 pt, wenn mehrere Schilder auf einem Bild liegen.
    var isSmall = false

    var body: some View {
        Text(text)
            .font(isSmall ? .custom(Grundriss.strongFont, size: 12, relativeTo: .caption) : Grundriss.smallStrong)
            .foregroundStyle(Color(hex: Grundriss.inkHex))
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .padding(.horizontal, isSmall ? 8 : 10)
            .padding(.vertical, isSmall ? 4 : 5)
            .background(Capsule().fill(Color.white.opacity(0.94)))
            .dynamicTypeSize(...DynamicTypeSize.xxLarge)
            .allowsHitTesting(false)
    }
}

/// Die Strecke: ein Feld je Schritt, breit nach Kosten; die volle Breite ist das Budget, der graue Rest bleibt übrig.
/// Dieselben Nummern wie im Foto. Darunter, was bezahlt, geplant und übrig ist.
struct Budgetstrecke: View {
    let changes: [InteriorProposal.Change]
    /// Budget in Euro, 0 = frei.
    var budget: Int = 0
    var done: Set<Int> = []
    var selected: Int?
    /// Schmal und ohne Nummern, für Listen und Karten.
    var isSlim = false
    var onSelect: ((Int) -> Void)?
    @Environment(\.dynamicTypeSize) private var typeSize

    private var isLarge: Bool { typeSize.isAccessibilitySize }
    private var height: CGFloat { isSlim ? (isLarge ? 20 : 12) : (isLarge ? 44 : 32) }
    private var stand: BudgetStand { BudgetStand(changes: changes, done: done, budget: budget) }

    var body: some View {
        if !changes.isEmpty {
            VStack(alignment: .leading, spacing: 8) {
                GeometryReader { geo in band(geo.size.width) }.frame(height: height)
                if !isSlim { figures }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(T("plan.progress", done.count, changes.count))
            .accessibilityValue(stand.spoken)
        }
    }

    private func band(_ total: CGFloat) -> some View {
        let minimum: CGFloat = isSlim ? 14 : (isLarge ? 44 : 26)
        let layout = BandLayout(changes.map(BandLayout.value), budget: budget, total: total, minimum: minimum)
        return HStack(spacing: 3) {
            ForEach(changes.indices, id: \.self) { index in
                field(index).frame(width: layout.widths[index])
            }
            if layout.rest > 0 {
                RoundedRectangle(cornerRadius: radius, style: .continuous).fill(Grundriss.free).frame(width: layout.rest)
            }
        }
        .overlay(alignment: .leading) {
            if let mark = layout.budgetMark {
                Rectangle().fill(Grundriss.warn).frame(width: 2, height: height + 8).offset(x: mark - 1)
            }
        }
    }

    private var radius: CGFloat { isSlim ? 4 : 7 }

    private func field(_ index: Int) -> some View {
        let isDone = done.contains(index)
        let isSelected = selected == index
        let shape = RoundedRectangle(cornerRadius: radius, style: .continuous)
        return shape.fill(isDone ? Grundriss.accentFill : Grundriss.tint)
            .overlay(shape.strokeBorder(isSelected && !isDone ? Grundriss.accent : Color.clear, lineWidth: isSlim ? 1.5 : 2))
            .overlay {
                if !isSlim {
                    if isDone {
                        Image(systemName: "checkmark").font(.system(size: isLarge ? 18 : 13, weight: .bold)).foregroundStyle(Grundriss.onAccent)
                    } else {
                        Text("\(index + 1)").font(.custom(Grundriss.strongFont, fixedSize: isLarge ? 22 : 14)).foregroundStyle(Grundriss.accent)
                    }
                }
            }
            .contentShape(Rectangle().inset(by: isSlim ? 0 : -6))
            .onTapGesture { onSelect?(index) }
            .allowsHitTesting(onSelect != nil)
    }

    // MARK: Angaben

    private struct Figure: Identifiable {
        let id: Int
        let amount: String
        let word: String
        var color: Color = Grundriss.ink
    }

    private var list: [Figure] {
        let stand = stand
        var result: [Figure] = []
        if let paid = stand.paidText { result.append(Figure(id: 0, amount: paid, word: T("money.paid"), color: Grundriss.accent)) }
        if let open = stand.openText { result.append(Figure(id: 1, amount: open, word: T("money.planned"))) }
        if let left = stand.leftText { result.append(Figure(id: 2, amount: left, word: T("money.left"))) }
        if let over = stand.overText { result.append(Figure(id: 3, amount: over, word: T("money.over"), color: Grundriss.warn)) }
        return result
    }

    private var figures: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .top, spacing: 12) {
                ForEach(list) { item in
                    if item.id >= 2 { Spacer(minLength: 0) }
                    column(item)
                }
            }
            VStack(alignment: .leading, spacing: 4) {
                ForEach(list) { item in line(item) }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func column(_ item: Figure) -> some View {
        let isRight = item.id >= 2
        return VStack(alignment: isRight ? .trailing : .leading, spacing: 0) {
            Text(item.amount).font(Grundriss.noteStrong).foregroundStyle(item.color)
            Text(item.word).font(Grundriss.small).foregroundStyle(Grundriss.mute)
        }
        .fixedSize()
        // „geplant“ beginnt immer an derselben Stelle.
        .frame(minWidth: item.id == 0 ? 74 : nil, alignment: isRight ? .trailing : .leading)
    }

    private func line(_ item: Figure) -> some View {
        (Text(item.amount).font(Grundriss.noteStrong).foregroundColor(item.color)
            + Text(" " + item.word).font(Grundriss.note).foregroundColor(Grundriss.mute))
            .fixedSize(horizontal: false, vertical: true)
    }
}

/// Ausschnitt aus dem eigenen Foto: zeigt in Listen, wo im Zimmer der Schritt passiert.
struct StellenBild: View {
    let image: UIImage?
    let spot: PhotoSpot?
    let number: Int
    var isDone = false
    var side: CGFloat = 56

    var body: some View {
        if let image, let spot, spot.isVisible {
            let area = SpotMap.crop(around: spot, image: image.size)
            let scale = side / max(area.width, 1)
            let shape = RoundedRectangle(cornerRadius: 14, style: .continuous)
            Image(uiImage: image).resizable()
                .frame(width: image.size.width * scale, height: image.size.height * scale)
                .offset(x: -area.minX * scale, y: -area.minY * scale)
                .frame(width: side, height: side, alignment: .topLeading)
                .clipShape(shape)
                .overlay(alignment: .bottomTrailing) { SchrittMarke(number: number, isDone: isDone, size: 20).padding(4) }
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
        if let image = room.stageImage {
            RaumFoto(image: image, changes: room.proposal?.changes ?? [], done: room.done, selected: selected,
                     tag: tag, minRatio: minRatio, onSelect: onSelect)
        } else if let after = room.afterImage {
            RaumFoto(image: after, tag: T("room.after.label"), minRatio: minRatio)
        } else {
            LeererSucher()
        }
    }

    /// Sagt, warum das Bild anders aussieht als das Zimmer heute.
    private var tag: String? {
        if room.isExample { return T("ideas.example.label") }
        let isOld = room.currentPhoto == nil && !room.done.isEmpty
        if room.previewPhoto != nil { return isOld ? T("photo.before.colour") : T("paint.tag") }
        return isOld ? T("photo.before") : nil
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

/// Beispielzimmer mit allen Schritten und Kosten (Begrüßung und erster Start), immer als Beispiel beschriftet.
struct BeispielZimmer: View {
    /// Im Einstieg steht das Bild als Karte, auf der leeren Startseite randlos.
    var isCard = true
    static let budget = 800

    var body: some View {
        if let image = UIImage(named: "DemoBefore") {
            let changes = DemoProposal.proposal?.changes ?? []
            VStack(spacing: 16) {
                RaumFoto(image: image, changes: changes, tag: T("ideas.example.label"), minRatio: isCard ? 0.92 : 1.4)
                    .clipShape(RoundedRectangle(cornerRadius: isCard ? Grundriss.radius : 0, style: .continuous))
                Budgetstrecke(changes: changes, budget: Self.budget)
                    .padding(.horizontal, isCard ? 0 : Grundriss.gutter)
            }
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
        return [room.name, steps == 0 ? "" : stepsText(steps)].filter { !$0.isEmpty }.joined(separator: ", ")
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            VStack(alignment: .leading, spacing: 2) {
                Text(T("done.title"))
                    .font(Grundriss.finale)
                    .tracking(-1.4)
                    .minimumScaleFactor(0.6)
                    .lineLimit(1)
                    .accessibilityAddTraits(.isHeader)
                Text(facts).font(Grundriss.body).foregroundStyle(Grundriss.mute).fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, Grundriss.gutter)
            if let before = room.photoImage, let after = room.afterImage {
                // Links das alte, rechts das neue Bild; der Griff steht so, dass vom neuen das meiste zu sehen ist.
                Vorhang(before: before, after: after, height: 360, share: 0.36)
            } else if let after = room.afterImage {
                RaumFoto(image: after)
            }
            Budgetstrecke(changes: room.proposal?.changes ?? [], budget: room.budget, done: room.done)
                .padding(.horizontal, Grundriss.gutter)
            if let before = room.photoImage, let after = room.afterImage {
                Button(T("done.share")) {
                    shared = SharedImage(image: BeforeAfterImage.make(before: before, after: after))
                }
                .buttonStyle(.grundriss)
                .padding(.horizontal, Grundriss.gutter)
            }
        }
        .sheet(item: $shared) { ShareSheet(items: [$0.image]) }
    }
}

/// „5 Schritte“, „1 Schritt“.
func stepsText(_ count: Int) -> String { count == 1 ? T("done.steps.one") : T("done.steps", count) }

/// „noch 3 Schritte“, „noch 1 Schritt“.
func stepsLeftText(_ count: Int) -> String { count == 1 ? T("plan.left.one") : T("plan.left", count) }
