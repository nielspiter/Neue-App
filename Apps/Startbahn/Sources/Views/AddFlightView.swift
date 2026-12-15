import SwiftUI
import SwiftData
import PhotoCore

/// Flug hinzufügen (Entwurf A „Nummer, Tag, fertig“, SOLL.md P2: ≤ 3 Tipps): Nummer eingeben, Tag wählen, Treffer als
/// Bordkarte, ein Knopf. Fassung 1 sucht in den Beispieldaten; ohne Treffer kann man den Flug von Hand eintragen.
struct AddFlightView: View {
    @Environment(CoreServices.self) private var core
    @Environment(AppNav.self) private var nav
    @Environment(\.modelContext) private var context
    @Query private var flights: [Flight]

    @State private var number = ""
    @State private var day = Calendar.current.startOfDay(for: .now)
    @State private var showDatePicker = false
    @State private var results: [FlightInfo] = []
    @State private var searched = ""
    @State private var showManual = false
    @State private var showScanner = false
    /// Vorbelegung für „Von Hand“ nach einem Scan ohne passenden Treffer.
    @State private var scanned: BoardingPass.Leg?
    @FocusState private var focused: Bool

    var source: FlightDataSource = SampleFlightSource()

    private var days: [Date] {
        let cal = Calendar.current
        let today = cal.startOfDay(for: .now)
        // Gestern (gelandeter Flug fürs Logbuch/Rechte) bis 6 Tage voraus (Astra-Runde 2, Punkt 7: größere Datumswahl).
        return (-1..<7).compactMap { cal.date(byAdding: .day, value: $0, to: today) }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    PageTitle(text: T("add.title"))
                    FieldLabel(text: T("add.number"))
                    TextField(T("add.number.hint"), text: $number)
                        .font(Typo.light(26, .title2))
                        .textInputAutocapitalization(.characters)
                        .autocorrectionDisabled()
                        .focused($focused)
                        .submitLabel(.search)
                        .onSubmit(search)
                        .padding(.vertical, 10)
                        .overlay(alignment: .bottom) { Rectangle().fill(focused ? Palette.accent : Palette.hair).frame(height: focused ? 1.5 : 1) }
                        .padding(.top, 2)
                        .accessibilityIdentifier("flightNumber")
                    Button { showScanner = true } label: {
                        Label(T("scan.button"), systemImage: "barcode.viewfinder")
                            .font(Typo.text(15, .semibold))
                            .foregroundStyle(Palette.accent)
                            .padding(.vertical, 10)
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("scanPass")

                    FieldLabel(text: T("add.day")).padding(.top, 14)
                    ScrollViewReader { proxy in
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(days, id: \.self) { d in
                                    dayCard(top: label(d), date: d.formatted(.dateTime.day().month(.abbreviated).locale(AppLang.locale)),
                                            on: Calendar.current.isDate(d, inSameDayAs: day)) { day = d; showDatePicker = false; search() }
                                        .id(d)
                                }
                                dayCard(top: T("add.otherDay"), date: isOtherDay ? day.formatted(.dateTime.day().month(.abbreviated).locale(AppLang.locale)) : nil,
                                        on: isOtherDay) { withAnimation(.snappy) { showDatePicker.toggle() } }
                            }
                            .padding(.vertical, 6)
                        }
                        .onAppear {
                            if let today = days.first(where: { Calendar.current.isDateInToday($0) }) { proxy.scrollTo(today, anchor: .leading) }
                        }
                    }
                    if showDatePicker {
                        DatePicker(T("add.day"), selection: $day, displayedComponents: .date)
                            .datePickerStyle(.graphical)
                            .tint(Palette.accent)
                            .onChange(of: day) { _, _ in if showDatePicker { showDatePicker = false; search() } }
                    }

                    if !searched.isEmpty {
                        SectionRow(title: T("add.found"), trailing: results.isEmpty ? "0" : "\(results.count)")
                        if results.isEmpty {
                            Text(T("add.none", searched)).font(Typo.text(15)).foregroundStyle(Palette.ink)
                        }
                        ForEach(results) { r in result(r) }
                    }

