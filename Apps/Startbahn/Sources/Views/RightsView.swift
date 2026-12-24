import SwiftUI
import UIKit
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
    private var candidates: [Flight] {
        flights.filter { $0.isRightsCase(now: now) }
    }
    private var open: [Flight] { candidates.filter { Self.counts($0) } }

    /// Zählt zur Summe: ein Betrag steht fest, ist noch nicht gefordert, und die Ankunft ist eingetragen, nicht geschätzt.
    static func counts(_ f: Flight) -> Bool { f.rights.amount > 0 && f.claimedAt == nil && !f.arrivalIsEstimate }

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    PageTitle(text: T("rights.title"), tight: true)
                    total.padding(.top, big ? 8 : 20)
                    if let first = open.first { firstCase(first).padding(.top, big ? 20 : 32) }
                    others
                    legal
                }
                .padding(.horizontal, 18).padding(.bottom, 24)
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            }
            .background(Palette.paper)
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: UUID.self) { id in
                if let f = flights.first(where: { $0.uuid == id }) { RightsDetailView(flight: f).onAppear { nav.sheetSeen = true } }
            }
            .onAppear(perform: openRequested)
            .onChange(of: nav.rightsFlight) { _, _ in openRequested() }
            .task { await openShot() }
        }
    }

    private var total: some View {
        VStack(alignment: .leading, spacing: 4) {
            BigAmount(Double(open.reduce(0) { $0 + $1.rights.amount }).money())
            Text(open.isEmpty ? T("rights.nothingOpen") : open.count == 1 ? T("rights.fromFlight") : T("rights.fromFlights", open.count))
                .font(Typo.text(15)).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
    }

    /// Der jüngste offene Fall: Name, Tag, Bahn, der eine Knopf.
    private func firstCase(_ f: Flight) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(f.displayNumber.replacingOccurrences(of: " ", with: "\u{00A0}") + " " + f.route).font(Typo.text(17, .semibold)).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
            DotText(big ? [Self.summary(f)] : [f.scheduledDeparture.shortDay(in: f.originAirport?.timeZone), f.delayOnRunway != nil ? "" : Self.summary(f)])
                .font(Typo.text(15)).foregroundStyle(Palette.muted)
            if let late = f.delayOnRunway { DelayLine(minutes: late).padding(.top, 12) }
            // Er öffnet den Fall mit dem Schreiben.
            Button(T("rights.demand", Double(f.rights.amount).money())) { path = [f.uuid] }
                .buttonStyle(BlockButtonStyle()).padding(.top, 16)
                .accessibilityIdentifier("claimNow")
            Text(T("rights.likelyPerPerson")).font(Typo.label).foregroundStyle(Palette.muted)
                .multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity).padding(.top, 8)
        }
    }

    @ViewBuilder private var others: some View {
        let first = open.first?.uuid
        let rest = candidates.filter { $0.uuid != first }
        if candidates.isEmpty {
            Text(T("rights.empty")).font(Typo.text(17)).foregroundStyle(Palette.ink).padding(.vertical, 24)
                .fixedSize(horizontal: false, vertical: true)
        } else if !rest.isEmpty {
            if first != nil {
                Text(T("rights.others")).font(Typo.label).foregroundStyle(Palette.muted).padding(.top, 24).padding(.bottom, 8).accessibilityAddTraits(.isHeader)
            } else {
                Spacer(minLength: 0).frame(height: 24)
            }
            ForEach(rest, id: \.uuid) { f in NavigationLink(value: f.uuid) { row(f) }.buttonStyle(.plain) }
        } else {
            Spacer(minLength: 0).frame(height: 24)
        }
    }

    /// Eine Zeile, der Rest mit einem Tipp.
    private var legal: some View {
        VStack(alignment: .leading, spacing: 4) {
            FlexRow(alignment: .firstTextBaseline, spacing: 8) {
                Text(T("rights.short")).font(Typo.text(13)).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true)
                FlexGap()
                Button(T(more ? "action.less" : "action.more")) { more.toggle() }
                    .font(Typo.text(13, .semibold)).foregroundStyle(Palette.accent)
                    .frame(minWidth: 44, minHeight: 44, alignment: big ? .leading : .trailing)
                    .accessibilityIdentifier("rightsMore")
            }
            if more { RightsExplained() }
        }
        .overlay(alignment: .top) { Rectangle().fill(Palette.hair).frame(height: 1) }
    }

    private func openRequested() {
        guard let id = nav.rightsFlight else { return }
        nav.rightsFlight = nil
        path = [id]
    }

    /// Nur für Bildschirmfotos (`-shotCase EW9581`): diesen Fall öffnen, sobald die Beispiele da sind.
    private func openShot() async {
        guard ShotTime.isShot, let number = UserDefaults.standard.string(forKey: "shotCase") else { return }
        for _ in 0..<40 where path.isEmpty {
            try? await Task.sleep(for: .milliseconds(300))
            if let f = flights.first(where: { $0.number == number }) { path = [f.uuid] }
        }
    }

    private func row(_ f: Flight) -> some View {
        FlexRow(spacing: 10) {
            VStack(alignment: .leading, spacing: 2) {
                Text(f.displayNumber + " " + f.route).font(Typo.text(17, .semibold)).foregroundStyle(Palette.ink)
                DotText([f.scheduledDeparture.shortDay(in: f.originAirport?.timeZone), Self.summary(f)])
                    .font(Typo.label.monospacedDigit()).foregroundStyle(Palette.muted)
            }
            .multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
            FlexGap()
            HStack(spacing: 8) {
                value(f)
                Image(systemName: "chevron.right").font(.system(size: 13, weight: .semibold)).foregroundStyle(Palette.muted).accessibilityHidden(true)
            }
        }
        .padding(.vertical, 8).frame(minHeight: 64)
        .contentShape(Rectangle())
        .overlay(alignment: .top) { Rectangle().fill(Palette.hair).frame(height: 1) }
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

    /// Betrag mit „voraussichtlich“, was schon gefordert ist, kein Anspruch oder die offene Frage.
    private func value(_ f: Flight) -> some View {
        let r = f.rights
        return VStack(alignment: big ? .leading : .trailing, spacing: 2) {
            if let key = Self.openKey(f) {
                Text(T(key)).font(Typo.text(15, .semibold)).foregroundStyle(Palette.accent)
            } else if r.amount > 0 {
                Text(Double(r.amount).money()).font(Typo.text(17, .semibold).monospacedDigit()).foregroundStyle(Palette.ink)
                Text(f.claimedAt.map { T("rights.claimed", $0.formatted(.dateTime.day().month(.twoDigits).locale(AppLang.locale))) } ?? T("rights.likely"))
                    .font(Typo.label).foregroundStyle(Palette.muted)
            } else {
                Text(T(r.verdict == .ukRules ? "rights.ukTag" : r.verdict == .movedForward ? "rights.earlyTag" : "rights.noClaim")).font(Typo.text(15)).foregroundStyle(Palette.muted)
            }
        }
        .multilineTextAlignment(big ? .leading : .trailing)
    }

    /// „3 h 41 min später“, „Annulliert“ oder „pünktlich“. Ohne Angabe behauptet die App keine Pünktlichkeit.
    static func summary(_ f: Flight) -> String {
        switch f.rightsInput.disruption {
        case .cancellation: return T("disruption.cancellation")
        case .deniedBoarding: return T("disruption.deniedBoarding")
        default:
            if f.departureEarlierMinutes > 60, f.arrivalDelayMinutes < 180 { return T("rights.earlier", f.departureEarlierMinutes.hoursMinutes) }
            if f.arrivalDelayMinutes > 0 { return T("rights.later", f.arrivalDelayMinutes.hoursMinutes) }
            if f.actualArrival == nil { return f.disruption == .delay ? T("disruption.delay") : "" }
            return T("rights.onTime")
        }
    }
}

