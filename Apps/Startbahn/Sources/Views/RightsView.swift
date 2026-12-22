import SwiftUI
import UIKit
import SwiftData
import PhotoCore

/// Fluggastrechte (SOLL.md V1, eigener Nutzen gegen Apple 4.3). Oben die offenen Ansprüche, darunter je Flug
/// Betrag + Kennzeichen + „Warum“ (Entwurf A, Runde 2). Der Prüfer bleibt immer gratis.
struct RightsView: View {
    @Environment(AppNav.self) private var nav
    @Query(sort: \Flight.scheduledDeparture, order: .reverse) private var flights: [Flight]
    @State private var path: [UUID] = []

    /// Vergangene oder gestörte eigene Flüge, die geprüft werden können. Beispiele bleiben draußen: Hier geht es um echtes Geld.
    private var candidates: [Flight] {
        flights.filter { !$0.isSample }.filter { !$0.isUpcoming() || $0.status == .cancelled || $0.arrivalDelayMinutes >= 15 }
    }
    private var open: [Flight] { candidates.filter { $0.rights.amount > 0 && $0.claimedAt == nil } }

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    PageTitle(text: T("rights.title"))
                    let total = open.reduce(0) { $0 + $1.rights.amount }
                    let amount = Text(Double(total).money()).font(Typo.light(48)).foregroundStyle(total > 0 ? Palette.signal : Palette.ink)
                    let from = Text(T("rights.fromFlights", open.count)).font(Typo.text(14)).foregroundStyle(Palette.muted)
                    // Bei sehr großer Schrift Betrag und Zusatz untereinander, damit der Betrag nie abgeschnitten wird (Bildschirmfoto 18.12.).
                    ViewThatFits(in: .horizontal) {
                        HStack(alignment: .firstTextBaseline, spacing: 8) { amount.lineLimit(1); from.lineLimit(1) }
                        VStack(alignment: .leading, spacing: 2) { amount.lineLimit(1).minimumScaleFactor(0.5); from }
                    }
                    Text(T("rights.intro")).font(Typo.text(14)).foregroundStyle(Palette.ink).padding(.top, 6)
                    if let first = open.first {
                        // Handlungsfähig: direkt zum Fall mit Schreiben (Blindprüfung 2, 15.12.).
                        Button(T("rights.claimNow")) { path = [first.uuid] }
                            .buttonStyle(BlockButtonStyle()).padding(.top, 14)
                            .accessibilityIdentifier("claimNow")
                    }

                    SectionRow(title: T("rights.flight"), trailing: T("rights.state"))
                    if candidates.isEmpty {
                        Text(T("rights.empty")).font(Typo.text(15)).foregroundStyle(Palette.ink).padding(.vertical, 8)
                    }
                    ForEach(Array(candidates.enumerated()), id: \.element.uuid) { i, f in
                        NavigationLink(value: f.uuid) { row(f, strong: i == 0) }.buttonStyle(.plain)
                    }
                    Text(T("rights.disclaimer")).font(Typo.text(11.5, .regular, .caption)).foregroundStyle(Palette.muted).padding(.top, 14)
                }
                .padding(.horizontal, 18).padding(.bottom, 24)
            }
            .background(Palette.paper)
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: UUID.self) { id in
                if let f = flights.first(where: { $0.uuid == id }) { RightsDetailView(flight: f) }
            }
            .onAppear(perform: openRequested)
            .onChange(of: nav.rightsFlight) { _, _ in openRequested() }
        }
    }

    private func openRequested() {
        guard let id = nav.rightsFlight else { return }
        nav.rightsFlight = nil
        path = [id]
    }

    private func row(_ f: Flight, strong: Bool) -> some View {
        let r = f.rights
        return TableRow(strong: strong) {
            VStack(alignment: .leading, spacing: 2) {
                Text("\(f.displayNumber) \(f.originAirport?.city ?? f.origin) → \(f.destinationAirport?.city ?? f.destination)")
                    .font(Typo.text(15, .bold, .headline)).lineLimit(2)
                Text(f.scheduledDeparture.shortDay(in: f.originAirport?.timeZone) + " · " + summary(f) + (r.amount > 0 ? " · " + Double(r.amount).money() : ""))
                    .font(Typo.mono(12, .caption)).foregroundStyle(Palette.muted)
            }
            Spacer(minLength: 0)
            if let claimed = f.claimedAt {
                OutlineTag(text: T("rights.claimed", claimed.formatted(.dateTime.day().month(.twoDigits).locale(AppLang.locale))))
            } else if r.amount > 0 {
                OutlineTag(text: T("rights.notClaimed"), color: Palette.signal)
            } else if r.verdict == .needsAirline {
                OutlineTag(text: T("rights.airlineAsk"), color: Palette.signal)
            } else if r.verdict == .needsReroute {
                OutlineTag(text: T("rights.rerouteAsk"), color: Palette.signal)
            } else if r.verdict == .ukRules {
                OutlineTag(text: T("rights.ukTag"))
            } else {
                Text(T("rights.noClaim")).font(Typo.mono(11, .caption)).foregroundStyle(Palette.muted)
            }
        }
        .foregroundStyle(Palette.ink)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private func summary(_ f: Flight) -> String {
        switch f.rightsInput.disruption {
        case .cancellation: return T("disruption.cancellation")
        case .deniedBoarding: return T("disruption.deniedBoarding")
        default: return "+" + max(0, f.arrivalDelayMinutes).hoursMinutes
        }
    }
}

