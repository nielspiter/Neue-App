import SwiftUI
import PhotoCore

/// Zeichnung des Zeitbands: aufeinanderfolgende Tage als durchgehendes Band in den zwei Zuhause-Farben. An jeder Übergabe
/// wechselt das Band mitten am Tag, zur Übergabezeit, die Farbe. Ohne Farbe lesbar: Jeder Abschnitt trägt den Namen
/// (bei wenig Platz die Initiale), Zuhause B ist schraffiert.
struct BandCanvas: View {
    let calculator: PlanCalculator
    let range: DayRange
    /// Breite eines Tages.
    let column: CGFloat
    let height: CGFloat
    let otherName: String
    /// Jetzt-Linie: Tag und Minuten nach Mitternacht; nil = keine.
    var now: (day: CivilDay, minutes: Int)?

    struct Segment: Equatable {
        let role: ParentRole
        /// In Tagesspalten, mit Bruchteil bis zur Übergabezeit.
        let start: CGFloat
        let end: CGFloat
    }

    /// Anteil des Tages bis zu einer Uhrzeit (0 … 1).
    static func fraction(_ minutes: Int) -> CGFloat {
        CGFloat(min(max(minutes, 0), 24 * 60)) / CGFloat(24 * 60)
    }

    /// Abschnitte des Bandes. Beginnt der Zeitraum an einem Übergabetag, steht vorn noch das vorige Zuhause.
    static func segments(_ calculator: PlanCalculator, _ range: DayRange) -> [Segment] {
        let changes = calculator.changeovers(in: range)
        var result: [Segment] = []
        var role = changes.first?.from ?? calculator.caretaker(on: range.start)
        var begin: CGFloat = 0
        for change in changes {
            let x = CGFloat(range.start.days(until: change.day)) + fraction(change.minutes)
            if x > begin { result.append(Segment(role: role, start: begin, end: x)) }
            role = change.to
            begin = x
        }
        result.append(Segment(role: role, start: begin, end: CGFloat(range.count)))
        return result
    }

    var body: some View {
        let list = Self.segments(calculator, range)
        ZStack(alignment: .topLeading) {
            ForEach(Array(list.enumerated()), id: \.offset) { _, segment in
                let width = column * (segment.end - segment.start)
                HomeFill(role: segment.role)
                    .frame(width: width, height: height)
                    .overlay {
                        if width >= 24 {
                            Text(label(segment.role, width: width))
                                .font(.system(size: 17, weight: .semibold))
                                .foregroundStyle(Style.onHome(segment.role))
                                .lineLimit(1)
                                .padding(.horizontal, 5)
                                .padding(.vertical, 1)
                                // Ruhiger Grund unter dem Namen, die Schraffur läuft nicht durch die Schrift.
                                .background(Style.home(segment.role), in: Capsule())
                        }
                    }
                    .offset(x: column * segment.start)
            }
            ForEach(list.dropFirst().indices, id: \.self) { index in
                Rectangle()
                    .fill(Style.background)
                    .frame(width: 3, height: height)
                    .offset(x: column * list[index].start - 1.5)
            }
            if let now, range.contains(now.day) {
                let x = column * (CGFloat(range.start.days(until: now.day)) + Self.fraction(now.minutes))
                VStack(spacing: 0) {
                    Circle().fill(Style.ink).frame(width: 9, height: 9)
                    Rectangle().fill(Style.ink).frame(width: 2, height: height + 4)
                }
                .offset(x: x - 4.5, y: -9)
            }
        }
        .frame(width: column * CGFloat(range.count), height: height, alignment: .topLeading)
    }

    /// Name des Zuhause im Band; passt er nicht, die Initiale.
    private func label(_ role: ParentRole, width: CGFloat) -> String {
        let name = role == .me ? T("bar.me") : otherName
        if width >= CGFloat(name.count) * 10 + 14 { return name }
        return role == .me ? T("bar.me.initial") : String(name.prefix(1)).uppercased()
    }
}

