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

/// Scheibe eines Schritts auf dem Foto, in denselben Farben wie sein Feld in der Strecke: weiß mit dunklem Rand „kommt noch“, schwarz mit
/// weißem Rand „jetzt dran“ oder gewählt, blau mit Haken „erledigt“. Im Dunkeln sind Schwarz und Weiß wie in der Strecke vertauscht.
struct SchrittMarke: View {
    let number: Int
    var isDone = false
    var isNow = false
    var size: CGFloat = 28

    private var isOpen: Bool { !isDone && !isNow }
    private var rim: Color {
        if isOpen { return Grundriss.ink }
        return isDone ? Grundriss.onDone : Grundriss.onInk
    }
    private var fill: Color {
        if isDone { return Grundriss.done }
        return isNow ? Grundriss.ink : Grundriss.mark
    }

    var body: some View {
        ZStack {
            Circle().fill(fill)
            Circle().strokeBorder(rim, lineWidth: 2)
            if isDone {
                Image(systemName: "checkmark").font(.system(size: size * 0.42, weight: .bold)).foregroundStyle(Grundriss.onDone)
            } else {
                Text("\(number)").font(.custom(Grundriss.strongFont, fixedSize: size * 0.5))
                    .foregroundStyle(isNow ? Grundriss.onInk : Grundriss.ink)
            }
        }
        .frame(width: size, height: size)
        .shadow(color: .black.opacity(0.22), radius: 4, y: 1)
    }
}

/// Nummer in einem Schild auf dem Foto: flach und grau wie in Strecke und Liste.
struct SchildNummer: View {
    let number: Int

    var body: some View {
        Text("\(number)").font(.custom(Grundriss.strongFont, fixedSize: 13))
            .frame(width: 24, height: 24)
            .background(Circle().fill(Color(hex: 0xDFE2E9)))
    }
}

/// Punkt genau an der Stelle eines Schritts: weiß mit dunklem Ring, auf jedem Foto gleich.
struct StellenPunkt: View {
    static let size: CGFloat = 11

    var body: some View {
        Circle().fill(Color.white)
            .overlay(Circle().strokeBorder(Color(hex: Grundriss.inkHex), lineWidth: 2.5))
            .frame(width: Self.size, height: Self.size)
            .shadow(color: .black.opacity(0.3), radius: 1.5)
    }
}

/// Strich von der Stelle zu ihrer Scheibe oder ihrem Schild: dunkel mit weißem Saum, damit er auf hellen und dunklen Fotos zu sehen ist.
struct StellenStrich: View {
    let from: CGPoint
    let to: CGPoint

    private var path: Path {
        Path { path in
            path.move(to: from)
            path.addLine(to: to)
        }
    }

    var body: some View {
        ZStack {
            path.stroke(Color.white, lineWidth: 4)
            path.stroke(Color(hex: Grundriss.inkHex), lineWidth: 2)
        }
    }
}

/// Schritte auf einem Foto: ein Punkt genau an der Stelle, ein kurzer senkrechter Strich und die Scheibe mit der Nummer.
/// Jeder Schritt behält seine Nummer, dieselbe wie in Strecke und Liste; die gewählte ist etwas größer.
struct FotoMarken: View {
    let changes: [InteriorProposal.Change]
    var done: Set<Int> = []
    var selected: Int?
    /// Nur der gewählte Schritt; die übrigen fallen weg.
    var showsOnlySelected = false
    /// Schritte ohne Nummer im Foto.
    var hidden: Set<Int> = []
    let image: CGSize
    let frame: CGSize
    var anchor = SpotMap.center
    /// Hier liegen Uhr oder Knöpfe.
    var blocked: [CGRect] = []
    var onSelect: ((Int) -> Void)?
    @Environment(\.dynamicTypeSize) private var typeSize

    /// So weit steht der Rand der Scheibe von ihrer Stelle weg.
    static let gap: CGFloat = 18
    /// Steht eine Nummer allein im Foto, dann weiter weg und zur Seite: Das Möbel darunter bleibt frei.
    static let wideGap: CGFloat = 48
    /// Um so viel ist die gewählte Scheibe größer.
    static let extra: CGFloat = 8

    private var size: CGFloat { typeSize.isAccessibilitySize ? 36 : 28 }

    private func side(_ index: Int) -> CGFloat { selected == index ? size + Self.extra : size }

    private struct Place {
        let index: Int
        let point: CGPoint
        let disc: CGPoint
    }

