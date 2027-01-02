import SwiftUI
import PhotoCore

// Neue Gestaltung (`LookVariant.bold`) des Starts: der Reisetag als senkrechte Zeitlinie. Oben das Flugzeug beim nächsten Halt, darunter Abflug, Ankunft,
// Umstieg und der nächste Flug, rechts je eine Uhrzeit. Nur bei einer Änderung steht daneben, was geplant war.

// MARK: Was auf der Bahn steht

/// Ein Umstieg des Tages: von welchem Flug zu welchem.
struct DayTransfer {
    let link: Plan.Connection
    let first: Flight
    let next: Flight
}

/// Eine Zeile der Bahn.
struct DayStop: Identifiable, Equatable {
    enum Mark: Equatable {
        /// Am Boden, vor dem Abflug. Am ersten Halt steht das Flugzeug.
        case lane
        /// Der Abflug.
        case takeoff
        /// Ein Punkt auf der Strecke.
        case ring
        /// Gesperrte Bahn, der Flug ist annulliert.
        case closed
        /// Zwischen Abflug und Ankunft, während man fliegt.
        case air
        case gap(Plan.Buffer)
    }

    let id: String
    let mark: Mark
    var word = ""
    /// Fassungen der Nebenzeile, die liebste zuerst; jede besteht aus ihren Zeilen.
    var subs: [[String]] = []
    /// Gate oder Terminal des Anschlusses: steht in der Nebenzeile und dort fett.
    var gate = ""
    /// Durchgestrichen daneben, nur ab 15 Minuten Änderung.
    var planned = ""
    var clock = ""
    /// Kalendertage nach dem Abflug, von dem die Seite handelt: „+1“.
    var shift = 0
    var strong = false
    var struck = false
    var spoken = ""

    /// Die hervorgehobene Zeit entspricht dem Plan. Gefärbt wird sie nicht: Grün steht auf der Bahn nur an einem Umstieg, der reicht.
    var isOnPlan: Bool { strong && !struck && planned.isEmpty }
    /// „+1“, über die Datumsgrenze „−1“; am selben Tag leer.
    var shiftText: String { shift == 0 ? "" : shift > 0 ? "+\(shift)" : "\u{2212}\(-shift)" }
}

/// Zusammen antippbar: ein Flug oder ein Umstieg.
struct DayPart: Identifiable {
    let id: String
    var flight: UUID?
    var transfer: DayTransfer?
    var stops: [DayStop] = []
    var spoken = ""
}

/// Die Regeln der Bahn, ohne Aussehen.
@MainActor
enum DayPlan {
    // MARK: Umstiege

    /// Der erste Umstieg wie bisher, danach jeder weitere bis zwölf Stunden. Reicht die Zeit irgendwo nicht, endet die Bahn dort; spätere Flüge
    /// stehen dann in der Liste darunter.
    static func chain(from f: Flight, upcoming: [Flight]) -> [DayTransfer] {
        var out: [DayTransfer] = []
        var last = f
        for next in upcoming where next.uuid != f.uuid {
            guard let link = Plan.connection(from: last, to: next) else { break }
            if !out.isEmpty {
                let goesOn = next.stayed != true && next.destination != f.origin && link.gapMinutes <= 12 * 60
                guard goesOn else { break }
            }
            out.append(DayTransfer(link: link, first: last, next: next))
            if link.buffer.isAlarm { break }
            last = next
        }
        return out
    }

    // MARK: Zeilen

    static func parts(_ f: Flight, transfers: [DayTransfer], now: Date) -> [DayPart] {
        var out = [lead(f, now: now)]
        for (i, t) in transfers.enumerated() {
            let id = "gap\(i)"
            out.append(DayPart(id: id, transfer: t, stops: [DayStop(id: id, mark: .gap(t.link.buffer))], spoken: spoken(t, now: now)))
            out.append(onward(t.next, base: f, lands: i + 1 < transfers.count, id: "next\(i)"))
        }
        return out
    }

