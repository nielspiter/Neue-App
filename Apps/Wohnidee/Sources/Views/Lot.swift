import SwiftUI
import UIKit
import PhotoCore

// Neue Gestaltung von „Start“ (`LookVariant.bold`), Raum in Arbeit: das Zimmer mit einer einzigen Stelle, dem nächsten Schritt.
// Davon getrennt darunter die Schrittleiste und in Worten, wie viele Schritte erledigt sind.

/// Wo die Stelle liegt, wie breit die Felder sind und was als Titel steht. Reine Rechnung, ohne Oberfläche.
enum LotRechnung {
    /// So weit bleibt die Mitte der Marke vom Rand des Fotos weg: Der Ring ist immer ganz zu sehen.
    static let inset: CGFloat = 20

    /// Mitte der Marke im Foto.
    static func point(_ spot: PhotoSpot, image: CGSize, frame: CGSize, anchor: CGPoint) -> CGPoint {
        let place: CGPoint = SpotMap.position(spot, image: image, frame: frame, anchor: anchor)
        let x: CGFloat = min(max(place.x, inset), max(frame.width - inset, inset))
        let y: CGFloat = min(max(place.y, inset), max(frame.height - inset, inset))
        return CGPoint(x: x, y: y)
    }

    /// Nennt ein langer Schritt zwei Dinge, steht das erste als Titel und das zweite als „Dazu gehört: …“ darunter. Kurze Namen und solche,
    /// die mit einem einzelnen Eigenschaftswort beginnen („Große, helle Leuchte …“), bleiben ganz. Ebenso, wenn es nach dem Komma klein
    /// weitergeht: Dann ist es eine nähere Angabe („… aus Eiche, rund und niedrig“) und kein zweites Ding.
    static func parts(_ title: String) -> (first: String, rest: String?) {
        guard title.count > 44 else { return (title, nil) }
        var from: String.Index = title.startIndex
        while let comma = title.range(of: ", ", range: from..<title.endIndex) {
            let first = String(title[..<comma.lowerBound])
            let rest = String(title[comma.upperBound...])
            if first.count >= 12, first.contains(" "), rest.first?.isUppercase == true { return (first, rest) }
            from = comma.upperBound
        }
        return (title, nil)
    }

    /// Von wo bis wo jedes Feld der Schrittleiste reicht: alle gleich breit, unabhängig vom Preis.
    static func fields(_ count: Int, total: CGFloat, gap: CGFloat = 3) -> [ClosedRange<CGFloat>] {
        guard count > 0 else { return [] }
        let width: CGFloat = max((total - gap * CGFloat(count - 1)) / CGFloat(count), 0)
        return (0..<count).map { index in
            let start: CGFloat = CGFloat(index) * (width + gap)
            return start...(start + width)
        }
    }

    /// Schriftgröße, in der auch das längste Wort in die Zeile passt: Kein Wort bricht im Wort.
    static func wordSafe(_ text: String, wanted: CGFloat, width: CGFloat) -> CGFloat {
        let words: [String] = text.split { $0.isWhitespace || $0 == "-" }.map { String($0) + "-" }
        let widest: CGFloat = words.map { self.width($0, size: wanted) }.max() ?? 0
        guard widest * 1.06 > width else { return wanted }
        return max(wanted * width / (widest * 1.06), 15)
    }

    static func width(_ text: String, size: CGFloat) -> CGFloat {
        let font: UIFont = UIFont(name: Grundriss.strongFont, size: size) ?? .systemFont(ofSize: size, weight: .semibold)
        return (text as NSString).size(withAttributes: [.font: font]).width
    }
}

/// Eine Zeile: was am Ende vom Budget bleibt. Leise der Rahmen, kräftig die Zahl.
struct EndeZeile: Equatable {
    var quiet = ""
    var strong = ""
    var isOver = false

    init(_ stand: BudgetStand) {
        if let over = stand.restLine, stand.isOver {
            strong = over
            isOver = true
        } else if let left = stand.leftText {
            quiet = T("start.left")
            strong = T("start.left.of", left, stand.budget.euro)
        } else if stand.budget > 0 {
            // Genau aufgebraucht: Was bezahlt ist, sagt hier mehr als „0 €“.
            strong = stand.paidLine
        } else {
            let planned: String = stand.plannedLine ?? ""
            quiet = stand.paid > 0 ? stand.paidLine + (planned.isEmpty ? "" : ",") : ""
            strong = planned
        }
    }