                    SectionRow(title: T("add.or"))
                    Button(T("add.manual")) { showManual = true }.buttonStyle(BlockButtonStyle(outlined: true))
                    Text(source.isSample ? T("add.sampleNote") : T("add.privacy"))
                        .font(Typo.text(12, .regular, .caption)).foregroundStyle(Palette.muted).padding(.top, 8)
                }
                .padding(.horizontal, 18).padding(.bottom, 24)
            }
            .background(Palette.paper)
            .toolbar(.hidden, for: .navigationBar)
            .sheet(isPresented: $showManual, onDismiss: { scanned = nil }) {
                ManualFlightView(prefillNumber: scanned?.number ?? number, day: day, prefillFrom: scanned?.origin ?? "",
                                 prefillTo: scanned?.destination ?? "", prefillSeat: scanned?.seat ?? "", onSave: { save($0) })
            }
            .fullScreenCover(isPresented: $showScanner) { BoardingPassScanView(onPass: take) }
        }
    }

    private var isOtherDay: Bool { !days.contains { Calendar.current.isDate($0, inSameDayAs: day) } }

    private func label(_ d: Date) -> String {
        let cal = Calendar.current
        if cal.isDateInToday(d) { return T("day.today") }
        if cal.isDateInTomorrow(d) { return T("day.tomorrow") }
        if cal.isDateInYesterday(d) { return T("day.yesterday") }
        return d.formatted(.dateTime.weekday(.abbreviated).locale(AppLang.locale))
    }

    /// Tageskarte: oben „Heute“/„Morgen“/Wochentag, darunter groß das Datum; Daumen-gerechte 64 × 68 pt.
    private func dayCard(top: String, date: String?, on: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Text(top)
                    .font(Typo.text(12, .regular, .caption))
                    .foregroundStyle(on ? Palette.accent : Palette.muted)
                    .lineLimit(1)
                if let date {
                    Text(date)
                        .font(Typo.text(17, .semibold, .headline))
                        .foregroundStyle(on ? Palette.accent : Palette.ink)
                        .lineLimit(1)
                } else {
                    Image(systemName: "calendar")
                        .font(.system(size: 17, weight: .regular))
                        .foregroundStyle(on ? Palette.accent : Palette.ink)
                }
            }
            .padding(.horizontal, 12)
            .frame(minWidth: 64, minHeight: 68)
            // Leicht: gewählt = getönte Fläche + feine Akzentlinie, sonst nur Haarlinie (Blindprüfung 15.12.).
            .background(on ? Palette.tint : Color.clear, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(on ? Palette.accent : Color.clear, lineWidth: 1.5))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(on ? .isSelected : [])
    }

    @ViewBuilder
    private func result(_ r: FlightInfo) -> some View {
        // Blindprüfung 3: Treffer als schlichte Zeile, die Bordkarte erscheint erst auf dem Start.
        let fromTz = Airports.find(r.origin)?.timeZone, toTz = Airports.find(r.destination)?.timeZone
        TableRow(strong: true) {
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 8) {
                    Text(FlightNumber.display(r.number)).font(Typo.text(15, .semibold, .headline)).foregroundStyle(Palette.ink)
                    if r.source == .sample { SampleTag() }
                }
                Text("\(Airports.find(r.origin)?.city ?? r.origin) → \(Airports.find(r.destination)?.city ?? r.destination)")
                    .font(Typo.text(14)).foregroundStyle(Palette.muted)
            }
            Spacer(minLength: 8)
            VStack(alignment: .trailing, spacing: 3) {
                Text(r.scheduledDeparture.clock(in: fromTz) + " – " + r.scheduledArrival.clock(in: toTz))
                    .font(Typo.text(15, .semibold, .headline)).foregroundStyle(Palette.ink)
                Text("\(r.origin) · \(r.destination)").font(Typo.text(12, .regular, .caption)).foregroundStyle(Palette.muted)
            }
        }
        .accessibilityElement(children: .combine)
        .padding(.top, 6)
        Button(T("add.button")) { add(r) }
            .buttonStyle(BlockButtonStyle()).padding(.top, 14)
            .accessibilityIdentifier("addFlight")
    }

    /// Ergebnis eines Bordkarten-Scans: jede Teilstrecke suchen. Treffer nur, wenn Start und Ziel zur Bordkarte passen;
    /// sonst „Von Hand“ mit Nummer, Strecke, Tag und Sitz vorbelegt (nie eine falsche Strecke übernehmen).
    private func take(_ pass: BoardingPass) {
        Task {
            for leg in pass.legs {
                let legDay = BoardingPass.date(dayOfYear: leg.dayOfYear) ?? day
                let found = (try? await source.search(number: leg.number, day: legDay)) ?? []
                let match = found.first { $0.origin == leg.origin && $0.destination == leg.destination }
                let ok: Bool = await MainActor.run {
                    if let match {
                        let f = Flight(info: match)
                        f.seat = leg.seat
                        f.bookingCode = leg.bookingCode
                        return save(f)
                    }
                    number = FlightNumber.display(leg.number)
                    day = legDay
                    scanned = leg
                    showManual = true
                    return false
                }
                if !ok { break }
            }
        }
    }

    private func search() {
        let n = FlightNumber.normalize(number)
        guard !n.isEmpty else { searched = number; results = []; return }
        focused = false
        Task {
            let found = (try? await source.search(number: n, day: day)) ?? []
            await MainActor.run { results = found; searched = FlightNumber.display(n) }
        }
    }

    private func add(_ r: FlightInfo) {
        save(Flight(info: r))
    }

    @discardableResult
    private func save(_ f: Flight) -> Bool {
        let upcoming = flights.filter { $0.isUpcoming() }.count
        if f.isUpcoming(), !Plan.canAdd(upcomingCount: upcoming, hasAccess: core.purchases.hasAccess) {
            core.isPaywallPresented = true
            return false
        }
        context.insert(f)
        try? context.save()
        Haptics.success()
        number = ""; results = []; searched = ""
        nav.tab = .flights
        return true
    }
}