    /// Der Flug, von dem die Seite handelt. Halte, die vorbei sind, fehlen; in der Luft bleiben Abflug und Ankunft.
    static func lead(_ f: Flight, now: Date) -> DayPart {
        let day = TravelDay(f), flies = day.inAir(now), zone = f.originAirport?.timeZone
        let name = [f.displayNumber.unbroken, f.seat.isEmpty ? "" : T("seat.value", f.seat.unbroken)]
        var stops: [DayStop] = []
        if !flies {
            for s in day.stops where now < s.at.addingTimeInterval(60) {
                let word = DepartureRunway.word(s.kind)
                stops.append(DayStop(id: s.kind.rawValue, mark: .lane, word: word, subs: lines(stops.isEmpty ? name : []), clock: s.at.clock(in: zone),
                                     shift: shift(s.at, zone, from: f), spoken: word + " " + s.at.clock(in: zone, unless: f.departure)))
            }
        }
        stops.append(departure(f, id: "departure", mark: flies ? .ring : .takeoff, word: T("detail.departure"), sub: stops.isEmpty ? name : [], base: f, strong: !flies))
        if flies {
            let minutes = Int(f.arrival.timeIntervalSince(f.departure) / 60)
            let long = T("detail.duration") + " " + minutes.hoursMinutes
            stops.append(DayStop(id: "air", mark: .air, subs: [[long]], spoken: long))
        }
        stops.append(arrival(f, id: "arrival", base: f, strong: flies))
        let said: [String] = [f.displayNumber, f.route] + stops.map(\.spoken)
        return DayPart(id: "lead", flight: f.uuid, stops: stops, spoken: said.joined(separator: ", "))
    }

    /// Der Anschlussflug: Nummer, Ziel, Gate, Abflug. Seine Ankunft steht nur da, wenn dort noch ein Umstieg folgt.
    static func onward(_ f: Flight, base: Flight, lands: Bool, id: String) -> DayPart {
        let gate = f.gate.isEmpty ? "" : T("detail.gate") + "\u{00A0}" + f.gate.unbroken
        let hall = f.terminal.isEmpty || !gate.isEmpty ? "" : T("detail.terminal") + "\u{00A0}" + f.terminal.unbroken
        let town = f.destinationAirport?.town ?? f.destination
        var stops = [departure(f, id: id, mark: .ring, word: f.displayNumber.unbroken, sub: [town, gate, hall], gate: gate.isEmpty ? hall : gate, base: base, strong: false)]
        if lands { stops.append(arrival(f, id: id + "arrival", base: base, strong: false)) }
        let said: [String] = [f.route] + stops.map(\.spoken)
        return DayPart(id: id, flight: f.uuid, stops: stops, spoken: said.joined(separator: ", "))
    }

    /// Annulliert: gesperrte Bahn, beide Zeiten durchgestrichen. Nicht mitgenommen: Der Flug ging, nur ohne einen; dann bleiben die Zeiten stehen.
    static func grounded(_ f: Flight) -> DayPart {
        let a = f.originAirport?.timeZone, b = f.destinationAirport?.timeZone, off = f.isCancelled
        let days = shift(f.scheduledArrival, b, from: f.scheduledDeparture, a)
        let day = days == 0 ? "" : f.scheduledArrival.shortDay(in: b)
        let mark: DayStop.Mark = off ? .closed : .ring
        let stops = [
            DayStop(id: "departure", mark: mark, word: T("detail.departure"), subs: lines([f.originAirport?.town ?? f.origin]),
                    clock: f.scheduledDeparture.clock(in: a), struck: off, spoken: T("detail.departurePlanned") + " " + f.scheduledDeparture.clock(in: a)),
            DayStop(id: "arrival", mark: mark, word: T("detail.arrival"), subs: lines([f.destinationAirport?.town ?? f.destination, day]),
                    clock: f.scheduledArrival.clock(in: b), shift: days, struck: off,
                    spoken: [T("detail.arrivalPlanned") + " " + f.scheduledArrival.clock(in: b), day].filter { !$0.isEmpty }.joined(separator: ", "))
        ]
        let said: [String] = [f.displayNumber, f.route, off ? T("flights.closed.a11y") : ""] + stops.map(\.spoken)
        return DayPart(id: "lead", flight: f.uuid, stops: stops, spoken: said.filter { !$0.isEmpty }.joined(separator: ", "))
    }

    /// Noch kein Flug: dieselbe Bahn ohne Uhrzeiten.
    static var blank: DayPart {
        DayPart(id: "lead", stops: [
            DayStop(id: "boarding", mark: .lane, word: T("runway.boarding")),
            DayStop(id: "departure", mark: .takeoff, word: T("detail.departure")),
            DayStop(id: "arrival", mark: .ring, word: T("detail.arrival"))
        ])
    }