/// Zeitband auf „Heute“: über die volle Breite, seitlich verschiebbar. Der vorderste Tag ist der gewählte, die
/// Überschrift der Seite nennt immer diesen Tag.
struct TodayBand: View {
    let calculator: PlanCalculator
    /// Erster Tag des Bandes: heute, oder der erste Tag des Plans, wenn er noch bevorsteht.
    let start: CivilDay
    let today: CivilDay
    let nowMinutes: Int
    let otherName: String
    @Binding var selected: CivilDay
    @ScaledMetric(relativeTo: .footnote) private var scaledColumn: CGFloat = 28
    @ScaledMetric(relativeTo: .footnote) private var labelRow: CGFloat = 20

    /// So viele Tage lassen sich nach vorn schieben.
    static let reach = 28
    private static let visible = 14

    private var range: DayRange { DayRange(start, start.adding(days: Self.reach + Self.visible - 1)) }

    var body: some View {
        let changes = calculator.changeovers(in: range)
        GeometryReader { proxy in
            let column = max(proxy.size.width / CGFloat(Self.visible), min(scaledColumn, 56))
            ScrollView(.horizontal) {
                HStack(spacing: 0) {
                    ForEach(range.days) { day in
                        dayLabel(day, isChange: changes.contains { $0.day == day })
                            .frame(width: column, height: labelRow)
                            .padding(.top, labelRow + 12 + Style.bandHeight + 8)
                            .contentShape(Rectangle())
                    }
                }
                .scrollTargetLayout()
                .background(alignment: .topLeading) {
                    ZStack(alignment: .topLeading) {
                        ForEach(timeLabels(changes, column: column)) { change in
                            let x = column * (CGFloat(start.days(until: change.day)) + BandCanvas.fraction(change.minutes))
                            Text(Fmt.time(change.minutes))
                                .font(Style.number(.footnote))
                                .foregroundStyle(Style.ink)
                                .fixedSize()
                                .frame(width: 60, height: labelRow)
                                .offset(x: max(x - 30, 0))
                        }
                        BandCanvas(calculator: calculator, range: range, column: column, height: Style.bandHeight,
                                   otherName: otherName, now: (today, nowMinutes))
                            .offset(y: labelRow + 12)
                    }
                }
            }
            .scrollIndicators(.hidden)
            .scrollTargetBehavior(.viewAligned)
            .scrollPosition(id: Binding(get: { selected.id }, set: { id in
                if let id { selected = CivilDay(ordinal: id) }
            }), anchor: .leading)
        }
        .frame(height: labelRow * 2 + Style.bandHeight + 22)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("today.bar"))
        .accessibilityValue(accessibilityText(changes))
        .accessibilityAdjustableAction { direction in
            let step = direction == .increment ? 1 : -1
            let target = selected.adding(days: step)
            if target >= start, target <= start.adding(days: Self.reach) { selected = target }
        }
    }

    /// Uhrzeiten über dem Band; stehen zwei Übergaben zu dicht, fehlt die zweite Uhrzeit statt zu überlappen.
    private func timeLabels(_ changes: [Changeover], column: CGFloat) -> [Changeover] {
        var result: [Changeover] = []
        var lastX: CGFloat = -1000
        for change in changes {
            let x = column * (CGFloat(start.days(until: change.day)) + BandCanvas.fraction(change.minutes))
            if x - lastX >= labelRow * 2.6 {
                result.append(change)
                lastX = x
            }
        }
        return result
    }

    /// Tag unter dem Band: Zahl, an Übergabetagen und heute kräftig.
    private func dayLabel(_ day: CivilDay, isChange: Bool) -> some View {
        let strong = isChange || day == selected
        return Text("\(day.day)")
            .font(Style.number(.footnote, weight: strong ? .semibold : .regular))
            .foregroundStyle(strong ? Style.ink : Style.mute)
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .overlay(alignment: .bottom) {
                if day == selected { Capsule().fill(Style.ink).frame(height: 2).offset(y: 3) }
            }
    }

    private func accessibilityText(_ changes: [Changeover]) -> String {
        let near = changes.filter { $0.day < start.adding(days: Self.visible) }
        guard !near.isEmpty else { return T("today.bar.none") }
        return near.map { T("today.bar.change", Fmt.dayShort($0.day), Fmt.time($0.minutes)) }.joined(separator: ", ")
    }
}

/// Zeitband ohne Schieben, für die Vorschau im Assistenten.
struct PreviewBand: View {
    let calculator: PlanCalculator
    let range: DayRange
    let otherName: String

