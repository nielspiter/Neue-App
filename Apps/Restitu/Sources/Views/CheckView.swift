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

    private var result: Assessment? { hasInput ? input.assess() : nil }

    var body: some View {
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
        .contentMargins(.bottom, (result?.high ?? 0) > 0 ? 24 : 0, for: .scrollContent)
        .background(Palette.paper)
        // Lauf 2 D3: „Brief erstellen“ fest über der Leiste (weißer Grund, feine Linie oben).
        .safeAreaInset(edge: .bottom) {
            if let r = result, r.high > 0 {
                MainButton(title: T("check.create")) { create(r) }
                    .accessibilityIdentifier("createCase")
                    .padding(16)
                    .background(Palette.paper)
                    .overlay(alignment: .top) { Rectangle().fill(Palette.line).frame(height: 1) }
            }
        }
        .sheet(isPresented: $editing) { CheckEditor(input: $input, hasInput: $hasInput) }
        .fullScreenCover(isPresented: $scanning) {
            PassScanner { raw in
                scanning = false
                if let pass = BoardingPassParser.parse(raw) {
                    scannedPass = pass
                    input.apply(pass)
                    hasInput = true
                    Haptics.success()
                } else {
                    Haptics.warning()
                    editing = true
                }
            } onCancel: { scanning = false }
            .ignoresSafeArea()
        }
        .onAppear(perform: shotDemo)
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
            HStack {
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
                    HStack(alignment: .firstTextBaseline) {
                        Text(row.0).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.muted)
                        Spacer()
                        Text(row.1).font(Typo.text(16, .medium, .body)).foregroundStyle(Palette.ink).multilineTextAlignment(.trailing)
                    }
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
        HStack(spacing: 14) {
            VStack(alignment: .leading, spacing: 2) {
                Text(p.from).font(Typo.value(24)).foregroundStyle(Palette.ink)
                Text(Airports.find(p.from)?.city ?? "").font(Typo.text(12, .regular, .caption)).foregroundStyle(Palette.muted)
            }
            Image(systemName: "airplane").foregroundStyle(Palette.muted)
            VStack(alignment: .leading, spacing: 2) {
                Text(p.to).font(Typo.value(24)).foregroundStyle(Palette.ink)
                Text(Airports.find(p.to)?.city ?? "").font(Typo.text(12, .regular, .caption)).foregroundStyle(Palette.muted)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                Text(p.flight).font(Typo.text(15, .semibold, .callout)).foregroundStyle(Palette.ink)
                Text(p.passengerName).font(Typo.text(12, .regular, .caption)).foregroundStyle(Palette.muted).lineLimit(1)
            }
        }
        .padding(14)
        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Palette.line, lineWidth: 1))
        .accessibilityElement(children: .combine)
    }

    private var readRows: [(String, String)] {
        var rows: [(String, String)] = []
        switch input.mode {
        case .flight:
            rows.append((T("check.f.flight"), Carriers.flightLabel(input.carrier, input.flightNumber)))
            rows.append((T("check.f.route"), "\(input.from.uppercased()) → \(input.to.uppercased())"))
        case .rail, .bus:
            rows.append((T("check.f.company"), input.carrier.isEmpty ? "–" : input.carrier))
            rows.append((T("check.f.price"), input.ticketPrice.money()))
        }
        rows.append((T("check.f.date"), input.date.formatted(.dateTime.day().month(.abbreviated).year().locale(AppLang.locale))))
        rows.append((T("check.f.what"), T("disruption.\(input.disruption.rawValue)")))
        if input.disruption != .deniedBoarding {
            rows.append((T(input.mode == .bus ? "check.f.departureDelay" : "check.f.delay"), hm(input.delayMinutes)))
        }
        rows.append((T("check.f.cause"), T("cause.\(input.cause.rawValue)")))
        return rows
    }

    private func hm(_ m: Int) -> String { T("common.hm", m / 60, m % 60) }

    // MARK: Folgt daraus

    private func followBlock(_ r: Assessment) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(T("check.follows")).font(Typo.text(14, .medium, .footnote)).foregroundStyle(Palette.muted)
            Text(T("verdict.\(r.verdict.rawValue)")).font(Typo.text(22, .semibold, .title3)).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
            if r.high > 0 {
                Text(r.isFixed ? r.low.money() : "\(r.low.money()) – \(r.high.money())")
                    .font(Typo.value(48, .largeTitle)).foregroundStyle(Palette.ink)
                    .accessibilityIdentifier("resultAmount")
            }
            // Lauf 5 D3: Gründe als Zeilen mit Haken (16 pt, Akzent), Text 15 pt.
            VStack(alignment: .leading, spacing: 0) {
                ForEach(Array(r.reasonKeys.enumerated()), id: \.element) { i, key in
                    HStack(alignment: .firstTextBaseline, spacing: 10) {
                        Image(systemName: "checkmark").font(.system(size: 16, weight: .semibold)).foregroundStyle(Palette.accent)
                            .accessibilityHidden(true)
                        Text(T(key)).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.ink)
                            .fixedSize(horizontal: false, vertical: true)
                        Spacer(minLength: 0)
                    }
                    .padding(.vertical, 10)
                    .overlay(alignment: .top) { if i > 0 { Rectangle().fill(Palette.line).frame(height: 1) } }
                }
            }
            Text(T("check.source", T(r.sourceKey), T("certainty.\(r.certainty.rawValue)")))
                .font(Typo.text(13, .regular, .footnote)).foregroundStyle(Palette.muted)
            if r.high > 0 {
                Text(T("check.create.note", Commission.saved(on: r.high).money()))
                    .font(Typo.text(13, .regular, .footnote)).foregroundStyle(Palette.muted)
            }
            TextLink(title: T("check.again")) { input = CheckInput(); scannedPass = nil; hasInput = false }
        }
        .padding(.top, 4)
    }

    private var missingBlock: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(T("check.missing")).font(Typo.text(17, .regular, .body)).foregroundStyle(Palette.ink)
            MainButton(title: T("check.edit")) { editing = true }
        }
    }

    private func create(_ r: Assessment) {
        guard Ledger.canAdd(openCount: cases.filter(\.isOpen).count, hasAccess: core.purchases.hasAccess) else {
            core.isPaywallPresented = true
            return
        }
        let c = input.makeCase(r)
        context.insert(c)
        try? context.save()
        Haptics.success()
        input = CheckInput()
        scannedPass = nil
        hasInput = false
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

/// Eingabe Feld für Feld (auch zum Ändern des Gelesenen).
struct CheckEditor: View {
    /// Platzhalter in `Palette.placeholder` (#8E8E93, Kontrast 3,3:1 auf Weiß).
    private func hint(_ key: String) -> Text { Text(T(key)).foregroundColor(Palette.placeholder) }

    @Environment(\.dismiss) private var dismiss
    @Binding var input: CheckInput
    @Binding var hasInput: Bool
    @State private var draft = CheckInput()
    @State private var hours = 0
    @State private var minutes = 0

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Picker(T("check.f.mode"), selection: $draft.mode) {
                        Text(T("mode.flight")).tag(TransportMode.flight)
                        Text(T("mode.rail")).tag(TransportMode.rail)
                        Text(T("mode.bus")).tag(TransportMode.bus)
                    }
                    .pickerStyle(.segmented)
                }
                Section {
                    if draft.mode == .flight {
                        TextField(T("check.f.carrier"), text: $draft.carrier, prompt: hint("check.f.carrier")).textInputAutocapitalization(.characters)
                        TextField(T("check.f.number"), text: $draft.flightNumber, prompt: hint("check.f.number")).keyboardType(.numbersAndPunctuation)
                        TextField(T("check.f.from"), text: $draft.from, prompt: hint("check.f.from")).textInputAutocapitalization(.characters)
                        TextField(T("check.f.to"), text: $draft.to, prompt: hint("check.f.to")).textInputAutocapitalization(.characters)
                        if Airports.find(draft.from) == nil || Airports.find(draft.to) == nil {
                            TextField(T("check.f.distance"), value: $draft.distanceKm, format: .number, prompt: hint("check.f.distance")).keyboardType(.numberPad)
                            Toggle(T("check.f.departsEU"), isOn: $draft.departsEU)
                            Toggle(T("check.f.arrivesEU"), isOn: $draft.arrivesEU)
                        }
                    } else {
                        TextField(T("check.f.company"), text: $draft.carrier, prompt: hint("check.f.company"))
                        TextField(T("check.f.train"), text: $draft.flightNumber, prompt: hint("check.f.train"))
                        TextField(T("check.f.price"), value: $draft.ticketPrice, format: .number.precision(.fractionLength(2)), prompt: hint("check.f.price")).keyboardType(.decimalPad)
                        if draft.mode == .bus {
                            TextField(T("check.f.distance"), value: $draft.distanceKm, format: .number, prompt: hint("check.f.distance")).keyboardType(.numberPad)
                        }
                    }
                    DatePicker(T("check.f.date"), selection: $draft.date, in: ...Date.now, displayedComponents: .date)
                }
                Section {
                    Picker(T("check.f.what"), selection: $draft.disruption) {
                        ForEach(Disruption.allCases, id: \.self) { Text(T("disruption.\($0.rawValue)")).tag($0) }
                    }
                    if draft.disruption != .deniedBoarding {
                        Stepper(T("check.f.hours", hours), value: $hours, in: 0...48)
                        Stepper(T("check.f.minutes", minutes), value: $minutes, in: 0...55, step: 5)
                    }
                    if draft.disruption == .cancellation, draft.mode == .flight {
                        TextField(T("check.f.notice"), value: Binding(get: { draft.noticeDays ?? 0 }, set: { draft.noticeDays = $0 }), format: .number, prompt: hint("check.f.notice"))
                            .keyboardType(.numberPad)
                    }
                    if draft.mode == .bus {
                        Toggle(T("check.f.choice"), isOn: $draft.choiceOffered)
                    }
                    Picker(T("check.f.cause"), selection: $draft.cause) {
                        ForEach(Cause.allCases, id: \.self) { Text(T("cause.\($0.rawValue)")).tag($0) }
                    }
                }
            }
            .navigationTitle(T("check.edit"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.done")) {
                        draft.delayMinutes = hours * 60 + minutes
                        input = draft
                        hasInput = true
                        dismiss()
                    }
                    .accessibilityIdentifier("editorDone")
                }
            }
            .onAppear {
                draft = input
                hours = input.delayMinutes / 60
                minutes = input.delayMinutes % 60
            }
        }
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
