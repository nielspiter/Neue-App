import SwiftUI
import SwiftData
import VisionKit
import PhotoCore

/// „Prüfen“ (Platz 1 = V4 „Gelesen und was daraus folgt“ + Auflagen): oben, was gelesen wurde (jede Zeile antippbar, sichtbarer
/// „Bearbeiten“-Knopf, Vorschau der Bordkarte), darunter, was daraus folgt – mit Rechenweg und Quelle, Betrag auf Weiß.
struct CheckView: View {
    @Environment(CoreServices.self) private var core
    @Environment(AppNav.self) private var nav
    @Environment(\.modelContext) private var context
    @Query private var cases: [CaseFile]
    @State private var input = CheckInput()
    @State private var editing = false
    @State private var scanning = false
    @State private var scannedPass: BoardingPass?
    @State private var hasInput = false
    @State private var noCamera = false
    /// Nach dem Scan geht das Eingabefeld erst auf, wenn die Kamera zu ist.
    @State private var editAfterScan = false
    @State private var fromScan = false
    @State private var notAPass = false
    @Environment(\.today) private var today

    private var result: Assessment? { hasInput ? input.assess(now: today) : nil }

    var body: some View {
        // Hier gelesen, damit das Blatt immer den neuesten Wert bekommt.
        let scanMode = fromScan
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                ScreenHeader(title: T("tab.check"))
                if hasInput { readBlock } else { startBlock }
                if let r = result { followBlock(r) } else if hasInput { missingBlock }
            }
            .padding(.horizontal, 20)
            // Lauf 5 D3: 24 pt Luft über dem fest stehenden Knopf (dessen Höhe hält `safeAreaInset` frei).
            .padding(.bottom, 24)
        }
        .contentMargins(.bottom, result?.canClaim == true ? 24 : 0, for: .scrollContent)
        .background(Palette.paper)
        .statusBarShield(Palette.paper)
        // Lauf 2 D3: „Brief erstellen“ fest über der Leiste (weißer Grund, feine Linie oben).
        .safeAreaInset(edge: .bottom) {
            if let r = result, r.canClaim {
                MainButton(title: T("check.create")) { create(r) }
                    .accessibilityIdentifier("createCase")
                    .padding(16)
                    .background(Palette.paper)
                    .overlay(alignment: .top) { Rectangle().fill(Palette.line).frame(height: 1) }
            }
        }
        .sheet(isPresented: $editing, onDismiss: { fromScan = false }) {
            CheckEditor(input: $input, hasInput: $hasInput, afterScan: scanMode)
        }
        .fullScreenCover(isPresented: $scanning, onDismiss: afterScan) {
            PassScanner { raw in
                if let pass = BoardingPassParser.parse(raw) {
                    scannedPass = pass
                    input.apply(pass)
                    hasInput = true
                    editAfterScan = true
                    Haptics.success()
                } else {
                    notAPass = true
                    Haptics.warning()
                }
                scanning = false
            } onCancel: { scanning = false }
            .ignoresSafeArea()
        }
        .onAppear(perform: shotDemo)
    }

    /// Nach einer Bordkarte: gleich fragen, was passiert ist. Vorher gibt es kein Urteil.
    private func afterScan() {
        guard editAfterScan else { return }
        editAfterScan = false
        fromScan = true
        editing = true
    }

    /// Nur für automatische Bildschirmfotos (`-shotCheckDemo YES`): ein typischer Fall wie im Entwurf (Flug FRA → LIS, 3:40 h später).
    private func shotDemo() {
        guard UserDefaults.standard.bool(forKey: "shotCheckDemo"), !hasInput else { return }
        input.mode = .flight; input.carrier = "LH"; input.flightNumber = "1172"
        input.from = "FRA"; input.to = "LIS"
        // Derselbe Beispielfall wie auf allen Bildschirmfotos (DemoData): gleicher Reisetag.
        input.date = DemoData.travelDate()
        input.passengerName = "Erika Mustermann"; input.bookingCode = "X7KQ2P"
        input.disruption = .delay; input.delayMinutes = 220
        hasInput = true
    }

    // MARK: Start: zwei Wege

    /// Restitu-D2: Kamerafeld (300 pt, Ecken 20, helle Fläche) mit Umriss einer Bordkarte; „Bordkarte scannen“ ist der Hauptknopf,
    /// „Angaben eintippen“ der Textlink. Ohne Kamera (z. B. Simulator) erklärt ein Hinweis, dass nur Eintippen geht.
    private var startBlock: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(T("check.intro")).font(Typo.text(26, .regular, .title2)).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
            Button(action: startScan) { cameraField }
                .buttonStyle(.plain)
                .accessibilityLabel(T("check.scan"))
            VStack(spacing: 4) {
                MainButton(title: T("check.scan"), symbol: "barcode.viewfinder", action: startScan)
                    .accessibilityIdentifier("scanButton")
                TextLink(title: T("check.manual")) { editing = true }
                    .accessibilityIdentifier("manualButton")
            }
            if notAPass {
                Text(T("check.notAPass")).font(Typo.text(16, .medium, .callout)).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Palette.tint, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .accessibilityIdentifier("notAPass")
            }
            Text(T("check.private")).font(Typo.text(13, .regular, .footnote)).foregroundStyle(Palette.muted)
        }
        .alert(T("check.noCamera"), isPresented: $noCamera) {
            Button(T("check.manual")) { editing = true }
            Button(T("common.cancel"), role: .cancel) {}
        } message: {
            Text(T("check.noCamera.sub"))
        }
    }

    private func startScan() {
        notAPass = false
        if PassScanner.isAvailable { scanning = true } else { noCamera = true }
    }

    /// Helles Kamerafeld mit nachgezeichneter Bordkarte und Strichcode (feine Linien in der Akzentfarbe).
    private var cameraField: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 20, style: .continuous).fill(Palette.tint)
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Capsule().fill(Palette.accent.opacity(0.35)).frame(width: 64, height: 8)
                    Spacer()
                    Image(systemName: "airplane").font(.system(size: 15, weight: .regular)).foregroundStyle(Palette.accent.opacity(0.6))
                }
                HStack(spacing: 10) {
                    Capsule().fill(Palette.accent.opacity(0.25)).frame(width: 44, height: 14)
                    Rectangle().fill(Palette.accent.opacity(0.25)).frame(height: 1)
                    Capsule().fill(Palette.accent.opacity(0.25)).frame(width: 44, height: 14)
                }
                Capsule().fill(Palette.accent.opacity(0.18)).frame(width: 120, height: 8)
                Barcode().fill(Palette.accent.opacity(0.7)).frame(height: 44)
            }
            .padding(20)
            .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(Palette.accent.opacity(0.5), style: StrokeStyle(lineWidth: 1.2, dash: [6, 4])))
            .padding(.horizontal, 28)
        }
        .frame(height: 300)
        .frame(maxWidth: .infinity)
        .accessibilityIdentifier("cameraField")
    }

    // MARK: Gelesen

    private var readBlock: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline) {
                Text(T("check.read")).font(Typo.text(14, .medium, .footnote)).foregroundStyle(Palette.muted)
                Spacer()
                Button(T("check.edit")) { editing = true }
                    .font(Typo.text(15, .semibold, .callout)).foregroundStyle(Palette.accent)
                    .accessibilityIdentifier("editButton")
            }
            .padding(.bottom, 6)
            if let pass = scannedPass { passPreview(pass).padding(.bottom, 10) }
            Rectangle().fill(Palette.line).frame(height: 1)
            ForEach(readRows, id: \.0) { row in
                Button { editing = true } label: {
                    PairRow(label: row.0, value: row.1)
                    .padding(.vertical, 11)
                    .overlay(alignment: .bottom) { Rectangle().fill(Palette.line).frame(height: 1) }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
    }

    /// Vorschau der gelesenen Bordkarte (nachgezeichnet, kein gespeichertes Foto).
    private func passPreview(_ p: BoardingPass) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline, spacing: 14) {
                airport(p.from)
                Image(systemName: "airplane").foregroundStyle(Palette.muted).accessibilityHidden(true)
                airport(p.to)
                Spacer(minLength: 0)
            }
            Text([p.flight, p.passengerName].filter { !$0.isEmpty }.joined(separator: " · "))
                .font(Typo.text(14, .medium, .footnote)).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Palette.line, lineWidth: 1))
        .accessibilityElement(children: .combine)
    }

    private func airport(_ code: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(code).font(Typo.value(24)).foregroundStyle(Palette.ink)
            Text(Airports.find(code)?.city ?? "").font(Typo.text(12, .regular, .caption)).foregroundStyle(Palette.muted)
                .lineLimit(2)
        }
    }

    private var readRows: [(String, String)] {
        var rows: [(String, String)] = []
        let open = T("check.open")
        switch input.mode {
        case .flight:
            let flight = Carriers.flightLabel(input.carrier, input.flightNumber)
            rows.append((T("check.f.flight"), flight.isEmpty ? open : flight))
            let stops = [input.from, input.via, input.to].map { $0.uppercased() }.filter { !$0.isEmpty }
            rows.append((T("check.f.route"), stops.isEmpty ? open : stops.joined(separator: " → ")))
        case .rail, .bus:
            rows.append((T("check.f.company"), input.carrier.isEmpty ? open : input.carrier))
            if input.mode == .rail { rows.append((T("check.f.ticket"), T("ticket.\(input.ticket.rawValue)"))) }
            if input.mode == .rail, input.ticket == .season {
                rows.append((T("check.f.season"), T("season.\(input.seasonRate.rawValue)")))
            } else {
                rows.append((T("check.f.price"), input.ticketPrice > 0 ? input.ticketPrice.money() : open))
            }
        }
        rows.append((T("check.f.date"), input.date.formatted(.dateTime.day().month(.abbreviated).year().locale(AppLang.locale))))
        rows.append((T("check.f.what"), T("disruption.\(input.disruption.rawValue)")))
        if input.asksDelay {
            rows.append((T(input.mode == .bus ? "check.f.departureDelay" : "check.f.delay"), input.delayMinutes.map(LetterBuilder.duration) ?? open))
        }
        if input.mode == .flight, input.disruption == .cancellation {
            rows.append((T("check.f.notice"), input.notice.map { T("notice.\($0.rawValue)") } ?? open))
        }
        if input.asksReroute { rows.append((T("check.f.reroute"), input.rerouteOffered.map { T("answer.\($0.rawValue)") } ?? open)) }
        if input.asksCause { rows.append((T("check.f.cause"), T(input.mode == .rail ? "cause.rail.\(input.cause.rawValue)" : "cause.\(input.cause.rawValue)"))) }
        return rows
    }

    // MARK: Folgt daraus

    private func followBlock(_ r: Assessment) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(T("check.follows")).font(Typo.text(14, .medium, .footnote)).foregroundStyle(Palette.muted)
            Text(T("verdict.\(r.verdict.rawValue)")).font(Typo.text(22, .semibold, .title3)).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
            if r.high > 0 {
                Text(amountText(r))
                    .font(Typo.value(48, .largeTitle)).foregroundStyle(Palette.ink)
                    .lineLimit(1).minimumScaleFactor(0.5)
                    .accessibilityIdentifier("resultAmount")
                if input.mode == .flight {
                    Text(T("check.perPerson")).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.muted)
                }
            }
            // Gründe als Zeilen: Haken nur für Erfülltes, neutrales Zeichen für Einschränkungen (Lauf 6).
            VStack(alignment: .leading, spacing: 0) {
                ForEach(Array(r.reasonKeys.enumerated()), id: \.element) { i, key in ReasonRow(key: key, divider: i > 0) }
            }
            Text(T("check.source", T(r.sourceKey), T(r.certaintyKey)))
                .font(Typo.text(13, .regular, .footnote)).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
            if r.canClaim {
                Text(T("check.create.note", Commission.saved(on: r.high).money()))
                    .font(Typo.text(13, .regular, .footnote)).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
            TextLink(title: T("check.again"), action: reset)
        }
        .padding(.top, 4)
    }

    /// Fester Betrag, Spanne oder „bis zu …“ (statt „0 € – 400 €“).
    private func amountText(_ r: Assessment) -> String {
        if r.isFixed { return r.low.money() }
        return r.low > 0 ? "\(r.low.money()) – \(r.high.money())" : T("check.upTo", r.high.money())
    }

    private func reset() {
        input = CheckInput()
        scannedPass = nil
        hasInput = false
        notAPass = false
    }

    /// Was noch fehlt, einzeln genannt.
    private var missingBlock: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(T("check.missing")).font(Typo.text(22, .semibold, .title3)).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
            VStack(alignment: .leading, spacing: 0) {
                ForEach(Array(input.missing.enumerated()), id: \.element) { i, need in
                    Text(T("check.need.\(need.rawValue)")).font(Typo.text(16, .regular, .body)).foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.vertical, 10)
                        .overlay(alignment: .top) { if i > 0 { Rectangle().fill(Palette.line).frame(height: 1) } }
                }
            }
            MainButton(title: T("check.complete")) { editing = true }
                .accessibilityIdentifier("completeButton")
            TextLink(title: T("check.again"), action: reset)
        }
        .accessibilityIdentifier("missingBlock")
    }

    private func create(_ r: Assessment) {
        guard Ledger.canAdd(openCount: cases.filter(\.isOpen).count, hasAccess: core.purchases.hasAccess) else {
            core.isPaywallPresented = true
            return
        }
        let c = input.makeCase(r)
        Ledger.prefill(c, from: cases)
        context.insert(c)
        try? context.save()
        Haptics.success()
        reset()
        nav.tab = .files
        nav.openCase = c
    }
}

