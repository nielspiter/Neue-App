import SwiftUI
import SwiftData
import UIKit
import PhotoCore

/// Umstieg im Maß: grau, was Weg und Gateschluss brauchen, farbig die Reserve bis zum Abflug: grün, wenn sie reicht, in eigener Farbe und mit
/// dem Wort „Knapp“, wenn nicht viel bleibt. Reicht die Zeit nicht, ist die Linie so lang wie der Richtwert; am Strich geht der Anschluss,
/// dahinter gestrichelt, was fehlt. Der Richtwert ist eine Annahme der App und heißt auch so; antippen erklärt ihn.
struct ConnectionStrip: View {
    let connection: Plan.Connection
    let first: Flight
    let next: Flight
    let now: Date
    let onGuide: () -> Void
    let onSteps: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var big: Bool { typeSize.isAccessibilitySize }
    private var zone: TimeZone? { next.originAirport?.timeZone }
    private var title: String { T("conn.title", next.originAirport?.city ?? next.origin) }
    private var arrives: String { first.arrival.clock(in: zone) }
    private var leaves: String { next.departure.clock(in: zone) }
    /// Ankunft plus Richtwert.
    private var guide: String { first.arrival.addingTimeInterval(TimeInterval(connection.needMinutes * 60)).clock(in: zone) }

    /// Anteil der Reserve an der ganzen Umsteigezeit.
    static func share(_ c: Plan.Connection) -> Double {
        c.gapMinutes > 0 ? min(1, max(0, Double(c.spareMinutes) / Double(c.gapMinutes))) : 0
    }

    /// Stelle des Abflugs auf der zu kurzen Linie. Vom fehlenden Rest bleiben immer ein paar Striche zu sehen.
    static func cut(_ c: Plan.Connection, width: CGFloat) -> CGFloat {
        guard c.needMinutes > 0 else { return 0 }
        return max(0, min(width - 18, width * CGFloat(max(0, c.gapMinutes)) / CGFloat(c.needMinutes)))
    }

    /// „Ankunft geschätzt“, solange niemand die echte genannt hat; an einem anderen Tag als der Anschluss mit Tag.
    static func arrivalLabel(_ first: Flight, next: Date, in tz: TimeZone?) -> String {
        let word = T(first.arrivalIsEstimate ? "conn.estimated" : "conn.arrive")
        return first.arrival <= next || first.arrival.daysAhead(of: next, in: tz) == 0 ? word : word + " " + first.arrival.shortDay(in: tz)
    }

    /// „LH 400 nach New York“, wo es eng ist „LH 400 → JFK“; geht er erst am nächsten Tag, mit Tag davor.
    static func nextLabel(_ next: Flight, after arrival: Date, in tz: TimeZone?, short: Bool = false) -> String {
        let flight = short ? next.displayNumber + " → " + next.destination : T("detail.route", next.displayNumber, next.destinationAirport?.town ?? next.destination)
        return next.departure.daysAhead(of: arrival, in: tz) > 0 ? next.departure.shortDay(in: tz) + " · " + flight : flight
    }

    var body: some View {
        Group {
            if connection.buffer == .gone { gone.transition(.opacity) } else { strip.transition(.opacity) }
        }
        .animation(Moving.animation(.easeInOut(duration: reduceMotion ? 0.2 : 0.3), reduced: false), value: connection.buffer == .gone)
    }

    // MARK: Anschluss weg

