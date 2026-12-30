import SwiftUI
import SwiftData
import PhotoCore

/// Fluggastrechte (SOLL.md V1, eigener Nutzen gegen Apple 4.3). Oben die Summe, darunter der jüngste offene Fall mit seiner Bahn und
/// dem einen Knopf, dann die übrigen Flüge. Der Prüfer bleibt immer gratis.
struct RightsView: View {
    @Environment(AppNav.self) private var nav
    @Query(sort: \Flight.scheduledDeparture, order: .reverse) private var flights: [Flight]
    @State private var path: [UUID] = []
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.jetzt) private var now
    @State private var more = false

    private var big: Bool { typeSize.isAccessibilitySize }
    /// Vergangene oder gestörte eigene Flüge, die geprüft werden können. Beispiele bleiben draußen: Hier geht es um echtes Geld.
    private var candidates: [Claim] { Self.claims(flights, now: now) }

    /// Eine Reise in einer Buchung ist ein Fall und zählt einmal, auch solange die Frage danach offen ist.
    static func claims(_ flights: [Flight], now: Date) -> [Claim] {
        Trips(flights).claims(for: flights.filter { $0.isRightsCase(now: now) })
    }

    /// Ohne Betrag, aber nicht erledigt: Hier kann etwas zustehen.
    static func needsAdvice(_ c: Claim) -> Bool { [.advise, .unclear, .movedForward, .ukRules].contains(c.rights.verdict) }

    /// Zählt zur Summe: ein Betrag steht fest, ist noch nicht gefordert, und die Ankunft ist eingetragen, nicht geschätzt.
    static func counts(_ c: Claim) -> Bool { c.rights.amount > 0 && c.claimedAt == nil && !c.isEstimate }

    var body: some View {
        let all = candidates, open = all.filter { Self.counts($0) }
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    head(all, open: open)
                    if let first = open.first { firstCase(first).padding(.top, big ? 16 : 24) }
                    others(all, without: open.first?.last.uuid)
                    if !all.isEmpty { legal }
                }
                .titlePlace().rand().padding(.bottom, 16)
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            }
            .statusGround()
            .background(Palette.paper)
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: UUID.self) { id in
                if let f = flights.first(where: { $0.uuid == id }) { RightsDetailView(flight: f).id(id) }
            }
            .onAppear(perform: openRequested)
            .onChange(of: nav.rightsFlight) { _, _ in openRequested() }
            #if DEBUG
            .task { await openShot() }
            #endif
        }
    }

    /// Mit offenem Geld die Summe, sonst was ist: nichts offen, oder nur noch Fragen. Nie „0 €“.
    @ViewBuilder private func head(_ all: [Claim], open: [Claim]) -> some View {
        if !open.isEmpty {
            VStack(alignment: .leading, spacing: 4) {
                TitleBlock(title: T("rights.title"), sub: open.count == 1 ? T("rights.possible.one") : T("rights.possible", open.count))
                BigAmount(Double(open.reduce(0) { $0 + $1.rights.amount }).money())
            }
            .accessibilityElement(children: .combine)
        } else if all.contains(where: { Self.openKey($0, now: now) != nil || Self.needsAdvice($0) }) {
            TitleBlock(title: T("rights.title"), sub: T("rights.none.sub"))
        } else {
            TitleBlock(title: T("rights.none.title"), sub: T("rights.none.sub"))
            if !big { EmptyDelayLine().padding(.top, 24) }
            Text(T("rights.none.text")).schrift(.t17).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true).padding(.top, 24)
            if all.isEmpty {
                // Wer wegen eines alten Flugs kommt, trägt ihn hier ein.
                Button(T("rights.checkPast")) { nav.past = true; nav.tab = .add }
                    .buttonStyle(BlockButtonStyle()).padding(.top, 24).accessibilityIdentifier("checkPast")
            }
        }
    }

    /// Der jüngste offene Fall: Name, Tag, Bahn, der eine Knopf.
    private func firstCase(_ c: Claim) -> some View {
        let depends = Self.dependsOnCause(c)
        let parts = big ? [Self.summary(c), depends ? T("rights.causeOpen") : ""] : [c.day, c.delayOnRunway != nil ? "" : Self.summary(c), depends ? T("rights.causeOpen") : ""]
        return VStack(alignment: .leading, spacing: 0) {
            NameText(name: c.name, parts: parts)
            if let late = c.delayOnRunway { DelayLine(minutes: late).padding(.top, 8) }
            // Er öffnet den Fall mit dem Schreiben.
            Button(T("rights.demand", Double(c.rights.amount).money())) { path = [c.last.uuid] }
                .buttonStyle(BlockButtonStyle()).padding(.top, 16)
                .accessibilityIdentifier("claimNow")
            Text(T(depends ? "rights.byCause" : "rights.likelyPerPerson")).schrift(.t13).foregroundStyle(Palette.muted)
                .multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity).padding(.top, 8)
        }
    }

    static func dependsOnCause(_ c: Claim) -> Bool {
        if case .depends = c.rights.verdict { return true }
        return false
    }

    @ViewBuilder private func others(_ all: [Claim], without first: UUID?) -> some View {
        let rest = all.filter { $0.last.uuid != first }
        if !rest.isEmpty {
            if first != nil { SectionTitle(text: T("rights.others")) }
            VStack(spacing: 0) {
                ForEach(rest, id: \.last.uuid) { c in NavigationLink(value: c.last.uuid) { row(c) }.buttonStyle(.plain) }
                Line()
            }
            .padding(.top, first == nil ? 24 : 0)
        }
    }

    /// Ein Satz, „Mehr“ direkt dahinter; die ganze Zeile klappt auf.
    private var legal: some View {
        let word: Text = Text(T(more ? "action.less" : "action.more")).font(Schrift.t13b.font(at: typeSize)).foregroundColor(Palette.accent)
        return VStack(alignment: .leading, spacing: 0) {
            Button { more.toggle() } label: {
                (Text(T("rights.short") + " ") + word).schrift(.t13).foregroundStyle(Palette.muted)
                    .multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading).contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("rightsMore")
            if more { RightsExplained() }
        }
        // 12 bis zum Satz: Die Tippfläche ragt darüber hinaus.
        .padding(.top, big ? 12 : -1)
    }

    private func openRequested() {
        guard let id = nav.rightsFlight else { return }
        nav.rightsFlight = nil
        path = [id]
    }

    #if DEBUG
    /// Nur für Bildschirmfotos (`-shotCase EW9581`): diesen Fall öffnen, sobald die Beispiele da sind.
    private func openShot() async {
        guard ShotTime.isShot, let number = UserDefaults.standard.string(forKey: "shotCase") else { return }
        for _ in 0..<40 where path.isEmpty {
            try? await Task.sleep(for: .milliseconds(300))
            if let f = flights.first(where: { $0.number == number }) { path = [f.uuid] }
        }
    }
    #endif

    private func row(_ c: Claim) -> some View {
        Row(stacks: true) {
            NameText(name: c.name, parts: [c.day, Self.summary(c)])
        } value: {
            HStack(spacing: 8) { value(c); Arrow() }
        }
        .accessibilityElement(children: .combine)
    }

    /// Die offene Frage einer Zeile, wenn noch etwas fehlt. Eine geschätzte Ankunft ist noch keine Antwort.
    static func openKey(_ c: Claim, now: Date = .now) -> String? {
        if c.awaitsArrival { return c.hasLanded(now) ? "rights.addArrival" : "rights.afterLanding" }
        if c.flewLeg != nil { return c.hasLanded(now) ? "rights.flewAsk" : "rights.afterLanding" }
        switch c.rights.verdict {
        case .needsBooking: return "rights.bookingAsk"
        case .needsStay: return "rights.stayAsk"
        case .needsAirline: return "rights.airlineAsk"
        case .needsNotice: return "rights.noticeAsk"
        case .needsReroute: return "rights.rerouteAsk"
        default: return nil
        }
    }

    /// Betrag mit seiner Bedingung, was schon gefordert ist, kein Anspruch oder die offene Frage.
    private func value(_ c: Claim) -> some View {
        let r = c.rights
        return VStack(alignment: big ? .leading : .trailing, spacing: 2) {
            if let key = Self.openKey(c, now: now) {
                Text(T(key)).schrift(.t15b).foregroundStyle(Palette.accent)
                claimedNote(c)
            } else if r.amount > 0 {
                Text(Double(r.amount).money()).schrift(.t17b).foregroundStyle(Palette.ink)
                Text(c.claimedAt.map { T("rights.claimed", $0.dayMonth()) } ?? T(Self.dependsOnCause(c) ? "rights.byCause.short" : "rights.likely"))
                    .schrift(.t13).foregroundStyle(Palette.muted)
            } else {
                Text(T(Self.tagKey(r.verdict)))
                    .schrift(.t17).foregroundStyle(Palette.muted)
                claimedNote(c)
            }
        }
        .multilineTextAlignment(big ? .leading : .trailing)
        .fixedSize(horizontal: !big, vertical: true)
    }

    /// Schon gefordert, ganz oder zum Teil: Das steht auch neben einer offenen Frage.
    @ViewBuilder private func claimedNote(_ c: Claim) -> some View {
        if let at = c.claimedAt { Text(T("rights.claimed", at.dayMonth())).schrift(.t13).foregroundStyle(Palette.muted) }
    }

    static func tagKey(_ verdict: Eu261.Verdict) -> String {
        switch verdict {
        case .ukRules: return "rights.ukTag"
        case .movedForward: return "rights.earlyTag"
        case .unclear: return "rights.unclearTag"
        case .advise: return "rights.adviseTag"
        default: return "rights.noClaim"
        }
    }

    /// „3 h 41 min später“, „annulliert“ oder „pünktlich“. Ohne Angabe behauptet die App keine Pünktlichkeit.
    static func summary(_ c: Claim) -> String {
        if c.legs.count == 1, c.first.isMissed { return T("state.missed") }
        switch c.input.disruption {
        case .cancellation: return T("state.cancelled")
        case .deniedBoarding: return T("disruption.deniedBoarding")
        default:
            let late = c.input.arrivalDelayMinutes ?? 0
            if c.input.departureEarlierMinutes > 60, late < 180 { return T("rights.earlier", c.input.departureEarlierMinutes.hoursMinutes) }
            if late > 0 { return T("rights.later", late.hoursMinutes) }
            // Verpasst, und die Ankunft am letzten Ziel steht noch nicht da.
            if c.booking != .alone { return c.input.arrivalDelayMinutes == nil ? T("disruption.delay") : T("rights.onTime") }
            if c.first.actualArrival == nil { return c.first.disruption == .delay ? T("disruption.delay") : "" }
            return T("rights.onTime")
        }
    }
}