/// Strichcode als Form (feste Strichbreiten, wirkt wie PDF417 auf einer Bordkarte).
struct Barcode: Shape {
    private static let widths: [CGFloat] = [3, 1, 2, 1, 1, 3, 2, 1, 3, 1, 2, 2, 1, 1, 3, 1, 2, 1, 3, 2, 1, 1, 2, 3, 1, 2, 1, 1, 3, 2]

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let unit = rect.width / (Self.widths.reduce(0, +) * 2)
        var x = rect.minX
        for (i, w) in Self.widths.enumerated() {
            let width = w * unit
            if i % 2 == 0 { path.addRect(CGRect(x: x, y: rect.minY, width: width, height: rect.height)) }
            x += width * 2
        }
        return path
    }
}

/// Eingabe Feld für Feld (auch zum Ändern des Gelesenen). Nichts ist still vorausgewählt: Offenes steht als „bitte wählen“ da.
struct CheckEditor: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var input: CheckInput
    @Binding var hasInput: Bool
    /// Nach dem Scan: „Was war“ steht oben, die Flugdaten sind schon gelesen.
    var afterScan = false
    @State private var draft: CheckInput

    init(input: Binding<CheckInput>, hasInput: Binding<Bool>, afterScan: Bool = false) {
        _input = input
        _hasInput = hasInput
        self.afterScan = afterScan
        _draft = State(initialValue: input.wrappedValue)
    }

    var body: some View {
        NavigationStack {
            Form {
                if afterScan {
                    whatSection
                    tripSection
                } else {
                    Section {
                        Picker(T("check.f.mode"), selection: $draft.mode) {
                            Text(T("mode.flight")).tag(TransportMode.flight)
                            Text(T("mode.rail")).tag(TransportMode.rail)
                            Text(T("mode.bus")).tag(TransportMode.bus)
                        }
                        .pickerStyle(.segmented)
                    }
                    tripSection
                    whatSection
                }
            }
            .scrollDismissesKeyboard(.interactively)
            .onChange(of: draft.mode) { _, mode in
                if !CheckInput.disruptions(for: mode).contains(draft.disruption) { draft.disruption = .delay }
            }
            .navigationTitle(T(afterScan ? "check.intro" : "check.edit"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.done")) {
                        input = draft
                        hasInput = true
                        dismiss()
                    }
                    .accessibilityIdentifier("editorDone")
                }
            }
        }
    }

    // MARK: Reise

    private var tripSection: some View {
        Section {
            if draft.mode == .flight { flightFields } else { groundFields }
            DatePicker(T("check.f.date"), selection: $draft.date, in: ...Date.now, displayedComponents: .date)
        }
    }

    @ViewBuilder private var flightFields: some View {
        LabeledField(title: T("check.f.carrier"), text: $draft.carrier, hint: T("check.f.carrier.hint"))
            .autocorrectionDisabled()
        LabeledField(title: T("check.f.number"), text: $draft.flightNumber, hint: "1172").keyboardType(.numbersAndPunctuation)
        airportRow(T("check.f.from"), $draft.from)
        airportRow(T("check.f.to"), $draft.to)
        airportRow(T("check.f.via"), $draft.via, optional: true)
        if !draft.from.isEmpty, !draft.to.isEmpty, Airports.find(draft.from) == nil || Airports.find(draft.to) == nil {
            AmountField(title: T("check.f.distance"), value: $draft.distanceKm, fraction: 0)
        }
        if !draft.from.isEmpty, Airports.find(draft.from) == nil { AnswerPicker(title: T("check.f.departsEU"), answer: $draft.departsEU) }
        if !draft.to.isEmpty, Airports.find(draft.to) == nil { AnswerPicker(title: T("check.f.arrivesEU"), answer: $draft.arrivesEU) }
        if draft.needsCarrierQuestion { AnswerPicker(title: T("check.f.carrierEU"), answer: $draft.carrierEU) }
    }

    @ViewBuilder private var groundFields: some View {
        LabeledField(title: T("check.f.company"), text: $draft.carrier, hint: draft.mode == .rail ? "Deutsche Bahn" : "FlixBus")
        LabeledField(title: T("check.f.train"), text: $draft.flightNumber, hint: draft.mode == .rail ? "ICE 597" : "N42")
        LabeledField(title: T("check.f.fromPlace"), text: $draft.from, hint: "")
        LabeledField(title: T("check.f.toPlace"), text: $draft.to, hint: "")
        if draft.mode == .rail {
            Picker(T("check.f.ticket"), selection: $draft.ticket) {
                ForEach(TicketKind.allCases, id: \.self) { Text(T("ticket.\($0.rawValue)")).tag($0) }
            }
        }
        if draft.mode == .rail, draft.ticket == .season {
            Picker(T("check.f.season"), selection: $draft.seasonRate) {
                ForEach(SeasonRate.allCases, id: \.self) { Text(T("season.\($0.rawValue)")).tag($0) }
            }
            .pickerStyle(.navigationLink)
        } else {
            AmountField(title: T("check.f.price"), value: $draft.ticketPrice)
        }
        if draft.mode == .bus { AnswerPicker(title: T("check.f.busLong"), answer: $draft.busLong) }
    }

    private func airportRow(_ title: String, _ code: Binding<String>, optional: Bool = false) -> some View {
        NavigationLink {
            AirportPicker(title: title, code: code, optional: optional)
        } label: {
            PairRow(label: title, value: code.wrappedValue.isEmpty ? T(optional ? "check.f.via.none" : "check.choose") : Airports.label(code.wrappedValue))
        }
    }

    // MARK: Was ist passiert

    private var whatSection: some View {
        Section {
            Picker(T("check.f.what"), selection: $draft.disruption) {
                ForEach(CheckInput.disruptions(for: draft.mode), id: \.self) { Text(T("disruption.\($0.rawValue)")).tag($0) }
            }
            if draft.asksDelay {
                DurationField(title: T(draft.mode == .bus ? "check.f.departureDelay" : "check.f.delay"), minutes: $draft.delayMinutes)
            }
            if draft.mode == .flight, draft.disruption == .cancellation {
                Picker(T("check.f.notice"), selection: $draft.notice) {
                    Text(T("check.choose")).tag(Notice?.none)
                    ForEach(Notice.allCases, id: \.self) { Text(T("notice.\($0.rawValue)")).tag(Notice?.some($0)) }
                }
            }
            if draft.asksReroute {
                AnswerPicker(title: T("check.f.reroute"), answer: $draft.rerouteOffered)
                if draft.rerouteOffered == .yes {
                    if draft.disruption == .cancellation { DurationField(title: T("check.f.rerouteEarlier"), minutes: $draft.rerouteEarlier) }
                    DurationField(title: T("check.f.rerouteLater"), minutes: $draft.rerouteLater)
                }
            }
            if draft.mode == .bus { AnswerPicker(title: T("check.f.choice"), answer: $draft.choiceOffered) }
            if draft.asksCause {
                Picker(T("check.f.cause"), selection: $draft.cause) {
                    ForEach(Cause.allCases, id: \.self) { Text(T(draft.mode == .rail ? "cause.rail.\($0.rawValue)" : "cause.\($0.rawValue)")).tag($0) }
                }
            }
        } footer: {
            if draft.mode == .flight, draft.disruption == .delay { Text(T("check.f.delay.hint")) }
            if draft.mode == .rail, draft.disruption == .cancellation { Text(T("check.f.delay.rail")) }
        }
    }
}