    /// Kein Balken und keine Dauer mehr: was ist, ein Satz und was jetzt zu tun ist. Der Text öffnet weiter den Anschlussflug.
    private var gone: some View {
        VStack(alignment: .leading, spacing: 0) {
            NavigationLink(value: next.uuid) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(title).schrift(.t17b).foregroundStyle(Palette.ink)
                    red(T(first.arrival > now ? "conn.gone" : "conn.goneLanded", next.displayNumber.unbroken))
                    if !big { ask }
                }
                .multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
                .accessibilityElement(children: .combine)
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("connectingFlight")
            main.padding(.top, big ? 8 : 16)
            // Bei größter Schrift kommt der Knopf zuerst, damit er ohne Rollen da ist.
            if big { ask.fixedSize(horizontal: false, vertical: true).padding(.top, 40) }
        }
    }

    private func red(_ text: String) -> some View {
        Text(text).schrift(.event).foregroundStyle(Palette.danger).fixedSize(horizontal: false, vertical: true)
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }

    private var ask: some View { Text(T(Self.askKey(first, now: now))).schrift(.t15).foregroundStyle(Palette.ink) }

    /// Eine Bitte, keine Aussage: Ob der Anschluss wartet und was gebucht ist, weiß die App nicht.
    static func askKey(_ first: Flight, now: Date) -> String {
        first.arrival <= now ? "conn.goneAskNow" : TravelDay(first).inAir(now) ? "conn.goneAskLanding" : "conn.goneAsk"
    }

    /// Bei größter Schrift kurz und flach, damit der Knopf frei über der Menüleiste steht.
    private var main: some View {
        Button(T(big ? "conn.stepsShort" : "conn.steps"), action: onSteps).buttonStyle(BlockButtonStyle(low: true)).accessibilityIdentifier("nextSteps")
    }

    // MARK: Balken

    private var isShort: Bool { connection.buffer == .short || connection.buffer == .planned }

    /// Farbe des Urteils: grün, knapp, rot.
    static func color(_ buffer: Plan.Buffer) -> Color {
        switch buffer {
        case .good: return Palette.accent
        case .tight, .planned: return Palette.caution
        case .short, .gone: return Palette.danger
        }
    }

    /// Bei größter Schrift steht der Knopf vor dem Balken, damit er ohne Rollen da ist.
    private var early: Bool { big && connection.buffer == .short }

    private var strip: some View {
        VStack(alignment: .leading, spacing: 0) {
            if early {
                Text(title).schrift(.t17b).foregroundStyle(Palette.ink)
                red(Self.words(connection).strong).padding(.top, 4)
                main.padding(.top, 16).padding(.bottom, 40)
            }
            VStack(alignment: .leading, spacing: 0) {
                if early { Text(connection.gapMinutes.hoursMinutes).schrift(.t17b).foregroundStyle(Palette.ink) } else {
                    head
                    if connection.buffer == .short { red(Self.words(connection).strong).padding(.top, 4) } else { verdict.padding(.top, 4) }
                }
                Group { if isShort { shortBar } else { reserveBar } }.padding(.top, 8)
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(spoken)
            .accessibilityAction(named: T("conn.guideWhy"), onGuide)
            ends
            if connection.buffer == .planned { Note(text: T("conn.plannedOK"), top: 8).accessibilityHidden(true) }
            if let hurry = hurry {
                Text(hurry).schrift(connection.buffer == .short ? .t17 : .t15).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true)
                    .padding(.top, connection.buffer == .short ? 12 : 8)
            }
            if connection.buffer == .short, !early { main.padding(.top, 16) }
        }
    }

    @ViewBuilder private var head: some View {
        let gap = connection.gapMinutes.hoursMinutes
        if big {
            Text(title).schrift(.t17b).foregroundStyle(Palette.ink)
            Text(gap).schrift(.t17b).foregroundStyle(Palette.ink)
        } else {
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                Text(title).schrift(.t17b).fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                Text(gap).schrift(.t17b).lineLimit(1).fixedSize()
            }
            .foregroundStyle(Palette.ink)
        }
    }

    /// Das Urteil in einem Satz: fett und farbig, was zählt, dahinter in Tinte der Bezug zum Richtwert.
    static func words(_ c: Plan.Connection) -> (strong: String, rest: String) {
        let spare = c.spareMinutes.hoursMinutes, short = c.shortMinutes.hoursMinutes
        switch c.buffer {
        case .good: return (T("conn.reserve", spare), " " + T("conn.after", c.needMinutes))
        case .tight: return (T("conn.tight", spare), " " + T("conn.after", c.needMinutes))
        case .planned: return (T("conn.planned"), T("conn.plannedBy", short, c.needMinutes))
        case .short, .gone: return (T("conn.short", short), " " + T("conn.shortFor", c.needMinutes))
        }
    }

    /// „über Richtwert 65 min“, zerlegt: Nur der Richtwert selbst ist unterstrichen.
    static func guideParts(_ rest: String, need: Int) -> (before: String, guide: String, after: String) {
        guard let range = rest.range(of: T("conn.guideValue", need), options: .caseInsensitive) else { return ("", rest, "") }
        return (String(rest[..<range.lowerBound]), String(rest[range]), String(rest[range.upperBound...]))
    }

    /// Die ganze Zeile öffnet die Erklärung, 44 hoch, ohne die Seite zu dehnen.
    private var verdict: some View {
        let words = Self.words(connection), parts = Self.guideParts(words.rest, need: connection.needMinutes)
        let strong: Text = Text(words.strong).font(Schrift.t15b.font(at: typeSize)).foregroundColor(Self.color(connection.buffer))
        let guide: Text = Text(parts.guide).underline(true, pattern: .dot, color: Palette.muted)
        let rest: Text = (Text(parts.before) + guide + Text(parts.after)).foregroundColor(Palette.ink)
        return Button(action: onGuide) {
            (strong + rest).schrift(.t15).multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
                .padding(.vertical, 12).contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .padding(.vertical, -12)
        .accessibilityIdentifier("guide")
    }

    private var reserveBar: some View {
        GeometryReader { geo in
            let need = geo.size.width * CGFloat(1 - Self.share(connection))
            Capsule().fill(Self.color(connection.buffer))
            Rectangle().fill(Palette.runwayAhead).frame(width: need)
        }
        .frame(height: 8)
        .clipShape(Capsule())
        .accessibilityHidden(true)
    }

    /// Die zu kurze Bahn: grau bis zum Abflug, dort ein Strich, dahinter gestrichelt, was zum Richtwert fehlt.
    private var shortBar: some View {
        GeometryReader { geo in
            let x = Self.cut(connection, width: geo.size.width), y = geo.size.height / 2
            if x > 6 { Capsule().fill(Palette.runwayAhead).frame(width: x, height: 6).position(x: x / 2, y: y) }
            Path { p in
                p.move(to: CGPoint(x: x + 7, y: y))
                p.addLine(to: CGPoint(x: geo.size.width, y: y))
            }
            .stroke(Self.color(connection.buffer), style: StrokeStyle(lineWidth: 3, dash: [7, 4]))
            Rectangle().fill(Palette.ink).frame(width: 2, height: 18).position(x: x + 1, y: y)
        }
        .frame(height: 18)
        .accessibilityHidden(true)
    }

    // MARK: Zeiten

    @ViewBuilder private var ends: some View {
        let from = Self.arrivalLabel(first, next: next.departure, in: zone), to = Self.nextLabel(next, after: first.arrival, in: zone)
        let short = Self.nextLabel(next, after: first.arrival, in: zone, short: true)
        if big {
            VStack(alignment: .leading, spacing: 0) {
                Text(from + " " + arrives).schrift(.t15).foregroundStyle(Palette.ink).accessibilityHidden(true)
                link {
                    VStack(alignment: .leading, spacing: 0) {
                        HStack(spacing: 8) { Text(T("detail.departure") + " " + leaves).schrift(.t15).foregroundStyle(Palette.ink); Arrow() }
                        Text(to).schrift(.t15).foregroundStyle(Palette.muted)
                    }
                }
            }
            .padding(.top, 8)
        } else if isShort {
            // Bei zu kurzer Zeit zählt nur Ankunft und Abflug; der Richtwert steht dann im Blatt.
            let shows = connection.buffer == .planned
            ViewThatFits(in: .horizontal) {
                underCut(from, to, shows)
                underCut(from, short, shows)
                VStack(alignment: .leading, spacing: 2) {
                    pair(from, arrives, Palette.ink).accessibilityHidden(true)
                    link { HStack(spacing: 6) { pair(T("detail.departure"), leaves, Palette.ink); Arrow() } }
                    if shows { pair(T("conn.guide"), guide, Palette.muted).accessibilityHidden(true) }
                }
                .padding(.top, 8)
            }
        } else {
            ViewThatFits(in: .horizontal) {
                bothEnds(from, to)
                bothEnds(from, short)
            }
            .padding(.top, 8)
        }
    }

    /// Ankunft links, der Abflug unter dem Strich im Balken, dahinter der Richtwert, wenn er zählt.
    private func underCut(_ from: String, _ to: String, _ shows: Bool) -> some View {
        CutCaptions(ratio: CGFloat(connection.gapMinutes) / CGFloat(connection.needMinutes)) {
            moment(arrives, from, .leading).accessibilityHidden(true)
            link { moment(leaves, to, .trailing, arrow: true) }
            if shows { moment(guide, T("conn.guide"), .trailing, color: Palette.muted).accessibilityHidden(true) }
        }
        .padding(.top, 4)
    }

    private func bothEnds(_ from: String, _ to: String) -> some View {
        HStack(alignment: .top, spacing: 8) {
            moment(arrives, from, .leading).accessibilityHidden(true)
            Spacer(minLength: 0)
            link { moment(leaves, to, .trailing, arrow: true) }
        }
    }

    /// Der Anschlussflug steht nur hier und öffnet sich mit einem Tipp; die Fläche ragt unsichtbar über den Text hinaus.
    private func link<Label: View>(@ViewBuilder _ label: () -> Label) -> some View {
        NavigationLink(value: next.uuid) { label().padding(.vertical, 6).contentShape(Rectangle()).padding(.vertical, -6) }
            .buttonStyle(.plain)
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier("connectingFlight")
    }

    private func moment(_ clock: String, _ label: String, _ align: HorizontalAlignment, arrow: Bool = false, color: Color = Palette.ink, sub: Color = Palette.muted) -> some View {
        VStack(alignment: align, spacing: 0) {
            Text(clock).schrift(.t15b).foregroundStyle(color)
            HStack(spacing: 4) {
                Text(label).schrift(.t13).foregroundStyle(sub)
                if arrow { Arrow() }
            }
        }
        .lineLimit(1)
        .accessibilityElement(children: .combine)
    }

    private func pair(_ word: String, _ clock: String, _ color: Color) -> some View {
        let strong: Text = Text(clock).font(Schrift.t15b.font(at: typeSize))
        return (Text(word + " ") + strong).schrift(.t15).foregroundStyle(color)
    }

    // MARK: Sätze

    static func assume(_ c: Plan.Connection) -> String { T("conn.assume", c.walkMinutes, Plan.gateCloseMinutes) }

    private var assumption: String {
        let guide = Self.assume(connection)
        return connection.buffer == .planned ? T("conn.plannedOK") + " " + guide : guide
    }

    /// Bei wenig Zeit: wohin nach der Landung. Ein nach Plan knapper Umstieg braucht das erst am Reisetag.
    private var hurry: String? {
        switch connection.buffer {
        case .good, .gone: return nil
        case .planned where first.departure.daysAhead(of: now, in: first.originAirport?.timeZone) > 0: return nil
        case .planned, .tight, .short: return next.gate.isEmpty ? T("conn.hurryNoGate") : T("conn.hurry", next.gate.unbroken)
        }
    }

    private var spoken: String {
        Self.spoken(connection, title: title, arrival: Self.arrivalLabel(first, next: next.departure, in: zone) + " " + arrives,
                    departure: T("detail.departure") + " " + leaves, assumption: assumption)
    }

    /// „Umstieg Frankfurt, 50 min, 15 min zu wenig für Richtwert 65 min, Ankunft geschätzt 09:15, Abflug 10:05, Richtwert …“.
    static func spoken(_ c: Plan.Connection, title: String, arrival: String, departure: String, assumption: String, verdict: String? = nil) -> String {
        let said = Self.words(c)
        return [title, c.gapMinutes.hoursMinutes, verdict ?? said.strong + said.rest, arrival, departure, assumption].joined(separator: ", ")
    }
}

