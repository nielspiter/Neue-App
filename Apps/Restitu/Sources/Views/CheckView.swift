import SwiftUI
import SwiftData
import VisionKit
import AVFoundation
import PhotoCore

/// „Prüfen“: ein Beispiel je Verkehrsmittel, was möglich ist, dann scannen oder eintippen.
/// Danach das Ergebnis mit hellem Pfeil, denn gefordert ist noch nichts; darunter die Gründe und die Angaben.
@MainActor
struct CheckView: View {
    @Environment(CoreServices.self) private var core
    @Environment(AppNav.self) private var nav
    @Environment(\.modelContext) private var context
    @Query private var cases: [CaseFile]
    @State private var editing = false
    @State private var scanning = false
    @State private var noCamera = false
    @State private var cameraDenied = false
    @State private var problem: String?
    /// Nach dem Scan geht das Eingabefeld erst auf, wenn die Kamera zu ist.
    @State private var editAfterScan = false
    @State private var fromScan = false
    @State private var notAPass = false
    @State private var showsHowTo = false
    @State private var showsReasons = false
    @Environment(\.today) private var today
    @Environment(\.dynamicTypeSize) private var typeSize

    private var input: CheckInput {
        get { nav.check }
        nonmutating set { nav.check = newValue }
    }
    private var hasInput: Bool {
        get { nav.checkDone }
        nonmutating set { nav.checkDone = newValue }
    }
    private var inputBinding: Binding<CheckInput> { Binding(get: { nav.check }, set: { nav.check = $0 }) }
    private var doneBinding: Binding<Bool> { Binding(get: { nav.checkDone }, set: { nav.checkDone = $0 }) }