/// Flughafen suchen: Ort, Name oder Code. Fehlt er in der Liste, lässt sich der Code trotzdem übernehmen.
struct AirportPicker: View {
    @Environment(\.dismiss) private var dismiss
    let title: String
    @Binding var code: String
    var optional = false
    @State private var query = ""

    private var typedCode: String? {
        let q = query.trimmingCharacters(in: .whitespaces).uppercased()
        return q.count == 3 && q.allSatisfy(\.isLetter) && Airports.find(q) == nil ? q : nil
    }

    var body: some View {
        List {
            if optional, !code.isEmpty { Button(T("check.f.via.none")) { choose("") } }
            if query.count < 2 { Text(T("airport.hint")).foregroundStyle(Palette.muted) }
            ForEach(Airports.search(query)) { a in
                Button { choose(a.code) } label: {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(Airports.label(a.code)).foregroundStyle(Palette.ink)
                        Text(Locale(identifier: AppLang.current).localizedString(forRegionCode: a.country) ?? a.country)
                            .font(Typo.text(13, .regular, .footnote)).foregroundStyle(Palette.muted)
                    }
                }
            }
            if let typed = typedCode { Button(T("airport.use", typed)) { choose(typed) } }
        }
        .searchable(text: $query, placement: .navigationBarDrawer(displayMode: .always), prompt: T("airport.search"))
        .autocorrectionDisabled()
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
    }

    private func choose(_ value: String) {
        code = value
        dismiss()
    }
}

