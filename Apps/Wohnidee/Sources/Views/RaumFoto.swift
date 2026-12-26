import SwiftUI
import UIKit
import SwiftData
import PhotoCore

/// Nummer eines Schritts in Listen: grau „kommt noch“, schwarz „jetzt dran“ oder gewählt, blau mit Haken „erledigt“.
/// Dieselbe Nummer steht im Foto und in der Strecke.
struct NummerKreis: View {
    let number: Int
    var isDone = false
    var isNow = false
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let side: CGFloat = typeSize.isAccessibilitySize ? 44 : 26
        ZStack {
            Circle().fill(isDone ? Grundriss.done : (isNow ? Grundriss.ink : Grundriss.later))
            if isDone {
                Image(systemName: "checkmark").font(.system(size: side * 0.46, weight: .bold)).foregroundStyle(Grundriss.onDone)
            } else {
                Text("\(number)").font(.custom(Grundriss.strongFont, fixedSize: side * 0.54))
                    .foregroundStyle(isNow ? Grundriss.onInk : Grundriss.ink)
            }
        }
        .frame(width: side, height: side)
    }
}

/// Scheibe eines Schritts auf dem Foto.
struct SchrittMarke: View {
    let number: Int
    var isDone = false
    var isNow = false
    /// Allein auf dem Foto: Die Farbe darf wie in der Strecke mit dem Aussehen wechseln, im Dunkeln also hell sein.
    var isAlone = false
    var size: CGFloat = 28

    var body: some View {
        ZStack {
            Circle().fill(SchrittMarke.fill(isDone: isDone, isNow: isNow, isAlone: isAlone))
            if isDone {
                Image(systemName: "checkmark").font(.system(size: size * 0.42, weight: .bold)).foregroundStyle(Grundriss.onDone)
            } else {
                Text("\(number)").font(.custom(Grundriss.strongFont, fixedSize: size * 0.5))
                    .foregroundStyle(isNow ? (isAlone ? Grundriss.onInk : Color.white) : Color(hex: Grundriss.inkHex))
            }
        }
        .frame(width: size, height: size)
        .shadow(color: .black.opacity(0.22), radius: 4, y: 1)
    }

    /// Neben anderen Nummern immer dieselben Farben: Im Dunkeln wäre „jetzt dran“ sonst weiß wie die übrigen.
    static func fill(isDone: Bool, isNow: Bool, isAlone: Bool = false) -> Color {
        if isDone { return Grundriss.done }
        guard isNow else { return Color.white }
        return isAlone ? Grundriss.ink : Color(hex: Grundriss.inkHex)
    }
}

/// Schritte auf einem Foto: ein Punkt genau an der Stelle, ein Strich und die Scheibe mit der Nummer daneben.
/// Ist ein Schritt gewählt, hat nur er eine Nummer, dafür groß; die anderen sind Punkte, die man antippen kann.
/// Mit `numbersAll` behalten alle ihre Nummer, die gewählte ist etwas größer: dort, wo darunter die Liste mit denselben Nummern steht.
struct FotoMarken: View {
    let changes: [InteriorProposal.Change]
    var done: Set<Int> = []
    var selected: Int?
    /// Auch die Punkte der anderen Schritte fallen weg.
    var showsOnlySelected = false
    /// Auch mit gewähltem Schritt behält jeder seine Nummer.
    var numbersAll = false
    let image: CGSize
    let frame: CGSize
    var anchor = SpotMap.center
    /// Hier liegen Uhr oder Knöpfe.
    var blocked: [CGRect] = []
    var onSelect: ((Int) -> Void)?
    @Environment(\.dynamicTypeSize) private var typeSize

    /// Eine Nummer allein: groß, und die übrigen Schritte höchstens als Punkte.
    private var isSingle: Bool {
        if showsOnlySelected { return true }
        guard !numbersAll, let selected, changes.indices.contains(selected) else { return false }
        return changes[selected].spot?.isVisible ?? false
    }
    private var size: CGFloat {
        if isSingle { return typeSize.isAccessibilitySize ? 56 : 46 }
        return typeSize.isAccessibilitySize ? 36 : 28
    }
    /// Abstand der Scheibe von ihrer Stelle. Allein steht sie weiter weg, damit das Möbel darunter frei bleibt.
    private var reach: CGFloat { size / 2 + (isSingle ? 48 : 18) }