    var body: some View {
        VStack(spacing: 6) {
            GeometryReader { proxy in
                BandCanvas(calculator: calculator, range: range, column: proxy.size.width / CGFloat(max(range.count, 1)),
                           height: Style.bandHeight, otherName: otherName)
            }
            .frame(height: Style.bandHeight)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            HStack {
                Text(Fmt.dayShort(range.start))
                Spacer(minLength: 8)
                Text(Fmt.dayShort(range.end))
            }
            .font(Style.text(.footnote))
            .foregroundStyle(Style.mute)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(calculator.changeovers(in: range)
            .map { T("today.bar.change", Fmt.dayShort($0.day), Fmt.time($0.minutes)) }.joined(separator: ", "))
    }
}

/// Betreuungstage je Zuhause als Waage: links „Du 15 Tage“, rechts „Jana 16 Tage“, darunter der Balken.
struct ShareScale: View {
    let share: CareShare
    let names: ParentNames

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .firstTextBaseline) {
                    side(.me)
                    Spacer(minLength: 12)
                    side(.other)
                }
                VStack(alignment: .leading, spacing: 4) {
                    side(.me)
                    side(.other)
                }
            }
            BalanceBeam(tilt: Self.tilt(share))
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("scale.a11y", T("bar.me"), TN("count.days", share.me), "\(share.percentMe)",
                              names(.other), TN("count.days", share.other), "\(share.percentOther)"))
    }

    /// Neigung: positiv = rechts schwerer.
    nonisolated static func tilt(_ share: CareShare) -> Double {
        guard share.total > 0 else { return 0 }
        return min(max(Double(share.other - share.me) / Double(share.total) * 20, -1), 1)
    }

    private func side(_ role: ParentRole) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 6) {
            HomeSwatch(role: role, size: 11)
            Text(role == .me ? T("bar.me") : names(.other))
                .font(Style.text(.body))
            Text(TN("count.days", share.days(role)))
                .font(Style.number(.body))
        }
        .foregroundStyle(Style.ink)
        .lineLimit(1)
    }
}

/// Zeichnung einer Waage: Balken mit Drehpunkt, an den Enden Gewichte oder Schalen in den Zuhause-Farben.
struct BalanceBeam: View {
    /// -1 … 1: positiv = rechte Seite tiefer.
    let tilt: Double
    private let pans = false

    var body: some View {
        ZStack {
            ScaleFrameShape(tilt: tilt, pans: pans)
                .stroke(Style.ink, style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
            ScaleWeightShape(tilt: tilt, pans: pans, right: false).fill(Style.homeA)
            ScaleWeightShape(tilt: tilt, pans: pans, right: true).fill(Style.homeB)
            // Ohne Farbe unterscheidbar: rechtes Gewicht (Zuhause B) schraffiert.
            HatchShape(spacing: 4)
                .stroke(Style.onHome.opacity(0.5), lineWidth: 1.2)
                .clipShape(ScaleWeightShape(tilt: tilt, pans: pans, right: true))
        }
        .frame(height: pans ? 76 : 34)
        .accessibilityHidden(true)
    }
}

/// Gemeinsame Maße der Waage (Balkenenden und Drehpunkt) für Rahmen und Gewichte.
struct ScaleGeometry {
    let left: CGPoint
    let right: CGPoint
    let pivot: CGPoint
    let bottom: CGFloat

    init(rect: CGRect, tilt: Double, pans: Bool) {
        let clamped = CGFloat(min(max(tilt, -1), 1))
        let inset: CGFloat = pans ? 30 : 20
        let pivotY = rect.minY + (pans ? 20 : 12)
        let drop = clamped * (pans ? 12 : 4)
        pivot = CGPoint(x: rect.midX, y: pivotY)
        left = CGPoint(x: rect.minX + inset, y: pivotY - drop)
        right = CGPoint(x: rect.maxX - inset, y: pivotY + drop)
        bottom = rect.maxY - 1
    }
}

struct ScaleFrameShape: Shape {
    var tilt: Double
    var pans: Bool