    private var places: [Place] {
        let shown = changes.indices.filter { index in
            (changes[index].spot?.isVisible ?? false) && !hidden.contains(index) && (!showsOnlySelected || index == selected)
        }
        let points: [CGPoint] = shown.map { SpotMap.position(changes[$0].spot ?? PhotoSpot(x: 50, y: 50), image: image, frame: frame, anchor: anchor) }
        // Liegt die Stelle außerhalb des Ausschnitts, zeigte die Marke auf nichts: Dann steht der Schritt nur in Strecke und Liste.
        let seen = shown.indices.filter { CGRect(origin: .zero, size: frame).contains(points[$0]) }
        let radius = (showsOnlySelected ? size + Self.extra : size) / 2
        let wanted = SpotMap.discs(for: seen.map { points[$0] }, reach: radius + (showsOnlySelected ? Self.wideGap : Self.gap), radius: radius,
                                   frame: frame, blocked: blocked, isBeside: showsOnlySelected)
        let discs = SpotMap.spread(wanted, distance: size * 1.3, frame: frame, inset: radius + 3)
        return seen.indices.map { Place(index: shown[seen[$0]], point: points[seen[$0]], disc: discs[$0]) }
    }

    var body: some View {
        let places = self.places
        ZStack {
            ForEach(places, id: \.index) { place in
                StellenStrich(from: place.point, to: place.disc)
                StellenPunkt().position(place.point)
            }
            .allowsHitTesting(false)
            .accessibilityHidden(true)
            ForEach(places, id: \.index) { place in
                disc(place.index).position(place.disc)
            }
        }
        .frame(width: frame.width, height: frame.height)
    }