    /// Zwischen den anderen Nummern ist die gewählte etwas größer.
    private func side(_ index: Int) -> CGFloat { !isSingle && selected == index ? size + 8 : size }

    private struct Place {
        let index: Int
        let point: CGPoint
        let disc: CGPoint
    }

    private struct Dot {
        let index: Int
        let point: CGPoint
    }

    /// Die nicht gewählten Schritte, wenn einer gewählt ist.
    private var dots: [Dot] {
        guard isSingle, !showsOnlySelected else { return [] }
        return changes.indices.compactMap { index -> Dot? in
            guard index != selected, let spot = changes[index].spot, spot.isVisible else { return nil }
            let point = SpotMap.position(spot, image: image, frame: frame, anchor: anchor)
            return CGRect(origin: .zero, size: frame).contains(point) ? Dot(index: index, point: point) : nil
        }
    }

    private func places(_ dots: [Dot]) -> [Place] {
        let shown = changes.indices.filter { index in
            (changes[index].spot?.isVisible ?? false) && (!isSingle || index == selected)
        }
        let points = shown.map { SpotMap.position(changes[$0].spot ?? PhotoSpot(x: 50, y: 50), image: image, frame: frame, anchor: anchor) }
        // Liegt die Stelle außerhalb des Ausschnitts, zeigte die Marke auf nichts: Dann steht der Schritt nur in Strecke und Liste.
        let seen = shown.indices.filter { CGRect(origin: .zero, size: frame).contains(points[$0]) }
        let wanted = SpotMap.discs(for: seen.map { points[$0] }, reach: reach, radius: size / 2, frame: frame,
                                   blocked: blocked + dots.map { CGRect(x: $0.point.x - 11, y: $0.point.y - 11, width: 22, height: 22) },
                                   isBeside: isSingle)
        let discs = SpotMap.spread(wanted, distance: size * 1.2, frame: frame, inset: size * 0.6)
        return seen.indices.map { Place(index: shown[seen[$0]], point: points[seen[$0]], disc: discs[$0]) }
    }

    var body: some View {
        let dots = self.dots
        let places = self.places(dots)
        ZStack {
            ForEach(dots, id: \.index) { item in
                dot(item.index).position(item.point)
            }
            ForEach(places, id: \.index) { place in
                line(place)
            }
            ForEach(places, id: \.index) { place in
                disc(place.index).position(place.disc)
            }
        }
        .frame(width: frame.width, height: frame.height)
    }