    private var result: Assessment? { hasInput ? input.assess(now: today) : nil }
    private var big: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        // Hier gelesen, damit das Blatt immer den neuesten Wert bekommt.
        let scanMode = fromScan
        let r = result
        let hasFooter = !hasInput || r?.canClaim == true
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                if !hasInput {
                    startBlock
                } else {
                    if let r { followBlock(r) } else { missingBlock }
                    if let r, big, r.canClaim { reasoning(r).padding(.top, 20) }
                    Hairline().padding(.top, 16)
                    if let r, Self.isClear(r) {
                        reasonsRow(r)
                        Hairline()
                    }
                    detailsRow
                    // Bei einem klaren Ergebnis steht das Kleingedruckte im Rechenweg.
                    if let r, !Self.isClear(r) { smallPrint(r).padding(.top, 22) }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 20)
            .padding(.top, hasInput && !big && PathSize.isTight ? 8 : 0)
            .padding(.bottom, 24)
        }
        .fixedFooter(shown: hasFooter && !big) { footer(r) }
        .background(Palette.paper)
        .statusBarShield(Palette.paper)
        .sheet(isPresented: $editing, onDismiss: { fromScan = false }) {
            CheckEditor(input: inputBinding, hasInput: doneBinding, afterScan: scanMode)
        }
        .sheet(isPresented: $showsHowTo) {
            HowToSheet(rows: ClaimRates.rows(input.mode), texts: Self.exceptions(input.mode, on: today))
        }
        .sheet(isPresented: $showsReasons) {
            if let r = result { CheckReasonsSheet(keys: r.reasonKeys, notes: notes(r)) }
        }
        .fullScreenCover(isPresented: $scanning, onDismiss: afterScan) {
            PassScanner { raw in
                if let pass = BoardingPassParser.parse(raw) {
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
            // Wo gerade gescannt wird, steht auch, dass nichts das iPhone verlässt.
            .overlay(alignment: .bottom) {
                Text(T("check.private")).font(Typo.text(15, .medium, .subheadline)).foregroundStyle(Color.white)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, 18).padding(.vertical, 12)
                    .background(Color.black.opacity(0.7), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .padding(.horizontal, 20).padding(.bottom, 24)
                    .allowsHitTesting(false)
                    .accessibilityIdentifier("scanPrivate")
            }
        }
        .alert(T("check.noCamera"), isPresented: $noCamera) {
            Button(T("check.manual")) { editing = true }
            Button(T("common.cancel"), role: .cancel) {}
        } message: {
            Text(T("check.noCamera.sub"))
        }
        // Die Kamera kann, darf aber nicht: Der Weg führt über die iOS-Einstellungen.
        .alert(T("check.cameraOff"), isPresented: $cameraDenied) {
            Button(T("check.cameraOff.open")) {
                if let url = URL(string: UIApplication.openSettingsURLString) { UIApplication.shared.open(url) }
            }
            Button(T("check.manual")) { editing = true }
            Button(T("common.cancel"), role: .cancel) {}
        } message: {
            Text(T("check.cameraOff.sub"))
        }
        .tellsProblem($problem)
        .onAppear(perform: shotDemo)
    }

    /// Nach einer Bordkarte: gleich fragen, was passiert ist. Vorher gibt es kein Urteil.
    private func afterScan() {
        guard editAfterScan else { return }
        editAfterScan = false
        fromScan = true
        editing = true
    }

    /// Nur für automatische Bildschirmfotos: `-shotMode rail|bus` wählt das Verkehrsmittel, `-shotCheckDemo YES` zeigt den
    /// Beispielfall (Eurowings HAM → PMI, 3:40 h später), `-shotEditor YES` öffnet das Eintippen, `-shotStep 1|2|3` dort den Schritt
    /// mit dem Beispielfall.
    private func shotDemo() {
        let defaults = UserDefaults.standard
        guard !hasInput else { return }
        if let mode = defaults.string(forKey: "shotMode").flatMap(TransportMode.init(rawValue:)) { input.mode = mode }
        if defaults.bool(forKey: "shotCheckDemo") {
            input = DemoData.newCheck()
            hasInput = true
        }
        if defaults.integer(forKey: "shotStep") > 0 { input = DemoData.newCheck() }
        if defaults.bool(forKey: "shotEditor") { editing = true }
    }

    // MARK: Start

    private var startBlock: some View {
        VStack(alignment: .leading, spacing: 0) {
            ScreenHeader(title: T("tab.check"))
            ModeSwitch(mode: Binding(get: { nav.check.mode }, set: { nav.selectCheckMode($0) })).padding(.top, 6)
            if notAPass, input.mode == .flight {
                Text(T("check.notAPass")).font(Typo.text(16, .medium, .callout)).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 18)
                    .accessibilityIdentifier("notAPass")
            }
            SampleCard(mode: input.mode).padding(.top, 14)
            Text(T("check.sentence.\(input.mode.rawValue)")).font(Typo.text(22, .regular, .title2)).tracking(-0.4).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 26)
                .accessibilityIdentifier("modeSentence")
            Button { showsHowTo = true } label: {
                HStack(spacing: 4) {
                    Text(T("check.howto")).font(Typo.text(15, .semibold, .subheadline))
                    Image(systemName: "chevron.right").font(Typo.fixed(12, .semibold, max: 20)).accessibilityHidden(true)
                }
                .foregroundStyle(Palette.accent)
                .frame(minHeight: 44).contentShape(Rectangle())
            }
            .buttonStyle(PressStyle())
            .accessibilityIdentifier("howTo")
            if big { footer(nil).padding(.top, 24) }
        }
    }

    /// Alle Einschränkungen in ganzen Sätzen, für das Blatt „So wird gerechnet“.
    static func exceptions(_ mode: TransportMode, on day: Date) -> [String] {
        switch mode {
        case .flight: return [T("check.note.flight"), reductionNote(on: day), T("why.cause.extraordinary")]
        case .rail: return [T("check.note.rail"), T("why.rail.forceMajeure")]
        case .bus: return [T("check.note.bus")]
        }
    }

    /// Die mögliche Kürzung: heute auf 300 € bei über 3.500 km und 3 bis 4 Stunden (Art. 7 Abs. 2 VO 261/2004). Für das neue
    /// Recht steht da, dass seine Werte noch nicht geprüft sind.
    static func reductionNote(on day: Date) -> String {
        T(FlightLaw.on(DayKey.string(day)).isConfirmed ? "check.note.flight.half" : "why.flight.newLaw")
    }

    /// Beim Flug ist „Bordkarte scannen“ der Hauptknopf und „Angaben eintippen“ der Textlink; Bahn und Fernbus haben keinen
    /// lesbaren Strichcode, dort ist Eintippen der Hauptknopf. Ohne Kamera erklärt ein Hinweis, dass nur Eintippen geht.
    @ViewBuilder private func footer(_ r: Assessment?) -> some View {
        if let r, r.canClaim {
            MainButton(title: T("check.create")) { create(r) }
                .accessibilityIdentifier("createCase")
        } else if input.mode == .flight {
            VStack(spacing: 4) {
                MainButton(title: T("check.scan"), symbol: "barcode.viewfinder", action: startScan)
                    .accessibilityIdentifier("scanButton")
                TextLink(title: T("check.manual")) { editing = true }
                    .accessibilityIdentifier("manualButton")
            }
            .padding(.bottom, -10)
        } else {
            MainButton(title: T("check.manual")) { editing = true }
                .accessibilityIdentifier("manualButton")
        }
    }

    private func startScan() {
        notAPass = false
        switch PassScanner.access {
        case .ready: scanning = true
        case .unsupported: noCamera = true
        case .denied: cameraDenied = true
        case .ask:
            Task {
                if await AVCaptureDevice.requestAccess(for: .video) { scanning = true } else { cameraDenied = true }
            }
        }
    }

    // MARK: Ergebnis

    /// Das Band vom Eintippen wendet und bringt den möglichen Betrag; hell, denn gefordert ist noch nichts. Bei größter Schrift steht der
    /// Betrag darüber.
    private func followBlock(_ r: Assessment) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            if r.high > 0 {
                // Eher kein Anspruch: Dann sagt das schon die Überschrift.
                if r.verdict == .unlikely {
                    header(T("verdict.\(r.verdict.rawValue)"), Typo.title)
                } else {
                    header(T("check.possible"), big ? Typo.question : Typo.title)
                }
                if big {
                    BigNumber(text: amountText(r), size: r.isFixed ? 84 : r.low > 0 ? 44 : 60)
                        .accessibilityIdentifier("resultAmount")
                    basis(r)
                    resultBand(r).padding(.top, 20)
                } else {
                    resultBand(r).padding(.top, 20)
                    Text(T("check.notClaimed")).font(Typo.text(17, .semibold)).foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 10)
                        .accessibilityHidden(true)
                    basis(r).padding(.top, 2)
                }
                if r.verdict == .uncertain { verdictText(r).padding(.top, 12) }
            } else {
                header(Self.headline(r), Typo.title)
            }
            // Größte Schrift: Betrag und Hauptknopf stehen im ersten Bild, die Gründe folgen darunter.
            if big, r.canClaim { footer(r).padding(.top, 20) } else { reasoning(r).padding(.top, 20) }
        }
    }

    /// Überschrift ohne Betrag. Wo es keine geprüfte Regel gibt, steht genau das da und kein Urteil.
    static func headline(_ r: Assessment) -> String { T(r.hasNoRule ? "verdict.noRule" : "verdict.\(r.verdict.rawValue)") }

    private func basis(_ r: Assessment) -> some View {
        Text(T(r.sourceKey) + (input.mode == .flight ? ", " + T("check.perPerson") : ""))
            .font(big ? Typo.text(17) : Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.muted)
            .fixedSize(horizontal: false, vertical: true)
    }

    /// Klares Ergebnis: Ein Satz genügt, die Prüfpunkte stehen einen Tipp tiefer. Ist etwas offen oder dagegen, stehen alle Gründe da.
    static func isClear(_ r: Assessment) -> Bool { r.verdict == .likely && r.canClaim }

    /// Der eine Satz „Warum“: der erste erfüllte Grund, der den Vorfall nennt (dass EU-Recht gilt, sagt schon die Verordnung darüber).
    static func why(_ keys: [String]) -> String? {
        let met = keys.filter { ReasonKind.of($0) == .met }
        return met.first { $0 != "why.flight.scope" } ?? met.first
    }

    @ViewBuilder private func reasoning(_ r: Assessment) -> some View {
        if Self.isClear(r) { shortReason(r) } else { reasons(r) }
    }

    /// Warum, und darunter in derselben Größe und Farbe jeder Vorbehalt: Der bleibt immer ganz und ohne Tippen sichtbar.
    private func shortReason(_ r: Assessment) -> some View {
        let limits = r.reasonKeys.filter { ReasonKind.of($0) == .limit }
        return VStack(alignment: .leading, spacing: 6) {
            if let key = Self.why(r.reasonKeys) { Text(T(key)).font(Typo.text(17, .semibold)).foregroundStyle(Palette.ink) }
            ForEach(limits, id: \.self) { key in
                Text(T(key + ".short")).font(Typo.text(17)).foregroundStyle(Palette.ink)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("resultWhy")
    }

    private func reasonsRow(_ r: Assessment) -> some View {
        Button { showsReasons = true } label: {
            LinkRow(title: T("case.why"), value: TPlural("case.reasons", count: r.reasonKeys.count, r.reasonKeys.count))
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("resultReasonsRow")
    }

    /// Haken nur für Erfülltes, Strich für Vorbehalte (Lauf 6). Die ganzen Sätze stehen in der Akte unter „Rechenweg“.
    private func reasons(_ r: Assessment) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(r.reasonKeys, id: \.self) { ReasonRow(key: $0, short: true) }
        }
        .accessibilityIdentifier("resultReasons")
    }

    private func header(_ title: String, _ font: Font) -> some View {
        SheetHeader(title: title, font: font, closeID: "checkAgain", closeLabel: T("check.again"), onClose: reset)
    }

    private func verdictText(_ r: Assessment) -> some View {
        Text(T("verdict.\(r.verdict.rawValue)")).font(Typo.text(17, .semibold)).foregroundStyle(Palette.ink)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityIdentifier("verdict")
    }

    private func resultBand(_ r: Assessment) -> some View {
        let trip = Self.tripLines(input)
        let whole = [trip.route, trip.detail].filter { !$0.isEmpty }.joined(separator: ", ")
        // Hinten steht, was war: Start, Ziel und die Verspätung an der Ankunft. Vorn kommt dafür der Betrag zurück.
        let places = Self.places(input)
        let ends = BandEnds(from: places.from, to: places.to, note: trip.detail, isAtEnd: input.disruption == .delay)
        let metrics: BandMetrics = big ? .low : PathSize.isTight ? .result : .large
        return VStack(alignment: .leading, spacing: 8) {
            BandView(metrics: metrics, look: .open, ends: big ? nil : ends,
                     amount: big ? "" : amountText(r), run: 0.6, turnsOnly: true)
                .padding(.horizontal, -BandMetrics.edge)
            if big { Text(T("check.notClaimed")).font(Typo.text(17, .semibold)).foregroundStyle(Palette.ink) }
            if big, !whole.isEmpty {
                Text(whole).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel([whole, big ? "" : amountText(r), T("check.notClaimed")].filter { !$0.isEmpty }.joined(separator: ", "))
        .accessibilityIdentifier("resultBand")
    }

    /// Start und Ziel, beim Flug mit dem Ortsnamen zum Code.
    static func places(_ input: CheckInput) -> (from: String, to: String) {
        func place(_ s: String) -> String {
            guard input.mode == .flight else { return s.trimmingCharacters(in: .whitespaces) }
            return Airports.find(s)?.localCity ?? s.uppercased()
        }
        return (place(input.from), place(input.to))
    }

    /// Strecke mit Pfeil und „3 Std. 40 Min. später als geplant“, dessen Dauer nie in sich umbricht.
    static func tripLines(_ input: CheckInput) -> (route: String, detail: String) {
        let places = Self.places(input)
        // Bricht die Strecke um, steht der Pfeil vor dem Ziel.
        let route = [places.from, places.to].filter { !$0.isEmpty }.joined(separator: " →\u{00A0}")
        if input.disruption != .delay { return (route, CheckInput.label(input.disruption, input.mode)) }
        // Beim Fernbus zählt die Abfahrt, nicht die Ankunft: keine Verspätung am Ziel behaupten.
        guard input.mode != .bus, let m = input.delayMinutes, m > 0 else { return (route, "") }
        return (route, T("check.late", LetterBuilder.duration(m).replacingOccurrences(of: " ", with: "\u{00A0}")))
    }

    /// Alle Angaben, zum Ändern.
    private var detailsRow: some View {
        let ref = Self.reference(input)
        return Button { editing = true } label: {
            LinkRow(title: T("check.read"), value: ref.isEmpty ? input.date.dayMonthYear : ref)
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("editButton")
    }

    /// „EW 7582“, „ICE 597“ oder leer.
    static func reference(_ input: CheckInput) -> String {
        let code = input.mode == .flight ? Carriers.code(for: input.carrier) : ""
        let raw = input.flightNumber.trimmingCharacters(in: .whitespaces)
        let number = input.mode == .flight ? Carriers.number(raw, carrier: input.carrier) : raw
        return [code.count <= 3 ? code : "", number].filter { !$0.isEmpty }.joined(separator: "\u{00A0}")
    }

    /// Quelle mit Sicherheit und, was ein Portal behielte.
    private func notes(_ r: Assessment) -> [String] {
        // Ohne geprüfte Regel gibt es keine Quelle und keine Sicherheit zu nennen.
        r.hasNoRule ? [] : [T("check.source", T(r.sourceKey), T(r.certaintyKey))] + (r.canClaim ? [T("check.create.note", Commission.saved(on: r.high).money())] : [])
    }

    private func smallPrint(_ r: Assessment) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            ForEach(notes(r), id: \.self) { Text($0) }
        }
        .font(Typo.text(13, .regular, .footnote)).foregroundStyle(Palette.muted)
        .fixedSize(horizontal: false, vertical: true)
        .padding(.top, 10)
    }

    /// Fester Betrag, Spanne oder „bis zu …“ (statt „0 € – 400 €“).
    private func amountText(_ r: Assessment) -> String {
        if r.isFixed { return r.low.money() }
        return r.low > 0 ? "\(r.low.money()) – \(r.high.money())" : T("check.upTo", r.high.money())
    }

    private func reset() {
        // Wer eine Bahnfahrt geprüft hat, landet wieder bei der Bahn.
        let mode = input.mode
        input = CheckInput()
        input.mode = mode
        hasInput = false
        notAPass = false
    }

    /// Was noch fehlt, einzeln genannt.
    private var missingBlock: some View {
        VStack(alignment: .leading, spacing: 14) {
            header(T("check.missing"), Typo.title)
            NeedList(needs: input.missing)
            MainButton(title: T("check.complete")) { editing = true }
                .accessibilityIdentifier("completeButton")
        }
        .accessibilityIdentifier("missingBlock")
    }

    private func create(_ r: Assessment) {
        guard Ledger.canAdd(openCount: Ledger.occupied(cases), hasAccess: core.purchases.hasAccess) else {
            core.isPaywallPresented = true
            return
        }
        let c = input.makeCase(r)
        Ledger.prefill(c, from: cases)
        // Geht es nicht, bleibt die Prüfung mit allen Angaben stehen.
        guard CaseStore.add([c], to: context) else {
            problem = T("save.failed")
            return
        }
        Haptics.success()
        reset()
        nav.tab = .files
        nav.openCase = c
    }
}

extension View {
    /// Sagt in einem Satz, was nicht ging. Liegt im Hintergrund, damit er neben einem anderen Hinweis derselben Seite erscheint.
    func tellsProblem(_ problem: Binding<String?>) -> some View {
        background {
            Color.clear.alert(problem.wrappedValue ?? "", isPresented: Binding(get: { problem.wrappedValue != nil }, set: { if !$0 { problem.wrappedValue = nil } })) {
                Button(T("common.done"), role: .cancel) {}
            }
        }
    }
}

/// Was für ein Ergebnis noch fehlt, einzeln genannt.
struct NeedList: View {
    let needs: [CheckInput.Need]

    var body: some View {
        RowStack(items: needs) { need in
            Text(T("check.need.\(need.rawValue)")).font(Typo.text(17)).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.vertical, 12)
        }
    }
}

