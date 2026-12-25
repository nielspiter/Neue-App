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
    private var candidates: [Flight] { flights.filter { $0.isRightsCase(now: now) } }
    private var open: [Flight] { candidates.filter { Self.counts($0) } }

    /// Zählt zur Summe: ein Betrag steht fest, ist noch nicht gefordert, und die Ankunft ist eingetragen, nicht geschätzt.
    static func counts(_ f: Flight) -> Bool { f.rights.amount > 0 && f.claimedAt == nil && !f.arrivalIsEstimate }

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    head
                    if let first = open.first { firstCase(first).padding(.top, big ? 16 : 24) }
                    others
                    if !candidates.isEmpty { legal }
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
    @ViewBuilder private var head: some View {
        if !open.isEmpty {
            VStack(alignment: .leading, spacing: 4) {
                TitleBlock(title: T("rights.title"), sub: open.count == 1 ? T("rights.possible.one") : T("rights.possible", open.count))
                BigAmount(Double(open.reduce(0) { $0 + $1.rights.amount }).money())
            }
            .accessibilityElement(children: .combine)
        } else if candidates.contains(where: { Self.openKey($0) != nil }) {
            TitleBlock(title: T("rights.title"), sub: T("rights.none.sub"))
        } else {
            TitleBlock(title: T("rights.none.title"), sub: T("rights.none.sub"))
            if !big { EmptyDelayLine().padding(.top, 24) }
            Text(T("rights.none.text")).schrift(.t17).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true).padding(.top, 24)
            if candidates.isEmpty {
                Text(T("rights.empty")).schrift(.t17).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true).padding(.top, 12)
            }
        }
    }

    /// Der jüngste offene Fall: Name, Tag, Bahn, der eine Knopf.
    private func firstCase(_ f: Flight) -> some View {
        let depends = Self.dependsOnCause(f), day = f.scheduledDeparture.shortDay(in: f.originAirport?.timeZone)
        let parts = big ? [Self.summary(f), depends ? T("rights.causeOpen") : ""] : [day, f.delayOnRunway != nil ? "" : Self.summary(f), depends ? T("rights.causeOpen") : ""]
        return VStack(alignment: .leading, spacing: 0) {
            NameText(name: f.displayNumber.unbroken + " " + f.route, parts: parts)
            if let late = f.delayOnRunway { DelayLine(minutes: late).padding(.top, 8) }
            // Er öffnet den Fall mit dem Schreiben.
            Button(T("rights.demand", Double(f.rights.amount).money())) { path = [f.uuid] }
                .buttonStyle(BlockButtonStyle()).padding(.top, 16)
                .accessibilityIdentifier("claimNow")
            Text(T(depends ? "rights.byCause" : "rights.likelyPerPerson")).schrift(.t13).foregroundStyle(Palette.muted)
                .multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity).padding(.top, 8)
        }
    }

    static func dependsOnCause(_ f: Flight) -> Bool {
        if case .depends = f.rights.verdict { return true }
        return false
    }

    @ViewBuilder private var others: some View {
        let first = open.first?.uuid
        let rest = candidates.filter { $0.uuid != first }
        if !rest.isEmpty {
            if first != nil { SectionTitle(text: T("rights.others")) }
            VStack(spacing: 0) {
                ForEach(rest, id: \.uuid) { f in NavigationLink(value: f.uuid) { row(f) }.buttonStyle(.plain) }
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

    private func row(_ f: Flight) -> some View {
        Row(stacks: true) {
            NameText(name: f.displayNumber.unbroken + " " + f.route, parts: [f.scheduledDeparture.shortDay(in: f.originAirport?.timeZone), Self.summary(f)])
        } value: {
            HStack(spacing: 8) { value(f); Arrow() }
        }
        .accessibilityElement(children: .combine)
    }

    /// Die offene Frage einer Zeile, wenn noch etwas fehlt. Eine geschätzte Ankunft ist noch keine Antwort.
    static func openKey(_ f: Flight) -> String? {
        if f.awaitsArrival { return "rights.addArrival" }
        switch f.rights.verdict {
        case .needsAirline: return "rights.airlineAsk"
        case .needsReroute: return "rights.rerouteAsk"
        default: return nil
        }
    }

    /// Betrag mit seiner Bedingung, was schon gefordert ist, kein Anspruch oder die offene Frage.
    private func value(_ f: Flight) -> some View {
        let r = f.rights
        return VStack(alignment: big ? .leading : .trailing, spacing: 2) {
            if let key = Self.openKey(f) {
                Text(T(key)).schrift(.t15b).foregroundStyle(Palette.accent)
            } else if r.amount > 0 {
                Text(Double(r.amount).money()).schrift(.t17b).foregroundStyle(Palette.ink)
                Text(f.claimedAt.map { T("rights.claimed", $0.dayMonth()) } ?? T(Self.dependsOnCause(f) ? "rights.byCause.short" : "rights.likely"))
                    .schrift(.t13).foregroundStyle(Palette.muted)
            } else {
                Text(T(r.verdict == .ukRules ? "rights.ukTag" : r.verdict == .movedForward ? "rights.earlyTag" : "rights.noClaim"))
                    .schrift(.t17).foregroundStyle(Palette.muted)
            }
        }
        .multilineTextAlignment(big ? .leading : .trailing)
        .fixedSize(horizontal: !big, vertical: true)
    }

    /// „3 h 41 min später“, „annulliert“ oder „pünktlich“. Ohne Angabe behauptet die App keine Pünktlichkeit.
    static func summary(_ f: Flight) -> String {
        switch f.rightsInput.disruption {
        case .cancellation: return T("state.cancelled")
        case .deniedBoarding: return T("disruption.deniedBoarding")
        default:
            if f.departureEarlierMinutes > 60, f.arrivalDelayMinutes < 180 { return T("rights.earlier", f.departureEarlierMinutes.hoursMinutes) }
            if f.arrivalDelayMinutes > 0 { return T("rights.later", f.arrivalDelayMinutes.hoursMinutes) }
            if f.actualArrival == nil { return f.disruption == .delay ? T("disruption.delay") : "" }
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

struct CarrierQuestion: View {
    @Bindable var flight: Flight

    var body: some View {
        AnswerList(options: Eu261.Carrier.allCases.map { ($0, CarrierChoice.long(flight, $0)) }, chosen: flight.carrier) { flight.carrier = $0 }
    }
}

struct CarrierRow: View {
    @Bindable var flight: Flight

    private var options: [MenuRow<Eu261.Carrier?>.Option] {
        var all: [MenuRow<Eu261.Carrier?>.Option] = Eu261.Carrier.allCases.map {
            MenuRow<Eu261.Carrier?>.Option($0, CarrierChoice.long(flight, $0), short: CarrierChoice.short(flight, $0))
        }
        all.append(MenuRow<Eu261.Carrier?>.Option(nil, T("answer.open")))
        return all
    }

    var body: some View {
        MenuRow(text: T("rights.operatedBy"), selection: Binding(get: { flight.carrier }, set: { flight.carrier = $0 }), options: options)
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
        SheetHead(title: flight.asksCarrier && flight.carrier == nil ? T("rights.carrierQuestion") : T("rights.yours"), sub: Self.outcome(flight) ?? "",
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
    static func outcome(_ f: Flight) -> String? {
        if let promise = Eu261.promise(f) { return T("rights.promise", promise.hours, Double(promise.amount).money()) }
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
    @State private var gone = false
    @State private var editing: Editing?
    @State private var writing = false
    @State private var draft: FlightDraft?
    @State private var unsure = false

    /// Wo das Blatt „Ändern“ aufgeht.
    struct Editing: Identifiable {
        let start: FlightEditView.Start
        var id: String { start.rawValue }
    }

    var body: some View {
        let c = RightsCase.make(flight, flights: flights, now: now)
        VStack(spacing: 0) {
            PageBar { BarButton(T("detail.edit")) { edit(.top) }.accessibilityIdentifier("correctFlight") }
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    head(c)
                    if let late = c.delay, !typeSize.isAccessibilitySize {
                        DelayLine(minutes: late, counts: flight.delayOnRunway != nil).padding(.top, 12)
                    }
                    if let next = c.missed { missedNote(next).padding(.top, 16) }
                    if let q = c.question { answers(q).padding(.top, 16) }
                    actions(c)
                    if !c.lines.isEmpty {
                        VStack(spacing: 0) {
                            ForEach(Array(c.lines.enumerated()), id: \.offset) { _, line in row(line) }
                            Line()
                        }
                        // Unter einem Textknopf schließt die Liste direkt an.
                        .padding(.top, c.action == .letter || flight.claimedAt != nil && c.amount > 0 ? 0 : 24)
                    }
                    Note(text: T("rights.disclaimer"))
                }
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                .rand().padding(.bottom, 16)
            }
        }
        .background(Palette.paper)
        .toolbar(.hidden, for: .navigationBar)
        .sheet(item: $editing, onDismiss: {
            guard gone else { return }
            context.delete(flight)
            try? context.save()
            dismiss()
        }) { e in FlightEditView(flight: flight, start: e.start) { gone = true } }
        .sheet(isPresented: $writing) { LetterView(flight: flight, amount: c.amount) }
        .sheet(item: $draft) { d in ManualFlightView(draft: d, step: nil, showsNumber: true) { $0.apply(to: flight) } }
        #if DEBUG
        .task { await openShot() }
        #endif
    }

    private func edit(_ start: FlightEditView.Start) { editing = Editing(start: start) }

    // MARK: Kopf

    @ViewBuilder private func head(_ c: RightsCase) -> some View {
        let zone = flight.originAirport?.timeZone
        // Bei größter Schrift ohne Bahn: Die Verspätung steht dann in der Unterzeile.
        let late = typeSize.isAccessibilitySize ? c.delay.map { T("rights.later", $0.hoursMinutes) } ?? "" : ""
        VStack(alignment: .leading, spacing: 0) {
            PageTitle(text: c.title)
            let number = flight.displayNumber.unbroken, day = flight.scheduledDeparture.shortDay(in: zone)
            // Dort fehlt für die Strecke der Platz: Man hört sie, zu sehen ist sie in der Liste und unter „Ändern“.
            DotText(typeSize.isAccessibilitySize ? [number + ", " + day, late, flight.sampleMark] : [number, flight.townRoute, day, flight.sampleMark])
                .schrift(.t15).foregroundStyle(Palette.muted).padding(.top, 2)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel([number, flight.townRoute, day, late, flight.sampleMark].filter { !$0.isEmpty }.joined(separator: ", "))
            if c.amount > 0 {
                VStack(alignment: .leading, spacing: 2) {
                    BigAmount(Double(c.amount).money())
                    Text(c.note).schrift(.t15).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true)
                    if !c.reply.isEmpty { Text(c.reply).schrift(.t15b).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true) }
                }
                .padding(.top, 4)
                .accessibilityElement(children: .combine)
            } else if !c.note.isEmpty {
                Text(c.note).schrift(.t15).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true).padding(.top, 12)
            }
        }
    }

    /// Bei einer gemeinsamen Buchung zählt der letzte Flug. Ob es eine war, weiß die App nicht, darum steht die Bedingung da.
    private func missedNote(_ next: Flight) -> some View {
        let number = next.displayNumber.unbroken
        let strong: Text = Text(T("rights.missed", number)).font(Schrift.t17b.font(at: typeSize))
        return (strong + Text(" " + T("rights.missedText", number))).schrift(.t17).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true)
    }

    // MARK: Antworten

    @ViewBuilder private func answers(_ q: RightsCase.Question) -> some View {
        switch q {
        case .carrier: CarrierQuestion(flight: flight)
        case .seat: SeatQuestion(flight: flight)
        case .rerouted:
            AnswerList(options: [(0, T("answer.no")), (1, T("rights.rerouted.yes")), (-1, T("answer.open"))],
                       chosen: flight.rerouted == true ? 1 : unsure ? -1 : nil) { choice in
                unsure = choice < 0
                flight.rerouted = choice < 0 ? nil : choice == 1
                if choice == 1 { edit(.arrival) }
            }
        case .rerouteDeparture:
            AnswerList(options: Self.departures.map { ($0.0, T($0.1)) }) { flight.rerouteEarlierMinutes = $0 }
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

    @ViewBuilder private func actions(_ c: RightsCase) -> some View {
        switch c.action {
        case .letter:
            main(T("rights.letter"), id: "openLetter") { writing = true }
            Button(T("rights.markClaimed")) { flight.markClaimed(letterCopied: false, now: now) }
                .buttonStyle(BlockButtonStyle(outlined: true)).accessibilityIdentifier("markClaimed")
        case .enterArrival: main(T("rights.addArrival"), id: "addArrival") { edit(.arrival) }
        case .whatHappened: main(T("edit.what"), id: "whatHappened") { edit(.what) }
        case .chooseAirport: main(T("rights.chooseAirport"), id: "chooseAirport") { draft = FlightDraft(flight: flight) }
        case .openNext:
            if let next = c.missed { main(T("rights.openFlight", next.displayNumber.unbroken), id: "openNext") { nav.rightsFlight = next.uuid } }
        case nil:
            if c.amount > 0 {
                Button(T("rights.letterView")) { writing = true }.buttonStyle(BlockButtonStyle(outlined: true))
                    .accessibilityIdentifier("openLetter")
                Button { flight.unmarkClaimed() } label: {
                    Text(T("rights.unmarkClaimed")).schrift(.t15).foregroundStyle(Palette.muted)
                        .frame(maxWidth: .infinity, minHeight: 44).contentShape(Rectangle())
                }
                .buttonStyle(.plain).accessibilityIdentifier("markClaimed")
            }
        }
    }

    private func main(_ title: String, id: String, action: @escaping () -> Void) -> some View {
        Button(title, action: action).buttonStyle(BlockButtonStyle()).padding(.top, 16).accessibilityIdentifier(id)
    }

    // MARK: Zeilen

    @ViewBuilder private func row(_ line: RightsCase.Line) -> some View {
        switch line {
        case .carrier: CarrierRow(flight: flight)
        case .seat: SeatRow(flight: flight)
        case .cause:
            MenuRow(text: T("edit.cause"), selection: $flight.causeRaw,
                    options: Eu261.Cause.allCases.map { .init($0.rawValue, T($0.titleKey), short: T($0.shortKey)) })
        case .rerouted:
            MenuRow(text: T("rights.check.rerouted"), selection: $flight.rerouted,
                    options: [.init(false, T("answer.no")), .init(true, T("answer.yes")), .init(nil, T("answer.open"))])
        case .rerouteDeparture:
            MenuRow(text: T("rights.rerouteQuestion"), selection: $flight.rerouteEarlierMinutes, options: Self.departureOptions)
        case .deadline:
            Row {
                VStack(alignment: .leading, spacing: 0) {
                    RowText(text: T("rights.deadline"))
                    Text(T("rights.deadline.guide")).schrift(.t13).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true)
                }
            } value: {
                // Am Abflugort gelesen, sonst stünde nach einem Abflug in New York der 1. Januar da. Immer eine Zeile.
                Text(flight.rights.deadline.dayMonthYear(in: flight.originAirport?.timeZone)).schrift(.t17).foregroundStyle(Palette.ink)
                    .lineLimit(1).fixedSize()
            }
            .accessibilityElement(children: .combine)
        case .check(let text, let passed): Row(text) { CheckMark(passed: passed) }.accessibilityElement(children: .combine)
        case .fact(let text, let value): Row(text, stacks: true) { factValue(line, value) }.accessibilityElement(children: .combine)
        }
    }

    /// „danach“ ist noch keine Antwort und steht darum im Nebentext.
    private func factValue(_ line: RightsCase.Line, _ value: String) -> some View {
        RowText(text: value, color: line == .fact(T("rights.carrierQuestion"), T("rights.later.step")) ? Palette.muted : Palette.ink)
    }

    #if DEBUG
    /// Nur für Bildschirmfotos: das Schreiben (`-shotLetter open|copied|typing|done`) oder „Ändern“ (`-shotCaseEdit YES`), sobald der Fall steht.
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