    private static func departure(_ f: Flight, id: String, mark: DayStop.Mark, word: String, sub: [String], gate: String = "", base: Flight, strong: Bool) -> DayStop {
        let zone = f.originAirport?.timeZone, late = f.departureDelayMinutes
        let changed = abs(late) >= 15
        let delay = changed ? T(late > 0 ? "day.later" : "flights.earlier", abs(late).hoursMinutes) : ""
        let parts = sub + [delay]
        let said: [String] = [word + " " + f.departure.clock(in: zone, unless: base.departure), FlightsView.planned(f) ?? ""] + parts
        return DayStop(id: id, mark: mark, word: word, subs: lines(parts), gate: gate, planned: changed ? f.scheduledDeparture.clock(in: zone) : "",
                       clock: f.departure.clock(in: zone), shift: shift(f.departure, zone, from: base), strong: strong,
                       spoken: said.filter { !$0.isEmpty }.joined(separator: ", "))
    }

    /// „Ankunft“, darunter „Frankfurt, geschätzt“, wo es eng ist „FRA, geschätzt“; an einem anderen Tag mit Datum.
    private static func arrival(_ f: Flight, id: String, base: Flight, strong: Bool) -> DayStop {
        let zone = f.destinationAirport?.timeZone, town = f.destinationAirport?.town ?? f.destination
        let days = shift(f.arrival, zone, from: base)
        let day = days != 0 || f.arrivalNeedsDay ? f.arrival.shortDay(in: zone) : ""
        func named(_ place: String) -> String { f.arrivalIsEstimate ? T("day.guess", place) : place }
        var subs = lines([named(town), day])
        if town != f.destination { subs += lines([named(f.destination), day]) }
        let changed = abs(f.arrivalDelayMinutes) >= 15
        let planned = changed ? f.scheduledArrival.clock(in: zone) : ""
        let word = T("detail.arrival"), clock = f.arrival.clock(in: zone)
        let said: [String] = [word + " " + clock, named(town), day, changed ? T("detail.planned", planned) : ""]
        return DayStop(id: id, mark: .ring, word: word, subs: subs, planned: planned, clock: clock, shift: days, strong: strong,
                       spoken: said.filter { !$0.isEmpty }.joined(separator: ", "))
    }

    private static func lines(_ parts: [String]) -> [[String]] {
        let filled = parts.filter { !$0.isEmpty }
        return filled.isEmpty ? [] : DotText.breaks(filled)
    }

    private static func shift(_ at: Date, _ zone: TimeZone?, from f: Flight) -> Int { shift(at, zone, from: f.departure, f.originAirport?.timeZone) }

    /// Unterschied der beiden Kalendertage, jeder an seinem Ort abgelesen. Über die Datumsgrenze auch −1.
    static func shift(_ at: Date, _ zone: TimeZone?, from base: Date, _ baseZone: TimeZone?) -> Int {
        var plain = Calendar(identifier: .gregorian)
        plain.timeZone = .gmt
        func day(_ date: Date, _ tz: TimeZone?) -> Date? {
            var there = Calendar(identifier: .gregorian)
            there.timeZone = tz ?? .current
            return plain.date(from: there.dateComponents([.year, .month, .day], from: date))
        }
        guard let from = day(base, baseZone), let to = day(at, zone) else { return 0 }
        return plain.dateComponents([.day], from: from, to: to).day ?? 0
    }

    // MARK: Worte zum Umstieg

    struct Words: Equatable {
        let title: String
        /// Vor dem Richtwert, fett in der Farbe des Urteils.
        var strong = ""
        var before = ""
        /// „Richtwert 65 min“, unterstrichen und mit „i“: Dahinter steht, woraus er besteht.
        var guide = ""
        var after = ""
        /// Was dazu noch zu sagen ist.
        var more: [String] = []
    }

    static func words(_ t: DayTransfer, now: Date) -> Words {
        let c = t.link, gap = c.gapMinutes.hoursMinutes, guide = T("conn.guideValue", c.needMinutes)
        let hurry = t.next.gate.isEmpty ? T("conn.hurryNoGate") : T("conn.hurry", t.next.gate.unbroken)
        switch c.buffer {
        case .good:
            // Gebaut wie die anderen Fälle: „45 min Reserve, Richtwert 65 min“. Grün wie die Linie daneben, sonst ist auf der Bahn nichts grün.
            return Words(title: T("conn.title", gap), strong: T("conn.reserve", c.spareMinutes.hoursMinutes), before: ", ", guide: guide)
        case .tight:
            let title = T("state.tight")
            return Words(title: title.prefix(1).localizedUppercase + title.dropFirst(), before: gap + ", ", guide: guide, more: [hurry])
        case .planned:
            // Ein nach Plan knapper Umstieg braucht den Weg erst am Reisetag.
            let today = t.first.departure.daysAhead(of: now, in: t.first.originAirport?.timeZone) <= 0
            return Words(title: T("conn.planned"), before: T("conn.title", gap) + ", ", guide: guide, more: [T("conn.plannedOK")] + (today ? [hurry] : []))
        case .short:
            return Words(title: T("day.short", c.shortMinutes.hoursMinutes), before: gap + ", ", guide: guide)
        case .gone:
            return Words(title: T(t.first.arrival > now ? "conn.gone" : "conn.goneLanded", t.next.displayNumber.unbroken), before: T(ConnectionStrip.askKey(t.first, now: now)))
        }
    }