extension CheckInput {
    /// Name des Vorfalls. Beim Fernbus sagt er, was das Gesetz verlangt: überbucht.
    static func label(_ d: Disruption, _ mode: TransportMode) -> String {
        T(mode == .bus && d == .deniedBoarding ? "disruption.bus.overbooked" : "disruption.\(d.rawValue)")
    }

    /// Neuer Vorfall. Nur ein Ausfall kann in der Zukunft liegen: Sonst gilt wieder die offene Auswahl des Scans oder heute.
    mutating func choose(_ d: Disruption, passDays: [String], now: Date = .now) {
        disruption = d
        if d == .cancellation {
            // Nur versehentlich gewechselt: Der gelesene oder gewählte Tag gilt wieder, außer es wurde inzwischen ein anderer gewählt.
            if let held = heldDay, DayKey.string(date) == DayKey.string(now) { date = held }
            heldDay = nil
            return
        }
        guard isAhead(now: now) else { return }
        if passDays.isEmpty { heldDay = date; date = now } else { yearChoices = passDays }
    }
}

/// Flug, Bahn oder Fernbus: eine Kapsel, das gewählte Feld weiß mit Ring in Akzentfarbe.
struct ModeSwitch: View {
    @Binding var mode: TransportMode

    var body: some View {
        HStack(spacing: 4) {
            item(.flight, "mode.flight")
            item(.rail, "mode.rail")
            item(.bus, "mode.bus")
        }
        .frame(height: 44)
        .background(Palette.card, in: Capsule())
        .accessibilityElement(children: .contain)
        .accessibilityLabel(T("check.f.mode"))
        .accessibilityIdentifier("modePicker")
    }