    var isEmpty: Bool { quiet.isEmpty && strong.isEmpty }
}

struct EndeText: View {
    let line: EndeZeile

    var body: some View {
        let gap: String = line.quiet.isEmpty || line.strong.isEmpty ? "" : " "
        let quiet: Text = Text(line.quiet + gap).font(Grundriss.body).foregroundColor(Grundriss.mute)
        let strong: Text = Text(line.strong).font(Grundriss.strong).foregroundColor(line.isOver ? Grundriss.warn : Grundriss.ink)
        (quiet + strong)
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Name des Schritts, groß und immer in ganzen Wörtern. Mit Pfeil, wenn Antippen die Einzelheiten öffnet.
struct SchrittName: View {
    let title: String
    /// Preis des Schritts.
    var note: String?
    var hasArrow = false
    var isTight = false
    @Environment(\.dynamicTypeSize) private var typeSize
    @ScaledMetric(relativeTo: .title) private var unit: CGFloat = 32

    private var parts: (first: String, rest: String?) { LotRechnung.parts(title) }

    private var size: CGFloat {
        let isLarge: Bool = typeSize.isAccessibilitySize
        let isLong: Bool = parts.first.count > 44
        let base: CGFloat = isLarge ? 22 : (isTight ? (isLong ? 23 : 27) : (isLong ? 26 : 32))
        let width: CGFloat = UIScreen.main.bounds.width - Grundriss.gutter * 2 - (hasArrow ? 28 : 0)
        return LotRechnung.wordSafe(parts.first, wanted: unit * base / 32, width: width)
    }

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 6) {
                Text(parts.first).font(.custom(Grundriss.strongFont, fixedSize: size)).tracking(-0.5)
                if let rest = parts.rest { Text(T("start.with", rest)).font(Grundriss.body) }
                if let note { Text(note).font(Grundriss.strong) }
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            if hasArrow {
                Image(systemName: "chevron.right").font(.system(size: 16, weight: .semibold)).accessibilityHidden(true)
            }
        }
        .foregroundStyle(Grundriss.ink)
        .frame(minHeight: PremiumMetrics.tapTarget)
        .contentShape(Rectangle())
    }
}

