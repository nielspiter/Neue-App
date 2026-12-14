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
    @FocusState private var focused: Bool

    var source: FlightDataSource = SampleFlightSource()

    private var days: [Date] {
        let cal = Calendar.current
        let today = cal.startOfDay(for: .now)
        return (0..<3).compactMap { cal.date(byAdding: .day, value: $0, to: today) }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    PageTitle(text: T("add.title"))
                    FieldLabel(text: T("add.number"))
                    TextField(T("add.number.hint"), text: $number)
                        .font(Typo.mono(22, .title2))
                        .textInputAutocapitalization(.characters)
                        .autocorrectionDisabled()
                        .focused($focused)
                        .submitLabel(.search)
                        .onSubmit(search)
                        .padding(12)
                        .background(Palette.card, in: RoundedRectangle(cornerRadius: Palette.radius))
                        .overlay(RoundedRectangle(cornerRadius: Palette.radius).stroke(Palette.ink, lineWidth: Palette.rule))
                        .padding(.top, 6)
                        .accessibilityIdentifier("flightNumber")

                    FieldLabel(text: T("add.day")).padding(.top, 14)
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 6) {
                            ForEach(days, id: \.self) { d in chip(label(d), on: Calendar.current.isDate(d, inSameDayAs: day)) { day = d; search() } }
                            chip(isOtherDay ? day.shortDay : T("add.otherDay"), on: isOtherDay) { showDatePicker = true }
                        }
                        .padding(.vertical, 6)
                    }
                    if showDatePicker {
                        DatePicker(T("add.day"), selection: $day, displayedComponents: .date)
                            .datePickerStyle(.graphical)
                            .tint(Palette.accent)
                            .onChange(of: day) { _, _ in showDatePicker = false; search() }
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
            .sheet(isPresented: $showManual) { ManualFlightView(prefillNumber: number, day: day, onSave: save) }
        }
    }

    private var isOtherDay: Bool { !days.contains { Calendar.current.isDate($0, inSameDayAs: day) } }

    private func label(_ d: Date) -> String {
        Calendar.current.isDateInToday(d) ? T("day.today") : Calendar.current.isDateInTomorrow(d) ? T("day.tomorrow") : d.shortDay
    }

    private func chip(_ text: String, on: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(text.uppercased(with: AppLang.locale))
                .font(Typo.mono(11, .caption))
                .padding(.horizontal, 9).padding(.vertical, 7)
                .foregroundStyle(on ? Palette.paper : Palette.ink)
                .background(on ? Palette.ink : Color.clear, in: RoundedRectangle(cornerRadius: Palette.radius))
                .overlay(RoundedRectangle(cornerRadius: Palette.radius).stroke(Palette.ink, lineWidth: Palette.rule))
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(on ? .isSelected : [])
    }

    @ViewBuilder
    private func result(_ r: FlightInfo) -> some View {
        HStack { Spacer(); if r.source == .sample { SampleTag() } }
        FlightPass(number: r.number, from: r.origin, to: r.destination, dep: r.scheduledDeparture, arr: r.scheduledArrival,
                   aircraft: r.aircraft,
                   stubTop: (r.scheduledDeparture.formatted(.dateTime.weekday(.wide).locale(AppLang.locale)),
                             r.scheduledDeparture.formatted(.dateTime.day().month(.twoDigits).locale(AppLang.locale))))
            .padding(.top, 6)
        Button(T("add.button")) { add(r) }
            .buttonStyle(BlockButtonStyle()).padding(.top, 14)
            .accessibilityIdentifier("addFlight")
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

    private func save(_ f: Flight) {
        let upcoming = flights.filter { $0.isUpcoming() }.count
        if f.isUpcoming(), !Plan.canAdd(upcomingCount: upcoming, hasAccess: core.purchases.hasAccess) {
            core.isPaywallPresented = true
            return
        }
        context.insert(f)
        try? context.save()
        Haptics.success()
        number = ""; results = []; searched = ""
        nav.tab = .flights
    }
}

/// Flug von Hand eintragen (ohne Flugdaten-Quelle): Nummer, von, nach, Abflug, Dauer.
struct ManualFlightView: View {
    var prefillNumber: String
    var day: Date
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
