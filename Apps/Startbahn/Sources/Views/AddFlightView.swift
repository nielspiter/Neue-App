import SwiftUI
import SwiftData
import PhotoCore

/// Flug eintragen (Design-Abnahme D3): Bordkarte scannen als Karte, sonst Nummer und Tag; „Weiter“ fest am unteren Rand.
/// Die App hat keine Flugdaten-Quelle. Strecke und Zeiten trägt der Nutzer selbst ein, nichts wird erfunden.
struct AddFlightView: View {
    @Environment(CoreServices.self) private var core
    @Environment(AppNav.self) private var nav
    @Environment(\.modelContext) private var context
    @Query private var flights: [Flight]

    @State private var number = ""
    @State private var day = Calendar.current.startOfDay(for: .now)
    @State private var showDatePicker = false
    @State private var showScanner = false
    /// Strecken, die noch einzutragen sind (eine Bordkarte kann bis zu vier haben).
    @State private var queue: [FlightDraft] = []
    @State private var total = 0
    @State private var current: FlightDraft?
    @State private var goOn = false
    @State private var scannedPass: BoardingPass?
    /// Fertiger Flug, der auf Plus wartet: Nach dem Kauf wird er ohne neue Eingabe gespeichert.
    @State private var waiting: FlightDraft?
    @FocusState private var focused: Bool
    @Environment(\.dynamicTypeSize) private var typeSize

    private var days: [Date] {
        let cal = Calendar.current
        let today = cal.startOfDay(for: .now)
        // Gestern (gelandeter Flug fürs Logbuch/Rechte) bis 6 Tage voraus (Astra-Runde 2, Punkt 7: größere Datumswahl).
        return (-1..<7).compactMap { cal.date(byAdding: .day, value: $0, to: today) }
    }

