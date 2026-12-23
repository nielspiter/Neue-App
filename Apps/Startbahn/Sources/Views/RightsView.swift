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
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var more = false

    /// Vergangene oder gestörte eigene Flüge, die geprüft werden können. Beispiele bleiben draußen: Hier geht es um echtes Geld.
    private var candidates: [Flight] {
        flights.filter { $0.isRightsCase() }
    }
    private var open: [Flight] { candidates.filter { $0.rights.amount > 0 && $0.claimedAt == nil } }

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    PageTitle(text: T("rights.title"))
                    // Erst das Geld, dann der Knopf, dann die Flüge; der Rechtstext steht ganz unten.
                    let total = open.reduce(0) { $0 + $1.rights.amount }
                    Text(Double(total).money()).font(Typo.light(48)).foregroundStyle(Palette.ink)
                        .lineLimit(1).minimumScaleFactor(0.5)
                        .dynamicTypeSize(...DynamicTypeSize.accessibility3)
                    Text(open.isEmpty ? T("rights.nothingOpen") : open.count == 1 ? T("rights.fromFlight") : T("rights.fromFlights", open.count))
                        .font(Typo.text(15)).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true)
                    if let first = open.first {
                        // Der Knopf nennt Betrag und Flug; er öffnet den Fall mit dem Schreiben.
                        Button(T("rights.claimFor", Double(first.rights.amount).money(), first.displayNumber.replacingOccurrences(of: " ", with: "\u{00A0}"))) { path = [first.uuid] }
                            .buttonStyle(BlockButtonStyle()).padding(.top, 14)
                            .dynamicTypeSize(...DynamicTypeSize.accessibility3)
                            .accessibilityIdentifier("claimNow")
                    }

                    Spacer(minLength: 0).frame(height: 24)
                    if candidates.isEmpty {
                        Text(T("rights.empty")).font(Typo.text(15)).foregroundStyle(Palette.ink).padding(.vertical, 8)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    ForEach(Array(candidates.enumerated()), id: \.element.uuid) { i, f in
                        NavigationLink(value: f.uuid) { row(f, strong: i == 0) }.buttonStyle(.plain)
                    }
                    legal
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

    /// Eine Zeile, der Rest mit einem Tipp.
    private var legal: some View {
        VStack(alignment: .leading, spacing: 4) {
            FlexRow(alignment: .firstTextBaseline, spacing: 8) {
                Text(T("rights.short")).font(Typo.text(13)).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true)
                FlexGap()
                Button(T(more ? "action.less" : "action.more")) { more.toggle() }
                    .font(Typo.text(13, .semibold)).foregroundStyle(Palette.accent)
                    .frame(minWidth: 44, minHeight: 44, alignment: .trailing)
                    .accessibilityIdentifier("rightsMore")
            }
            if more {
                Text(T("rights.intro") + " " + T("rights.disclaimer")).font(Typo.text(13)).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.top, 8)
        .overlay(alignment: .top) { Rectangle().fill(Palette.hair).frame(height: 1) }
    }

    private func openRequested() {
        guard let id = nav.rightsFlight else { return }
        nav.rightsFlight = nil
        path = [id]
    }

    private func row(_ f: Flight, strong: Bool) -> some View {
        let r = f.rights
        return TableRow(strong: strong) {
            VStack(alignment: .leading, spacing: 4) {
                Text("\(f.displayNumber) \(f.originAirport?.city ?? f.origin) → \(f.destinationAirport?.city ?? f.destination)")
                    .font(Typo.text(15, .bold, .headline)).fixedSize(horizontal: false, vertical: true)
                Text(f.scheduledDeparture.shortDay(in: f.originAirport?.timeZone) + " · " + summary(f))
                    .font(Typo.text(13).monospacedDigit()).foregroundStyle(Palette.muted)
                // Die Startbahn als Maß: Erst hinter der Schwelle bei drei Stunden gibt es Geld.
                if f.rightsInput.disruption == .delay { DelayLine(minutes: f.arrivalDelayMinutes) }
            }
            FlexGap()
            if r.amount > 0 {
                VStack(alignment: typeSize.isAccessibilitySize ? .leading : .trailing, spacing: 2) {
                    Text(Double(r.amount).money()).font(Typo.mono(17))
                    if let at = f.claimedAt {
                        Text(T("rights.claimed", at.formatted(.dateTime.day().month(.twoDigits).locale(AppLang.locale))))
                            .font(Typo.text(13)).foregroundStyle(Palette.muted)
                    } else {
                        // Nur wo die Rechnung einen Betrag ergibt. Die ganze Zeile öffnet den Fall mit dem Schreiben.
                        Text(T("rights.claim")).font(Typo.text(15, .semibold)).foregroundStyle(Palette.accent).frame(minHeight: 32)
                    }
                }
            } else if r.verdict == .needsAirline {
                OutlineTag(text: T("rights.airlineAsk"), color: Palette.signal)
            } else if r.verdict == .needsReroute {
                OutlineTag(text: T("rights.rerouteAsk"), color: Palette.signal)
            } else if r.verdict == .ukRules {
                OutlineTag(text: T("rights.ukTag"))
            } else {
                Text(T("rights.noClaim")).font(Typo.text(13)).foregroundStyle(Palette.muted)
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
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var gone = false
    @State private var editing = false
    @State private var copied = false

    var body: some View {
        let r = flight.rights
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                FlexRow {
                    FieldLabel(text: "\(flight.displayNumber) · \(flight.origin) → \(flight.destination) · \(flight.scheduledDeparture.shortDay(in: flight.originAirport?.timeZone))")
                    FlexGap()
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
                // Annullierung ohne Angabe zum Ersatzflug: erst fragen, dann ein Betrag.
                if Eu261.asksIfRerouted(flight.rightsInput) || (flight.rightsInput.disruption == .cancellation && flight.rerouted != nil) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(T("rights.reroutedQuestion")).font(Typo.text(15, .semibold)).foregroundStyle(Palette.ink)
                        Picker(T("rights.reroutedQuestion"), selection: $flight.rerouted) {
                            Text(T("answer.open")).tag(Bool?.none)
                            Text(T("answer.no")).tag(Bool?.some(false))
                            Text(T("answer.yes")).tag(Bool?.some(true))
                        }
                        .pickerStyle(.segmented)
                        .accessibilityIdentifier("reroutedAnswer")
                        if flight.rerouted == true, flight.actualArrival == nil {
                            Button(T("rights.enterArrival")) { editing = true }
                                .font(Typo.text(15, .semibold)).foregroundStyle(Palette.accent).frame(minHeight: 44)
                        } else if flight.rerouted == nil {
                            Text(T("rights.reroutedText")).font(Typo.text(13)).foregroundStyle(Palette.muted)
                        }
                    }
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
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
                        Text(checkText(c)).font(Typo.text(15)).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true)
                        FlexGap()
                        if ["rights.check.cause", "rights.check.rerouteDeparture", "rights.check.rerouted"].contains(c.key), c.passed == nil {
                            OutlineTag(text: T("rights.ask"), color: Palette.signal)
                        } else {
                            Text(checkValue(c)).font(Typo.mono(14))
                                .foregroundStyle(c.passed == true ? Palette.good : c.passed == false ? Palette.signal : Palette.ink)
                        }
                    }
                }

                SectionRow(title: T("rights.deadline"), trailing: r.deadline.formatted(.dateTime.day().month(.twoDigits).year().locale(AppLang.locale)))
                Text(T("rights.deadlineNote")).font(Typo.text(13)).foregroundStyle(Palette.muted)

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
                    .font(Typo.text(15, .semibold)).foregroundStyle(Palette.ink).frame(minHeight: 44).padding(.top, 8)
                Text(T("rights.disclaimer")).font(Typo.text(13)).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true).padding(.top, 10)
            }
            .padding(.horizontal, 18).padding(.bottom, 24)
        }
        .background(Palette.paper)
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $editing, onDismiss: {
            guard gone else { return }
            context.delete(flight)
            try? context.save()
            dismiss()
        }) { FlightEditView(flight: flight) { gone = true } }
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