/// Der volle Hinweis hinter „Mehr“: die Regel, was die Frist und was ein offener Grund bedeuten.
struct RightsExplained: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(T("rights.intro") + " " + T("rights.disclaimer"))
            Text(T("rights.deadline") + ": " + T("rights.deadlineNote"))
            Text(T("rights.causeOpenText"))
        }
        .schrift(.t13).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true)
    }
}

// MARK: Wer flog

/// „Wer hat den Flug durchgeführt?“ Bei Abflug außerhalb und Ankunft in der EU hängt alles daran, und die Flugnummer sagt es nicht.
enum CarrierChoice {
    static func long(_ f: Flight, _ c: Eu261.Carrier) -> String {
        switch c {
        case .ticket: return T("carrier.ticket", f.airline?.name ?? f.airlineCode)
        case .otherEU: return T("carrier.otherEU")
        case .otherOutside: return T("carrier.otherOutside")
        }
    }

    /// Der kurze Wert, wenn die Antwort als Zeile dasteht.
    static func short(_ f: Flight, _ c: Eu261.Carrier) -> String {
        switch c {
        case .ticket: return f.airline?.name ?? long(f, c)
        case .otherEU: return T("carrier.short.EU")
        case .otherOutside: return T("carrier.short.outside")
        }
    }
}