    private var ready: Bool { !FlightNumber.normalize(number).isEmpty }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    PageTitle(text: T("add.title"))
                    AddPass { scanPart } bottom: { handPart }
                    if showDatePicker {
                        DatePicker(T("add.day"), selection: $day, displayedComponents: .date)
                            .datePickerStyle(.graphical)
                            .tint(Palette.accent)
                            .onChange(of: day) { _, _ in showDatePicker = false }
                    }
                }
                .padding(.horizontal, 18).padding(.bottom, 24)
            }
            .scrollDismissesKeyboard(.interactively)
            .background(Palette.paper)
            .safeAreaInset(edge: .bottom) {
                // Erst mit einer Flugnummer erscheint der Knopf, dann direkt über der Tastatur.
                if ready {
                    Button(T("add.next"), action: enter)
                        .buttonStyle(BlockButtonStyle())
                        .accessibilityIdentifier("addNext")
                        .padding(.horizontal, 18).padding(.vertical, 10)
                        .background(Palette.paper)
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .onAppear {
                if nav.scan { nav.scan = false; showScanner = true }
            }
            .sheet(item: $current, onDismiss: next) { draft in
                ManualFlightView(draft: draft, step: total > 1 ? (total - queue.count, total) : nil, onSave: save)
            }
            .fullScreenCover(isPresented: $showScanner, onDismiss: {
                // Erst wenn die Kamera zu ist, das erste Eingabeblatt öffnen.
                guard let pass = scannedPass else { return }
                scannedPass = nil
                start(FlightDraft.queue(from: pass))
            }) {
                BoardingPassScanView { scannedPass = $0 }
            }
            .onChange(of: core.purchases.hasAccess) { _, on in
                guard on, let draft = waiting else { return }
                waiting = nil
                save(draft)
                next()
            }
        }
    }

    /// Oberer Teil der Bordkarte: der schnellste Weg. Eigener Strichcode statt Symbol.
    private var scanPart: some View {
        VStack(spacing: 0) {
            BarcodeArt().frame(height: typeSize.isAccessibilitySize ? 64 : 108).padding(.horizontal, 10)
            Button(T("scan.button")) { showScanner = true }
                .buttonStyle(BlockButtonStyle())
                .accessibilityIdentifier("scanPass")
                .padding(.top, 20)
            Text(T("scan.what")).font(Typo.text(13)).foregroundStyle(Palette.muted)
                .multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true).padding(.top, 10)
        }
        .padding(.horizontal, 18).padding(.top, 24).padding(.bottom, 22)
    }

    /// Unter der Lochlinie: Nummer und Tag von Hand.
    private var handPart: some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 0) {
                Text(T("add.orNumber")).font(Typo.text(13)).foregroundStyle(Palette.muted)
                TextField(T("add.number"), text: $number, prompt: Text(T("add.number.hint")).foregroundStyle(Palette.muted))
                    .font(Typo.light(40, .largeTitle))
                    .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                    .textInputAutocapitalization(.characters)
                    .autocorrectionDisabled()
                    .focused($focused)
                    .submitLabel(.continue)
                    .onSubmit(enter)
                    .padding(.vertical, 6)
                    .overlay(alignment: .bottom) { Rectangle().fill(focused ? Palette.accent : Palette.hair).frame(height: focused ? 1.5 : 1) }
                    .accessibilityIdentifier("flightNumber")
            }
            .padding(.horizontal, 18)
            dayRow.padding(.top, 8)
            Text(T("add.handNote")).font(Typo.text(13)).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true).padding(.top, 8).padding(.horizontal, 18)
        }
        .padding(.top, 18).padding(.bottom, 18)
    }

    private var dayRow: some View {
        ScrollViewReader { proxy in
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 4) {
                    ForEach(days, id: \.self) { d in
                        dayCard(top: label(d), date: d.formatted(.dateTime.day().month(.abbreviated).locale(AppLang.locale)),
                                on: Calendar.current.isDate(d, inSameDayAs: day)) { day = d; showDatePicker = false }
                            .id(d)
                    }
                    dayCard(top: T("add.otherDay"), date: isOtherDay ? day.formatted(.dateTime.day().month(.abbreviated).locale(AppLang.locale)) : nil,
                            on: isOtherDay) { withAnimation(.snappy) { showDatePicker.toggle() } }
                }
                .padding(.vertical, 6)
            }
            // Vier Tage füllen genau die Breite der Bordkarte.
            .contentMargins(.horizontal, 10, for: .scrollContent)
            .onAppear {
                if let today = days.first(where: { Calendar.current.isDateInToday($0) }) { proxy.scrollTo(today, anchor: .leading) }
            }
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
                    .font(Typo.text(13, .regular, .caption))
                    .foregroundStyle(on ? Palette.accent : Palette.muted)
                    .lineLimit(1)
                if let date {
                    Text(date)
                        .font(Typo.text(16, .semibold, .headline))
                        .foregroundStyle(on ? Palette.accent : Palette.ink)
                        .lineLimit(1)
                } else {
                    Image(systemName: "calendar")
                        .font(.system(size: 17, weight: .regular))
                        .foregroundStyle(on ? Palette.accent : Palette.ink)
                }
            }
            .padding(.horizontal, 6)
            .frame(minWidth: max(64, (UIScreen.main.bounds.width - 36 - 20 - 12) / 4), minHeight: 68)
            // Leicht: gewählt = getönte Fläche + feine Akzentlinie, sonst nur Haarlinie (Blindprüfung 15.12.).
            .background(on ? Palette.tint : Color.clear, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(on ? Palette.accent : Color.clear, lineWidth: 1.5))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(on ? .isSelected : [])
    }

    private func enter() {
        guard ready else { return }
        focused = false
        start([FlightDraft(number: FlightNumber.display(FlightNumber.normalize(number)), day: day)])
    }

    /// Eine oder mehrere Strecken nacheinander eintragen.
    private func start(_ drafts: [FlightDraft]) {
        waiting = nil
        queue = drafts
        total = drafts.count
        goOn = true
        next()
    }

    /// Nächste Strecke zeigen; bei „Abbrechen“ endet die Reihe, nach der letzten geht es zu den Flügen.
    private func next() {
        // Vierter kommender Flug ohne Plus: Eingabe behalten, dann erst die Bezahlseite (nicht über dem offenen Blatt).
        if waiting != nil { Kasse.shared.offen = true; return }
        guard goOn else { queue = []; total = 0; return }
        goOn = false
        if queue.isEmpty {
            if total > 0 { number = ""; total = 0; nav.tab = .flights }
        } else {
            current = queue.removeFirst()
        }
    }

    private func save(_ draft: FlightDraft) {
        guard let f = draft.flight() else { return }
        guard Plan.canSave(f, among: flights, hasAccess: core.purchases.hasAccess) else {
            waiting = draft
            return
        }
        // Mit dem ersten eigenen Flug verschwinden die Beispiele.
        DemoData.removeSamples(from: context)
        context.insert(f)
        try? context.save()
        Haptics.success()
        goOn = true
    }
}