    private func item(_ value: TransportMode, _ key: String) -> some View {
        let on = mode == value
        return Button {
            guard !on else { return }
            Haptics.tick()
            mode = value
        } label: {
            Text(T(key)).font(Typo.fixed(15, on ? .semibold : .regular, max: 21)).foregroundStyle(on ? Palette.accent : Palette.muted)
                .lineLimit(1).minimumScaleFactor(0.6)
                .padding(.horizontal, 8)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background {
                    if on { Capsule().fill(Palette.paper).overlay { Capsule().strokeBorder(Palette.accent, lineWidth: 1.5) } }
                }
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(on ? .isSelected : [])
        .accessibilityIdentifier("mode.\(value.rawValue)")
    }
}

/// Satz mit hervorgehobener Stelle: Was zwischen „**“ steht, ist halbfett.
enum Sentence {
    static func parts(_ text: String) -> [(text: String, strong: Bool)] {
        text.components(separatedBy: "**").enumerated().map { (text: $0.element, strong: $0.offset % 2 == 1) }.filter { !$0.text.isEmpty }
    }

    static func bold(_ text: String, _ font: Font, _ strong: Font) -> Text {
        parts(text).reduce(Text("")) { out, part in out + Text(part.text).font(part.strong ? strong : font) }
    }
}

/// „So wird gerechnet“: die Staffel der Beträge und wann weniger oder nichts gezahlt wird, je Verkehrsmittel.
struct HowToSheet: View {
    @Environment(\.dismiss) private var dismiss
    let rows: [ClaimRates.Row]
    let texts: [String]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    ClaimRates(rows: rows)
                    SectionTitle(T("check.exceptions")).padding(.top, 24)
                    RowStack(items: texts) { text in
                        Text(text).font(Typo.text(17)).foregroundStyle(Palette.ink).lineSpacing(2)
                            .fixedSize(horizontal: false, vertical: true)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.vertical, 14)
                    }
                }
                .padding(.horizontal, 20).padding(.bottom, 24)
            }
            .background(Palette.paper)
            .statusBarShield(Palette.paper)
            .fixedHeader { SheetHeader(title: T("check.howto"), font: Typo.lead(.semibold), lines: 2) { dismiss() } }
        }
        .presentationDetents([.large])
    }
}

/// „Rechenweg“ zum Ergebnis: alle Prüfpunkte in ganzen Sätzen, darunter Quelle und Provision.
struct CheckReasonsSheet: View {
    @Environment(\.dismiss) private var dismiss
    let keys: [String]
    let notes: [String]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    RowStack(items: keys) { ReasonRow(key: $0) }
                        .accessibilityIdentifier("resultReasons")
                    VStack(alignment: .leading, spacing: 8) {
                        ForEach(notes, id: \.self) { Text($0) }
                    }
                    .font(Typo.text(13, .regular, .footnote)).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 20)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 20).padding(.bottom, 24)
            }
            .background(Palette.paper)
            .statusBarShield(Palette.paper)
            .fixedHeader { SheetHeader(title: T("case.why"), font: Typo.lead(.semibold), lines: 2) { dismiss() } }
        }
        .presentationDetents([.fraction(0.65), .large])
        .presentationBackground(Palette.paper)
    }
}

/// Die Schritte beim Eintippen: je Seite eine Frage und ein Hauptknopf.
enum EditorStep: Equatable {
    case route, what, details

    /// Welcher Schritt nach einer fehlenden Angabe fragt.
    static func of(_ need: CheckInput.Need) -> EditorStep {
        switch need {
        case .from, .to, .distance, .departsEU, .arrivesEU, .busLong, .fromCountry, .toCountry: return .route
        case .delay, .notice, .reroute, .rerouteTimes, .choice, .year: return .what
        case .carrierEU, .price, .future: return .details
        }
    }

    /// Nach dem Scan ist die Strecke gelesen: Sie wird nur noch gefragt, wenn etwas daran offen ist.
    static func all(_ input: CheckInput, afterScan: Bool) -> [EditorStep] {
        guard afterScan else { return [.route, .what, .details] }
        return input.missing.contains { of($0) == .route } ? [.what, .route, .details] : [.what, .details]
    }

    /// Steht der Reisetag schon bei „Was ist passiert?“? Bei einem Ausfall hängt die nächste Frage von ihm ab. Nach einem Scan ohne
    /// Rückfrage zum Jahr steht er gleich im ersten Schritt, damit eine Karte aus einem früheren Jahr auffällt.
    static func asksDayFirst(_ input: CheckInput, afterScan: Bool, passDays: [String]) -> Bool {
        input.yearChoices.isEmpty && (input.disruption == .cancellation || (afterScan && passDays.isEmpty))
    }

    /// Wer Fehlendes ergänzt, landet gleich bei der ersten offenen Angabe.
    static func start(_ input: CheckInput, steps: [EditorStep], hasInput: Bool, afterScan: Bool) -> Int {
        guard hasInput, !afterScan else { return 0 }
        return steps.firstIndex { step in input.missing.contains { of($0) == step } } ?? 0
    }
}