    private static func spoken(_ t: DayTransfer, now: Date) -> String {
        let zone = t.next.originAirport?.timeZone, words = Self.words(t, now: now)
        guard t.link.buffer != .gone else { return words.title + ". " + words.before }
        let place = T("conn.title", t.next.originAirport?.city ?? t.next.origin)
        let said = ConnectionStrip.spoken(t.link, title: place, arrival: ConnectionStrip.arrivalLabel(t.first, next: t.next.departure, in: zone) + " " + t.first.arrival.clock(in: zone),
                                          departure: T("detail.departure") + " " + t.next.departure.clock(in: zone), assumption: ConnectionStrip.assume(t.link),
                                          verdict: t.link.buffer == .good ? words.strong + words.before + words.guide : nil)
        return ([said] + words.more).joined(separator: ", ")
    }
}

// MARK: Kopf

/// Titel, darunter groß das Gate, bei einem anderen Tag das Datum. Für VoiceOver ein Element.
struct DayHead: View {
    let title: String
    var strong = ""
    var rest: [String] = []
    var line: [String] = []
    /// Rot, eigene Zeile: Der Zubringer ging ohne einen.
    var bad = ""
    var spoken = ""

    @MainActor
    static func of(_ f: Flight, flights: [Flight], now: Date) -> DayHead {
        let day = TravelDay(f), next = day.next(now), inAir = next.kind == .arrival
        let a = f.originAirport?.timeZone, city = f.originAirport?.city ?? f.origin
        let title = next.title(from: now, in: inAir ? f.destinationAirport?.timeZone : a)
        var head = DayHead(title: title)
        if Plan.risk(for: f, in: flights) != nil { head.bad = T("state.risk") }
        if inAir {
            head.line = [T("hero.to", f.destinationAirport?.city ?? f.destination), T("flights.underway")]
        } else {
            let gate = f.gate.isEmpty ? "" : T("detail.gate") + "\u{00A0}" + f.gate.unbroken
            let hall = f.terminal.isEmpty ? "" : T("detail.terminal") + "\u{00A0}" + f.terminal.unbroken
            head.strong = gate.isEmpty ? hall : gate
            if !gate.isEmpty, !hall.isEmpty { head.rest = [hall] }
            let feeder = StartPage.feeder(of: f, in: flights, now: now)
            if let feeder, feeder.actualArrival == nil {
                // „Umstieg Frankfurt · laut Plan gelandet“
                head.line = T("flights.connecting", city).components(separatedBy: " · ")
            } else if f.departure.daysAhead(of: now, in: a) > 0 || head.strong.isEmpty {
                head.line = [f.departure.departureTitle(from: now, city: city, in: a), f.departure.shortDay(in: a)]
            } else {
                head.rest.append(city)
            }
        }
        if f.isSample { head.line.append(f.sampleMark) }
        let date = f.departure.day(.dateTime.weekday(.wide).day().month(.wide), in: a)
        let said: [String] = [title, head.strong] + head.rest + head.line + [head.bad, date]
        head.spoken = said.filter { !$0.isEmpty }.joined(separator: ", ")
        return head
    }

    private static let titel = Schrift(face: .head, size: 32, line: 38, style: .largeTitle)
    private static let titelKlein = Schrift(face: .head, size: 29, line: 34, style: .largeTitle)

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            PageTitle(text: title, schrift: Screen.isSmall ? Self.titelKlein : Self.titel)
            if !strong.isEmpty {
                ViewThatFits(in: .horizontal) {
                    HStack(alignment: .firstTextBaseline, spacing: 7) { place }
                    VStack(alignment: .leading, spacing: 0) { place }
                }
            }
            if !line.isEmpty { DotText(line).schrift(.t15).foregroundStyle(Palette.side).padding(.top, 2) }
            if !bad.isEmpty {
                Text(bad).schrift(.t17b).foregroundStyle(Palette.danger).fixedSize(horizontal: false, vertical: true).padding(.top, 2)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spoken)
        .accessibilityAddTraits(.isHeader)
    }

    @ViewBuilder private var place: some View {
        Text(strong).schrift(.urgent).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true)
        if !rest.isEmpty { DotText(rest).schrift(.t17).foregroundStyle(Palette.side) }
    }
}