extension String {
    /// Nummer oder Gate, das nie umbricht.
    var unbroken: String { replacingOccurrences(of: " ", with: "\u{00A0}") }
}

/// Zwei oder drei Beschriftungen unter der zu kurzen Linie: links, rechtsbündig am Strich, rechtsbündig am Ende. Die Wunschbreite ist die, bei der
/// überall 12 Abstand bleibt; passt sie nicht, zeigt `ViewThatFits` die Zeilen darunter.
private struct CutCaptions: Layout {
    /// Lage des Strichs, 0 bis 1.
    let ratio: CGFloat

    private func sizes(_ subviews: Subviews) -> [CGSize] { subviews.map { $0.sizeThatFits(.unspecified) } }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let s = sizes(subviews)
        guard s.count >= 2 else { return .zero }
        let left = (s[0].width + s[1].width + 10) / max(0.01, ratio), right = s.count > 2 ? (s[2].width + 14) / max(0.01, 1 - ratio) : 0
        let least = max(left, right)
        return CGSize(width: max(least, proposal.width ?? least), height: s.map(\.height).max() ?? 0)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard subviews.count >= 2 else { return }
        subviews[0].place(at: bounds.origin, anchor: .topLeading, proposal: .unspecified)
        subviews[1].place(at: CGPoint(x: bounds.minX + bounds.width * ratio + 2, y: bounds.minY), anchor: .topTrailing, proposal: .unspecified)
        if subviews.count > 2 { subviews[2].place(at: CGPoint(x: bounds.maxX, y: bounds.minY), anchor: .topTrailing, proposal: .unspecified) }
    }
}