    private func line(_ place: Place) -> some View {
        let isNow = selected == place.index
        let color = SchrittMarke.fill(isDone: done.contains(place.index), isNow: isNow, isAlone: isSingle)
        let dot: CGFloat = isSingle ? 12 : 8
        return ZStack {
            Path { path in
                path.move(to: place.point)
                path.addLine(to: place.disc)
            }
            .stroke(color, lineWidth: isSingle ? 3 : 2)
            .shadow(color: .black.opacity(0.3), radius: 1.5)
            Circle().fill(Color.white)
                .overlay(Circle().strokeBorder(Color(hex: Grundriss.inkHex), lineWidth: isSingle ? 3 : 1))
                .frame(width: dot, height: dot)
                .position(place.point)
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private func disc(_ index: Int) -> some View {
        button(index, SchrittMarke(number: index + 1, isDone: done.contains(index), isNow: selected == index, isAlone: isSingle, size: side(index)))
    }

    /// Weiß mit dunklem Rand, erledigt blau mit weißem Rand.
    private func dot(_ index: Int) -> some View {
        let isDone = done.contains(index)
        return button(index, Circle().fill(isDone ? Grundriss.done : Color.white)
            .overlay(Circle().strokeBorder(isDone ? Color.white : Color(hex: Grundriss.inkHex), lineWidth: 2))
            .frame(width: 14, height: 14)
            .shadow(color: .black.opacity(0.3), radius: 1.5))
    }

    @ViewBuilder private func button<Face: View>(_ index: Int, _ face: Face) -> some View {
        if let onSelect {
            Button { onSelect(index) } label: {
                face.frame(minWidth: PremiumMetrics.tapTarget, minHeight: PremiumMetrics.tapTarget).contentShape(Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("\(index + 1), \(changes[index].title)")
            .accessibilityAddTraits(selected == index ? .isSelected : [])
        } else {
            face.accessibilityHidden(true)
        }
    }
}

/// Der Held der App: das eigene Zimmer, darin an der richtigen Stelle die Schritte.
struct RaumFoto: View {
    /// `all`: ein gewählter Schritt trägt die Nummer, die übrigen sind Punkte. `numbered`: Jeder behält seine Nummer.
    enum Marks { case none, selected, all, numbered }

    let image: UIImage
    var changes: [InteriorProposal.Change] = []
    var done: Set<Int> = []
    var selected: Int?
    var marks: Marks = .all
    /// Was das Bild zeigt, wenn es nicht einfach das eigene Foto ist, z. B. „Farbprobe“ oder „Beispiel“.
    var tag: String?
    var height: CGFloat = 270
    /// Das Foto reicht bis unter die Uhr: Schleier oben, und die Nummern weichen Uhr und Knöpfen aus.
    var isUnderClock = false
    /// Höhe oben, in der auf einem Blatt Knöpfe über dem Foto liegen: Die Nummer weicht ihnen aus.
    var topBlocked: CGFloat = 0
    /// Dinge im Bild, die keine Nummer verdecken soll, in Anteilen von Breite und Höhe des Bildes.
    var keepsFree: [CGRect] = []
    var onSelect: ((Int) -> Void)?

    var body: some View {
        GeometryReader { geo in
            let spot = marks != .none ? selected.flatMap { changes.indices.contains($0) ? changes[$0].spot : nil } : nil
            let anchor = SpotMap.anchor(showing: spot, image: image.size, frame: geo.size, inset: 44)
            let area = SpotMap.fill(image.size, geo.size, anchor)
            ZStack(alignment: .topLeading) {
                Image(uiImage: image).resizable()
                    .frame(width: area.width, height: area.height)
                    .offset(x: area.minX, y: area.minY)
                    .allowsHitTesting(false)
                    .accessibilityLabel([T("result.photo"), tag ?? ""].filter { !$0.isEmpty }.joined(separator: ", "))
                if marks != .none {
                    FotoMarken(changes: changes, done: done, selected: selected, showsOnlySelected: marks == .selected, numbersAll: marks == .numbered,
                               image: image.size, frame: geo.size, anchor: anchor,
                               blocked: blocked(geo.size) + things(area), onSelect: onSelect)
                }
            }
            .frame(width: geo.size.width, height: geo.size.height, alignment: .topLeading)
            .clipped()
        }
        .frame(height: height)
        .overlay(alignment: .top) { if isUnderClock { UhrSchleier() } }
        .overlay(alignment: .bottomLeading) {
            if let tag { FotoSchild(text: tag).padding(.horizontal, Grundriss.gutter).padding(.bottom, 14) }
        }
    }

    private func things(_ area: CGRect) -> [CGRect] {
        keepsFree.map {
            CGRect(x: area.minX + area.width * $0.minX, y: area.minY + area.height * $0.minY, width: area.width * $0.width, height: area.height * $0.height)
        }
    }

    private func blocked(_ size: CGSize) -> [CGRect] {
        // Unten links liegt das Schild.
        let sign = tag == nil ? [] : [CGRect(x: 0, y: size.height - 46, width: size.width * 0.66, height: 46)]
        if isUnderClock { return RaumFoto.controls(size.width, isWide: marks == .selected) + sign }
        return topBlocked > 0 ? [CGRect(x: 0, y: 0, width: size.width, height: topBlocked)] + sign : sign
    }

    /// Uhrzeile und die beiden runden Knöpfe darunter; `isWide`: dort liegt der Name des Raums über die Breite.
    static func controls(_ width: CGFloat, isWide: Bool = false) -> [CGRect] {
        if isWide { return [CGRect(x: 0, y: 0, width: width, height: 112)] }
        return [CGRect(x: 0, y: 0, width: width, height: 58), CGRect(x: 0, y: 58, width: 72, height: 54), CGRect(x: width - 72, y: 58, width: 72, height: 54)]
    }
}

/// Kleines Schild auf einem Bild.
struct FotoSchild: View {
    let text: String

    var body: some View {
        Text(text)
            .font(Grundriss.smallStrong)
            .foregroundStyle(Color(hex: Grundriss.inkHex))
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(Capsule().fill(Color.white.opacity(0.94)))
            .dynamicTypeSize(...DynamicTypeSize.xxLarge)
            .allowsHitTesting(false)
    }
}

/// Die Strecke, randlos unter dem Foto: ein Feld je Schritt, breit nach Kosten; die volle Breite ist das Budget, das helle Ende
/// bleibt übrig. Dieselben Nummern wie im Foto.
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
    private var height: CGFloat { isSlim ? 18 : (isLarge ? 46 : 34) }
    private var stand: BudgetStand { BudgetStand(changes: changes, done: done, budget: budget) }

    var body: some View {
        if !changes.isEmpty {
            if onSelect == nil { strip } else { strip.accessibilityAdjustableAction { step($0) } }
        }
    }

    private var strip: some View {
        GeometryReader { geo in band(geo.size.width) }
            .frame(height: height)
            .padding(.top, 2)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(T("plan.progress", done.count, changes.count))
            .accessibilityValue(value)
    }

    /// Mit Auswahl nennt VoiceOver zuerst den gewählten Schritt.
    private var value: String {
        guard onSelect != nil, let selected, changes.indices.contains(selected) else { return stand.spoken }
        return [T("start.step", selected + 1, changes.count), changes[selected].title, stand.spoken].joined(separator: ", ")
    }

    private func step(_ direction: AccessibilityAdjustmentDirection) {
        guard let onSelect else { return }
        let now = selected ?? 0
        switch direction {
        case .increment: onSelect(min(now + 1, changes.count - 1))
        case .decrement: onSelect(max(now - 1, 0))
        @unknown default: break
        }
    }

    private func band(_ total: CGFloat) -> some View {
        let minimum: CGFloat = isSlim ? 14 : (isLarge ? 42 : 26)
        let layout = BandLayout(changes.map(BandLayout.value), budget: budget, total: total, minimum: minimum)
        return HStack(spacing: 2) {
            ForEach(changes.indices, id: \.self) { index in
                field(index).frame(width: layout.widths[index])
            }
            if layout.rest > 0 { Rectangle().fill(Grundriss.card).frame(width: layout.rest) }
        }
        .overlay(alignment: .leading) {
            if let mark = layout.budgetMark {
                Rectangle().fill(Grundriss.warn).frame(width: 3).offset(x: min(max(mark - 1.5, 0), total - 3))
            }
        }
    }

    private func field(_ index: Int) -> some View {
        let isDone = done.contains(index)
        let isNow = selected == index
        return Rectangle().fill(isDone ? Grundriss.done : (isNow ? Grundriss.ink : Grundriss.later))
            .overlay {
                // Ein erledigter Schritt, der gerade angesehen wird, bekommt einen Rahmen.
                if isDone, isNow, !isSlim { Rectangle().inset(by: 3).stroke(Grundriss.onDone, lineWidth: 2) }
            }
            .overlay {
                if !isSlim {
                    if isDone {
                        Image(systemName: "checkmark").font(.system(size: isLarge ? 18 : 13, weight: .bold)).foregroundStyle(Grundriss.onDone)
                    } else {
                        Text("\(index + 1)").font(.custom(Grundriss.strongFont, fixedSize: isLarge ? 22 : 15))
                            .foregroundStyle(isNow ? Grundriss.onInk : Grundriss.ink)
                    }
                }
            }
            .contentShape(Rectangle().inset(by: isSlim ? 0 : -5))
            .onTapGesture { onSelect?(index) }
            .allowsHitTesting(onSelect != nil)
    }
}

/// Zeile unter der Strecke: links was bezahlt ist, rechts was sicher übrig bleibt. Bei sehr großer Schrift untereinander.
struct BudgetZeile: View {
    let stand: BudgetStand
    /// Nur, was bezahlt ist; der Rest steht als helles Ende in der Strecke. Über dem Budget steht es immer da.
    var isShort = false
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let isLarge = typeSize.isAccessibilitySize
        VStack(alignment: .leading, spacing: 2) {
            if stand.budget > 0 || stand.paid > 0 || stand.restLine != nil {
                ViewThatFits(in: .horizontal) {
                    if !isLarge { HStack(alignment: .firstTextBaseline, spacing: 12) { paid.lineLimit(1); Spacer(minLength: 0); rest.lineLimit(1) } }
                    VStack(alignment: .leading, spacing: 2) { paid; rest }
                }
            }
        }
        .font(isLarge ? Grundriss.small : Grundriss.note)
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityHidden(true)
    }

    @ViewBuilder private var paid: some View {
        if stand.budget > 0 || stand.paid > 0 { Text(stand.paidLine).foregroundStyle(Grundriss.ink) }
    }

    @ViewBuilder private var rest: some View {
        if !isShort || stand.isOver || stand.budget == 0, let line = stand.restLine { Text(line).foregroundStyle(stand.isOver ? Grundriss.warn : Grundriss.mute) }
    }
}

/// Die Strecke mit ihrer Zeile auf einem Blatt: Sie rechnet schon beim Tippen mit, was der Betrag für das Budget bedeutet.
struct BudgetVorschau: View {
    let changes: [InteriorProposal.Change]
    let budget: Int
    let done: Set<Int>
    var selected: Int?
    /// Von Rand zu Rand; sonst in der Flucht des Inhalts mit runden Ecken.
    var isWide = false

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Budgetstrecke(changes: changes, budget: budget, done: done, selected: selected)
                .clipShape(RoundedRectangle(cornerRadius: isWide ? 0 : 8, style: .continuous))
            BudgetZeile(stand: BudgetStand(changes: changes, done: done, budget: budget))
                .padding(.horizontal, isWide ? Grundriss.gutter : 0)
        }
    }
}