// MARK: Bahn

private struct DayBounds: PreferenceKey {
    static let defaultValue: [String: Anchor<CGRect>] = [:]
    static func reduce(value: inout [String: Anchor<CGRect>], nextValue: () -> [String: Anchor<CGRect>]) {
        value.merge(nextValue()) { _, new in new }
    }
}

/// Maße nach dem Entwurf; kleine iPhones und die größte Schrift haben eigene.
private struct DaySizes {
    let lane: CGFloat
    /// Beginn der Texte.
    let text: CGFloat
    let plane: CGFloat
    let row: CGFloat
    let gap: CGFloat
    let now: CGFloat
    let clock: CGFloat
    let strong: CGFloat
    let planned: CGFloat

    @MainActor
    static func of(big: Bool) -> DaySizes {
        let small = Screen.isSmall
        if big { return DaySizes(lane: 26, text: 40, plane: 22, row: 60, gap: 80, now: 0, clock: 30, strong: 32, planned: 20) }
        return small ? DaySizes(lane: 28, text: 44, plane: 24, row: 50, gap: 64, now: 80, clock: 28, strong: 30, planned: 18)
            : DaySizes(lane: 30, text: 50, plane: 26, row: 70, gap: 92, now: 92, clock: 32, strong: 34, planned: 20)
    }
}