/// So hoch wie der Inhalt; bei größter Schrift ganz offen.
private struct FittingSheet: ViewModifier {
    @State private var height: CGFloat = 490
    @Environment(\.dynamicTypeSize) private var typeSize

    func body(content: Content) -> some View {
        ScrollView {
            content
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                .rand()
                .padding(.bottom, 20)
                .background(GeometryReader { geo in
                    Color.clear.onAppear { height = geo.size.height }.onChange(of: geo.size.height) { _, new in height = new }
                })
        }
        .scrollBounceBehavior(.basedOnSize)
        .sheetLook()
        .presentationDetents(typeSize.isAccessibilitySize ? [.large] : [.height(height)])
    }
}

/// Kleines Blatt hinter „Richtwert 65 min“: woraus er besteht und was er nicht ist.
struct GuideSheet: View {
    let connection: Plan.Connection
    @Environment(\.dismiss) private var dismiss

    private var title: String {
        let words = T("conn.guideValue", connection.needMinutes)
        return words.prefix(1).uppercased() + words.dropFirst()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            SheetHead(title: title, button: T("action.done")) { dismiss() }
            Text(ConnectionStrip.assume(connection)).schrift(.t17).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true).padding(.top, 12)
            Text(T("conn.guideText")).schrift(.t15).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true).padding(.top, 8)
        }
        .modifier(FittingSheet())
    }
}