/// Strecke und Zeiten von Hand eintragen oder ändern. Uhrzeiten wie auf der Buchung, also jeweils in Ortszeit.
struct ManualFlightView: View {
    @State var draft: FlightDraft
    /// (Nummer, Gesamtzahl) bei mehreren Strecken.
    let step: (Int, Int)?
    let onSave: (FlightDraft) -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    ClearField(T("add.number.hint"), text: $draft.number).textInputAutocapitalization(.characters).autocorrectionDisabled()
                    airportRow(T("manual.from"), code: $draft.from)
                    airportRow(T("manual.to"), code: $draft.to)
                    DatePicker(T("add.day"), selection: $draft.day, displayedComponents: .date)
                } header: {
                    if let step { Text(T("manual.step", step.0, step.1)) }
                } footer: {
                    if draft.fromPass { Text(T("manual.fromPass")) }
                }
                Section {
                    timeRow(T("detail.departure"), text: $draft.depText, place: draft.from, id: "depTime")
                    timeRow(T("detail.arrival"), text: $draft.arrText, place: draft.to, id: "arrTime")
                    if let t = draft.times() {
                        LabeledContent(T("detail.duration"), value: Int(t.arrival.timeIntervalSince(t.departure) / 60).hoursMinutes)
                    }
                } footer: {
                    Text(T("manual.footer"))
                }
                Section {
                    ClearField(T("detail.seat"), text: $draft.seat).textInputAutocapitalization(.characters)
                    ClearField(T("detail.booking"), text: $draft.bookingCode).textInputAutocapitalization(.characters)
                }
            }
            .navigationTitle(T("add.manual"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("action.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("action.save")) {
                        onSave(draft)
                        dismiss()
                    }
                    .disabled(!draft.isValid)
                    .accessibilityIdentifier("saveFlight")
                }
            }
        }
    }

    private func airportRow(_ label: String, code: Binding<String>) -> some View {
        NavigationLink {
            AirportPicker(title: label, code: code)
        } label: {
            FlexRow {
                Text(label)
                FlexGap()
                if let a = Airports.find(code.wrappedValue) {
                    Text("\(a.city) · \(a.iata)").foregroundStyle(Palette.muted)
                } else {
                    // Kürzel von der Bordkarte, das die Tabelle nicht kennt: sagen statt still leeren.
                    Text(code.wrappedValue.isEmpty ? T("manual.choose") : T("manual.unknownAirport", code.wrappedValue)).foregroundStyle(Palette.muted)
                }
            }
        }
    }

    private func timeRow(_ label: String, text: Binding<String>, place: String, id: String) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                if let a = Airports.find(place) { Text(T("manual.localTime", a.city)).font(.footnote).foregroundStyle(Palette.muted) }
            }
            Spacer(minLength: 8)
            TextField("00:00", text: text, prompt: Text(verbatim: "00:00").foregroundStyle(Palette.muted))
                .keyboardType(.numberPad)
                .multilineTextAlignment(.trailing)
                .font(Typo.light(26, .title2))
                .frame(maxWidth: 130)
                .onChange(of: text.wrappedValue) { _, new in
                    let pretty = ClockTime.pretty(new)
                    if pretty != new { text.wrappedValue = pretty }
                }
                .accessibilityLabel(label)
                .accessibilityIdentifier(id)
        }
    }
}

/// Flughafen suchen: Stadt, Name oder Kürzel.
struct AirportPicker: View {
    let title: String
    @Binding var code: String
    @State private var query = ""
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        List(Airports.search(query)) { a in
            Button {
                code = a.iata
                dismiss()
            } label: {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(a.city).foregroundStyle(Palette.ink)
                        if !a.name.isEmpty { Text(a.name).font(.footnote).foregroundStyle(Palette.muted) }
                    }
                    Spacer()
                    Text(a.iata).font(Typo.mono(15)).foregroundStyle(a.iata == code ? Palette.accent : Palette.muted)
                }
            }
        }
        .searchable(text: $query, placement: .navigationBarDrawer(displayMode: .always), prompt: T("manual.search"))
        .autocorrectionDisabled()
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
    }
}
