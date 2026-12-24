import SwiftUI
import SwiftData
import PhotoCore

/// Flug eintragen: eine Bordkarte mit Abriss. Oben scannen, unten Nummer und Tag. Je Zustand genau ein voller Knopf:
/// zuerst „Bordkarte scannen“, mit einer gültigen Nummer „Weiter“.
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
    @Environment(\.jetzt) private var clock

    /// Die nächsten vier Tage stehen da, alles andere (auch gestern) über „Datum“.
    static func days(from now: Date, calendar: Calendar = .current) -> [Date] {
        let today = calendar.startOfDay(for: now)
        return (0..<4).compactMap { calendar.date(byAdding: .day, value: $0, to: today) }
    }

    private var days: [Date] { Self.days(from: clock) }
    private var ready: Bool { !FlightNumber.normalize(number).isEmpty }

    var body: some View {
        NavigationStack {
            ScrollViewReader { scroll in
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        PageTitle(text: T("add.title"))
                        AddPass { scanPart } bottom: { handPart }.padding(.top, 10)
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
                // Bei offener Tastatur rückt die Karte hoch, bis „Weiter“ ganz über ihr steht.
                .onChange(of: focused && ready) { _, both in if both { reveal(scroll) } }
            }
            .background(Palette.paper)
            .toolbar(.hidden, for: .navigationBar)
            .onAppear {
                if nav.scan { nav.scan = false; showScanner = true }
                shotStart()
            }
            // Nach Mitternacht heißt „Heute“ ein anderer Tag: Wer nichts anderes gewählt hat, bleibt bei heute.
            .onChange(of: Calendar.current.startOfDay(for: clock)) { old, new in
                if Calendar.current.isDate(day, inSameDayAs: old) { day = new }
            }
            .sheet(item: $current, onDismiss: next) { draft in
                ManualFlightView(draft: draft, step: total > 1 ? (total - queue.count, total) : nil, onSave: save)
                    .onAppear { nav.sheetSeen = true }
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

    private func reveal(_ scroll: ScrollViewProxy) {
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(350))
            withAnimation(.easeOut(duration: 0.25)) { scroll.scrollTo("weiter", anchor: .bottom) }
        }
    }

    /// Nur für Bildschirmfotos: Nummer eingetippt und morgen gewählt, oder gleich das Blatt „Strecke und Zeiten“.
    private func shotStart() {
        let defaults = UserDefaults.standard
        guard ShotTime.isShot, days.count > 1 else { return }
        if let shot = defaults.string(forKey: "shotNumber") { number = FlightNumber.display(FlightNumber.normalize(shot)); day = days[1] }
        if defaults.bool(forKey: "shotManual"), current == nil {
            var draft = FlightDraft(number: "OS 111", day: days[1])
            draft.from = "VIE"; draft.to = "FRA"; draft.depText = "06:50"; draft.arrText = "08:15"
            draft.leaveText = "04:20"; draft.boardingText = "06:10"; draft.seat = "14A"; draft.gate = "F 27"
            // Erst wenn die Seite steht: Ein Blatt, das schon beim Erscheinen aufgehen soll, verschluckt iOS manchmal.
            let filled = draft
            Task { @MainActor in
                for _ in 0..<8 where !nav.sheetSeen {
                    try? await Task.sleep(for: .milliseconds(700))
                    current = filled
                    try? await Task.sleep(for: .milliseconds(1200))
                    if !nav.sheetSeen { current = nil }
                }
            }
        }
    }

    /// Oberer Teil der Bordkarte: der schnellste Weg. Die Zeichnung ist kein Code und nicht antippbar.
    private var scanPart: some View {
        VStack(spacing: 0) {
            if !typeSize.isAccessibilitySize { CodeArt() }
            Button(T("scan.button")) { focused = false; showScanner = true }
                .buttonStyle(BlockButtonStyle(outlined: ready))
                .accessibilityIdentifier("scanPass")
                .padding(.top, typeSize.isAccessibilitySize ? 0 : ready ? 12 : 20)
            if !ready {
                Text(T("scan.what")).font(Typo.text(13)).foregroundStyle(Palette.muted)
                    .multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true).padding(.top, 8)
            }
        }
        .padding(.horizontal, 16).padding(.top, 24).padding(.bottom, ready ? 12 : 24)
    }

    /// Unter der Lochlinie: Nummer und Tag von Hand.
    private var handPart: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T(ready ? "add.number" : "add.orNumber")).font(Typo.text(13)).foregroundStyle(Palette.muted)
            TextField(T("add.number"), text: $number, prompt: Text(T("add.number.hint")).foregroundStyle(Palette.ghost))
                .font(Typo.light(40, .largeTitle)).foregroundStyle(Palette.ink)
                .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                .textInputAutocapitalization(.characters)
                .autocorrectionDisabled()
                .focused($focused)
                .submitLabel(.continue)
                .onSubmit(enter)
                .frame(minHeight: 48)
                .padding(.bottom, 6)
                .overlay(alignment: .bottom) { Rectangle().fill(focused || ready ? Palette.accent : Palette.hair).frame(height: focused || ready ? 1.5 : 1) }
                .accessibilityIdentifier("flightNumber")
            Text(Self.months(days)).font(Typo.label).foregroundStyle(Palette.muted).padding(.top, 16)
            dayRow.padding(.top, 4)
            if ready {
                Button(T("add.next"), action: enter)
                    .buttonStyle(BlockButtonStyle())
                    .accessibilityIdentifier("addNext")
                    .padding(.top, 20).padding(.bottom, 12)
                    .id("weiter")
            } else {
                Text(T("add.handNote")).font(Typo.text(13)).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true).padding(.top, 12)
            }
        }
        .padding(.horizontal, 16).padding(.top, 20).padding(.bottom, ready ? 8 : 20)
    }

    /// „Dezember 2026“, bei Monatswechsel „Dezember / Januar“.
    static func months(_ days: [Date]) -> String {
        guard let first = days.first, let last = days.last else { return "" }
        if Calendar.current.isDate(first, equalTo: last, toGranularity: .month) {
            return first.formatted(.dateTime.month(.wide).year().locale(AppLang.locale))
        }
        let style = Date.FormatStyle.dateTime.month(.wide).locale(AppLang.locale)
        return first.formatted(style) + " / " + last.formatted(style)
    }

    /// Vier Tage und „Datum“, ohne Abstand; das erste Feld beginnt an der Textkante.
    @ViewBuilder private var dayRow: some View {
        if typeSize.isAccessibilitySize {
            VStack(alignment: .leading, spacing: 4) { dayCards(width: nil) }
        } else {
            HStack(spacing: 0) { dayCards(width: min(64, (UIScreen.main.bounds.width - 36 - 32) / 5)) }
        }
    }

    @ViewBuilder private func dayCards(width: CGFloat?) -> some View {
        ForEach(days, id: \.self) { d in
            dayCard(top: label(d), date: Self.dayNumber(d), on: Calendar.current.isDate(d, inSameDayAs: day), width: width) {
                day = d
                showDatePicker = false
            }
        }
        dayCard(top: T("add.date"), date: isOtherDay ? day.formatted(.dateTime.day().month(.defaultDigits).locale(AppLang.locale)) : nil,
                on: isOtherDay, width: width) { withAnimation(.snappy) { showDatePicker.toggle() } }
    }

    private var isOtherDay: Bool { !days.contains { Calendar.current.isDate($0, inSameDayAs: day) } }

    static func dayNumber(_ d: Date) -> String { d.formatted(.dateTime.day().locale(AppLang.locale)) }

    private func label(_ d: Date) -> String {
        switch days.firstIndex(of: d) {
        case 0: return T("day.today.short")
        case 1: return T("day.tomorrow")
        default: return d.formatted(.dateTime.weekday(.abbreviated).locale(AppLang.locale))
        }
    }

    /// Ein Tag: Wort 13, darunter die Zahl. 64 × 60, innen je 8.
    private func dayCard(top: String, date: String?, on: Bool, width: CGFloat?, action: @escaping () -> Void) -> some View {
        let shape = RoundedRectangle(cornerRadius: 14, style: .continuous)
        return Button(action: action) {
            Group {
                if width == nil {
                    HStack(spacing: 12) { dayWord(top, on); dayValue(date, on) }.padding(.horizontal, 12).frame(minHeight: 52, alignment: .leading)
                } else {
                    VStack(spacing: 1) { dayWord(top, on); dayValue(date, on) }.padding(.horizontal, 8).frame(width: width, height: 60)
                }
            }
            .background(on ? Palette.tint : Color.clear, in: shape)
            .overlay(shape.strokeBorder(on ? Palette.accent : Color.clear, lineWidth: 1.5))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(on ? .isSelected : [])
    }

    private func dayWord(_ text: String, _ on: Bool) -> some View {
        Text(text).font(Typo.text(13, .regular, .caption)).foregroundStyle(on ? Palette.accent : Palette.muted)
            .lineLimit(1).minimumScaleFactor(0.75)
    }

    @ViewBuilder private func dayValue(_ date: String?, _ on: Bool) -> some View {
        if let date {
            Text(date).font(Typo.text(17, .semibold, .headline)).foregroundStyle(on ? Palette.accent : Palette.ink)
                .lineLimit(1).minimumScaleFactor(0.75)
        } else {
            Image(systemName: "calendar").font(.system(size: 18)).foregroundStyle(Palette.ink).frame(height: 22)
        }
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

/// Strecke und Zeiten von Hand eintragen oder ändern, dazu freiwillig der Reisetag. Uhrzeiten wie auf der Buchung, also in Ortszeit.
struct ManualFlightView: View {
    @State var draft: FlightDraft
    /// (Nummer, Gesamtzahl) bei mehreren Strecken.
    let step: (Int, Int)?
    /// Bestehender Flug oder Bordkarte: Nummer und Tag lassen sich hier noch ändern.
    var showsNumber = false
    let onSave: (FlightDraft) -> Void
    /// So sah es beim Öffnen aus.
    @State private var opened: FlightDraft?
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize

    /// Wischen darf nichts Getipptes und nichts Gescanntes verwerfen; dafür gibt es „Abbrechen“.
    static func holdsInput(_ draft: FlightDraft, opened: FlightDraft?) -> Bool { draft.fromPass || (opened.map { $0 != draft } ?? false) }

    private var title: String {
        let number = FlightNumber.normalize(draft.number)
        return number.isEmpty ? T("add.manual") : FlightNumber.display(number)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if let step { Text(T("manual.step", step.0, step.1)).font(Typo.label).foregroundStyle(Palette.muted) }
                    PageTitle(text: title, tight: true)
                    Text(draft.day.formatted(.dateTime.weekday(.wide).day().month(.wide).locale(AppLang.locale)))
                        .font(Typo.text(15)).foregroundStyle(Palette.muted)
                    if draft.fromPass { note(T("manual.fromPass")) }
                    route.padding(.top, 20)
                    travelDay.padding(.top, 28)
                }
                .padding(.horizontal, 18).padding(.bottom, 24)
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            }
            .scrollDismissesKeyboard(.interactively)
            .background(Palette.paper)
            .safeAreaInset(edge: .bottom, spacing: 0) {
                Button(T("action.save")) {
                    onSave(draft)
                    dismiss()
                }
                .buttonStyle(BlockButtonStyle())
                .disabled(!draft.isValid)
                .accessibilityIdentifier("saveFlight")
                .padding(.horizontal, 18).padding(.vertical, 12)
                .background(Palette.paper.ignoresSafeArea(edges: .bottom))
                .overlay(alignment: .top) { Rectangle().fill(Palette.hair).frame(height: 1) }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button(T("action.cancel")) { dismiss() } } }
        }
        .tint(Palette.accent)
        .onAppear { if opened == nil { opened = draft } }
        .interactiveDismissDisabled(Self.holdsInput(draft, opened: opened))
    }

    private var route: some View {
        VStack(alignment: .leading, spacing: 0) {
            if showsNumber || draft.fromPass {
                row(T("add.number")) { textField(T("add.number"), text: $draft.number, hint: T("add.number.hint"), id: "manualNumber") }
                row(T("add.day")) { DatePicker(T("add.day"), selection: $draft.day, displayedComponents: .date).labelsHidden() }
            }
            airportRow(T("manual.from"), code: $draft.from)
            timeRow(local(T("detail.departure"), draft.from), text: $draft.depText, id: "depTime")
            airportRow(T("manual.to"), code: $draft.to)
            timeRow(local(T("detail.arrival"), draft.to), text: $draft.arrText, id: "arrTime")
            if let t = draft.times() {
                row(T("detail.duration")) {
                    Text(Int(t.arrival.timeIntervalSince(t.departure) / 60).hoursMinutes).font(Typo.text(17).monospacedDigit()).foregroundStyle(Palette.muted)
                }
            }
            line
            note(T("manual.footer") + (showsNumber ? " " + T("manual.delayHint") : ""))
        }
    }

    private var travelDay: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("edit.day")).font(Typo.text(17, .semibold)).foregroundStyle(Palette.ink).padding(.bottom, 8).accessibilityAddTraits(.isHeader)
            timeRow(T("edit.leave"), text: $draft.leaveText, id: "leaveTime")
            timeRow(T("edit.boarding"), text: $draft.boardingText, id: "boardingTime")
            row(T("detail.seat")) { textField(T("detail.seat"), text: $draft.seat, id: "seat") }
            row(T("detail.gate")) { textField(T("detail.gate"), text: $draft.gate, id: "gate") }
            row(T("detail.terminal")) { textField(T("detail.terminal"), text: $draft.terminal, id: "terminal") }
            row(T("detail.booking")) { textField(T("detail.booking"), text: $draft.bookingCode, id: "booking") }
            line
            note(T("edit.dayFooter"))
        }
    }

    private var line: some View { Rectangle().fill(Palette.hair).frame(height: 1).accessibilityHidden(true) }

    private func note(_ text: String) -> some View {
        Text(text).font(Typo.label).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true).padding(.top, 12)
    }

    private func row<Value: View>(_ label: String, @ViewBuilder value: () -> Value) -> some View {
        let shown = value()
        return SheetRow(label: label) { shown }
    }

    private func local(_ label: String, _ code: String) -> String {
        Airports.find(code).map { label + ", " + T("manual.localTime", $0.city) } ?? label
    }

    private func textField(_ label: String, text: Binding<String>, hint: String = "–", id: String) -> some View {
        TextField(label, text: text, prompt: Text(hint).foregroundStyle(Palette.ghost))
            .textInputAutocapitalization(.characters).autocorrectionDisabled()
            .font(Typo.text(17)).foregroundStyle(Palette.ink)
            .multilineTextAlignment(typeSize.isAccessibilitySize ? .leading : .trailing)
            .frame(minWidth: 90, minHeight: 44)
            .accessibilityIdentifier(id)
    }

    private func airportRow(_ label: String, code: Binding<String>) -> some View {
        NavigationLink {
            AirportPicker(title: label, code: code)
        } label: {
            row(label) {
                Group {
                    if let a = Airports.find(code.wrappedValue) {
                        Text("\(a.city) (\(a.iata))").foregroundStyle(Palette.ink)
                    } else {
                        // Kürzel von der Bordkarte, das die Tabelle nicht kennt: sagen statt still leeren.
                        Text(code.wrappedValue.isEmpty ? T("manual.choose") : T("manual.unknownAirport", code.wrappedValue)).foregroundStyle(Palette.accent)
                    }
                }
                .font(Typo.text(17)).multilineTextAlignment(typeSize.isAccessibilitySize ? .leading : .trailing)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func timeRow(_ label: String, text: Binding<String>, id: String) -> some View {
        row(label) {
            TextField("00:00", text: text, prompt: Text(verbatim: "00:00").foregroundStyle(Palette.ghost))
                .keyboardType(.numberPad)
                .multilineTextAlignment(typeSize.isAccessibilitySize ? .leading : .trailing)
                .font(Typo.text(17).monospacedDigit()).foregroundStyle(Palette.ink)
                .frame(minHeight: 44)
                .frame(maxWidth: 110)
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