/// Der Reisetag von oben nach unten. Ein Tipp auf einen Flug öffnet ihn, ein Tipp auf den Umstieg erklärt den Richtwert.
struct DayRunway: View {
    let parts: [DayPart]
    let now: Date
    /// Anteil des Flugs, der laut Plan geflogen ist; 1: gelandet.
    var share: Double = 0
    var onGuide: (Plan.Connection) -> Void = { _ in }
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var big: Bool { typeSize.isAccessibilitySize }
    private var sizes: DaySizes { DaySizes.of(big: big) }
    private var stops: [DayStop] { parts.flatMap(\.stops) }
    /// Zwei Spalten nur, wenn sich eine Zeit geändert hat.
    private var changed: Bool { stops.contains { !$0.planned.isEmpty } }
    /// Fällt eine Zeit auf einen anderen Tag, bekommt „+1“ eine eigene schmale Spalte: So stehen alle Ziffern weiter untereinander.
    private var dayColumn: CGFloat { !big && stops.contains { $0.shift != 0 } ? 20 : 0 }
    /// Ohne Uhrzeiten ist es nur das leere Bild.
    private var isBlank: Bool { stops.allSatisfy(\.clock.isEmpty) }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if changed, !big { columns }
            ForEach(parts) { part($0) }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .backgroundPreferenceValue(DayBounds.self) { anchors in
            GeometryReader { geo in
                let rows: [DayDrawing.Spot] = stops.compactMap { stop in
                    anchors[stop.id].map { DayDrawing.Spot(mark: stop.mark, frame: geo[$0]) }
                }
                DayDrawing(rows: rows, width: sizes.lane, plane: sizes.plane, share: share, isBlank: isBlank)
            }
            .allowsHitTesting(false)
            .accessibilityHidden(true)
        }
        .accessibilityHidden(isBlank)
    }

    /// „Geplant“ und „Gilt jetzt“ über den Uhrzeiten; vorgelesen wird es bei jeder Zeit.
    private var columns: some View {
        HStack(alignment: .firstTextBaseline, spacing: 14) {
            Spacer(minLength: sizes.text)
            Text(T("day.planned")).schrift(.t15).foregroundStyle(Palette.side)
            Text(T("day.now")).schrift(.t15b).foregroundStyle(Palette.ink).frame(minWidth: sizes.now - 8, alignment: .trailing)
        }
        .padding(.trailing, dayColumn)
        .lineLimit(1)
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .frame(minHeight: 24)
        .accessibilityHidden(true)
    }

    @ViewBuilder private func part(_ p: DayPart) -> some View {
        if let t = p.transfer {
            if t.link.buffer == .gone {
                gap(p, t).accessibilityElement(children: .ignore).accessibilityLabel(p.spoken)
            } else {
                Button { onGuide(t.link) } label: {
                    gap(p, t).accessibilityElement(children: .ignore).accessibilityLabel(p.spoken)
                }
                .buttonStyle(.plain)
                .accessibilityHint(T("conn.guideWhy"))
                .accessibilityIdentifier("guide")
            }
        } else if let id = p.flight {
            NavigationLink(value: id) {
                rows(p).accessibilityElement(children: .ignore).accessibilityLabel(p.spoken)
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier(p.id == "lead" ? "nextFlight" : "connectingFlight")
        } else {
            rows(p)
        }
    }

    private func rows(_ p: DayPart) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(p.stops) { stop in
                row(stop)
                    .frame(maxWidth: .infinity, minHeight: height(stop), alignment: .leading)
                    .anchorPreference(key: DayBounds.self, value: .bounds) { [stop.id: $0] }
            }
        }
        .contentShape(Rectangle())
    }

    private func height(_ stop: DayStop) -> CGFloat { stop.mark == .air ? sizes.gap - 16 : sizes.row }

    // MARK: Eine Zeile

    @ViewBuilder private func row(_ stop: DayStop) -> some View {
        if big {
            VStack(alignment: .leading, spacing: 0) {
                word(stop)
                if !stop.clock.isEmpty {
                    HStack(alignment: .firstTextBaseline, spacing: 14) {
                        if !stop.planned.isEmpty { before(stop.planned) }
                        clock(stop)
                    }
                    .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                }
                sub(stop)
            }
            .padding(.leading, sizes.text).padding(.vertical, 8)
        } else {
            HStack(spacing: 0) {
                VStack(alignment: .leading, spacing: 0) {
                    word(stop)
                    sub(stop)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.leading, sizes.text)
                if !stop.planned.isEmpty { before(stop.planned).padding(.leading, 9).layoutPriority(1) }
                if stop.mark != .air {
                    Group { if stop.clock.isEmpty { dashes } else { clock(stop) } }
                        .frame(minWidth: sizes.now + dayColumn, alignment: .trailing).padding(.leading, 6).layoutPriority(1)
                }
            }
            .padding(.vertical, 4)
        }
    }

    @ViewBuilder private func word(_ stop: DayStop) -> some View {
        if !stop.word.isEmpty {
            Text(stop.word).schrift(.t17b).foregroundStyle(isBlank ? Palette.muted : Palette.ink).fixedSize(horizontal: false, vertical: true)
        }
    }

    /// Die erste Fassung, die passt; zuletzt darf die liebste zwischen den Wörtern umbrechen.
    @ViewBuilder private func sub(_ stop: DayStop) -> some View {
        if let whole = stop.subs.first {
            ViewThatFits(in: .horizontal) {
                ForEach(stop.subs.indices, id: \.self) { i in
                    VStack(alignment: .leading, spacing: 0) {
                        ForEach(stop.subs[i].indices, id: \.self) { n in marked(stop.subs[i][n], stop.gate).lineLimit(1) }
                    }
                }
                marked(whole.joined(separator: " "), stop.gate).fixedSize(horizontal: false, vertical: true)
            }
            .multilineTextAlignment(.leading)
            .schrift(.t15).foregroundStyle(Palette.side)
        }
    }

    /// Das Gate des Anschlusses fett und dunkel: Dorthin muss man beim Umsteigen.
    private func marked(_ line: String, _ gate: String) -> Text {
        guard !gate.isEmpty, let range = line.range(of: gate) else { return Text(line) }
        let before = String(line[..<range.lowerBound]), after = String(line[range.upperBound...])
        let strong: Text = Text(gate).font(Schrift.t15b.font(at: typeSize)).foregroundColor(Palette.ink)
        return Text(before) + strong + Text(after)
    }

    /// Die Uhrzeit, rechts daneben „+1“, wenn sie auf einen anderen Tag fällt.
    private func clock(_ stop: DayStop) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 3) {
            digits(stop)
            if stop.shift != 0 || dayColumn > 0 {
                Text(verbatim: stop.shiftText).schrift(.t13b).foregroundStyle(Palette.ink).lineLimit(1).fixedSize()
                    .dynamicTypeSize(...(big ? DynamicTypeSize.accessibility1 : .large))
                    .frame(width: dayColumn > 0 ? dayColumn - 3 : nil, alignment: .leading)
            }
        }
    }

    private func digits(_ stop: DayStop) -> some View {
        let face = stop.strong ? Schrift(face: .head, size: sizes.strong, line: 36, style: .title2) : Schrift.light(sizes.clock, 36)
        let color: Color = stop.struck ? Palette.muted : Palette.ink
        return Text(stop.clock).schrift(face).foregroundStyle(color).lineLimit(1).fixedSize()
            .contentTransition(.numericText())
            .animation(Moving.animation(.easeInOut(duration: 0.3), reduced: reduceMotion), value: stop.clock)
            .overlay { if stop.struck { strike } }
            .dynamicTypeSize(...(big ? DynamicTypeSize.accessibility1 : .xLarge))
    }

    private func before(_ text: String) -> some View {
        Text(text).schrift(Schrift(face: .text, size: sizes.planned, line: 26, style: .title2)).foregroundStyle(Palette.muted).lineLimit(1).fixedSize()
            .overlay { strike }
            .dynamicTypeSize(...(big ? DynamicTypeSize.accessibility1 : .xLarge))
    }

    private var strike: some View {
        Capsule().fill(Palette.danger).frame(height: 2).padding(.horizontal, -3).rotationEffect(.degrees(-13))
    }

    private var dashes: some View {
        HStack(spacing: 6) {
            ForEach(0..<4, id: \.self) { _ in Capsule().fill(Palette.ghost).frame(width: 12, height: 2.5) }
        }
    }

    // MARK: Umstieg

    private static let titel = Schrift(face: .head, size: 24, line: 28, style: .title2)
    private static let titelKlein = Schrift(face: .head, size: 22, line: 25, style: .title2)

    private func gap(_ p: DayPart, _ t: DayTransfer) -> some View {
        let words = DayPlan.words(t, now: now), tone = ConnectionStrip.color(t.link.buffer)
        return VStack(alignment: .leading, spacing: 2) {
            Text(words.title).schrift(Screen.isSmall ? Self.titelKlein : Self.titel).foregroundStyle(t.link.buffer == .good ? Palette.ink : tone)
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            note(words, tone).schrift(noteFace.plain)
            ForEach(words.more, id: \.self) { Text($0).schrift(.t15).foregroundStyle(Palette.ink) }
        }
        .multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
        .padding(.leading, sizes.text).padding(.vertical, 8)
        .frame(maxWidth: .infinity, minHeight: sizes.gap, alignment: .leading)
        .contentShape(Rectangle())
        .anchorPreference(key: DayBounds.self, value: .bounds) { [p.id: $0] }
    }

    /// Wie die anderen Nebenzeilen, damit „45 min Reserve, Richtwert 65 min“ mit dem „i“ auch auf schmalen iPhones in eine Zeile passt.
    private var noteFace: (plain: Schrift, strong: Schrift) { big ? (.t17, .t17b) : (.t15, .t15b) }

    /// Die ganze Zeile öffnet die Erklärung; Unterstreichung und „i“ in der Farbe aller Knöpfe zeigen, dass man tippen kann.
    private func note(_ words: DayPlan.Words, _ tone: Color) -> Text {
        let strong: Text = Text(words.strong).font(noteFace.strong.font(at: typeSize)).foregroundColor(tone)
        let before: Text = Text(words.before).foregroundColor(Palette.ink)
        let guide: Text = Text(words.guide).underline(true, color: Palette.accent).foregroundColor(Palette.ink)
        let sign: Text = words.guide.isEmpty ? Text(verbatim: "") : Text(verbatim: "\u{202F}") + Text(Image(systemName: "info.circle")).font(.footnote).foregroundColor(Palette.accent)
        let after: Text = Text(words.after).foregroundColor(Palette.ink)
        return strong + before + guide + sign + after
    }
}