/// „Alle Flüge in einer Buchung?“ bei genau einem Umstieg, als Zeile weiter änderbar.
struct BookingRow: View {
    let legs: [Flight]

    var body: some View {
        let answers = legs.dropFirst().map(\.bookedTogether)
        let now: Bool? = answers.contains(nil) ? nil : answers.allSatisfy { $0 == true }
        MenuRow(text: T("rights.booking"), selection: Binding<Bool?>(get: { now }, set: { Claim.answer($0, for: legs) }),
                options: [.init(true, T("rights.booking.yes"), short: T("answer.yes")), .init(false, T("rights.booking.no"), short: T("answer.no")), .init(nil, T("answer.open"))])
    }
}

/// Bei mehreren Umstiegen für jeden eine Zeile: „OS 111 + LH 400: eine Buchung“.
struct BookingLegRow: View {
    let before: Flight
    @Bindable var flight: Flight

    var body: some View {
        MenuRow(text: T("rights.bookingLeg", Claim.numbers([before, flight])), selection: $flight.bookedTogether,
                options: [.init(true, T("answer.yes")), .init(false, T("answer.no")), .init(nil, T("answer.open"))])
    }
}

/// „Mit LH 400 geflogen“: weiter änderbar. „Nein“ verknüpft einen späteren Flug auf derselben Strecke.
struct FlewRow: View {
    let flight: Flight
    let flights: [Flight]

    var body: some View {
        let now: Bool? = flight.link == .answer ? false : flight.flew
        MenuRow(text: T("rights.flew", flight.displayNumber.unbroken), selection: Binding<Bool?>(get: { now }, set: { Claim.answerFlew($0, for: flight, in: flights) }),
                options: [.init(true, T("answer.yes")), .init(false, T("answer.no")), .init(nil, T("answer.open"))])
    }
}