/// Blatt „Nächste Schritte“: der erste Schritt hervorgehoben mit dem einen vollen Knopf, die beiden anderen als ganze Zeilen. Nichts darin
/// ist eine Zusage.
struct NextStepsView: View {
    let reason: NextSteps.Reason
    let first: Flight
    let next: Flight
    /// Öffnet den Fall des ersten Flugs.
    let onRights: () -> Void
    @Query private var flights: [Flight]
    @State private var copied = false
    @State private var draft: FlightDraft?
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            SheetHead(title: NextSteps.title(reason), sub: NextSteps.sub(reason, first: first, next: next), button: T("action.done")) { dismiss() }
            if let fact { Text(fact).schrift(.t15).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true).padding(.top, 8) }
            ask.padding(.top, 20)
            VStack(spacing: 0) {
                step(T("steps.new"), T("steps.newText", next.displayNumber.unbroken), id: "stepNew") { draft = FlightDraft(instead: next, after: first) }
                step(T("flights.claim"), T("steps.rightsText", first.destinationAirport?.city ?? first.destination), id: "stepRights") {
                    dismiss()
                    onRights()
                }
                Line()
            }
            .padding(.top, 20)
            Note(text: T("steps.rebookText") + " " + NextSteps.note(reason, first: first, next: next))
        }
        .modifier(FittingSheet())
        .sheet(item: $draft) { d in
            ManualFlightView(draft: d, step: nil, showsNumber: true) { new in
                guard NextSteps.replace(next, with: new, flights: flights, context: context) else { return false }
                dismiss()
                return true
            }
        }
    }

    /// Bei zu kurzer Zeit woraus der Richtwert besteht, bei verlorenem Anschluss die beiden Uhrzeiten.
    private var fact: String? {
        switch reason {
        case .short: return Plan.connection(from: first, to: next).map(ConnectionStrip.assume)
        case .gone:
            let zone = next.originAirport?.timeZone
            return first.arrivalIsEstimate ? T("conn.goneText", next.departure.clock(in: zone), first.arrival.clock(in: zone)) : nil
        case .cancelled: return nil
        }
    }

    private var ask: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(T("steps.rebook")).schrift(.event).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true)
                .dynamicTypeSize(...DynamicTypeSize.accessibility1).accessibilityAddTraits(.isHeader)
            Text(T("steps.first")).schrift(.t17).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true)
            Button(T(copied ? "steps.copied" : "steps.copy"), action: copy).buttonStyle(BlockButtonStyle()).padding(.top, 8)
                .accessibilityIdentifier("stepCopy")
        }
    }

    private func copy() {
        LetterView.put(NextSteps.letter(reason, first: first, next: next))
        Haptics.success()
        UIAccessibility.post(notification: .announcement, argument: T("steps.copied"))
        copied = true
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(3))
            copied = false
        }
    }

    private func step(_ name: String, _ text: String, id: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Row {
                VStack(alignment: .leading, spacing: 2) {
                    Text(name).schrift(.t17b).foregroundStyle(Palette.ink)
                    Text(text).schrift(.t15).foregroundStyle(Palette.muted)
                }
                .multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
            } value: { Arrow() }
            .accessibilityElement(children: .combine)
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier(id)
    }
}