/// Ein Flug im Rechte-Prüfer: Betrag mit Stempel, Gründe als Tabelle, Frist, Schreiben zum Kopieren.
struct RightsDetailView: View {
    @Bindable var flight: Flight
    @State private var editing = false
    @State private var copied = false

    var body: some View {
        let r = flight.rights
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                HStack {
                    FieldLabel(text: "\(flight.displayNumber) · \(flight.origin) → \(flight.destination) · \(flight.scheduledDeparture.shortDay(in: flight.originAirport?.timeZone))")
                    Spacer()
                    if flight.isSample { SampleTag() }
                }
                .padding(.top, 4)
                PageTitle(text: T(headlineKey(r.verdict)), size: 28)
                HStack(alignment: .bottom, spacing: 12) {
                    if r.verdict.showsAmount {
                        Text(Double(r.amount).money()).font(Typo.light(64)).foregroundStyle(r.amount > 0 ? Palette.signal : Palette.ink)
                            .lineLimit(1).minimumScaleFactor(0.5)
                    }
                    if r.verdict != .ukRules { Stamp(text: "EU 261").padding(.bottom, 10) }
                }
                if r.amount > 0 {
                    Text(T("rights.perPerson") + (r.reduced ? " · " + T("rights.reduced", Double(r.tier).money()) : ""))
                        .font(Typo.text(13)).foregroundStyle(Palette.muted)
                }
                // Kennt die App das Kürzel nicht, entscheidet der Sitz der Airline: fragen statt „kein Anspruch“.
                if flight.airline == nil, r.verdict == .needsAirline || flight.airlineInEU != nil {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(T("rights.airlineQuestion", flight.airlineCode)).font(Typo.text(15, .semibold)).foregroundStyle(Palette.ink)
                        Picker(T("rights.airlineQuestion", flight.airlineCode), selection: $flight.airlineInEU) {
                            Text(T("answer.open")).tag(Bool?.none)
                            Text(T("answer.yes")).tag(Bool?.some(true))
                            Text(T("answer.no")).tag(Bool?.some(false))
                        }
                        .pickerStyle(.segmented)
                        .accessibilityIdentifier("airlineSeat")
                    }
                    .padding(12)
                    .background(Palette.surface, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .padding(.top, 10)
                }
                // Der Ersatzflug kam bald an: Ob es Geld gibt, hängt daran, wie viel früher er abflog (Art. 5 Abs. 1 c).
                if Eu261.asksForReroute(flight.rightsInput) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(T("rights.rerouteQuestion")).font(Typo.text(15, .semibold)).foregroundStyle(Palette.ink)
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
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Palette.surface, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .padding(.top, 10)
                }
                if r.verdict == .ukRules {
                    Text(T("rights.ukText")).font(Typo.text(15)).foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
                // Verbesserung Astra Runde 2: offene Ursache direkt unter dem Betrag, nicht erst in der Liste.
                if case .depends = r.verdict {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(T("rights.causeOpen")).font(Typo.text(15, .semibold)).foregroundStyle(Palette.ink)
                        Text(T("rights.causeOpenText")).font(Typo.text(13)).foregroundStyle(Palette.muted)
                    }
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Palette.surface, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .padding(.top, 10)
                }