/// „Aufenthalt in Hamburg“: nur umgestiegen oder dort geblieben, weiter änderbar.
struct StayRow: View {
    @Bindable var flight: Flight

    var body: some View {
        MenuRow(text: T("rights.stay", flight.originAirport?.city ?? flight.origin), selection: $flight.stayed,
                options: [.init(false, T("rights.stay.no")), .init(true, T("rights.stay.yes")), .init(nil, T("answer.open"))])
    }
}

struct CarrierQuestion: View {
    @Bindable var flight: Flight

    var body: some View {
        AnswerList(options: Eu261.Carrier.allCases.map { ($0, CarrierChoice.long(flight, $0)) }, chosen: flight.carrier) { flight.carrier = $0 }
    }
}

struct CarrierRow: View {
    @Bindable var flight: Flight
    /// Bei mehreren Strecken steht die Flugnummer dabei.
    var isNamed = false

    private var options: [MenuRow<Eu261.Carrier?>.Option] {
        var all: [MenuRow<Eu261.Carrier?>.Option] = Eu261.Carrier.allCases.map {
            MenuRow<Eu261.Carrier?>.Option($0, CarrierChoice.long(flight, $0), short: CarrierChoice.short(flight, $0))
        }
        all.append(MenuRow<Eu261.Carrier?>.Option(nil, T("answer.open")))
        return all
    }

    var body: some View {
        MenuRow(text: (isNamed ? flight.displayNumber.unbroken + ": " : "") + T("rights.operatedBy"), selection: Binding(get: { flight.carrier }, set: { flight.carrier = $0 }), options: options)
    }
}

/// Die Airline der Nummer flog selbst, und die App kennt sie nicht: Dann entscheidet ihr Sitz.
struct SeatQuestion: View {
    @Bindable var flight: Flight
    @State private var unsure = false

    var body: some View {
        AnswerList(options: [(1, T("rights.seat.yes")), (0, T("rights.seat.no")), (-1, T("answer.open"))], chosen: unsure ? -1 : nil) { choice in
            unsure = choice < 0
            flight.airlineInEU = choice < 0 ? nil : choice == 1
        }
    }
}

/// Dieselbe Erklärung als Blatt, vom Flug aus. Hängt sie daran, wer fliegt, steht zuerst die Frage und darunter, was die Antwort heißt.
struct RightsInfo: View {
    @Bindable var flight: Flight
    let flights: [Flight]
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                HeadInScroll(head: head)
                if flight.asksCarrier { carrier.padding(.top, 12) }
                Text(T("rights.intro")).schrift(.t17).foregroundStyle(Palette.ink).padding(.top, 16)
                Text(T("rights.disclaimer")).schrift(.t15).foregroundStyle(Palette.muted).padding(.top, 12)
            }
            .fixedSize(horizontal: false, vertical: true)
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            .rand().padding(.bottom, 24).underHead()
        }
        .pinnedHead(head)
        .sheetLook()
        .presentationDetents(flight.asksCarrier ? [.large] : [.medium, .large])
    }

    private var head: SheetHead {
        SheetHead(title: flight.asksCarrier && flight.carrier == nil ? T("rights.carrierQuestion") : T("rights.yours"), sub: Self.outcome(flight, flights: flights) ?? "",
                  button: T("action.done")) { dismiss() }
    }

    @ViewBuilder private var carrier: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("rights.carrierNote")).schrift(.t15).foregroundStyle(Palette.ink).padding(.bottom, 16)
            if flight.carrier == nil { CarrierQuestion(flight: flight) } else {
                CarrierRow(flight: flight)
                Line()
                if flight.carrier == .ticket, flight.airline == nil {
                    SectionTitle(text: T("rights.seat.title", flight.airlineCode))
                    if flight.airlineInEU == nil { SeatQuestion(flight: flight) } else { SeatRow(flight: flight) }
                }
            }
        }
    }

    /// Was bei diesem Flug gilt, ehe er stattfindet: das Versprechen, „gilt nicht“ oder, solange es offen ist, nichts.
    /// Ist der Flug Teil einer Reise, gilt der Betrag nur für ihn allein: In einer Buchung zählt die ganze Strecke.
    static func outcome(_ f: Flight, flights: [Flight]) -> String? {
        if let promise = Eu261.promise(f) {
            let alone = !f.isSample && Plan.trip(with: f, in: flights).count > 1
            return T(alone ? "rights.promiseAlone" : "rights.promise", promise.hours, Double(promise.amount).money())
        }
        return Eu261.delayRule(f.rightsInput) == .outside ? T("rights.outside") : nil
    }
}

/// Der beantwortete Sitz, weiter änderbar.
struct SeatRow: View {
    @Bindable var flight: Flight