/// Flug von Hand eintragen (ohne Flugdaten-Quelle): Nummer, von, nach, Abflug, Dauer.
struct ManualFlightView: View {
    var prefillNumber: String
    var day: Date
    var prefillFrom = ""
    var prefillTo = ""
    var prefillSeat = ""
    var onSave: (Flight) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var number = ""
    @State private var from = ""
    @State private var to = ""
    @State private var departure = Date()
    @State private var hours = 2
    @State private var minutes = 0
    @State private var seat = ""

    private var valid: Bool {
        !FlightNumber.normalize(number).isEmpty && Airports.find(from) != nil && Airports.find(to) != nil && from != to
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField(T("add.number.hint"), text: $number).textInputAutocapitalization(.characters).autocorrectionDisabled()
                    Picker(T("manual.from"), selection: $from) { airportOptions }
                    Picker(T("manual.to"), selection: $to) { airportOptions }
                    DatePicker(T("manual.departure"), selection: $departure)
                    Stepper(T("manual.duration", (hours * 60 + minutes).hoursMinutes),
                            onIncrement: { step(15) }, onDecrement: { step(-15) })
                    TextField(T("detail.seat"), text: $seat).textInputAutocapitalization(.characters)
                } footer: {
                    Text(T("manual.footer"))
                }
            }
            .navigationTitle(T("add.manual"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("action.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("action.save")) {
                        let f = Flight(number: number, origin: from, destination: to, scheduledDeparture: departure,
                                       scheduledArrival: departure.addingTimeInterval(TimeInterval((hours * 60 + minutes) * 60)))
                        f.seat = seat.uppercased()
                        dismiss()
                        onSave(f)
                    }
                    .disabled(!valid)
                }
            }
            .onAppear {
                number = prefillNumber
                if Airports.find(prefillFrom) != nil { from = prefillFrom }
                if Airports.find(prefillTo) != nil { to = prefillTo }
                seat = prefillSeat
                let cal = Calendar.current
                departure = cal.date(bySettingHour: 9, minute: 0, second: 0, of: day) ?? day
            }
        }
    }

    @ViewBuilder
    private var airportOptions: some View {
        Text("–").tag("")
        ForEach(Airports.all.sorted { $0.city < $1.city }) { a in Text("\(a.city) · \(a.iata)").tag(a.iata) }
    }

    private func step(_ delta: Int) {
        let total = min(20 * 60, max(15, hours * 60 + minutes + delta))
        hours = total / 60; minutes = total % 60
    }
}