                SectionRow(title: T("rights.why"))
                ForEach(Array(r.checks.enumerated()), id: \.offset) { i, c in
                    TableRow(strong: i == 0) {
                        Text(checkText(c)).font(Typo.text(15)).foregroundStyle(Palette.ink)
                        Spacer()
                        if ["rights.check.cause", "rights.check.rerouteDeparture"].contains(c.key), c.passed == nil {
                            OutlineTag(text: T("rights.ask"), color: Palette.signal)
                        } else {
                            Text(checkValue(c)).font(Typo.mono(14))
                                .foregroundStyle(c.passed == true ? Palette.good : c.passed == false ? Palette.signal : Palette.ink)
                        }
                    }
                }

                SectionRow(title: T("rights.deadline"), trailing: r.deadline.formatted(.dateTime.day().month(.twoDigits).year().locale(AppLang.locale)))
                Text(T("rights.deadlineNote")).font(Typo.text(12)).foregroundStyle(Palette.muted)

                if r.amount > 0 {
                    Button {
                        UIPasteboard.general.string = letter(r)
                        Haptics.success()
                        copied = true
                    } label: { Text(T(copied ? "rights.copied" : "rights.copy")) }
                        .buttonStyle(BlockButtonStyle()).padding(.top, 18)
                    Button(flight.claimedAt == nil ? T("rights.markClaimed") : T("rights.unmarkClaimed")) {
                        flight.claimedAt = flight.claimedAt == nil ? .now : nil
                    }
                    .buttonStyle(BlockButtonStyle(outlined: true)).padding(.top, 8)
                }
                Button(T("rights.correct")) { editing = true }
                    .font(Typo.text(14, .semibold)).foregroundStyle(Palette.ink).padding(.top, 14)
                Text(T("rights.disclaimer")).font(Typo.text(11.5, .regular, .caption)).foregroundStyle(Palette.muted).padding(.top, 10)
            }
            .padding(.horizontal, 18).padding(.bottom, 24)
        }
        .background(Palette.paper)
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $editing) { FlightEditView(flight: flight) }
    }

    private func headlineKey(_ v: Eu261.Verdict) -> String {
        switch v {
        case .likely: return "rights.head.likely"
        case .depends: return "rights.head.depends"
        case .none: return "rights.head.none"
        case .needsAirline: return "rights.head.airline"
        case .needsReroute: return "rights.head.reroute"
        case .ukRules: return "rights.head.uk"
        case .unknown: return "rights.head.unknown"
        }
    }

    private func checkText(_ c: Eu261.Check) -> String {
        switch c.key {
        case "rights.check.distance": return T(c.key, Int(c.value) ?? 0)
        case "rights.check.delay", "rights.check.reroute", "rights.check.rerouteDeparture": return T(c.key, c.value)
        case "rights.check.notice": return T(c.key, Int(c.value) ?? 0)
        default: return T(c.key)
        }
    }

    private func checkValue(_ c: Eu261.Check) -> String {
        if c.key == "rights.check.distance", let d = Double(c.value) {
            return d <= 1500 ? "≤ 1.500 km" : d <= 3500 ? "≤ 3.500 km" : "> 3.500 km"
        }
        if let p = c.passed { return p ? "✓" : "✗" }
        return c.value
    }

    /// Schreiben an die Airline (zum Kopieren). Fragt den Grund gleich mit ab.
    private func letter(_ r: Eu261.Result) -> String {
        let airline = flight.airline?.name ?? flight.airlineCode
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
