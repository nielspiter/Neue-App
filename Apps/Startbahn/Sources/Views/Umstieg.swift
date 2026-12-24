import SwiftUI
import UIKit
import PhotoCore

/// Umstieg im Maß: grau, was Weg und Gateschluss brauchen, grün die Reserve bis zum Abflug. Reicht die Zeit nicht, ist die Linie so lang wie
/// der Richtwert; am Strich geht der Anschluss, dahinter gestrichelt, was fehlt. Der Richtwert ist eine Annahme der App und heißt auch so.
struct ConnectionStrip: View {
    let connection: Plan.Connection
    let first: Flight
    let next: Flight
    let now: Date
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

    /// „LH 400 → JFK“, geht er erst am nächsten Tag, mit Tag davor.
    static func nextLabel(_ next: Flight, after arrival: Date, in tz: TimeZone?) -> String {
        let flight = next.displayNumber + " → " + next.destination
        return next.departure.daysAhead(of: arrival, in: tz) > 0 ? next.departure.shortDay(in: tz) + " · " + flight : flight
    }

    var body: some View {
        Group {
            if connection.buffer == .gone { gone.transition(.opacity) } else { strip.transition(.opacity) }
        }
        .animation(Moving.animation(.easeInOut(duration: reduceMotion ? 0.2 : 0.3), reduced: false), value: connection.buffer == .gone)
    }

    // MARK: Anschluss weg

    /// Kein Balken und keine Dauer mehr: was ist und was jetzt zu tun ist. Der Text öffnet weiter den Anschlussflug.
    private var gone: some View {
        VStack(alignment: .leading, spacing: 0) {
            NavigationLink(value: next.uuid) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(title).schrift(.t17b).foregroundStyle(Palette.ink)
                    Text(T("conn.gone", next.displayNumber.unbroken)).schrift(.event).foregroundStyle(Palette.danger)
                        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                    Text(T("conn.goneText", leaves, arrives)).schrift(.t15).foregroundStyle(Palette.ink)
                }
                .multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
                .accessibilityElement(children: .combine)
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("connectingFlight")
            Button(T("conn.steps"), action: onSteps).buttonStyle(BlockButtonStyle()).padding(.top, 16)
                .accessibilityIdentifier("nextSteps")
        }
    }

    // MARK: Balken

    private var isShort: Bool { connection.buffer == .short || connection.buffer == .planned }

    private var strip: some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 0) {
                head
                verdict.padding(.top, 4)
                Group { if isShort { shortBar } else { reserveBar } }.padding(.top, 8)
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(spoken)
            ends
            Note(text: assumption, top: 8).accessibilityHidden(true)
            if let hurry = hurry {
                Text(hurry).schrift(.t15).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true).padding(.top, 4)
            }
            if connection.buffer == .short {
                Button(T("conn.steps"), action: onSteps).buttonStyle(LinkStyle()).accessibilityIdentifier("nextSteps")
            }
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

    private var verdict: some View {
        let words = Self.words(connection)
        let color: Color = connection.buffer == .good ? Palette.accent : connection.buffer.isAlarm ? Palette.danger : Palette.ink
        let strong: Text = Text(words.strong).font(Schrift.t15b.font(at: typeSize)).foregroundColor(color)
        let rest: Text = Text(words.rest).foregroundColor(Palette.ink)
        return (strong + rest).schrift(.t15).fixedSize(horizontal: false, vertical: true)
    }

    private var reserveBar: some View {
        GeometryReader { geo in
            let need = geo.size.width * CGFloat(1 - Self.share(connection))
            Capsule().fill(Palette.accent)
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
            .stroke(connection.buffer.isAlarm ? Palette.danger : Palette.muted, style: StrokeStyle(lineWidth: 3, dash: [7, 4]))
            Rectangle().fill(Palette.ink).frame(width: 2, height: 18).position(x: x + 1, y: y)
        }
        .frame(height: 18)
        .accessibilityHidden(true)
    }

    // MARK: Zeiten

    @ViewBuilder private var ends: some View {
        let from = Self.arrivalLabel(first, next: next.departure, in: zone), to = Self.nextLabel(next, after: first.arrival, in: zone)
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
            let color = connection.buffer.isAlarm ? Palette.danger : Palette.muted
            ViewThatFits(in: .horizontal) {
                CutCaptions(ratio: CGFloat(connection.gapMinutes) / CGFloat(connection.needMinutes)) {
                    moment(arrives, from, .leading).accessibilityHidden(true)
                    link { moment(leaves, to, .trailing, arrow: true) }
                    moment(guide, T("conn.guide"), .trailing, color: color, sub: color).accessibilityHidden(true)
                }
                .padding(.top, 4)
                VStack(alignment: .leading, spacing: 2) {
                    pair(from, arrives, Palette.ink).accessibilityHidden(true)
                    link { HStack(spacing: 6) { pair(T("detail.departure"), leaves, Palette.ink); Arrow() } }
                    pair(T("conn.guide"), guide, color).accessibilityHidden(true)
                }
                .padding(.top, 8)
            }
        } else {
            HStack(alignment: .top, spacing: 8) {
                moment(arrives, from, .leading).accessibilityHidden(true)
                Spacer(minLength: 0)
                link { moment(leaves, to, .trailing, arrow: true) }
            }
            .padding(.top, 8)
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

    private var assumption: String {
        let guide = T("conn.assume", connection.walkMinutes, Plan.gateCloseMinutes)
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
    static func spoken(_ c: Plan.Connection, title: String, arrival: String, departure: String, assumption: String) -> String {
        let said = Self.words(c)
        return [title, c.gapMinutes.hoursMinutes, said.strong + said.rest, arrival, departure, assumption].joined(separator: ", ")
    }
}

extension String {
    /// Nummer oder Gate, das nie umbricht.
    var unbroken: String { replacingOccurrences(of: " ", with: "\u{00A0}") }
}

/// Drei Beschriftungen unter der zu kurzen Linie: links, rechtsbündig am Strich, rechtsbündig am Ende. Die Wunschbreite ist die, bei der
/// überall 12 Abstand bleibt; passt sie nicht, zeigt `ViewThatFits` die Zeilen darunter.
private struct CutCaptions: Layout {
    /// Lage des Strichs, 0 bis 1.
    let ratio: CGFloat

    private func sizes(_ subviews: Subviews) -> [CGSize] { subviews.map { $0.sizeThatFits(.unspecified) } }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let s = sizes(subviews)
        guard s.count == 3 else { return .zero }
        let left = (s[0].width + s[1].width + 10) / max(0.01, ratio), right = (s[2].width + 14) / max(0.01, 1 - ratio)
        let least = max(left, right)
        return CGSize(width: max(least, proposal.width ?? least), height: s.map(\.height).max() ?? 0)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard subviews.count == 3 else { return }
        subviews[0].place(at: bounds.origin, anchor: .topLeading, proposal: .unspecified)
        subviews[1].place(at: CGPoint(x: bounds.minX + bounds.width * ratio + 2, y: bounds.minY), anchor: .topTrailing, proposal: .unspecified)
        subviews[2].place(at: CGPoint(x: bounds.maxX, y: bounds.minY), anchor: .topTrailing, proposal: .unspecified)
    }
}