/// Das eigene Zimmer mit einer Stelle, mit Abstand darunter die Schrittleiste. `height` gilt für beides zusammen.
struct RaumMitLot: View {
    let room: SavedRoom
    let selected: Int?
    let height: CGFloat
    let onSelect: (Int) -> Void
    let onOpen: () -> Void
    /// Zeigt das Foto einen alten Stand, führt das Schild darauf zum neuen Foto.
    var onPhoto: (() -> Void)?
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.uhrHoehe) private var clock

    private var isLarge: Bool { typeSize.isAccessibilitySize }
    private var bar: CGFloat { isLarge ? 14 : 8 }
    /// Zwischen Foto und Leiste: Sie gehört zum Text darunter, nicht zum Bild.
    private static let gap: CGFloat = 14

    var body: some View {
        GeometryReader { geo in block(geo.size.width) }
            .frame(height: height)
    }

    /// Lage der gewählten Stelle: der Ausschnitt des Fotos und die Marke darin. `nil` ohne Foto oder ohne Stelle.
    private struct Ziel {
        let anchor: CGPoint
        let point: CGPoint
        let isDone: Bool
    }

    private func ziel(_ changes: [InteriorProposal.Change], image: UIImage?, frame: CGSize) -> Ziel? {
        guard let image, let selected, changes.indices.contains(selected), let spot = changes[selected].spot, spot.isVisible else { return nil }
        let anchor: CGPoint = SpotMap.anchor(showing: spot, image: image.size, frame: frame, inset: 44)
        let point: CGPoint = LotRechnung.point(spot, image: image.size, frame: frame, anchor: anchor)
        return Ziel(anchor: anchor, point: point, isDone: room.done.contains(selected))
    }

    private func block(_ width: CGFloat) -> some View {
        let changes: [InteriorProposal.Change] = room.proposal?.changes ?? []
        let strip: CGFloat = changes.isEmpty ? 0 : bar + Self.gap
        let frame = CGSize(width: width, height: max(height - strip, 1))
        let image: UIImage? = room.stageImage
        let ziel: Ziel? = self.ziel(changes, image: image, frame: frame)
        return ZStack(alignment: .topLeading) {
            VStack(spacing: 0) {
                photo(image, frame: frame, ziel: ziel)
                if !changes.isEmpty {
                    SchrittLeiste(changes: changes, stand: room.budgetStand, done: room.done, selected: selected, height: bar, onSelect: onSelect)
                        .padding(.horizontal, Grundriss.gutter)
                        .padding(.top, Self.gap)
                }
            }
            if let ziel { LotMarke(isDone: ziel.isDone).position(ziel.point) }
            pill(ziel?.point, width: width)
        }
        .frame(width: width, height: height, alignment: .topLeading)
    }

    @ViewBuilder
    private func photo(_ image: UIImage?, frame: CGSize, ziel: Ziel?) -> some View {
        if let image {
            RaumFoto(image: image, marks: .none, height: frame.height, isUnderClock: true, crop: ziel?.anchor)
                .overlay(alignment: .bottom) { sign(ziel?.point, width: frame.width) }
        } else {
            RoomHero(room: room, marks: .none, height: frame.height, isUnderClock: true)
        }
    }

    /// Was das Foto zeigt („Vor dem Start“, „Farbprobe“), auf der Seite neben der Marke.
    @ViewBuilder
    private func sign(_ point: CGPoint?, width: CGFloat) -> some View {
        if let text = RoomHero.sign(for: room) {
            let isRight: Bool = (point?.x ?? width) < width / 2
            let free: CGFloat = point.map { isRight ? width - $0.x : $0.x } ?? width
            signLabel(text)
                .frame(maxWidth: max(free - Grundriss.gutter - LotMarke.size / 2 - 6, 80), alignment: isRight ? .trailing : .leading)
                .padding(.horizontal, Grundriss.gutter)
                .padding(.bottom, 14)
                .frame(maxWidth: .infinity, alignment: isRight ? .trailing : .leading)
        }
    }

    @ViewBuilder
    private func signLabel(_ text: String) -> some View {
        if let onPhoto { StandPille(text: text, action: onPhoto) } else { FotoSchild(text: text, lines: 2) }
    }

    /// Name des Raums. Liegt die Stelle links oben, rückt er nach rechts und lässt sie frei.
    private func pill(_ point: CGPoint?, width: CGFloat) -> some View {
        let isHigh: Bool = point.map { $0.y < clock + UnterUhr.roomy(clock) + PremiumMetrics.tapTarget + LotMarke.size / 2 + 4 } ?? false
        let x: CGFloat = point?.x ?? width
        let isRight: Bool = isHigh && x < width / 2
        let most: CGFloat = isHigh ? max(x, width - x) - LotMarke.size / 2 : width
        return FotoPille(title: room.name, hint: T("ideas.open"), id: "ideas.active", gap: UnterUhr.roomy(clock), action: onOpen)
            .frame(maxWidth: max(most, 120), alignment: isRight ? .trailing : .leading)
            .frame(width: width, alignment: isRight ? .trailing : .leading)
    }
}

/// „Vor dem Start“ mit Kamera: sagt, was das Foto zeigt, und macht beim Antippen ein neues vom heutigen Stand.
struct StandPille: View {
    let text: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 7) {
                Text(text).font(Grundriss.smallStrong).lineLimit(2).minimumScaleFactor(0.7).multilineTextAlignment(.leading)
                Image(systemName: "camera").font(.system(size: 15, weight: .semibold)).accessibilityHidden(true)
            }
            .foregroundStyle(Color(hex: Grundriss.inkHex))
            .padding(.horizontal, 13)
            .frame(minHeight: PremiumMetrics.tapTarget)
            .background(Capsule().fill(Color.white).shadow(color: .black.opacity(0.16), radius: 6, y: 1))
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        .accessibilityLabel(text + ", " + T("photo.progress"))
        .accessibilityIdentifier("ideas.progress")
    }
}