    func path(in rect: CGRect) -> Path {
        let geometry = ScaleGeometry(rect: rect, tilt: tilt, pans: pans)
        var path = Path()
        path.move(to: geometry.left)
        path.addLine(to: geometry.right)
        // Drehpunkt: Dreieck unter der Mitte.
        path.move(to: geometry.pivot)
        path.addLine(to: CGPoint(x: geometry.pivot.x - 10, y: geometry.bottom))
        path.addLine(to: CGPoint(x: geometry.pivot.x + 10, y: geometry.bottom))
        path.closeSubpath()
        if pans {
            for end in [geometry.left, geometry.right] {
                path.move(to: CGPoint(x: end.x - 18, y: end.y + 26))
                path.addLine(to: end)
                path.addLine(to: CGPoint(x: end.x + 18, y: end.y + 26))
            }
        }
        return path
    }
}

struct ScaleWeightShape: Shape {
    var tilt: Double
    var pans: Bool
    var right: Bool

    func path(in rect: CGRect) -> Path {
        let geometry = ScaleGeometry(rect: rect, tilt: tilt, pans: pans)
        let end = right ? geometry.right : geometry.left
        var path = Path()
        if pans {
            // Schale: Halbschale unter den Fäden.
            let y = end.y + 26
            path.move(to: CGPoint(x: end.x - 22, y: y))
            path.addQuadCurve(to: CGPoint(x: end.x + 22, y: y), control: CGPoint(x: end.x, y: y + 20))
            path.closeSubpath()
        } else {
            path.addRect(CGRect(x: end.x - 11, y: end.y - 11, width: 22, height: 10))
        }
        return path
    }
}

/// Öffnet die Bezahlseite des Kerns als Vollbild, auch aus einem Blatt heraus. Es gibt nur diese eine Bezahlseite.
struct PlusPagePresenter: ViewModifier {
    @Environment(CoreServices.self) private var core
    @Binding var isPresented: Bool

    func body(content: Content) -> some View {
        content.fullScreenCover(isPresented: $isPresented) {
            PaywallView(content: core.paywall) { isPresented = false }
                .environment(\.theme, core.config.theme)
                .environment(core)
        }
    }
}

extension View {
    func plusPage(isPresented: Binding<Bool>) -> some View { modifier(PlusPagePresenter(isPresented: isPresented)) }
}

/// Eingabe einer Uhrzeit als Minuten nach Mitternacht.
struct MinutesPicker: View {
    let title: String
    @Binding var minutes: Int

    var body: some View {
        DatePicker(title, selection: Binding(
            get: { CivilDay(2000, 1, 1).date(minutes: minutes) },
            set: { date in
                let parts = CivilDay.calendar.dateComponents([.hour, .minute], from: date)
                minutes = (parts.hour ?? 0) * 60 + (parts.minute ?? 0)
            }
        ), displayedComponents: .hourAndMinute)
    }
}

/// Eingabe eines Tages.
struct DayPicker: View {
    let title: String
    @Binding var day: CivilDay

    var body: some View {
        DatePicker(title, selection: Binding(
            get: { day.date(minutes: 12 * 60) },
            set: { day = CivilDay($0) }
        ), displayedComponents: .date)
    }
}

/// Schalter „ich / der andere Elternteil“.
struct ParentPicker: View {
    @Environment(DataStore.self) private var store
    let title: String
    @Binding var role: ParentRole

    var body: some View {
        Picker(title, selection: $role) {
            ForEach(ParentRole.allCases, id: \.self) { role in
                Text(store.name(role)).tag(role)
            }
        }
    }
}

/// Zeile mit Text und Pfeil, die etwas öffnet.
struct ArrowRow: View {
    let text: String
    var detail: String?
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(text).font(Style.text(.body)).foregroundStyle(Style.ink)
                    if let detail {
                        Text(detail).font(Style.text(.footnote)).foregroundStyle(Style.mute)
                    }
                }
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Style.mute)
                    .accessibilityHidden(true)
            }
            .padding(.vertical, 6)
            .frame(minHeight: Style.tap)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

/// Titel eines Reiters: überall 34 pt, links, auf gleicher Höhe.
struct ScreenTitle: View {
    let text: String
    init(_ text: String) { self.text = text }

    var body: some View {
        Text(text)
            .font(Style.hero)
            .foregroundStyle(Style.ink)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }
}