/// „Ihr Flug“ in Schritten: Strecke, Vorfall, Flugdaten; auch zum Ändern des Gelesenen. Das Verkehrsmittel steht schon auf
/// „Prüfen“ fest. Offenes steht als „bitte wählen“ in Akzentfarbe da.
struct CheckEditor: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize
    @Binding var input: CheckInput
    @Binding var hasInput: Bool
    @State private var draft: CheckInput
    @State private var steps: [EditorStep]
    @State private var index: Int
    /// Mögliche Tage laut Bordkarte; die Auswahl bleibt nach dem Bestätigen stehen, damit man sie ändern kann.
    @State private var passDays: [String]
    /// Zum Ändern einer Akte: Gesichert wird erst, wenn nichts mehr fehlt.
    private let mustBeComplete: Bool
    private let afterScan: Bool

    init(input: Binding<CheckInput>, hasInput: Binding<Bool>, afterScan: Bool = false, mustBeComplete: Bool = false) {
        self.mustBeComplete = mustBeComplete
        self.afterScan = afterScan
        _input = input
        _hasInput = hasInput
        let draft = Self.start(input.wrappedValue)
        let steps = EditorStep.all(draft, afterScan: afterScan)
        // Nur für automatische Bildschirmfotos (`-shotStep 2`).
        let shot = UserDefaults.standard.integer(forKey: "shotStep")
        let first = EditorStep.start(draft, steps: steps, hasInput: hasInput.wrappedValue, afterScan: afterScan)
        _draft = State(initialValue: draft)
        _passDays = State(initialValue: draft.yearChoices)
        _steps = State(initialValue: steps)
        _index = State(initialValue: shot > 0 ? min(shot, steps.count) - 1 : first)
    }

    /// Ein Vorfall, den es bei diesem Verkehrsmittel nicht gibt, wird zur Verspätung.
    static func start(_ input: CheckInput) -> CheckInput {
        var draft = input
        if !CheckInput.disruptions(for: draft.mode).contains(draft.disruption) { draft.disruption = .delay }
        return draft
    }

    private var big: Bool { typeSize.isAccessibilitySize }

    private var question: String {
        switch steps[index] {
        case .route: return T("check.step.route")
        case .what: return T("check.intro")
        case .details: return T(draft.mode == .flight ? "check.step.flight" : "check.step.trip")
        }
    }

    /// Eine Seite, mindestens so hoch wie der freie Platz `height`.
    private func page(_ height: CGFloat) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                // Sonst zeigt das Band, wie weit man ist.
                if big {
                    Text(stepText).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.muted)
                        .accessibilityIdentifier("editorStep")
                }
                Text(question).font(Typo.title).tracking(-0.4).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 2)
                    .accessibilityAddTraits(.isHeader)
                Group {
                    switch steps[index] {
                    case .route: routeBlock
                    case .what: whatBlock
                    case .details: detailBlock
                    }
                }
                // Felder dürfen nicht in den freien Platz wachsen, der gehört dem Band.
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 14)
                if big {
                    forward.padding(.top, 24)
                } else {
                    // Immer unten über dem Knopf, damit es von Schritt zu Schritt an derselben Stelle wächst.
                    Spacer(minLength: 16)
                    stepBand
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 4)
            .padding(.bottom, 12)
            .frame(maxWidth: .infinity, minHeight: height, alignment: .topLeading)
        }
    }

    var body: some View {
        NavigationStack {
            GeometryReader { geo in
                page(geo.size.height)
                    // Jeder Schritt beginnt oben, und eine offene Tastatur schließt sich.
                    .id(index)
                    .scrollDismissesKeyboard(.interactively)
            }
            .fixedFooter(shown: !big) { forward }
            .background(Palette.paper)
            .statusBarShield(Palette.paper)
            // Nur noch für den Zurück-Knopf der Flughafensuche.
            .navigationTitle(T("check.title.\(draft.mode.rawValue)"))
            .fixedHeader { editorHeader }
        }
        // Vor dem ersten Ergebnis bleibt jede Eingabe stehen, auch wenn das Blatt weggewischt wird.
        .onChange(of: draft) { _, new in
            if !hasInput && !mustBeComplete { input = new }
        }
        // Eine Änderung am fertigen Ergebnis geht nicht durch Wegwischen verloren; das Kreuz verwirft sie bewusst.
        .interactiveDismissDisabled(hasInput && draft != Self.start(input))
    }

    private var editorHeader: some View {
        HStack(alignment: .top, spacing: 12) {
            if index > 0 {
                RoundCloseButton(symbol: "chevron.left", id: "editorBack", label: T("common.back")) { index -= 1 }
            }
            SheetHeader(title: T("check.title.\(draft.mode.rawValue)"), font: Typo.question, lines: 1) { dismiss() }
        }
    }

    private var stepText: String { T("check.step", index + 1, steps.count) }

    // MARK: Band

    /// Je Schritt ein Stück mit der Antwort darin; es wird dunkel, sobald der Schritt beantwortet ist.
    private var stepBand: some View {
        let pieces = steps.indices.map { k in
            CheckBand.Piece(text: Self.answer(steps[k], draft), isDone: k <= index && Self.isAnswered(steps[k], draft))
        }
        return CheckBand(pieces: pieces, current: index)
            .padding(.horizontal, -BandMetrics.edge)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(stepText)
            .accessibilityIdentifier("editorStep")
    }

    static func isAnswered(_ step: EditorStep, _ input: CheckInput) -> Bool {
        (step != .route || hasRoute(input)) && !input.missing.contains { EditorStep.of($0) == step }
    }

    /// „HAM → PMI“, „3 Std. 40 Min.“, „EW 7582“.
    static func answer(_ step: EditorStep, _ input: CheckInput) -> String {
        switch step {
        case .route:
            let ends = [input.from, input.to].map { $0.trimmingCharacters(in: .whitespaces) }
            return ends.map { input.mode == .flight ? $0.uppercased() : $0 }.joined(separator: " → ")
        case .what:
            guard input.disruption == .delay, let minutes = input.delayMinutes else { return CheckInput.label(input.disruption, input.mode) }
            return LetterBuilder.duration(minutes)
        case .details:
            let ref = CheckView.reference(input)
            return ref.isEmpty ? input.date.dayMonth : ref
        }
    }

    /// Der eine Hauptknopf: „Weiter“, am Ende „Anspruch prüfen“.
    private var forward: some View {
        let isLast = index == steps.count - 1
        let noRoute = steps[index] == .route && !Self.hasRoute(draft)
        let needs = mustBeComplete && isLast ? draft.missing : []
        let isBlocked = noRoute || !needs.isEmpty
        return VStack(spacing: 10) {
            if !needs.isEmpty {
                Text(T("check.missing") + ": " + needs.map { T("check.need.\($0.rawValue)") }.joined(separator: ", "))
                    .font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.muted)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("editorMissing")
            }
            if noRoute {
                Text(T("check.step.missing")).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.muted)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            MainButton(title: T(!isLast ? "common.next" : mustBeComplete ? "common.save" : "check.submit")) {
                guard isLast else { index += 1; return }
                input = draft
                hasInput = true
                dismiss()
            }
            .disabled(isBlocked)
            .accessibilityIdentifier(isLast ? "editorDone" : "editorNext")
        }
    }

    /// Ohne Start und Ziel geht es nicht weiter.
    static func hasRoute(_ input: CheckInput) -> Bool {
        [input.from, input.to].allSatisfy { !$0.trimmingCharacters(in: .whitespaces).isEmpty }
    }

    // MARK: Strecke

    private var routeBlock: some View {
        VStack(alignment: .leading, spacing: 10) {
            if draft.mode == .flight {
                airportEnds
                NavigationLink {
                    AirportPicker(title: T("check.f.via"), code: $draft.via, optional: true)
                } label: {
                    EditorRow(title: T("check.f.via"), value: draft.via.isEmpty ? T("check.f.via.none") : Airports.label(draft.via))
                }
                .buttonStyle(.plain)
                flightQuestions
            } else {
                LabeledField(title: T("check.f.fromPlace"), text: $draft.from, hint: "Hamburg", isBoxed: true)
                countryRow("check.f.fromCountry", $draft.fromCountry)
                LabeledField(title: T("check.f.toPlace"), text: $draft.to, hint: "Köln", isBoxed: true)
                countryRow("check.f.toCountry", $draft.toCountry)
                if draft.hasNoRule {
                    Text(T("why.ground.noRule")).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityIdentifier("noRule")
                }
                if draft.mode == .bus { AnswerPicker(title: T("check.f.busLong"), answer: $draft.busLong) }
            }
        }
    }

    /// Das Land wird gefragt, nie angenommen: Davon hängt ab, welches Recht gilt.
    private func countryRow(_ key: String, _ code: Binding<String?>) -> some View {
        ChoiceRow(title: T(key), selection: code, options: openOptions(Countries.choices.map(\.code)) { Countries.name($0) },
                  isOpen: code.wrappedValue == nil)
    }

    /// Wie auf der Bordkarte: Start und Ziel an den beiden Enden eines Pfeils, darunter eine Linie. Jede Hälfte öffnet ihre Auswahl.
    /// Der Pfeil ist hell, solange ein Ende fehlt. Bei großer Schrift stehen beide untereinander.
    @ViewBuilder private var airportEnds: some View {
        if big {
            VStack(alignment: .leading, spacing: 10) {
                airportEnd(T("check.f.from"), $draft.from, isStart: true)
                airportEnd(T("check.need.to"), $draft.to, isStart: false)
            }
        } else {
            HStack(alignment: .top, spacing: 0) {
                airportEnd(T("check.f.from"), $draft.from, isStart: true)
                airportEnd(T("check.need.to"), $draft.to, isStart: false)
            }
            .fixedSize(horizontal: false, vertical: true)
            .fieldBox()
        }
    }

    private func airportEnd(_ title: String, _ code: Binding<String>, isStart: Bool) -> some View {
        let sign = code.wrappedValue.uppercased()
        let name = sign.isEmpty ? T("check.choose") : Airports.find(sign)?.localCity ?? ""
        return NavigationLink {
            AirportPicker(title: title, code: code)
        } label: {
            endLabel(title, sign, name, isStart: isStart)
                .contentShape(Rectangle())
                .accessibilityElement(children: .ignore)
                .accessibilityLabel([title, name, sign].filter { !$0.isEmpty }.joined(separator: ", "))
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder private func endLabel(_ title: String, _ sign: String, _ name: String, isStart: Bool) -> some View {
        if big {
            VStack(alignment: .leading, spacing: 2) {
                endTitle(title)
                // Der Winkel steht am Rand des Feldes, in einer Linie mit den Feldern darunter.
                HStack(spacing: 6) {
                    endCode(sign)
                    Spacer(minLength: 0)
                    Image(systemName: "chevron.down").font(Typo.fixed(14, .semibold, max: 22)).foregroundStyle(Palette.subtle)
                }
                Text(name).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(sign.isEmpty ? Palette.accent : Palette.muted)
                    .multilineTextAlignment(.leading)
            }
            .fixedSize(horizontal: false, vertical: true)
            .editorField()
        } else {
            VStack(alignment: isStart ? .leading : .trailing, spacing: 2) {
                endTitle(title).lineLimit(1).minimumScaleFactor(0.7)
                HStack(spacing: 10) {
                    if isStart { endCode(sign) }
                    routeHalf(isStart: isStart)
                    if !isStart { endCode(sign) }
                }
                endName(name, isOpen: sign.isEmpty)
            }
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity, alignment: isStart ? .leading : .trailing)
        }
    }

    private func endTitle(_ title: String) -> some View {
        Text(title).font(Typo.text(13, .regular, .footnote)).foregroundStyle(Palette.muted)
    }

    /// Der Code groß; fehlt er, ein Plus an derselben Stelle.
    private func endCode(_ sign: String) -> some View {
        Group {
            if sign.isEmpty {
                Image(systemName: "plus.circle").font(Typo.fixed(32, max: 38)).foregroundStyle(Palette.accent)
            } else {
                Text(sign).font(Typo.fixed(44, max: 50)).tracking(-1).foregroundStyle(Palette.ink)
                    .lineLimit(1).fixedSize()
            }
        }
        .frame(minHeight: 60)
    }

    /// Ort und kleiner Pfeil: Hier öffnet sich eine Auswahl.
    private func endName(_ name: String, isOpen: Bool) -> some View {
        HStack(spacing: 5) {
            Text(name).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(isOpen ? Palette.accent : Palette.muted)
                .multilineTextAlignment(.leading)
            Image(systemName: "chevron.down").font(Typo.fixed(12, .semibold, max: 20)).foregroundStyle(isOpen ? Palette.accent : Palette.subtle)
        }
    }

    /// Eine Hälfte des Streckenpfeils: beim Start der Schaft, beim Ziel die Spitze. Zusammen ein durchgehender Strich.
    private func routeHalf(isStart: Bool) -> some View {
        let color = Self.hasRoute(draft) ? Palette.accent : Palette.bandOpen
        return GeometryReader { geo in
            if isStart {
                // Etwas länger als die Hälfte, damit an der runden Spitze keine Kerbe bleibt.
                Rectangle().fill(color).frame(width: geo.size.width + 3, height: 2.6).offset(y: 10.7)
            } else {
                PlainArrow(length: max(geo.size.width, 12), color: color)
            }
        }
        .frame(height: 24)
        .accessibilityHidden(true)
    }

    /// Nur bei Flughäfen, die nicht in der Liste stehen.
    @ViewBuilder private var flightQuestions: some View {
        let noStart = !draft.from.isEmpty && Airports.find(draft.from) == nil
        let noEnd = !draft.to.isEmpty && Airports.find(draft.to) == nil
        if !draft.from.isEmpty, !draft.to.isEmpty, noStart || noEnd {
            AmountField(title: T("check.f.distance"), value: $draft.distanceKm, fraction: 0, isBoxed: true)
        }
        if noStart { AnswerPicker(title: T("check.f.departsEU"), answer: $draft.departsEU) }
        if noEnd { AnswerPicker(title: T("check.f.arrivesEU"), answer: $draft.arrivesEU) }
    }

    // MARK: Was ist passiert

    private var whatBlock: some View {
        VStack(alignment: .leading, spacing: 10) {
            RowStack(items: CheckInput.disruptions(for: draft.mode)) { disruptionRow($0) }
                .fieldBox()
            yearRow
            if EditorStep.asksDayFirst(draft, afterScan: afterScan, passDays: passDays) { dateField }
            if draft.asksDelay {
                DurationField(title: T(draft.mode == .bus ? "check.f.departureDelay" : "check.f.delay"), minutes: $draft.delayMinutes, isLarge: true)
                    .padding(.top, 8)
            }
            if let hint {
                Text(hint).font(Typo.text(13, .regular, .footnote)).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if draft.mode == .flight, draft.disruption == .cancellation {
                let choices = draft.noticeChoices()
                let known = Binding(get: { draft.knownNotice() }, set: { draft.notice = $0 })
                // Mindestens 14 Tage bis zum Flug: Dann steht die Antwort fest.
                ChoiceRow(title: T("check.f.notice"), selection: known,
                          options: openOptions(choices) { T("notice.\($0.rawValue)") }.filter { choices.count > 1 || $0.0 != nil },
                          isOpen: known.wrappedValue == nil)
            }
            if draft.asksReroute {
                AnswerPicker(title: T("check.f.reroute"), answer: $draft.rerouteOffered)
                if draft.rerouteOffered == .yes {
                    if draft.disruption == .cancellation {
                        DurationField(title: T("check.f.rerouteEarlier"), minutes: $draft.rerouteEarlier)
                    }
                    DurationField(title: T("check.f.rerouteLater"), minutes: $draft.rerouteLater)
                }
            }
            if draft.mode == .bus { AnswerPicker(title: T("check.f.choice"), answer: $draft.choiceOffered) }
            if draft.asksCause {
                ChoiceRow(title: T("check.f.cause"), selection: $draft.cause,
                          options: Cause.allCases.map { ($0, T(draft.mode == .flight ? "cause.\($0.rawValue)" : "cause.rail.\($0.rawValue)")) })
            }
        }
    }

    /// Nach einem Scan mit unklarem Jahr: die möglichen Tage mit Jahr, einer muss bestätigt werden.
    @ViewBuilder private var yearRow: some View {
        let days = passDays.filter { day in DayKey.date(day).map { $0 <= draft.latestDay() } ?? false }
        let current = DayKey.string(draft.date)
        if !draft.yearChoices.isEmpty || days.contains(current) {
            let choice = Binding<String?>(get: { draft.yearChoices.isEmpty ? current : nil }, set: { day in
                guard let day, let date = DayKey.date(day) else { return }
                draft.date = date
                draft.yearChoices = []
            })
            ChoiceRow(title: T("check.f.year"), selection: choice, options: openOptions(days) { DayKey.date($0)?.dayMonthYear ?? $0 },
                      isOpen: choice.wrappedValue == nil)
        }
    }

    private var dateField: some View {
        // Ein nicht mehr wählbarer Tag wird nie still durch einen anderen ersetzt: `CheckInput.choose` setzt ihn sichtbar neu.
        DatePicker(selection: $draft.date, in: ...max(draft.latestDay(), draft.date), displayedComponents: .date) {
            Text(T("check.f.date")).font(Typo.text(13, .regular, .footnote)).foregroundStyle(Palette.muted)
        }
        .editorField()
    }

    private func disruptionRow(_ value: Disruption) -> some View {
        let on = draft.disruption == value
        return Button { Haptics.tick(); draft.choose(value, passDays: passDays) } label: {
            HStack(spacing: 14) {
                RadioMark(isOn: on)
                Text(CheckInput.label(value, draft.mode)).font(Typo.text(17, on ? .medium : .regular)).foregroundStyle(Palette.ink)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
            }
            .frame(minHeight: 50)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(on ? .isSelected : [])
        .accessibilityIdentifier("disruption.\(value.rawValue)")
    }

    private var hint: String? {
        if draft.mode == .flight, draft.disruption == .delay { return T("check.f.delay.hint") }
        if draft.mode == .rail, draft.disruption == .cancellation, draft.asksDelay { return T("check.f.delay.rail") }
        return nil
    }

    // MARK: Reise

    private var detailBlock: some View {
        let isFlight = draft.mode == .flight
        let company = isFlight ? T("check.f.carrier.hint") : draft.mode == .rail ? "Deutsche Bahn" : "FlixBus"
        let number = isFlight ? "1172" : draft.mode == .rail ? "ICE 597" : "N42"
        return VStack(alignment: .leading, spacing: 10) {
            LabeledField(title: T(isFlight ? "check.f.carrier" : "check.f.company"), text: $draft.carrier, hint: company, isBoxed: true)
                .autocorrectionDisabled()
            LabeledField(title: T(isFlight ? "check.f.number" : "check.f.train"), text: $draft.flightNumber, hint: number, isBoxed: true)
                .keyboardType(isFlight ? .numbersAndPunctuation : .default)
            // Eigenes Feld: Neben der Flugnummer säße der Datumsknopf immer auf einer anderen Höhe.
            if draft.yearChoices.isEmpty, !EditorStep.asksDayFirst(draft, afterScan: afterScan, passDays: passDays) { dateField }
            if draft.needsCarrierQuestion { AnswerPicker(title: T("check.f.carrierEU"), answer: $draft.carrierEU) }
            if draft.mode == .rail {
                ChoiceRow(title: T("check.f.ticket"), selection: $draft.ticket, options: TicketKind.allCases.map { ($0, T("ticket.\($0.rawValue)")) })
            }
            if draft.mode == .rail, draft.ticket == .season {
                ChoiceRow(title: T("check.f.season"), selection: $draft.seasonRate, options: SeasonRate.allCases.map { ($0, T("season.\($0.rawValue)")) })
            } else if !isFlight {
                AmountField(title: T("check.f.price"), value: $draft.ticketPrice, isBoxed: true)
            }
        }
    }
}

/// Auswahl der Eingabe in der Feldform (`editorField`): Beschriftung immer klein und grau darüber, Wert immer dunkel; nur was noch offen ist, steht in Akzentfarbe.
struct EditorRow: View {
    let title: String
    let value: String
    var isOpen = false

    var body: some View {
        HStack(spacing: 10) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(Typo.text(13, .regular, .footnote)).foregroundStyle(Palette.muted)
                Text(value).font(Typo.text(17)).foregroundStyle(isOpen ? Palette.accent : Palette.ink)
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
            Chevron()
        }
        .editorField()
        .accessibilityElement(children: .combine)
    }
}

/// Antworten mit „bitte wählen“ vorn, solange noch nichts gewählt ist.
private func openOptions<Value>(_ all: [Value], label: (Value) -> String) -> [(Value?, String)] {
    var out: [(Value?, String)] = [(nil, T("check.choose"))]
    for value in all { out.append((value, label(value))) }
    return out
}

/// Auswahl aus wenigen Antworten als Zeile der Eingabe.
struct ChoiceRow<Value: Hashable>: View {
    let title: String
    @Binding var selection: Value
    let options: [(Value, String)]
    /// Noch nicht beantwortet.
    var isOpen = false

    var body: some View {
        Menu {
            Picker(title, selection: $selection) {
                ForEach(options.indices, id: \.self) { i in Text(options[i].1).tag(options[i].0) }
            }
        } label: {
            EditorRow(title: title, value: current, isOpen: isOpen)
        }
        .buttonStyle(.plain)
    }

    private var current: String { options.first(where: { $0.0 == selection })?.1 ?? T("check.choose") }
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
        ChoiceRow(title: title, selection: $answer,
                  options: openOptions(Answer.allCases) { T("answer.\($0.rawValue)") },
                  isOpen: answer == nil)
    }
}