/// Der volle Hinweis hinter „Mehr“.
struct RightsExplained: View {
    var body: some View {
        Text(T("rights.intro") + " " + T("rights.disclaimer")).font(Typo.text(13)).foregroundStyle(Palette.muted)
            .fixedSize(horizontal: false, vertical: true)
    }
}

/// „Wer hat den Flug durchgeführt?“ Bei Abflug außerhalb und Ankunft in der EU hängt alles daran, und die Flugnummer sagt es nicht.
struct CarrierQuestion: View {
    @Bindable var flight: Flight
    /// Steht die Frage schon groß darüber, steht sie hier nicht noch einmal.
    var titled = true
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if titled {
                Text(T("rights.carrierQuestion")).font(Typo.text(17, .semibold)).foregroundStyle(Palette.ink).accessibilityAddTraits(.isHeader)
                Text(T("rights.carrierNote")).font(Typo.text(13)).foregroundStyle(Palette.muted).padding(.top, 4)
            }
            VStack(spacing: 0) {
                option(.ticket, T("carrier.ticket", flight.airline?.name ?? flight.airlineCode))
                option(.otherEU, T("carrier.otherEU"))
                option(.otherOutside, T("carrier.otherOutside"))
                // Zurück auf offen geht erst, wenn etwas gewählt ist.
                if flight.carrier != nil { option(nil, T("answer.open")) }
            }
            .padding(.top, 12)
            // Die Airline der Nummer fliegt selbst, und die App kennt ihr Kürzel nicht: Dann entscheidet ihr Sitz.
            if flight.carrier == .ticket, flight.airline == nil { seat.padding(.top, 16) }
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func option(_ carrier: Eu261.Carrier?, _ text: String) -> some View {
        let on = flight.carrier == carrier && carrier != nil
        return Button {
            flight.carrier = carrier
            Haptics.tick()
        } label: {
            HStack(spacing: 12) {
                Text(text).font(Typo.text(17)).foregroundStyle(Palette.ink).multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: on ? "checkmark.circle.fill" : "circle").font(.system(size: typeSize.isAccessibilitySize ? 28 : 22))
                    .foregroundStyle(on ? Palette.accent : Palette.muted).accessibilityHidden(true)
            }
            .padding(.vertical, 8).frame(minHeight: 53).contentShape(Rectangle())
            .overlay(alignment: .top) { Rectangle().fill(Palette.hair).frame(height: 1) }
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(on ? .isSelected : [])
        .accessibilityIdentifier("carrier." + (carrier?.rawValue ?? "open"))
    }