/// Alles links der Texte: das Flugzeug am nächsten Halt, Punkte und Strecke dazwischen. Die Lage folgt den Zeilen, wie hoch sie auch werden.
private struct DayDrawing: View {
    struct Spot {
        let mark: DayStop.Mark
        let frame: CGRect
    }

    let rows: [Spot]
    let width: CGFloat
    let plane: CGFloat
    let share: Double
    let isBlank: Bool

    private var middle: CGFloat { width / 2 }

    var body: some View {
        Canvas { ctx, _ in
            closed(ctx)
            course(ctx)
        }
    }

    // MARK: Gesperrte Bahn

    private func tarmac(_ ctx: GraphicsContext, _ top: CGFloat, _ end: CGFloat) {
        ctx.fill(Path(CGRect(x: 0, y: top, width: width, height: end - top)), with: .color(Palette.surface))
        for x in [0, width - 1.5] { ctx.fill(Path(CGRect(x: x, y: top, width: 1.5, height: end - top)), with: .color(Palette.runwayAhead)) }
    }

    /// So sperrt man echte Bahnen: mit Kreuzen.
    private func closed(_ ctx: GraphicsContext) {
        let shut = rows.filter { $0.mark == .closed }
        guard let first = shut.first, let last = shut.last else { return }
        tarmac(ctx, first.frame.minY + 4, last.frame.maxY - 4)
        let arm = width * 0.28
        for spot in shut {
            let y = spot.frame.midY
            var p = Path()
            p.move(to: CGPoint(x: middle - arm, y: y - arm))
            p.addLine(to: CGPoint(x: middle + arm, y: y + arm))
            p.move(to: CGPoint(x: middle + arm, y: y - arm))
            p.addLine(to: CGPoint(x: middle - arm, y: y + arm))
            ctx.stroke(p, with: .color(Palette.ink), style: StrokeStyle(lineWidth: 4, lineCap: .round))
        }
    }