/// Ja / Nein / Weiß nicht, anfangs offen.
struct AnswerPicker: View {
    let title: String
    @Binding var answer: Answer?

    var body: some View {
        Picker(title, selection: $answer) {
            Text(T("check.choose")).tag(Answer?.none)
            ForEach(Answer.allCases, id: \.self) { Text(T("answer.\($0.rawValue)")).tag(Answer?.some($0)) }
        }
    }
}

/// Textfeld mit fester Beschriftung darüber (bleibt auch bei ausgefülltem Feld lesbar).
struct LabeledField: View {
    let title: String
    @Binding var text: String
    var hint = ""
    var lines = false

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title).font(Typo.text(13, .regular, .footnote)).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
            TextField(title, text: $text, prompt: Text(hint).foregroundColor(Palette.placeholder), axis: lines ? .vertical : .horizontal)
        }
    }
}

/// Stunden und Minuten, minutengenau (179 und 180 Minuten machen beim Flug den Unterschied). Leer = noch nicht beantwortet.
struct DurationField: View {
    let title: String
    @Binding var minutes: Int?
    @State private var hoursText = ""
    @State private var minutesText = ""

    /// Beide leer: keine Angabe.
    static func total(hours: String, minutes: String) -> Int? {
        let h = Int(hours.filter(\.isNumber)), m = Int(minutes.filter(\.isNumber))
        guard h != nil || m != nil else { return nil }
        return min(h ?? 0, 240) * 60 + min(m ?? 0, 6000)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title).font(Typo.text(13, .regular, .footnote)).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
            HStack(spacing: 16) {
                part($hoursText, T("unit.hours"))
                part($minutesText, T("unit.minutes"))
            }
        }
        .onAppear {
            guard let m = minutes, hoursText.isEmpty, minutesText.isEmpty else { return }
            hoursText = String(m / 60)
            minutesText = String(m % 60)
        }
        .onChange(of: hoursText) { _, _ in minutes = Self.total(hours: hoursText, minutes: minutesText) }
        .onChange(of: minutesText) { _, _ in minutes = Self.total(hours: hoursText, minutes: minutesText) }
    }

    private func part(_ text: Binding<String>, _ unit: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 6) {
            TextField(unit, text: text, prompt: Text("–").foregroundColor(Palette.placeholder))
                .keyboardType(.numberPad)
                .multilineTextAlignment(.trailing)
                .frame(minWidth: 36, maxWidth: 64)
                .accessibilityLabel("\(title), \(unit)")
            Text(unit).foregroundStyle(Palette.muted)
        }
    }
}

