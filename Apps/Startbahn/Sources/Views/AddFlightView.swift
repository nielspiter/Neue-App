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
    @State private var day = Calendar.app.startOfDay(for: .now)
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
    static func days(from now: Date, calendar: Calendar = .app) -> [Date] {
        let today = calendar.startOfDay(for: now)
        return (0..<4).compactMap { calendar.date(byAdding: .day, value: $0, to: today) }
    }

    /// Für einen früheren Flug: gestern, unter „Datum“ gewählt.
    static func yesterday(_ now: Date, calendar: Calendar = .app) -> Date {
        let today = calendar.startOfDay(for: now)
        return calendar.date(byAdding: .day, value: -1, to: today) ?? today
    }

    private var days: [Date] { Self.days(from: clock) }
    private var ready: Bool { !FlightNumber.normalize(number).isEmpty }

    var body: some View {
        NavigationStack {
            ScrollViewReader { scroll in
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        PageTitle(text: T("add.title"))
                        AddPass { scanPart } bottom: { handPart }.padding(.top, 16)
                        if showDatePicker {
                            DatePicker(T("add.day"), selection: $day, displayedComponents: .date)
                                .datePickerStyle(.graphical)
                                .tint(Palette.accent)
                                .onChange(of: day) { _, _ in showDatePicker = false }
                        }
                    }
                    .titlePlace().rand().padding(.bottom, 16)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                }
                .scrollDismissesKeyboard(.interactively)
                // Bei offener Tastatur rückt die Karte hoch, bis „Weiter“ ganz über ihr steht.
                .onChange(of: focused && ready) { _, both in if both { reveal(scroll) } }
            }
            .statusGround()
            .background(Palette.paper)
            .toolbar(.hidden, for: .navigationBar)
            .onAppear {
                if nav.scan { nav.scan = false; showScanner = true }
                number = nav.typedNumber
                if let typed = nav.typedDay { day = typed }
                if nav.past { nav.past = false; day = Self.yesterday(clock) }
                #if DEBUG
                shotStart()
                #endif
            }
            .onChange(of: number) { _, new in nav.typedNumber = new }
            .onChange(of: day) { _, new in nav.typedDay = Calendar.app.isDate(new, inSameDayAs: clock) ? nil : new }
            .task { await reopen() }
            // Nach Mitternacht heißt „Heute“ ein anderer Tag: Wer nichts anderes gewählt hat, bleibt bei heute.
            .onChange(of: Calendar.app.startOfDay(for: clock)) { old, new in
                if Calendar.app.isDate(day, inSameDayAs: old) { day = new }
            }
            .sheet(item: $current, onDismiss: next) { draft in
                ManualFlightView(draft: draft, step: total > 1 ? (total - queue.count, total) : nil, onSave: save, onEdit: hold)
                    .onAppear {
                        // Für das Foto der Flughafensuche zählt erst die Suche.
                        if !ShotTime.isShot || UserDefaults.standard.string(forKey: "shotQuery") == nil { nav.sheetSeen = true }
                    }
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
                guard save(draft) else {
                    current = draft
                    return
                }
                next()
            }
            // Bezahlseite ohne Kauf geschlossen: Die ausgefüllte Eingabe liegt wieder da.
            .onChange(of: Kasse.shared.offen) { _, open in
                guard !open, !core.purchases.hasAccess, let draft = waiting else { return }
                waiting = nil
                current = draft
            }
        }
    }

    private func reveal(_ scroll: ScrollViewProxy) {
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(350))
            withAnimation(.easeOut(duration: 0.25)) { scroll.scrollTo("weiter", anchor: .bottom) }
        }
    }

    #if DEBUG
    /// Nur für Bildschirmfotos: `-shotNumber` Nummer eingetippt und morgen gewählt, `-shotManual full|pass|unknown` das Blatt
    /// „Strecke und Zeiten“, `-shotScan live|wrong|none|denied` der Scanner.
    private func shotStart() {
        let defaults = UserDefaults.standard
        guard ShotTime.isShot, days.count > 1 else { return }
        if defaults.bool(forKey: "shotPast") { day = Self.yesterday(clock) }
        if let shot = defaults.string(forKey: "shotNumber") { number = FlightNumber.display(FlightNumber.normalize(shot)); day = days[1] }
        if defaults.string(forKey: "shotScan") != nil { showScanner = true }
        guard let state = defaults.string(forKey: "shotManual"), current == nil else { return }
        // Erst wenn die Seite steht: Ein Blatt, das schon beim Erscheinen aufgehen soll, verschluckt iOS manchmal.
        let filled = DemoData.shotDraft(state, day: days[1])
        total = state == "pass" ? 2 : 1
        queue = state == "pass" ? [filled] : []
        Task { @MainActor in
            let once = defaults.string(forKey: "shotQuery") != nil
            for i in 1..<9 where !nav.sheetSeen {
                try? await Task.sleep(for: .milliseconds(700))
                if current == nil { current = filled }
                try? await Task.sleep(for: .milliseconds(1200 * i))
                if !nav.sheetSeen, !once { current = nil }
            }
        }
    }
    #endif

    private var big: Bool { typeSize.isAccessibilitySize }

    /// Oberer Teil der Bordkarte: der schnellste Weg. Die Zeichnung ist kein Code und nicht antippbar.
    private var scanPart: some View {
        VStack(spacing: 0) {
            if !big { CodeArt() }
            Button(T("scan.button")) { focused = false; showScanner = true }
                .buttonStyle(BlockButtonStyle(outlined: ready))
                .accessibilityIdentifier("scanPass")
                .padding(.top, big ? 0 : ready ? 12 : 24)
            if !ready {
                Text(T("scan.what")).schrift(.t13).foregroundStyle(Palette.muted)
                    .multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true).padding(.top, 8)
            }
        }
        .padding(.horizontal, 16).padding(.top, 24).padding(.bottom, ready ? 12 : 24)
    }

    /// Unter der Lochlinie: Nummer und Tag von Hand.
    private var handPart: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T(ready ? "add.number" : "add.orNumber")).schrift(.t13).foregroundStyle(Palette.muted)
            TextField(T("add.number"), text: $number, prompt: Text(T("add.number.hint")).foregroundStyle(Palette.ghost))
                .schrift(.light(40, 48)).foregroundStyle(Palette.ink)
                .dynamicTypeSize(...DynamicTypeSize.xxLarge)
                .textInputAutocapitalization(.characters)
                .autocorrectionDisabled()
                .focused($focused)
                .submitLabel(.continue)
                .onSubmit(enter)
                .padding(.bottom, 4)
                .overlay(alignment: .bottom) { Rectangle().fill(focused || ready ? Palette.accent : Palette.hair).frame(height: focused || ready ? 1.5 : 1) }
                .accessibilityIdentifier("flightNumber")
            Text(Self.months(days)).schrift(.t13).foregroundStyle(Palette.muted).padding(.top, 16)
            dayRow.padding(.top, 4)
            if ready {
                Button(T("add.next"), action: enter)
                    .buttonStyle(BlockButtonStyle())
                    .accessibilityIdentifier("addNext")
                    .padding(.top, 20)
                    .id("weiter")
            } else {
                Text(T("add.handNote")).schrift(.t13).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true).padding(.top, 12)
            }
        }
        .padding(.horizontal, 16).padding(.vertical, 20)
    }

    /// „Dezember 2026“, bei Monatswechsel „Dezember / Januar“.
    static func months(_ days: [Date]) -> String {
        guard let first = days.first, let last = days.last else { return "" }
        if Calendar.app.isDate(first, equalTo: last, toGranularity: .month) {
            return capital(first.formatted(.dateTime.month(.wide).year().locale(AppLang.locale).inAppCalendar))
        }
        let style = Date.FormatStyle.dateTime.month(.wide).locale(AppLang.locale).inAppCalendar
        return capital(first.formatted(style)) + " / " + last.formatted(style)
    }

    /// Am Zeilenanfang groß, auch wo Monate klein geschrieben werden („Décembre 2026“).
    private static func capital(_ s: String) -> String { s.prefix(1).uppercased() + s.dropFirst() }

    /// Vier Tage und „Datum“, ohne Abstand; das erste Feld beginnt an der Textkante.
    @ViewBuilder private var dayRow: some View {
        if big {
            VStack(alignment: .leading, spacing: 0) { dayCards(width: nil) }
        } else {
            HStack(spacing: 0) { dayCards(width: min(64, ((Screen.row - 32) / 5).rounded(.down))) }
        }
    }

    @ViewBuilder private func dayCards(width: CGFloat?) -> some View {
        ForEach(days, id: \.self) { d in
            dayCard(top: label(d), date: Self.dayNumber(d), on: Calendar.app.isDate(d, inSameDayAs: day), width: width) {
                day = d
                showDatePicker = false
            }
        }
        dayCard(top: T("add.date"), date: isOtherDay ? day.formatted(.dateTime.day().month(.defaultDigits).locale(AppLang.locale).inAppCalendar) : nil,
                on: isOtherDay, width: width) { withAnimation(.snappy) { showDatePicker.toggle() } }
    }

    private var isOtherDay: Bool { !days.contains { Calendar.app.isDate($0, inSameDayAs: day) } }

    static func dayNumber(_ d: Date) -> String { d.formatted(.dateTime.day().locale(AppLang.locale).inAppCalendar) }

    private func label(_ d: Date) -> String {
        switch days.firstIndex(of: d) {
        case 0: return T("day.today.short")
        case 1: return T("day.tomorrow")
        default: return d.formatted(.dateTime.weekday(.abbreviated).locale(AppLang.locale).inAppCalendar)
        }
    }

    /// Ein Tag: Wort 13, darunter die Zahl. 64 × 60; bei größter Schrift eine Zeile, 56 hoch.
    private func dayCard(top: String, date: String?, on: Bool, width: CGFloat?, action: @escaping () -> Void) -> some View {
        let shape = RoundedRectangle(cornerRadius: 14, style: .continuous)
        return Button(action: action) {
            Group {
                if let width {
                    VStack(spacing: 0) {
                        Text(top).schrift(.t13).foregroundStyle(on ? Palette.accent : Palette.muted).lineLimit(1).minimumScaleFactor(0.75)
                        dayValue(date, on, icon: 20)
                    }
                    .padding(.top, 10).frame(width: width, height: 60, alignment: .top)
                } else {
                    HStack(spacing: 12) {
                        Text(top).schrift(.t17).foregroundStyle(on ? Palette.accent : Palette.ink)
                        Spacer(minLength: 0)
                        dayValue(date, on, icon: 30)
                    }
                    .padding(.horizontal, 12).frame(minHeight: 56)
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

    @ViewBuilder private func dayValue(_ date: String?, _ on: Bool, icon: CGFloat) -> some View {
        if let date {
            Text(date).schrift(.t17b).foregroundStyle(on ? Palette.accent : Palette.ink).lineLimit(1)
        } else {
            Icon(.calendar, size: icon).foregroundStyle(Palette.ink).padding(.top, icon == 20 ? 1 : 0)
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
        if let draft = waiting {
            Kasse.shared.open(reason: T("paywall.fourth", FlightNumber.display(FlightNumber.normalize(draft.number)).unbroken, Plan.used(flights, now: clock) + 1, Plan.freeUpcoming))
            return
        }
        guard goOn else { queue = []; total = 0; HeldEntry.clear(); return }
        goOn = false
        if queue.isEmpty {
            HeldEntry.clear()
            if total > 0 { number = ""; total = 0; nav.tab = .flights }
        } else {
            let draft = queue.removeFirst()
            // Eine gescannte Karte zählt schon als Eingabe, von Hand erst das erste Getippte.
            if draft.fromPass { hold(draft) } else { HeldEntry.clear() }
            current = draft
        }
    }

    private func hold(_ draft: FlightDraft) { HeldEntry(draft: draft, queue: queue, total: total).store() }

    /// Wurde die App mitten in der Eingabe beendet, liegt sie wieder da. Erst wenn die Seite steht: Sonst verschluckt iOS das Blatt manchmal.
    private func reopen() async {
        guard !ShotTime.isShot, HeldEntry.load() != nil else { return }
        try? await Task.sleep(for: .milliseconds(400))
        guard !Task.isCancelled, current == nil, waiting == nil, !showScanner, let held = HeldEntry.load() else { return }
        queue = held.queue
        total = held.total
        goOn = false
        current = held.draft
    }

    /// `false`: nicht gesichert. Wartet der Flug auf Plus, ist das kein Fehler: Die Eingabe bleibt liegen.
    private func save(_ draft: FlightDraft) -> Bool {
        guard let f = draft.flight() else { return false }
        if let known = Plan.twin(of: f, in: flights) {
            draft.completed(from: known).apply(to: known, among: flights)
            Plan.relink(after: known, in: flights)
            return done()
        }
        guard Plan.canSave(f, among: flights, hasAccess: core.purchases.hasAccess, now: clock) else {
            waiting = draft
            return true
        }
        // Mit dem ersten eigenen Flug verschwinden die Beispiele.
        DemoData.dropSamples(from: context)
        context.insert(f)
        // Auf der Strecke eines verlorenen Anschlusses ist er der neue Anschluss, auch wenn er hier eingetragen wird.
        Plan.add(f, to: flights)
        return done()
    }

    private func done() -> Bool {
        guard context.keep(tells: false) else { return false }
        Haptics.success()
        goOn = true
        return true
    }
}