/// Textfeld mit fester Beschriftung darüber (bleibt auch bei ausgefülltem Feld lesbar).
struct LabeledField: View {
    let title: String
    @Binding var text: String
    var hint = ""
    var lines = false
    /// In den Schritten beim Eintippen; in Formularen trägt schon die Zeile das Feld.
    var isBoxed = false
    @FocusState private var isOn: Bool

    var body: some View {
        if isBoxed {
            field.editorField(isOn: isOn).onTapGesture { isOn = true }
        } else {
            field
        }
    }

    private var field: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title).font(Typo.text(13, .regular, .footnote)).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
            TextField(title, text: $text, prompt: Text(hint).foregroundColor(Palette.placeholder), axis: lines ? .vertical : .horizontal)
                .focused($isOn)
        }
    }
}

/// Stunden und Minuten, minutengenau (179 und 180 Minuten machen beim Flug den Unterschied). Leer = noch nicht beantwortet.
struct DurationField: View {
    let title: String
    @Binding var minutes: Int?
    /// Die Verspätung selbst: große Zahlen.
    var isLarge = false
    private enum Part { case hours, minutes }
    @FocusState private var focus: Part?
    @State private var hoursText = ""
    @State private var minutesText = ""

    /// Beide leer: keine Angabe.
    static func total(hours: String, minutes: String) -> Int? {
        let h = Int(AmountField.latinDigits(hours).filter(\.isNumber)), m = Int(AmountField.latinDigits(minutes).filter(\.isNumber))
        guard h != nil || m != nil else { return nil }
        return min(h ?? 0, 240) * 60 + min(m ?? 0, 6000)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title).font(Typo.text(13, .regular, .footnote)).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
            HStack(spacing: 10) {
                part($hoursText, T("unit.hours"), .hours)
                part($minutesText, T("unit.minutes"), .minutes)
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

    /// Ein Tipp irgendwo auf das Feld öffnet die Tastatur. Zahl und Einheit stehen auf derselben Mitte.
    private func part(_ text: Binding<String>, _ unit: String, _ field: Part) -> some View {
        HStack(alignment: .center, spacing: 8) {
            TextField(unit, text: text, prompt: Text("0").foregroundColor(Palette.placeholder))
                .font(Typo.value(isLarge ? 40 : 24, .largeTitle)).foregroundStyle(Palette.ink)
                .keyboardType(.numberPad)
                .focused($focus, equals: field)
                .fixedSize()
                .accessibilityLabel("\(title), \(unit)")
            Text(unit).font(Typo.text(17)).foregroundStyle(Palette.muted)
                .lineLimit(1).minimumScaleFactor(0.7)
                .accessibilityHidden(true)
            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, minHeight: isLarge ? 64 : 50)
        .fieldBox(isOn: focus == field)
        .onTapGesture { focus = field }
    }
}

/// Betrag oder Zahl als Text, damit „Fertig“ auch gilt, solange die Tastatur noch offen ist.
struct AmountField: View {
    let title: String
    @Binding var value: Double
    var fraction = 2
    var isBoxed = false
    @State private var text = ""
    @FocusState private var isOn: Bool