/// Bild eines Raums mit seinen Schritten. Ohne Foto ein leerer Sucher statt eines fremden Zimmers.
struct RoomHero: View {
    let room: SavedRoom
    var selected: Int?
    var marks: RaumFoto.Marks = .all
    var height: CGFloat = 270
    var isUnderClock = false
    /// In der Liste steht der Stand in Worten darunter.
    var showsTag = true
    var topBlocked: CGFloat = 0
    var onSelect: ((Int) -> Void)?

    var body: some View {
        if let image = room.stageImage {
            RaumFoto(image: image, changes: room.proposal?.changes ?? [], done: room.done, selected: selected, marks: marks,
                     tag: showsTag ? tag : nil, height: height, isUnderClock: isUnderClock, topBlocked: topBlocked, onSelect: onSelect)
        } else if let after = room.afterImage {
            RaumFoto(image: after, marks: .none, tag: T("room.after.label"), height: height, isUnderClock: isUnderClock)
        } else {
            LeererSucher(height: height, isUnderClock: isUnderClock)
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
    var height: CGFloat = 210
    var isUnderClock = false

    var body: some View {
        Grundriss.card
            .frame(maxWidth: .infinity)
            .frame(height: height)
            .overlay {
                SucherEcken().stroke(Grundriss.mute, style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round))
                    .padding(28)
                    .padding(.top, isUnderClock ? 92 : 0)
            }
            .overlay {
                Text(T("room.nophoto"))
                    .font(Grundriss.strong)
                    .foregroundStyle(Grundriss.mute)
                    .multilineTextAlignment(.center)
                    .minimumScaleFactor(0.6)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                    .padding(44)
                    .padding(.top, isUnderClock ? 92 : 0)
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

/// Der schönste Moment: Raum fertig, das eigene Vorher und Nachher.
struct GeschafftBild: View {
    let room: SavedRoom
    var height: CGFloat = 360
    var isUnderClock = false

    var body: some View {
        VStack(spacing: 0) {
            if let before = room.photoImage, let after = room.afterImage {
                // Links das alte, rechts das neue Bild; der Griff steht so, dass vom neuen das meiste zu sehen ist.
                Vorhang(before: before, after: after, height: height, share: 0.4, isUnderClock: isUnderClock)
            } else if let after = room.afterImage {
                RaumFoto(image: after, marks: .none, height: height, isUnderClock: isUnderClock)
            }
            Budgetstrecke(changes: room.proposal?.changes ?? [], budget: room.budget, done: room.done)
        }
    }
}

/// „Geschafft.“ und darunter, was der Raum gekostet hat.
struct GeschafftText: View {
    let room: SavedRoom
    /// Öffnet den Raum; ohne Ziel steht kein Pfeil da.
    var onOpen: (() -> Void)?

    private var facts: String {
        let stand = room.budgetStand
        var parts: [String] = []
        if stand.paid > 0 { parts.append(T("money.paid.sum", stand.paid.euro)) }
        if let rest = stand.restLine { parts.append(rest) }
        if parts.isEmpty, room.stepCount > 0 { parts.append(stepsText(room.stepCount)) }
        return parts.joined(separator: ", ")
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(T("done.title"))
                .font(Grundriss.finale)
                .tracking(-1.4)
                .minimumScaleFactor(0.6)
                .lineLimit(1)
                .accessibilityAddTraits(.isHeader)
            if let onOpen {
                Button(action: onOpen) { line(hasArrow: true) }
                    .buttonStyle(.plain)
                    .accessibilityHint(T("ideas.open"))
                    .accessibilityIdentifier("ideas.active")
            } else {
                line(hasArrow: false)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func line(hasArrow: Bool) -> some View {
        HStack(spacing: 8) {
            (Text(room.name).foregroundColor(Grundriss.ink) + Text(facts.isEmpty ? "" : ", " + facts).foregroundColor(Grundriss.mute))
                .font(Grundriss.body)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
            if hasArrow {
                Image(systemName: "chevron.right").font(.system(size: 13, weight: .semibold)).accessibilityHidden(true)
            }
        }
        .frame(minHeight: PremiumMetrics.tapTarget)
        .contentShape(Rectangle())
    }
}

/// Teilt das Vorher und Nachher als ein Bild. Ohne beide Fotos gibt es nichts zu teilen.
struct VorherNachherTeilen: View {
    let room: SavedRoom
    @State private var shared: SharedImage?

    private struct SharedImage: Identifiable {
        let id = UUID()
        let image: UIImage
    }

    var body: some View {
        if let before = room.photoImage, let after = room.afterImage {
            Button(T("done.share")) { shared = SharedImage(image: BeforeAfterImage.make(before: before, after: after)) }
                .buttonStyle(.grundriss)
                .sheet(item: $shared) { ShareSheet(items: [$0.image]) }
        }
    }
}

/// „5 Schritte“, „1 Schritt“.
func stepsText(_ count: Int) -> String { count == 1 ? T("done.steps.one") : T("done.steps", count) }

/// Überschrift eines Vorschlags. Der Stil steht nur da, wenn einer gewählt war; die Schritte führen dorthin, das Bild zeigt ihn nicht.
func proposalTitle(steps: Int, style: Style?) -> String {
    guard let style else { return steps == 1 ? T("result.steps.room.one") : T("result.steps.room", steps) }
    return steps == 1 ? T("result.steps.to.one", style.title) : T("result.steps.to", steps, style.title)
}