    private var seat: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(T("rights.airlineQuestion", flight.airlineCode)).font(Typo.text(17, .semibold)).foregroundStyle(Palette.ink)
            Picker(T("rights.airlineQuestion", flight.airlineCode), selection: $flight.airlineInEU) {
                Text(T("answer.open")).tag(Bool?.none)
                Text(T("answer.yes")).tag(Bool?.some(true))
                Text(T("answer.no")).tag(Bool?.some(false))
            }
            .pickerStyle(.segmented)
            .accessibilityIdentifier("airlineSeat")
        }
    }
}

/// Dieselbe Erklärung als Blatt, vom Flug aus. Hängt sie daran, wer fliegt, steht zuerst die Frage und darunter, was die Antwort heißt.
struct RightsInfo: View {
    @Bindable var flight: Flight
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    PageTitle(text: T("rights.yours"))
                    if flight.asksCarrier {
                        if let text = Self.outcome(flight) { Text(text).font(Typo.text(17, .semibold)).foregroundStyle(Palette.ink) }
                        CarrierQuestion(flight: flight).padding(.bottom, 12)
                    }
                    Text(T("rights.intro")).font(Typo.text(17)).foregroundStyle(Palette.ink)
                    Text(T("rights.disclaimer")).font(Typo.text(15)).foregroundStyle(Palette.muted)
                }
                .fixedSize(horizontal: false, vertical: true)
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                .padding(.horizontal, 18).padding(.bottom, 24)
            }
            .background(Palette.paper)
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button(T("action.done")) { dismiss() } } }
        }
        .tint(Palette.accent)
        .presentationDetents(flight.asksCarrier ? [.large] : [.medium, .large])
    }

    /// Was bei diesem Flug gilt, ehe er stattfindet: das Versprechen, „gilt nicht“ oder, solange es offen ist, nichts.
    static func outcome(_ f: Flight) -> String? {
        if let promise = Eu261.promise(f) { return T("rights.promise", promise.hours, Double(promise.amount).money()) }
        return Eu261.delayRule(f.rightsInput) == .outside ? T("rights.outside") : nil
    }
}

/// Ein Flug im Rechte-Prüfer: Strecke, Betrag, Bahn, Gründe, Frist, Schreiben zum Kopieren.
struct RightsDetailView: View {
    @Bindable var flight: Flight
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var gone = false
    @State private var editing = false
    /// Wo das Blatt aufgeht: oben, bei der Ankunft oder bei „Was ist passiert?“.
    @State private var start = FlightEditView.Start.top
    @State private var copied = false