/// Ein gleich breites Feld je Schritt: blau erledigt, schwarz jetzt dran, grau kommt noch. Antippen wählt den Schritt.
/// Was die Felder zählen, steht darunter in Worten (`plan.progress`); VoiceOver liest beides hier.
struct SchrittLeiste: View {
    let changes: [InteriorProposal.Change]
    let stand: BudgetStand
    let done: Set<Int>
    let selected: Int?
    let height: CGFloat
    let onSelect: (Int) -> Void

    var body: some View {
        GeometryReader { geo in
            let fields: [ClosedRange<CGFloat>] = LotRechnung.fields(changes.count, total: geo.size.width)
            HStack(spacing: 3) {
                ForEach(changes.indices, id: \.self) { index in
                    field(index).frame(width: fields[index].upperBound - fields[index].lowerBound)
                }
            }
        }
        .frame(height: height)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("plan.progress", done.count, changes.count))
        .accessibilityValue(value)
        .accessibilityAdjustableAction { step($0) }
    }

    private func field(_ index: Int) -> some View {
        let isDone: Bool = done.contains(index)
        let isNow: Bool = selected == index
        let color: Color = isDone ? Grundriss.done : (isNow ? Grundriss.ink : Grundriss.later)
        return Capsule().fill(color)
            .overlay {
                // Ein erledigter Schritt, der gerade angesehen wird, bekommt einen Rahmen.
                if isDone, isNow { Capsule().strokeBorder(Grundriss.ink, lineWidth: 2) }
            }
            .contentShape(TippForm())
            .onTapGesture { onSelect(index) }
    }

    /// VoiceOver nennt zuerst den gewählten Schritt.
    private var value: String {
        guard let selected, changes.indices.contains(selected) else { return stand.spoken }
        return [T("start.step", selected + 1, changes.count), changes[selected].title, stand.spoken].joined(separator: ", ")
    }

    private func step(_ direction: AccessibilityAdjustmentDirection) {
        let now: Int = selected ?? 0
        switch direction {
        case .increment: onSelect(min(now + 1, changes.count - 1))
        case .decrement: onSelect(max(now - 1, 0))
        @unknown default: break
        }
    }
}

/// Die Felder sind flach, antippen lassen sie sich trotzdem auf mindestens 44 Punkt Höhe: das meiste davon über dem Foto.
private struct TippForm: Shape {
    func path(in rect: CGRect) -> Path {
        let area = CGRect(x: rect.minX, y: rect.minY - 24, width: rect.width, height: rect.height + 36)
        return Path(area)
    }
}

/// Über dem Budget: Betrag in Textgröße mit Warnzeichen, darunter der Weg zu den Preisen aller Schritte.
struct UeberBudget: View {
    let line: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(alignment: .firstTextBaseline, spacing: 10) {
                Image(systemName: "exclamationmark.triangle.fill").foregroundStyle(Grundriss.warn).accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 2) {
                    Text(line).font(Grundriss.strong).foregroundStyle(Grundriss.warn)
                    Text(T("start.over.fix")).font(Grundriss.body).foregroundStyle(Grundriss.ink)
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: "chevron.right").foregroundStyle(Grundriss.ink).accessibilityHidden(true)
            }
            .font(.system(size: 16, weight: .semibold))
            .padding(.horizontal, 14)
            .padding(.vertical, 9)
            .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Grundriss.card))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        .accessibilityIdentifier("ideas.over")
    }
}

/// Ring genau an der Stelle des gewählten Schritts, in der Farbe seines Felds, mit Saum: auf hellen und dunklen Fotos zu sehen.
struct LotMarke: View {
    static let size: CGFloat = 32
    var isDone = false

    var body: some View {
        let color: Color = isDone ? Grundriss.done : Grundriss.ink
        let rim: Color = isDone ? Grundriss.onDone : Grundriss.onInk
        Circle().fill(rim)
            .overlay(Circle().strokeBorder(color, lineWidth: 6).padding(3))
            .frame(width: Self.size, height: Self.size)
            .shadow(color: .black.opacity(0.3), radius: 3, y: 1)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}