    /// „1.250,50“, „1250.5“ und „89,90 €“. Ein einzelnes Zeichen vor genau drei Ziffern zählt als Tausenderpunkt, wenn die Sprache es so schreibt.
    static func parse(_ raw: String, locale: Locale = AppLang.locale) -> Double {
        var s = latinDigits(raw).filter { $0.isNumber || $0 == "," || $0 == "." }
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

    /// Arabische und andere Ziffern als 0 bis 9, das arabische Komma als Komma: Sonst würde aus dem Preis still 0.
    static func latinDigits(_ raw: String) -> String {
        String(raw.map { (sign: Character) -> Character in
            if sign == "\u{066B}" { return "," }
            guard let value = sign.wholeNumberValue, value >= 0, value <= 9 else { return sign }
            return Character(String(value))
        })
    }

    var body: some View {
        if isBoxed {
            field.editorField(isOn: isOn).onTapGesture { isOn = true }
        } else {
            field
        }
    }

    private var field: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title).font(Typo.text(13, .regular, .footnote)).foregroundStyle(Palette.muted)
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                TextField(title, text: $text, prompt: Text("–").foregroundColor(Palette.placeholder))
                    .keyboardType(fraction > 0 ? .decimalPad : .numberPad)
                    .focused($isOn)
                // Felder mit Nachkommastellen sind immer Euro-Beträge.
                if fraction > 0, !title.contains("€") { Text(verbatim: "€").foregroundStyle(Palette.muted).accessibilityHidden(true) }
            }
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

    enum Access: Equatable { case ready, ask, denied, unsupported }

    /// Ob gescannt werden kann, noch gefragt werden muss, verboten ist oder das Gerät es gar nicht kann.
    static func access(supported: Bool, available: Bool, camera: AVAuthorizationStatus) -> Access {
        guard supported else { return .unsupported }
        switch camera {
        case .notDetermined: return .ask
        case .denied, .restricted: return .denied
        default: return available ? .ready : .unsupported
        }
    }

    @MainActor static var access: Access {
        access(supported: DataScannerViewController.isSupported, available: DataScannerViewController.isAvailable,
               camera: AVCaptureDevice.authorizationStatus(for: .video))
    }

    func makeUIViewController(context: Context) -> UINavigationController {
        let scanner = DataScannerViewController(
            recognizedDataTypes: [.barcode(symbologies: [.pdf417, .aztec, .qr, .dataMatrix])],
            qualityLevel: .accurate, recognizesMultipleItems: false, isHighlightingEnabled: true)
        scanner.delegate = context.coordinator
        scanner.navigationItem.leftBarButtonItem = UIBarButtonItem(systemItem: .close, primaryAction: UIAction { _ in onCancel() })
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