    var body: some View {
        let r = flight.rights
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                // Klein, damit das Ergebnis oder die Frage die eine große Zeile bleibt.
                Text(T("detail.route", flight.originAirport?.city ?? flight.origin, flight.destinationAirport?.city ?? flight.destination))
                    .font(Typo.text(17, .semibold)).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 4)
                    .accessibilityAddTraits(.isHeader)
                FlexRow {
                    DotText(headLine).font(Typo.text(14)).foregroundStyle(Palette.muted)
                    FlexGap()
                    if flight.isSample { SampleTag() }
                }
                .padding(.top, 2)
                verdict(r).padding(.top, 24)
                questions
                if let late = flight.delayOnRunway { DelayLine(minutes: late).padding(.top, 12) }
                if r.verdict == .ukRules {
                    Text(T("rights.ukText")).font(Typo.text(15)).foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
                VStack(spacing: 0) {
                    ForEach(Array(r.checks.enumerated()), id: \.offset) { _, c in reason(checkText(c)) { checkMark(c) } }
                    if canExpire(r) {
                        reason(T("rights.deadline")) {
                            // Am Abflugort gelesen, sonst stünde nach einem Abflug in New York der 1. Januar da.
                            Text(r.deadline.day(.dateTime.day().month(.twoDigits).year(), in: flight.originAirport?.timeZone)).monospacedDigit()
                        }
                    }
                    Rectangle().fill(Palette.hair).frame(height: 1)
                }
                .padding(.top, 12)
                actions(r)
                Group {
                    // Offene Ursache: erklären, warum „je nach Grund“ dabeisteht.
                    if case .depends = r.verdict { Text(T("rights.causeOpenText")).padding(.bottom, 8) }
                    if canExpire(r) { Text(T("rights.deadlineNote")).padding(.bottom, 8) }
                    Text(T("rights.disclaimer"))
                }
                .font(Typo.text(13)).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true)
                .padding(.top, 8)
            }
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            .padding(.horizontal, 18).padding(.bottom, 24)
        }
        .background(Palette.paper)
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $editing, onDismiss: {
            start = .top
            guard gone else { return }
            context.delete(flight)
            try? context.save()
            dismiss()
        }) { FlightEditView(flight: flight, start: start) { gone = true } }
    }

    /// Eine Frist steht nur da, wo auch ein Betrag oder eine offene Frage danach steht.
    private func canExpire(_ r: Eu261.Result) -> Bool { ![.none, .needsArrival, .movedForward].contains(r.verdict) }

    private func edit(from place: FlightEditView.Start) {
        start = place
        editing = true
    }

    private func enterArrival() { edit(from: .arrival) }

    /// „EW 9581 · Mi. 11. Nov.“, ohne Bahn dazu „Annulliert“ oder „4 h später“.
    private var headLine: [String] {
        [flight.displayNumber, flight.scheduledDeparture.shortDay(in: flight.originAirport?.timeZone), flight.delayOnRunway != nil ? "" : RightsView.summary(flight)]
    }

    /// Betrag mit „voraussichtlich“ direkt darunter, oder ein Satz, wenn es keinen gibt.
    @ViewBuilder private func verdict(_ r: Eu261.Result) -> some View {
        if r.amount > 0 {
            VStack(alignment: .leading, spacing: 4) {
                BigAmount(Double(r.amount).money())
                DotText(perPerson(r)).font(Typo.text(15)).foregroundStyle(Palette.muted)
                if flight.arrivalIsEstimate {
                    Text(T("rights.estimate")).font(Typo.text(15)).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true)
                }
            }
            .accessibilityElement(children: .combine)
        } else {
            VStack(alignment: .leading, spacing: 4) {
                Text(T(asksWhoFlew ? "rights.carrierQuestion" : headlineKey(r.verdict))).font(Typo.head(28, .title)).foregroundStyle(Palette.ink)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                    .accessibilityAddTraits(.isHeader)
                if let note = asksWhoFlew ? "rights.carrierNote" : noteKey(r.verdict) { Text(T(note)).font(Typo.text(15)).foregroundStyle(Palette.muted) }
                if flight.arrivalIsEstimate, flight.awaitsArrival { Text(T("rights.estimate")).font(Typo.text(15)).foregroundStyle(Palette.muted) }
            }
            .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// Noch hat niemand gesagt, welche Airline flog: Dann ist diese Frage die Überschrift.
    private var asksWhoFlew: Bool { flight.rights.verdict == .needsAirline && flight.carrier == nil }

    /// Der Satz darunter. „Ab 3 Stunden“ steht nur, wo es ab drei Stunden auch Geld gibt; den Grund „unter 3 h“ nennt die erste Zeile der Liste.
    private func noteKey(_ v: Eu261.Verdict) -> String? {
        let rule = Eu261.delayRule(flight.rightsInput)
        switch v {
        case .none: return flight.rightsInput.disruption == .deniedBoarding && rule == .excused ? nil : rule.noteKey
        case .needsArrival: return rule == .counts ? "rights.fromThree" : nil
        case .movedForward: return "rights.earlyText"
        default: return nil
        }
    }

    private func perPerson(_ r: Eu261.Result) -> [String] {
        var text = T("rights.perPerson")
        if case .depends = r.verdict { text = T("rights.perPersonDepends") }
        return [text, r.reduced ? T(Self.reducedKey(flight.rightsInput.disruption), Double(r.tier).money()) : ""]
    }

    /// Warum es nur die Hälfte ist: bei Verspätung die Zeit, sonst der Ersatzflug.
    static func reducedKey(_ d: Eu261.Disruption) -> String { d == .delay ? "rights.reducedDelay" : "rights.reduced" }

    /// Offene Fragen stehen zwischen Betrag und Gründen.
    @ViewBuilder private var questions: some View {
        // Abflug außerhalb, Ankunft in der EU: Es zählt, wer flog. Die Antwort bleibt stehen und änderbar.
        if flight.asksCarrier, flight.rights.verdict == .needsAirline || flight.carrier != nil {
            CarrierQuestion(flight: flight, titled: !asksWhoFlew).padding(.top, asksWhoFlew ? 4 : 24).padding(.bottom, 8)
        }
        // Annullierung ohne Angabe zum Ersatzflug: erst fragen, dann ein Betrag.
        if Eu261.asksIfRerouted(flight.rightsInput) || (flight.rightsInput.disruption == .cancellation && flight.rerouted != nil) {
            question(T("rights.reroutedQuestion")) {
                Picker(T("rights.reroutedQuestion"), selection: $flight.rerouted) {
                    Text(T("answer.open")).tag(Bool?.none)
                    Text(T("answer.no")).tag(Bool?.some(false))
                    Text(T("answer.yes")).tag(Bool?.some(true))
                }
                .pickerStyle(.segmented)
                .accessibilityIdentifier("reroutedAnswer")
                if flight.rerouted == true, flight.actualArrival == nil {
                    Button(T("rights.enterArrival"), action: enterArrival)
                        .font(Typo.text(15, .semibold)).foregroundStyle(Palette.accent).frame(minHeight: 44)
                } else if flight.rerouted == nil {
                    Text(T("rights.reroutedText")).font(Typo.text(13)).foregroundStyle(Palette.muted)
                }
            }
        }
        // Der Ersatzflug kam bald an: Ob es Geld gibt, hängt daran, wie viel früher er abflog (Art. 5 Abs. 1 c).
        if Eu261.asksForReroute(flight.rightsInput) {
            question(T("rights.rerouteQuestion")) {
                Picker(T("rights.rerouteQuestion"), selection: $flight.rerouteEarlierMinutes) {
                    Text(T("answer.open")).tag(Int?.none)
                    Text(T("reroute.same")).tag(Int?.some(0))
                    Text(T("reroute.hour1")).tag(Int?.some(60))
                    Text(T("reroute.hour2")).tag(Int?.some(120))
                    Text(T("reroute.more")).tag(Int?.some(180))
                }
                .pickerStyle(.menu)
                .accessibilityIdentifier("rerouteDeparture")
            }
        }
    }

    private func question<Answer: View>(_ text: String, @ViewBuilder answer: () -> Answer) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(text).font(Typo.text(17, .semibold)).foregroundStyle(Palette.ink)
            answer()
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 20)
    }

    private func reason<Value: View>(_ text: String, @ViewBuilder value: () -> Value) -> some View {
        TableRow {
            Text(text).font(Typo.text(17)).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true)
            FlexGap()
            value().font(Typo.text(15, .semibold)).foregroundStyle(Palette.ink)
        }
        .frame(minHeight: 52)
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder private func checkMark(_ c: Eu261.Check) -> some View {
        if ["rights.check.cause", "rights.check.rerouteDeparture", "rights.check.rerouted"].contains(c.key), c.passed == nil {
            Text(T("rights.ask")).foregroundStyle(Palette.accent)
        } else if c.key == "rights.check.delay", c.passed == false {
            Text(T("rights.under3"))
        } else if let passed = c.passed {
            Image(systemName: passed ? "checkmark" : "xmark").foregroundStyle(passed ? Palette.good : Palette.ink)
                .accessibilityLabel(T(passed ? "answer.yes" : "answer.no"))
        } else {
            Text(checkValue(c)).monospacedDigit()
        }
    }

    /// Mit Betrag: das Schreiben als voller Knopf. Fehlt die Ankunft oder ist sie nur geschätzt: erst sie. Sonst nur „Angaben korrigieren“.
    @ViewBuilder private func actions(_ r: Eu261.Result) -> some View {
        VStack(spacing: 4) {
            if flight.awaitsArrival {
                Button(T("rights.addArrival"), action: enterArrival)
                    .buttonStyle(BlockButtonStyle())
                    .accessibilityIdentifier("addArrival")
            } else if r.verdict == .movedForward, flight.departure <= .now {
                // Vor dem Abflug nicht: Als „annulliert“ verschwände der Flug vom Start, obwohl man ihn noch nimmt.
                Button(T("edit.what")) { edit(from: .what) }
                    .buttonStyle(BlockButtonStyle())
                    .accessibilityIdentifier("whatHappened")
            } else if r.amount > 0 {
                Button {
                    UIPasteboard.general.string = letter(r)
                    Haptics.success()
                    copied = true
                } label: { Text(T(copied ? "rights.copied" : "rights.copy")) }
                    .buttonStyle(BlockButtonStyle())
                    .accessibilityIdentifier("copyLetter")
                Button(flight.claimedAt == nil ? T("rights.markClaimed") : T("rights.unmarkClaimed")) {
                    flight.claimedAt = flight.claimedAt == nil ? .now : nil
                }
                .buttonStyle(BlockButtonStyle(outlined: true)).padding(.top, 4)
                .accessibilityIdentifier("markClaimed")
            }
            Button(T("rights.correct")) { edit(from: .top) }
                .buttonStyle(BlockButtonStyle(outlined: true))
                .accessibilityIdentifier("correctFlight")
        }
        .padding(.top, 20)
    }

    private func headlineKey(_ v: Eu261.Verdict) -> String {
        switch v {
        case .likely, .depends, .unknown: return "rights.head.unknown"
        case .none: return "rights.head.none"
        case .needsAirline: return "rights.head.airline"
        case .needsReroute: return "rights.head.reroute"
        case .needsArrival: return "rights.head.arrival"
        case .movedForward: return "rights.head.early"
        case .ukRules: return "rights.head.uk"
        }
    }

    private func checkText(_ c: Eu261.Check) -> String {
        switch c.key {
        case "rights.check.distance": return T(c.key, Int(c.value) ?? 0)
        case "rights.check.delay" where c.value == Eu261.hm(0): return T("rights.check.onTime")
        case "rights.check.delay", "rights.check.reroute", "rights.check.rerouteDeparture", "rights.check.early": return T(c.key, c.value)
        case "rights.check.notice": return T(c.key, Int(c.value) ?? 0)
        default: return T(c.key)
        }
    }

    private func checkValue(_ c: Eu261.Check) -> String {
        if c.key == "rights.check.distance", let d = Double(c.value) {
            return d <= 1500 ? "≤ 1.500 km" : d <= 3500 ? "≤ 3.500 km" : "> 3.500 km"
        }
        return c.value
    }

    /// Schreiben an die Airline (zum Kopieren). Fragt den Grund gleich mit ab.
    private func letter(_ r: Eu261.Result) -> String {
        // Flog eine andere, richtet sich die Forderung an sie. Ihren Namen kennt die App nicht.
        let airline = flight.asksCarrier && flight.carrier == .otherEU ? T("letter.carrier") : flight.airline?.name ?? flight.airlineCode
        let what: String
        switch flight.rightsInput.disruption {
        case .cancellation: what = T("letter.cancelled")
        case .deniedBoarding: what = T("letter.denied")
        default: what = T("letter.delayed", max(0, flight.arrivalDelayMinutes).hoursMinutes)
        }
        return T("letter.body", airline, flight.displayNumber, flight.scheduledDeparture.fullDay(in: flight.originAirport?.timeZone),
                 flight.originAirport?.city ?? flight.origin, flight.destinationAirport?.city ?? flight.destination,
                 what, Double(r.amount).money(), flight.bookingCode.ifEmpty("—"))
    }
}