    var body: some View {
        MenuRow(text: T("rights.seat.title", flight.airlineCode), selection: $flight.airlineInEU,
                options: [.init(true, T("rights.seat.yes")), .init(false, T("rights.seat.no")), .init(nil, T("answer.open"))])
    }
}

/// Wie lange vorher die Annullierung mitgeteilt wurde, im Fall und unter „Ändern“.
struct NoticeRow: View {
    @Bindable var flight: Flight

    private var options: [MenuRow<Notice?>.Option] {
        var all: [MenuRow<Notice?>.Option] = Notice.allCases.map { MenuRow<Notice?>.Option($0, $0.text) }
        all.append(MenuRow<Notice?>.Option(nil, T("answer.open")))
        return all
    }

    var body: some View {
        MenuRow(text: T("rights.notice"),
                selection: Binding<Notice?>(get: { flight.cancellationNoticeDays.map { Notice(days: $0) } }, set: { flight.cancellationNoticeDays = $0?.rawValue }),
                options: options)
    }
}

// MARK: Ein Fall

/// Ein Aufbau für alle Fälle (`RightsCase`): Titel ist das Ergebnis oder die offene Frage, dann Betrag, Bahn, Antworten oder Knopf, Gründe, Frist.
struct RightsDetailView: View {
    @Bindable var flight: Flight
    @Environment(AppNav.self) private var nav
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.jetzt) private var now
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query private var flights: [Flight]
    /// Im Blatt gelöscht: erst das Blatt schließen, dann den Flug entfernen.
    @State private var gone: Flight?
    @State private var editing: Editing?
    @State private var writing = false
    @State private var fixing: Fixing?
    @State private var unsure = false
    /// „Teils“ gewählt: ab dann je Umstieg fragen.
    @State private var parts = false

    /// Welchen Flug das Blatt „Ändern“ zeigt und wo es aufgeht.
    struct Editing: Identifiable {
        let flight: Flight
        let start: FlightEditView.Start
        var id: String { flight.uuid.uuidString + start.rawValue }
    }

    /// Ein Flug, dessen Flughafen die Tabelle nicht kennt, unter „Strecke und Zeiten“.
    struct Fixing: Identifiable {
        let flight: Flight
        let draft: FlightDraft
        var id: UUID { draft.id }
    }

    var body: some View {
        let claim = Claim.of(flight, in: flights)
        let c = RightsCase.make(claim, now: now, parts: parts)
        VStack(spacing: 0) {
            // Mehrere Flüge: Jeder steht unten als Zeile und öffnet dort sein „Ändern“.
            PageBar { if claim.flights.count == 1 { BarButton(T("detail.edit")) { edit(flight, .top) }.accessibilityIdentifier("correctFlight") } }
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    head(c, claim)
                    if let late = c.delay, !typeSize.isAccessibilitySize {
                        DelayLine(minutes: late, counts: claim.delayOnRunway != nil).padding(.top, 12)
                    }
                    if let q = c.question {
                        answers(q, claim).padding(.top, 16)
                        if unsure { Text(T("rights.adviseOpen")).schrift(.t15b).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true).padding(.top, 12) }
                    }
                    actions(c, claim)
                    details(c, claim)
                    if Self.canUnmark(c) { unmark(claim) }
                    Note(text: T("rights.disclaimer"))
                }
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                .rand().padding(.bottom, 16)
            }
            .shotBottom()
        }
        .background(Palette.paper)
        .toolbar(.hidden, for: .navigationBar)
        .sheet(item: $editing, onDismiss: {
            guard let f = gone else { return }
            gone = nil
            let last = f.uuid == flight.uuid
            guard let removal = Removal.remove(f, from: flights, context: context) else { return }
            nav.removal = removal
            if last { dismiss() }
        }) { e in FlightEditView(flight: e.flight, start: e.start) { gone = e.flight } }
        .sheet(isPresented: $writing) { LetterView(claim: claim, amount: c.amount) }
        .sheet(item: $fixing) { x in
            ManualFlightView(draft: x.draft, step: nil, showsNumber: true) {
                $0.apply(to: x.flight, among: flights)
                Plan.relink(after: x.flight, in: flights)
                return context.keep(tells: false)
            }
        }
        #if DEBUG
        .task { await openShot() }
        #endif
    }

    /// Die Zeilen des Falls und die Flüge der Reise, zwei benannte Gruppen. Steht darüber eine Frage, bekommen auch die Zeilen einen Titel: Sonst
    /// lägen zwei Linien mit leerem Streifen übereinander.
    @ViewBuilder private func details(_ c: RightsCase, _ claim: Claim) -> some View {
        let legs = c.lines.filter { if case .leg = $0 { return true } else { return false } }, rows = c.lines.filter { !legs.contains($0) }
        if !rows.isEmpty {
            if c.question != nil { SectionTitle(text: T("edit.mine")) }
            VStack(spacing: 0) {
                ForEach(Array(rows.enumerated()), id: \.offset) { _, line in row(line, claim) }
                Line()
            }
            // Unter einem Textknopf schließt die Liste direkt an.
            .padding(.top, c.question != nil || c.action == .letter || claim.claimedAt != nil && c.amount > 0 ? 0 : 24)
        }
        if !legs.isEmpty {
            SectionTitle(text: T("rights.tripFlights"))
            VStack(spacing: 0) {
                ForEach(Array(legs.enumerated()), id: \.offset) { _, line in row(line, claim) }
                Line()
            }
        }
    }

    private func edit(_ f: Flight, _ start: FlightEditView.Start) { editing = Editing(flight: f, start: start) }

    // MARK: Kopf

    @ViewBuilder private func head(_ c: RightsCase, _ claim: Claim) -> some View {
        // Bei größter Schrift ohne Bahn: Die Verspätung steht dann in der Unterzeile.
        let late = typeSize.isAccessibilitySize ? c.delay.map { T("rights.later", $0.hoursMinutes) } ?? "" : ""
        VStack(alignment: .leading, spacing: 0) {
            PageTitle(text: c.title)
            let number = claim.numbers, day = claim.day, route = claim.townRoute
            // Dort fehlt für die Strecke der Platz: Man hört sie, zu sehen ist sie in der Liste und unter „Ändern“.
            let named = claim.legs.count > 1 && claim.booking != .alone ? [number, day] : [number + ", " + day]
            DotText(typeSize.isAccessibilitySize ? named + [late, flight.sampleMark] : [number, route, day, flight.sampleMark])
                .schrift(.t15).foregroundStyle(Palette.muted).padding(.top, 2)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel([number, route, day, late, flight.sampleMark].filter { !$0.isEmpty }.joined(separator: ", "))
            if c.amount > 0 {
                VStack(alignment: .leading, spacing: 2) {
                    BigAmount(Double(c.amount).money())
                    Text(c.note).schrift(.t15).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true)
                    if !c.basis.isEmpty { Text(c.basis).schrift(.t15).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true) }
                    if !c.reply.isEmpty { DotText(c.reply.components(separatedBy: " · ")).schrift(.t15b).foregroundStyle(Palette.ink) }
                }
                .padding(.top, 4)
                .accessibilityElement(children: .combine)
            } else if !c.note.isEmpty {
                if c.replyLeads { DotText(c.reply.components(separatedBy: " · ")).schrift(.t15b).foregroundStyle(Palette.ink).padding(.top, 12) }
                Text(c.note).schrift(.t15).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true).padding(.top, c.replyLeads ? 4 : 12)
                if !c.basis.isEmpty { Text(c.basis).schrift(.t15).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true).padding(.top, 4) }
                if !c.reply.isEmpty, !c.replyLeads { DotText(c.reply.components(separatedBy: " · ")).schrift(.t15b).foregroundStyle(Palette.ink).padding(.top, 4) }
            }
        }
    }

    // MARK: Antworten

    @ViewBuilder private func answers(_ q: RightsCase.Question, _ claim: Claim) -> some View {
        let subject = claim.subject
        switch q {
        case .stay:
            AnswerList(options: [(0, T("rights.stay.no")), (1, T("rights.stay.yes")), (-1, T("answer.open"))], chosen: unsure ? -1 : nil) { choice in
                unsure = choice < 0
                claim.stayAt?.stayed = choice < 0 ? nil : choice == 1
            }
        case .booking:
            // „Teils“ nur, wo es mehr als einen Umstieg gibt.
            let some: [(Int, String)] = claim.legs.count > 2 ? [(2, T("rights.booking.some"))] : []
            let plain: [(Int, String)] = [(1, T("rights.booking.yes")), (0, T("rights.booking.no"))]
            AnswerList(options: plain + some + [(-1, T("answer.open"))], chosen: unsure ? -1 : nil) { choice in
                unsure = choice < 0
                parts = choice == 2
                if !parts { Claim.answer(choice < 0 ? nil : choice == 1, for: claim.legs) }
            }
        case .bookingLeg(let id):
            AnswerList(options: [(1, T("rights.booking.yes")), (0, T("rights.booking.no")), (-1, T("answer.open"))], chosen: unsure ? -1 : nil) { choice in
                unsure = choice < 0
                if let leg = claim.legs.first(where: { $0.uuid == id }) { leg.bookedTogether = choice < 0 ? nil : choice == 1 }
            }
        case .flew(let id):
            AnswerList(options: [(1, T("answer.yes")), (0, T("answer.no")), (-1, T("answer.open"))], chosen: unsure ? -1 : nil) { choice in
                unsure = choice < 0
                if let f = flights.first(where: { $0.uuid == id }) { Claim.answerFlew(choice < 0 ? nil : choice == 1, for: f, in: flights) }
            }
        case .carrier: CarrierQuestion(flight: claim.carrierLeg)
        case .seat: SeatQuestion(flight: claim.carrierLeg)
        case .notice:
            AnswerList(options: Notice.allCases.map { ($0.rawValue, $0.text) } + [(-1, T("answer.open"))], chosen: unsure ? -1 : nil) { choice in
                unsure = choice < 0
                subject.cancellationNoticeDays = choice < 0 ? nil : choice
            }
        case .rerouted:
            AnswerList(options: [(0, T("answer.no")), (1, T("rights.rerouted.yes")), (-1, T("answer.open"))],
                       chosen: subject.rerouted == true ? 1 : unsure ? -1 : nil) { choice in
                unsure = choice < 0
                subject.rerouted = choice < 0 ? nil : choice == 1
                // Steht der Ersatzflug schon mit seiner Ankunft da, ist nichts mehr einzutragen.
                let known = Claim.of(flight, in: flights)
                if choice == 1, known.input.arrivalDelayMinutes == nil { edit(known.arriving, .arrival) }
            }
        case .rerouteDeparture:
            AnswerList(options: Self.departures.map { ($0.0, T($0.1)) }) { subject.rerouteEarlierMinutes = $0 }
        }
    }

    /// Wie viel früher der Ersatzflug abflog (Art. 5 Abs. 1 c).
    private static let departures: [(Int, String)] = [(0, "reroute.same"), (60, "reroute.hour1"), (120, "reroute.hour2"), (180, "reroute.more")]

    private static var departureOptions: [MenuRow<Int?>.Option] {
        var all: [MenuRow<Int?>.Option] = departures.map { MenuRow<Int?>.Option($0.0, T($0.1)) }
        all.append(MenuRow<Int?>.Option(nil, T("answer.open")))
        return all
    }

    // MARK: Knöpfe

    @ViewBuilder private func actions(_ c: RightsCase, _ claim: Claim) -> some View {
        switch c.action {
        case .letter:
            main(T("rights.letter"), id: "openLetter", top: 24) { writing = true }
            // Mit Abstand: Sonst klebt der Text an der Linie darunter, bei größter Schrift auch am Hauptknopf.
            Button(T("rights.markClaimed")) { claim.markClaimed(letterCopied: false, now: now) }
                .buttonStyle(BlockButtonStyle(outlined: true, follows: true)).accessibilityIdentifier("markClaimed").padding(.bottom, 12)
        case .enterArrival: main(T("rights.addArrival"), id: "addArrival") { edit(claim.arriving, .arrival) }
        case .whatHappened: main(T("rights.addDetails"), id: "whatHappened") { edit(claim.subject, .what) }
        case .chooseAirport:
            main(T("rights.chooseAirport"), id: "chooseAirport") {
                let f = claim.first.originAirport == nil ? claim.first : claim.last
                fixing = Fixing(flight: f, draft: FlightDraft(flight: f))
            }
        case nil:
            if c.amount > 0 {
                Button(T("rights.letterView")) { writing = true }.buttonStyle(BlockButtonStyle(outlined: true))
                    .accessibilityIdentifier("openLetter").padding(.top, typeSize.isAccessibilitySize ? 20 : 12).padding(.bottom, 12)
            }
        }
    }

    private func main(_ title: String, id: String, top: CGFloat = 16, action: @escaping () -> Void) -> some View {
        Button(title, action: action).buttonStyle(BlockButtonStyle()).padding(.top, top).accessibilityIdentifier(id)
    }

    /// Gefordert, und es ist nichts mehr zu tun: Nur dann lässt sich der Vermerk hier zurücknehmen.
    static func canUnmark(_ c: RightsCase) -> Bool { c.action == nil && c.amount > 0 }

    /// Eine Korrektur, kein nächster Schritt: darum als letzte Zeile. Die Linie darüber hat schon die Liste.
    private func unmark(_ claim: Claim) -> some View {
        VStack(spacing: 0) {
            Button { claim.unmarkClaimed() } label: { Row(T("rights.unmarkClaimed"), muted: true, line: false) { EmptyView() } }
                .buttonStyle(.plain).accessibilityIdentifier("markClaimed")
            Line()
        }
    }

    // MARK: Zeilen

    @ViewBuilder private func row(_ line: RightsCase.Line, _ claim: Claim) -> some View {
        let subject = claim.subject
        switch line {
        case .carrier: CarrierRow(flight: claim.carrierLeg, isNamed: claim.outside.count > 1)
        case .otherCarrier(let id):
            if let f = claim.outside.first(where: { $0.uuid == id }) {
                CarrierRow(flight: f, isNamed: true)
                if f.carrier == .ticket, f.airline == nil, f.airlineInEU != nil { SeatRow(flight: f) }
            }
        case .stay(let id): if let f = claim.stays.first(where: { $0.uuid == id }) { StayRow(flight: f) }
        case .seat: SeatRow(flight: claim.carrierLeg)
        case .booking: BookingRow(legs: claim.linked)
        case .bookingLeg(let id):
            if let i = claim.linked.firstIndex(where: { $0.uuid == id }), i > 0 { BookingLegRow(before: claim.linked[i - 1], flight: claim.linked[i]) }
        case .flew(let id): if let f = claim.flewAnswers.first(where: { $0.uuid == id }) { FlewRow(flight: f, flights: flights) }
        case .notice: NoticeRow(flight: subject)
        case .leg(let id): if let f = claim.flights.first(where: { $0.uuid == id }) { legRow(f) }
        case .cause:
            MenuRow(text: T("edit.cause"), selection: Binding(get: { subject.causeRaw }, set: { subject.causeRaw = $0 }),
                    options: Eu261.Cause.allCases.map { .init($0.rawValue, T($0.titleKey), short: T($0.shortKey)) })
        case .rerouted:
            MenuRow(text: T("rights.check.rerouted"), selection: Binding<Bool?>(get: { claim.input.rerouted }, set: { subject.rerouted = $0 }),
                    options: [.init(false, T("answer.no")), .init(true, T("answer.yes")), .init(nil, T("answer.open"))])
        case .rerouteDeparture:
            MenuRow(text: T("rights.rerouteQuestion"), selection: Binding<Int?>(get: { subject.rerouteEarlierMinutes }, set: { subject.rerouteEarlierMinutes = $0 }),
                    options: Self.departureOptions)
        case .deadline:
            // Bei größter Schrift steht das Datum darunter, sonst zerreißt es „Richtwert Deutschland“.
            Row(stacks: true) {
                VStack(alignment: .leading, spacing: 0) {
                    RowText(text: T("rights.deadline"))
                    Text(T("rights.deadline.guide")).schrift(.t13).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true)
                }
            } value: {
                // Am Abflugort gelesen, sonst stünde nach einem Abflug in New York der 1. Januar da. Immer eine Zeile.
                Text(claim.rights.deadline.dayMonthYear(in: claim.first.originAirport?.timeZone)).schrift(.t17).foregroundStyle(Palette.ink)
                    .lineLimit(1).fixedSize()
            }
            .accessibilityElement(children: .combine)
        case .check(let text, let passed): Row(text) { CheckMark(passed: passed) }.accessibilityElement(children: .combine)
        case .fact(let text, let value): Row(text, stacks: true) { factValue(line, value) }.accessibilityElement(children: .combine)
        }
    }

    /// Ein Flug der Reise mit dem, was mit ihm war; antippen ändert ihn.
    private func legRow(_ f: Flight) -> some View {
        let state = f.isMissed ? T("state.missed") : RightsView.summary(Claim(f))
        return Button { edit(f, .top) } label: {
            Row { NameText(name: f.displayNumber.unbroken + " " + f.townRoute, parts: [f.scheduledDeparture.shortDay(in: f.originAirport?.timeZone), state]) } value: { Arrow() }
                .accessibilityElement(children: .combine)
        }
        .buttonStyle(.plain)
        .accessibilityHint(T("detail.edit"))
        .accessibilityIdentifier("leg." + f.number)
    }

    /// „danach“ ist noch keine Antwort und steht darum im Nebentext.
    private func factValue(_ line: RightsCase.Line, _ value: String) -> some View {
        RowText(text: value, color: line == .fact(T("rights.carrierQuestion"), T("rights.later.step")) ? Palette.muted : Palette.ink)
    }

    #if DEBUG
    /// Nur für Bildschirmfotos: das Schreiben (`-shotLetter open|copied|typing|done`), sobald der Fall steht.
    private func openShot() async {
        guard ShotTime.isShot else { return }
        guard UserDefaults.standard.string(forKey: "shotLetter") != nil else { nav.sheetSeen = true; return }
        for i in 1..<9 where !nav.sheetSeen {
            try? await Task.sleep(for: .milliseconds(800))
            writing = true
            try? await Task.sleep(for: .milliseconds(1500 * i))
            if !nav.sheetSeen { writing = false }
        }
    }
    #endif
}