/// Betrag oder Zahl als Text, damit „Fertig“ auch gilt, solange die Tastatur noch offen ist.
struct AmountField: View {
    let title: String
    @Binding var value: Double
    var fraction = 2
    @State private var text = ""

    /// „1.250,50“, „1250.5“ und „89,90 €“. Ein einzelnes Zeichen vor genau drei Ziffern zählt als Tausenderpunkt, wenn die Sprache es so schreibt.
    static func parse(_ raw: String, locale: Locale = AppLang.locale) -> Double {
        var s = raw.filter { $0.isNumber || $0 == "," || $0 == "." }
        let grouping = locale.groupingSeparator ?? ""
        if let last = s.lastIndex(where: { $0 == "," || $0 == "." }) {
            let mark = s[last]
            let after = s.distance(from: last, to: s.endIndex) - 1
            let marks = s.filter { $0 == "," || $0 == "." }
            let isGrouping = marks.allSatisfy { $0 == mark } && after == 3 && (String(mark) == grouping || marks.count > 1)
            let whole = String(s[..<last]).filter(\.isNumber)
            let rest = String(s[s.index(after: last)...])
            s = isGrouping ? whole + rest : whole + "." + rest
        }
        return min(Double(s) ?? 0, 100_000)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title).font(Typo.text(13, .regular, .footnote)).foregroundStyle(Palette.muted)
            TextField(title, text: $text, prompt: Text("–").foregroundColor(Palette.placeholder))
                .keyboardType(fraction > 0 ? .decimalPad : .numberPad)
        }
        .onAppear {
            guard value > 0, text.isEmpty else { return }
            text = value.formatted(.number.precision(.fractionLength(fraction)).grouping(.never).locale(AppLang.locale))
        }
        .onChange(of: text) { _, new in value = Self.parse(new) }
    }
}