    // MARK: Strecke

    private func course(_ ctx: GraphicsContext) {
        var from: CGFloat?
        var buffer: Plan.Buffer?
        var flies = false
        for spot in rows {
            let y = spot.frame.midY
            switch spot.mark {
            case .closed: break
            case .lane, .takeoff:
                // Das Flugzeug wartet am nächsten Halt; jeder weitere bis zum Abflug ist ein Punkt.
                if let from {
                    line(ctx, from, y - 11, Palette.ghost, StrokeStyle(lineWidth: 3, dash: [7, 5]))
                    ring(ctx, y)
                } else { draw(ctx, at: y) }
                from = y + (from == nil ? plane / 2 + 4 : 11)
            case .air: flies = true
            case .gap(let b): buffer = b
            case .ring:
                let landed = flies && share >= 1
                if let from {
                    let to = y - (landed ? plane / 2 + 3 : 11)
                    if flies { flown(ctx, from, to) } else { way(ctx, from, to, buffer) }
                }
                if landed { draw(ctx, at: y) } else { ring(ctx, y) }
                from = y + (landed ? plane / 2 + 3 : 11)
                buffer = nil
                flies = false
            }
        }
    }

    private func line(_ ctx: GraphicsContext, _ from: CGFloat, _ to: CGFloat, _ color: Color, _ style: StrokeStyle) {
        guard to > from else { return }
        var p = Path()
        p.move(to: CGPoint(x: middle, y: from))
        p.addLine(to: CGPoint(x: middle, y: to))
        ctx.stroke(p, with: .color(color), style: style)
    }

    /// Reicht der Umstieg, ist die Linie durchgezogen; sonst gestrichelt in der Farbe des Urteils, das daneben in Worten steht.
    private func way(_ ctx: GraphicsContext, _ from: CGFloat, _ to: CGFloat, _ buffer: Plan.Buffer?) {
        guard let buffer else { return line(ctx, from, to, Palette.ghost, StrokeStyle(lineWidth: 3, dash: [7, 5])) }
        let style = buffer == .good ? StrokeStyle(lineWidth: 4) : StrokeStyle(lineWidth: 4, dash: [7, 5])
        line(ctx, from, to, ConnectionStrip.color(buffer), style)
    }

    private func flown(_ ctx: GraphicsContext, _ from: CGFloat, _ to: CGFloat) {
        guard share < 1 else { return line(ctx, from, to, Palette.ink, StrokeStyle(lineWidth: 3)) }
        let room = max(0, to - from - plane - 6), at = from + 3 + plane / 2 + room * CGFloat(max(0, share))
        line(ctx, from, at - plane / 2 - 3, Palette.ink, StrokeStyle(lineWidth: 3))
        line(ctx, at + plane / 2 + 3, to, Palette.ghost, StrokeStyle(lineWidth: 3, dash: [7, 5]))
        draw(ctx, at: at)
    }

    private func ring(_ ctx: GraphicsContext, _ y: CGFloat) {
        let ring = Path(ellipseIn: CGRect(x: middle - 8, y: y - 8, width: 16, height: 16))
        ctx.fill(ring, with: .color(Palette.paper))
        ctx.stroke(ring, with: .color(isBlank ? Palette.ghost : Palette.ink), lineWidth: 3)
    }

    /// Das Flugzeug von oben, Nase nach unten.
    private func draw(_ ctx: GraphicsContext, at y: CGFloat) {
        var layer = ctx
        layer.translateBy(x: middle, y: y)
        layer.rotate(by: .degrees(90))
        let box = CGRect(x: -plane / 2, y: -plane / 2, width: plane, height: plane)
        layer.fill(GlyphShape(glyph: .plane).path(in: box), with: .color(isBlank ? Palette.ghost : Palette.ink))
    }
}