/// Blatt „Nächste Schritte“: drei Wege, überall dieselben. Nichts darin ist eine Zusage.
struct NextStepsView: View {
    let reason: NextSteps.Reason
    let first: Flight
    let next: Flight
    /// Öffnet den Fall des ersten Flugs.
    let onRights: () -> Void
    @State private var copied = false
    @State private var height: CGFloat = 490
    @State private var draft: FlightDraft?
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                SheetHead(title: NextSteps.title(reason), sub: NextSteps.sub(reason, first: first, next: next), button: T("action.done")) { dismiss() }
                VStack(spacing: 0) {
                    step(T("steps.rebook"), T("steps.rebookText"), T(copied ? "steps.copied" : "steps.copy"), id: "stepCopy", action: copy)
                    step(T("steps.new"), T("steps.newText", next.displayNumber.unbroken), T("action.enter"), id: "stepNew") { draft = FlightDraft(flight: next) }
                    step(T("flights.claim"), T("steps.rightsText", first.destinationAirport?.city ?? first.destination), T("action.open"), id: "stepRights") {
                        dismiss()
                        onRights()
                    }
                    Line()
                }
                .padding(.top, 16)
                Note(text: NextSteps.note(reason, first: first, next: next))
            }
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            .rand()
            .padding(.bottom, 20)
            .background(GeometryReader { geo in
                Color.clear.onAppear { height = geo.size.height }.onChange(of: geo.size.height) { _, new in height = new }
            })
        }
        .scrollBounceBehavior(.basedOnSize)
        .sheetLook()
        // So hoch wie der Inhalt.
        .presentationDetents(typeSize.isAccessibilitySize ? [.large] : [.height(height)])
        .sheet(item: $draft) { d in
            ManualFlightView(draft: d, step: nil, showsNumber: true) { new in
                new.apply(to: next)
                dismiss()
            }
        }
    }

    private func copy() {
        UIPasteboard.general.string = NextSteps.letter(reason, first: first, next: next)
        Haptics.success()
        UIAccessibility.post(notification: .announcement, argument: T("steps.copied"))
        copied = true
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(3))
            copied = false
        }
    }

    /// Name und Handlung in einer Zeile, darunter der Satz über die ganze Breite.
    private func step(_ name: String, _ text: String, _ action: String, id: String, action run: @escaping () -> Void) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Line()
            VStack(alignment: .leading, spacing: 2) {
                let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0))
                                                          : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 12))
                layout {
                    Text(name).schrift(.t17b).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Button(action, action: run).buttonStyle(LinkStyle(schrift: .t15b, reach: true)).fixedSize()
                        .accessibilityLabel(name + ", " + action).accessibilityIdentifier(id)
                }
                Text(text).schrift(.t15).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true)
            }
            .padding(.vertical, 14)
        }
    }
}