/// Liest den Strichcode der Bordkarte mit der Kamera (VisionKit, auf dem iPhone).
struct PassScanner: UIViewControllerRepresentable {
    let onFound: (String) -> Void
    let onCancel: () -> Void

    @MainActor static var isAvailable: Bool {
        DataScannerViewController.isSupported && DataScannerViewController.isAvailable
    }

    func makeUIViewController(context: Context) -> UINavigationController {
        let scanner = DataScannerViewController(
            recognizedDataTypes: [.barcode(symbologies: [.pdf417, .aztec, .qr, .dataMatrix])],
            qualityLevel: .accurate, recognizesMultipleItems: false, isHighlightingEnabled: true)
        scanner.delegate = context.coordinator
        scanner.navigationItem.leftBarButtonItem = UIBarButtonItem(systemItem: .cancel, primaryAction: UIAction { _ in onCancel() })
        scanner.navigationItem.title = T("check.scan.title")
        try? scanner.startScanning()
        return UINavigationController(rootViewController: scanner)
    }

    func updateUIViewController(_ controller: UINavigationController, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator(onFound: onFound) }

    @MainActor
    final class Coordinator: NSObject, DataScannerViewControllerDelegate {
        let onFound: (String) -> Void
        private var done = false
        init(onFound: @escaping (String) -> Void) { self.onFound = onFound }

        func dataScanner(_ dataScanner: DataScannerViewController, didAdd addedItems: [RecognizedItem], allItems: [RecognizedItem]) {
            guard !done else { return }
            for item in addedItems {
                if case .barcode(let code) = item, let value = code.payloadStringValue {
                    done = true
                    dataScanner.stopScanning()
                    onFound(value)
                    return
                }
            }
        }
    }
}