    private func disc(_ index: Int) -> some View {
        button(index, SchrittMarke(number: index + 1, isDone: done.contains(index), isNow: selected == index, size: side(index)))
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
    /// `all`: Jeder Schritt hat seine Nummer. `selected`: nur der gewählte.
    /// `prices`: jeder Schritt als Schild mit Preis und Strich zu seiner Stelle (neue Gestaltung, Beispielzimmer vor dem ersten Foto).
    enum Marks { case none, selected, all, prices }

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
    /// Oben helles, ruhiges Bild: Die dunkle Uhr braucht dort keine Aufhellung. Im Dunkelmodus bleibt der Schleier.
    var isBrightAtTop = false
    /// Höhe oben, in der auf einem Blatt Knöpfe über dem Foto liegen: Die Nummer weicht ihnen aus.
    var topBlocked: CGFloat = 0
    /// Dinge im Bild, die keine Nummer verdecken soll, in Anteilen von Breite und Höhe des Bildes.
    var keepsFree: [CGRect] = []
    /// Möbel im Bild, denen die Preisschilder ausweichen, in denselben Anteilen. Nur im Beispielzimmer bekannt.
    var furniture: [CGRect] = []
    /// Fester Ausschnitt; sonst wählt ihn das Foto nach dem gewählten Schritt.
    var crop: CGPoint?
    var onSelect: ((Int) -> Void)?
    @Environment(\.uhrHoehe) private var clock

    var body: some View {
        GeometryReader { geo in
            let spot = marks != .none ? selected.flatMap { changes.indices.contains($0) ? changes[$0].spot : nil } : nil
            let usual: CGPoint = marks == .prices
                ? PreisAnordnung.anchor(spots: changes.compactMap(\.spot), selected: spot, image: image.size, frame: geo.size)
                : SpotMap.anchor(showing: spot, image: image.size, frame: geo.size, inset: 44)
            let anchor: CGPoint = crop ?? usual
            let area = SpotMap.fill(image.size, geo.size, anchor)
            ZStack(alignment: .topLeading) {
                Image(uiImage: image).resizable()
                    .frame(width: area.width, height: area.height)
                    .offset(x: area.minX, y: area.minY)
                    .allowsHitTesting(false)
                    .accessibilityLabel([T("result.photo"), tag ?? ""].filter { !$0.isEmpty }.joined(separator: ", "))
                // Der Schleier liegt unter den Nummern, sonst bleicht er sie aus.
                if isUnderClock { UhrSchleier(isOnlyForDark: isBrightAtTop).frame(width: geo.size.width) }
                if marks == .prices {
                    PreisMarken(changes: changes, done: done, selected: selected, image: image.size, frame: geo.size, anchor: anchor,
                                blocked: priceBlocked(geo.size) + things(keepsFree, area), furniture: things(furniture, area), onSelect: onSelect)
                } else if marks != .none {
                    FotoMarken(changes: changes, done: done, selected: selected, showsOnlySelected: marks == .selected,
                               image: image.size, frame: geo.size, anchor: anchor,
                               blocked: blocked(geo.size) + things(keepsFree, area), onSelect: onSelect)
                }
            }
            .frame(width: geo.size.width, height: geo.size.height, alignment: .topLeading)
            .clipped()
        }
        .frame(height: height)
        .overlay(alignment: .bottomLeading) {
            if let tag { FotoSchild(text: tag).padding(.horizontal, Grundriss.gutter).padding(.bottom, 14) }
        }
    }

    private func things(_ shares: [CGRect], _ area: CGRect) -> [CGRect] {
        shares.map {
            CGRect(x: area.minX + area.width * $0.minX, y: area.minY + area.height * $0.minY, width: area.width * $0.width, height: area.height * $0.height)
        }
    }

    /// Uhr, Name des Raums und das Schild unten links. Rechts neben dem Namen bleibt Platz.
    private func priceBlocked(_ size: CGSize) -> [CGRect] {
        let hours = CGRect(x: 0, y: 0, width: size.width, height: clock)
        let name = CGRect(x: 0, y: clock, width: size.width * 0.52, height: 54)
        let sign = tag == nil ? [] : [CGRect(x: 0, y: size.height - 46, width: size.width * 0.5, height: 46)]
        return (isUnderClock ? [hours, name] : []) + sign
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
    var lines = 1

    var body: some View {
        Text(text)
            .font(Grundriss.smallStrong)
            .foregroundStyle(Color(hex: Grundriss.inkHex))
            .lineLimit(lines)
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
    /// Etwas höher, neue Gestaltung des Beispielzimmers.
    var isTall = false
    /// Eigene Höhe, neue Gestaltung von „Start“.
    var tallness: CGFloat?
    /// Im Feld des gewählten Schritts steht sein Preis in dieser Größe statt der Nummer.
    var priceSize: CGFloat?
    var onSelect: ((Int) -> Void)?
    @Environment(\.dynamicTypeSize) private var typeSize

    private var isLarge: Bool { typeSize.isAccessibilitySize }
    private var height: CGFloat { tallness ?? (isSlim ? 18 : (isLarge ? 46 : (isTall ? 40 : 34))) }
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

    /// Breite der Felder; dieselbe Rechnung für die Strecke, die Linie aus dem Foto und den Platz für den Preis.
    static func layout(_ changes: [InteriorProposal.Change], budget: Int, total: CGFloat, isLarge: Bool, isSlim: Bool = false) -> BandLayout {
        let minimum: CGFloat = isSlim ? 14 : (isLarge ? 42 : 26)
        return BandLayout(changes.map(BandLayout.value), budget: budget, total: total, minimum: minimum)
    }

    private func band(_ total: CGFloat) -> some View {
        let layout: BandLayout = Self.layout(changes, budget: budget, total: total, isLarge: isLarge, isSlim: isSlim)
        return HStack(spacing: 2) {
            ForEach(changes.indices, id: \.self) { index in
                field(index, inset(index, layout)).frame(width: layout.widths[index])
            }
            if layout.rest > 0 { Rectangle().fill(Grundriss.card).frame(width: layout.rest) }
        }
        .overlay(alignment: .leading) {
            if let mark = layout.budgetMark {
                Rectangle().fill(Grundriss.warn).frame(width: 3).offset(x: min(max(mark - 1.5, 0), total - 3))
            }
        }
    }

    /// Läuft die rote Grenze durch das gewählte Feld, rückt die Schrift daneben (nur neue Gestaltung von „Start“).
    private func inset(_ index: Int, _ layout: BandLayout) -> EdgeInsets {
        guard tallness != nil, index == selected else { return EdgeInsets() }
        let field: ClosedRange<CGFloat> = LotRechnung.fields(layout)[index]
        let area: ClosedRange<CGFloat> = LotRechnung.textArea(field, mark: layout.budgetMark)
        return EdgeInsets(top: 0, leading: area.lowerBound - field.lowerBound, bottom: 0, trailing: field.upperBound - area.upperBound)
    }

    private func field(_ index: Int, _ inset: EdgeInsets) -> some View {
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
                    } else if isNow, let priceSize {
                        Text(changes[index].priceText).font(.custom(Grundriss.strongFont, fixedSize: priceSize))
                            .foregroundStyle(Grundriss.onInk)
                            .lineLimit(1)
                            .fixedSize()
                            .padding(inset)
                    } else {
                        Text("\(index + 1)").font(.custom(Grundriss.strongFont, fixedSize: isLarge ? 22 : 15))
                            .foregroundStyle(isNow ? Grundriss.onInk : Grundriss.ink)
                            .padding(inset)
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
        if !isShort || stand.isOver || stand.budget == 0, let line = stand.restLine {
            Text(line).foregroundStyle(stand.isOver ? Grundriss.warn : Grundriss.mute)
        }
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
                     tag: showsTag ? Self.sign(for: room) : nil, height: height, isUnderClock: isUnderClock, topBlocked: topBlocked, onSelect: onSelect)
        } else if let after = room.afterImage {
            RaumFoto(image: after, marks: .none, tag: T("room.after.label"), height: height, isUnderClock: isUnderClock)
        } else {
            LeererSucher(height: height, isUnderClock: isUnderClock)
        }
    }

    /// Sagt, warum das Bild anders aussieht als das Zimmer heute.
    static func sign(for room: SavedRoom) -> String? {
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
                // Links das alte, rechts das neue Bild; der Griff steht so, dass vom neuen das meiste zu sehen ist
                // und im Beispielzimmer der Couchtisch ganz auf einer Seite liegt.
                Vorhang(before: before, after: after, height: height, share: 0.24, isUnderClock: isUnderClock)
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
