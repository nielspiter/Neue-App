import SwiftUI
import SwiftData
import VisionKit
import AVFoundation
import PhotoCore

/// Strichcode und Lebensmittel-Suche über Open Food Facts (Vorlage MacroFactor/Yazio/MyFitnessPal), ohne KI und ohne Abo.
/// Gesendet wird nur die Strichcode-Nummer bzw. der Suchbegriff (Datenblatt in APP.md).
struct FoodLookupSection: View {
    @Environment(\.theme) private var theme
    /// Vom Eingabefeld auf „Heute“: Suchfeld gleich mit Tastatur.
    let focusSearch: Bool
    /// Vom Strichcode-Knopf auf „Heute“: Strichcode-Kamera gleich offen.
    let startScanner: Bool
    let onAdd: (FoodProduct, Double) -> Void

    init(focusSearch: Bool = false, startScanner: Bool = false, onAdd: @escaping (FoodProduct, Double) -> Void) {
        self.focusSearch = focusSearch
        self.startScanner = startScanner
        self.onAdd = onAdd
    }

    @State private var query = ScreenshotSupport.foodSearch ?? ""
    @State private var results: [FoodProduct] = []
    @State private var state: LookupState = .idle
    /// Suchwort der letzten Suche: die Meldung „Nichts gefunden“ nennt es.
    @State private var searchedQuery = ""
    @State private var selected: FoodProduct?
    @State private var showScanner = false
    @State private var showLabelScanner = false
    @State private var pendingLabel: NutritionLabel.Values?
    @State private var didStart = false
    @FocusState private var searchFocused: Bool

    enum LookupState: Equatable { case idle, loading, empty, notFound, offline }

    private var language: String { Locale.current.language.languageCode?.identifier ?? "de" }

    var body: some View {
        Section {
            // Strichcode als erste und größte Aktion im Blatt (Urteil Runde 1, Punkt 8).
            if BarcodeScanner.isAvailable {
                Button {
                    showScanner = true
                } label: {
                    Label(T("food.scan"), systemImage: "barcode.viewfinder")
                        .font(GPText.section.font)
                        .frame(maxWidth: .infinity, minHeight: 44)
                }
                .buttonStyle(.borderedProminent)
                .tint(theme.accent)
                .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                // Ohne Strichcode in der Datenbank: Etikett lesen, auf dem iPhone.
                Button {
                    showLabelScanner = true
                } label: {
                    Label(T("label.scan"), systemImage: "text.viewfinder")
                        .frame(maxWidth: .infinity, minHeight: 36)
                }
                .buttonStyle(.bordered)
                .tint(Color.primary)
            }
            HStack {
                Image(systemName: "magnifyingglass").foregroundStyle(Color.surfaceSecondary)
                TextField(T("food.placeholder"), text: $query)
                    .focused($searchFocused)
                    .submitLabel(.search)
                    .autocorrectionDisabled()
                    .onSubmit { Task { await search() } }
                if state == .loading { ProgressView() }
            }
            switch state {
            case .empty: hint(T("food.empty.query", searchedQuery))
            case .notFound: hint(T("food.notFound"))
            case .offline: hint(T("food.offline"))
            case .idle, .loading: EmptyView()
            }
            // Paket P2: Grundlebensmittel ohne Netz, beim Tippen, vor den Treffern aus Open Food Facts.
            BasicFoodRows(query: query) { selected = $0 }
            ForEach(results.prefix(8)) { product in
                Button {
                    selected = product
                } label: {
                    HStack(alignment: .firstTextBaseline) {
                        FoodIconView(symbol: FoodIcons.symbol(for: product), label: FoodIcons.label(for: product))
                        VStack(alignment: .leading, spacing: 2) {
                            Text(product.name).foregroundStyle(.primary).lineLimit(2)
                            if !product.brand.isEmpty {
                                Text(product.brand).font(GPText.caption.font).foregroundStyle(Color.surfaceSecondary)
                            }
                        }
                        Spacer()
                        Text(product.unit == .milliliters
                             ? T("food.per100ml", Int(product.kcal100), Int(product.protein100.rounded()))
                             : T("food.per100", Int(product.kcal100), Int(product.protein100.rounded())))
                            .font(GPText.caption.font.monospacedDigit()).foregroundStyle(Color.surfaceSecondary)
                            .multilineTextAlignment(.trailing)
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        } header: {
            Text(T("food.title"))
        } footer: {
            Text(T("food.footer"))
        }
        .sheet(item: $selected) { product in
            PortionSheet(product: product) { grams in onAdd(product, grams) }
        }
        .sheet(isPresented: $showLabelScanner, onDismiss: {
            // Erst wenn das Kamerablatt ganz zu ist, die Mengen-Auswahl öffnen (sonst geht das zweite Blatt verloren).
            if let values = pendingLabel { pendingLabel = nil; selected = .fromLabel(values) }
        }) {
            NavigationStack {
                LabelScanner { values in
                    pendingLabel = values
                    showLabelScanner = false
                }
                .ignoresSafeArea()
                .navigationTitle(T("label.scan"))
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { showLabelScanner = false } }
                }
                .safeAreaInset(edge: .bottom) {
                    Text(T("label.hint")).font(GPText.caption.font).padding(12)
                        .frame(maxWidth: .infinity)
                        .background(.regularMaterial)
                }
            }
        }
        .sheet(isPresented: $showScanner) {
            BarcodeScanner { code in
                showScanner = false
                Task { await lookup(code) }
            }
            .ignoresSafeArea()
            .overlay(alignment: .topTrailing) { TorchButton() }
        }
        .onAppear {
            // Einmal je Öffnen: gewünschten Einstieg erst zeigen, wenn das Blatt steht (sonst gehen Tastatur oder Kamera verloren).
            guard !didStart else { return }
            didStart = true
            if startScanner, BarcodeScanner.isAvailable {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { showScanner = true }
            } else if focusSearch || startScanner {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { searchFocused = true }
            }
        }
        .task {
            // Nur Bildschirmfotos: `-foodSearch Skyr` sucht gleich los (echte Daten von Open Food Facts).
            if !query.isEmpty, results.isEmpty { await search() }
        }
    }

    private func hint(_ text: String) -> some View {
        Text(text).font(GPText.caption.font).foregroundStyle(Color.surfaceSecondary)
    }

    private func search() async {
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard q.count >= 2 else { return }
        // Eine Strichcode-Nummer im Suchfeld wird direkt nachgeschlagen.
        if OpenFoodFacts.isValidBarcode(q) { await lookup(q); return }
        searchedQuery = q
        state = .loading
        do {
            results = try await OpenFoodFacts.search(q, language: language, region: Locale.current.region?.identifier)
            state = results.isEmpty ? .empty : .idle
        } catch {
            results = []
            state = .offline
        }
    }

    private func lookup(_ code: String) async {
        state = .loading
        do {
            let product = try await OpenFoodFacts.product(code: code, language: language)
            results = [product]
            state = .idle
            selected = product
            Haptics.success()
        } catch OpenFoodFacts.LookupError.notFound {
            results = []
            state = .notFound
            Haptics.warning()
        } catch {
            results = []
            state = .offline
        }
    }
}

/// Menge wählen: Portion laut Packung, 100 g oder eigene Grammzahl; Werte rechnen sofort mit.
struct PortionSheet: View {
    @Environment(\.theme) private var theme
    @Environment(\.dismiss) private var dismiss
    @Environment(BookingDraft.self) private var booking: BookingDraft?
    /// GP-0098 (D268): Schutzstand für die Ringe (Richtwerte nur ohne Schutzfall); fehlt der Speicher, gilt der Stand ohne Plan.
    @Environment(PlanStore.self) private var planStore: PlanStore?
    @Environment(\.modelContext) private var context
    /// Angezeigtes Produkt; nach „Werte berichtigen“ mit den eigenen Werten.
    @State private var product: FoodProduct
    let onAdd: (Double) -> Void
    /// Nur nach einem Scan: Eintragen mit dem angezeigten (ggf. berichtigten) Produkt; zeigt „Werte berichtigen“.
    private let onAddScanned: ((FoodProduct, Double) -> Void)?
    @State private var grams: Double?
    @State private var editingValues = false
    /// D75: Ausgangsmenge für die Plakette am Kopf.
    private let initialGrams: Double

    init(product: FoodProduct, onAdd: @escaping (Double) -> Void) {
        _product = State(initialValue: product)
        self.onAdd = onAdd
        self.onAddScanned = nil
        // GP-0355 (Video 10.12., G21): in Stufe 2 keine voreingestellte Menge, leer bis zur Wahl.
        _grams = State(initialValue: Z2AmountFirst.startGrams(product, amountFirst: Z2AmountFirst.isOn(scanned: false)))
        initialGrams = product.defaultGrams
    }

    /// Nach einem Strichcode-Scan: Werte lassen sich auf diesem iPhone berichtigen (Entscheidung 2.12.2026).
    init(scanned product: FoodProduct, onAdd: @escaping (FoodProduct, Double) -> Void) {
        _product = State(initialValue: product)
        self.onAdd = { _ in }
        self.onAddScanned = onAdd
        _grams = State(initialValue: product.defaultGrams)
        initialGrams = product.defaultGrams
    }

    /// Nur das Detail aus der Suche (nicht nach einem Scan), nur Stufe 2.
    private var stage2Amounts: Bool { onAddScanned == nil && Z2SearchAmount.isOn() }
    /// GP-0355 (Video 10.12., G20–G24): Menge zuerst. Gleiche Bedingung wie `stage2Amounts`; Stufe 1, alte Oberfläche und
    /// das Blatt nach einem Scan bleiben wie bisher.
    private var amountFirst: Bool { Z2AmountFirst.isOn(scanned: onAddScanned != nil) }
    @AppStorage(Z2Archive.Item.amountNudge.key) private var archiveNudge = false
    @AppStorage(Z2Archive.Item.amountTools.key) private var archiveTools = false

    private var showsCorrection: Bool { onAddScanned != nil && ProductCorrections.canCorrect(product) }

    private var amount: FoodProduct.Amount { product.amount(grams: grams ?? 0) }

    var body: some View {
        NavigationStack {
            Form {
                if amountFirst {
                    amountFirstSections
                } else {
                if booking != nil {
                    Section { BookingHeader() }
                }
                // D75 (Leitbild Nr. 61, 62): auf der neuen Oberfläche oben die Werte groß mit Änderungs-Plakette wie im
                // Mengen-Blatt eigener Lebensmittel (D34, D56); Ballaststoffe, Zucker, Salz stehen weiter unten.
                if NewSurface.isOn {
                    Section {
                        let head = NewMealSummaryHeader(kcal: amount.kcal, protein: amount.protein, carbs: amount.carbs,
                                                        fat: amount.fat, isEstimate: false,
                                                        kcalDelta: amount.kcal - product.amount(grams: initialGrams).kcal)
                        if stage2Amounts {
                            // GP-0098 (D268, Stufe 2): zweite wischbare Karte Ballaststoffe/Zucker/Natrium.
                            Z2FoodDetailHeader(head: head, micros: product.micros(amount: grams ?? 0), grams: grams,
                                               showsTargets: ProtectionGate.showsNumbers(.nutrients, GateState.current(plan: planStore?.plan)))
                                .listRowInsets(EdgeInsets(top: 12, leading: 16, bottom: 12, trailing: 16))
                        } else {
                            head.listRowInsets(EdgeInsets(top: 12, leading: 16, bottom: 12, trailing: 16))
                        }
                    }
                }
                Section {
                    Text(product.displayName).font(GPText.section.font)
                    HStack {
                        Text(T("food.amount"))
                        Spacer()
                        TextField("100", value: $grams, format: .number.precision(.fractionLength(0)))
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 80)
                        Text(product.unit.symbol).foregroundStyle(Color.surfaceSecondary)
                    }
                    // Knöpfe aus `presetAmounts`: Portion laut Packung, 2 Portionen, 100 (G-13, getestet).
                    HStack(spacing: 8) {
                        if let serving = product.servingGrams {
                            chip(T("food.serving", product.amountText(serving)), serving)
                            chip(T("food.servings2"), serving * 2)
                        }
                        chip(product.amountText(100), 100)
                    }
                    // GP-0074 (D244, Stufe 2): wie im Foto-Ergebnis (D215) Weniger/Passt/Mehr und eine Summenzeile.
                    if stage2Amounts {
                        Z2NudgeRow(itemName: product.name, selected: Z2SearchAmount.selection(base: initialGrams, amount: grams),
                                   enabled: initialGrams > 0) { pick in
                            Haptics.tick()
                            grams = Z2SearchAmount.amount(base: initialGrams, step: pick)
                        }
                        Z2ItemSumRow(sum: Z2SearchAmount.sum(product: product, amount: grams), showsNumbers: true,
                                     unit: product.unit.symbol)
                        // GP-0131 (Nr. 62): Anzahl Portionen als Bruch oder Dezimalzahl (nur mit Portion laut Packung).
                        if let serving = product.servingGrams, serving > 0 {
                            Z2PortionCountRow(grams: $grams, serving: serving, unitSymbol: product.unit.symbol)
                        }
                    }
                    // Was gebucht wird, in einer Zeile: Menge und Werte stimmen mit dem Tagebuch überein.
                    if let grams, grams > 0 {
                        Text(T("food.books", product.amountText(grams), Int(amount.kcal), Int(amount.protein)))
                            .font(GPText.caption.font).foregroundStyle(Color.surfaceSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                } footer: {
                    Text(product.isBasicFood ? T("p2.basic.source") : T("food.source"))
                }
                // Paket P1: Haushaltsmaße und „nach Makros“ setzen die Menge darüber.
                P1AmountTools(itemID: product.id, servingGrams: product.servingGrams, unitSymbol: product.unit.symbol,
                              per100: Nutrients(kcal: product.kcal100, protein: product.protein100,
                                                carbs: product.carbs100, fat: product.fat100),
                              grams: $grams)
                if !NewSurface.isOn {
                    Section {
                        HStack(spacing: 10) {
                            GPMacroTile(nutrient: .kcal, value: "\(Int(amount.kcal)) kcal")
                            GPMacroTile(nutrient: .protein, value: "\(Int(amount.protein)) g")
                        }
                        .listRowBackground(Color.clear)
                    }
                }
                // GP-0131 (Nr. 61, nur Stufe 2 im Detail der Suche): alle Nährwerte hinter „Weitere Nährwerte“.
                if stage2Amounts {
                    Z2MoreNutrientsLink {
                        nutrientSection
                        // F13-ganz-weg: keine Vitamin-/Mineralstoff-Liste in Stufe 2.
                        if Z2Vitamins.showsInFoodDetail { microSection }
                    }
                } else {
                    nutrientSection
                }
                // Paket P2: Herkunft (USDA) bzw. Nutri-Score und „Bei Open Food Facts ergänzen oder Fehler melden“.
                P2ProductInfoSection(product: product)
                if showsCorrection { correctionSection }
                if !stage2Amounts { microSection }
                // Eigene Kopie (Datenbank) oder Etikett als eigenes Lebensmittel merken, zum Ändern und Wiederfinden.
                Section {
                    NavigationLink {
                        OwnFoodEditor(food: nil, draft: OwnFoodDraft.from(product: product))
                    } label: {
                        Label(T("lib7.food.saveCopy"), systemImage: "square.and.arrow.down")
                    }
                } footer: {
                    Text(product.isFromLabel ? T("lib7.food.saveCopy.label") : T("lib7.food.saveCopy.footer"))
                }
                }
            }
            .navigationTitle(T("food.portion"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(BookingLabel.confirm(booking, fallback: T("quick.add"))) {
                        let amount: Double = grams ?? 0
                        if let onAddScanned {
                            onAddScanned(product, amount)
                        } else {
                            onAdd(amount)
                        }
                        dismiss()
                    }
                    .disabled((grams ?? 0) <= 0)
                }
            }
        }
        .presentationDetents([.medium, .large])
        // Deckend: Menge und Buchung auf ruhiger Fläche, nichts scheint durch (Urteil Aufgaben-1, Bild 13b).
        .presentationBackground(Color(uiColor: .systemGroupedBackground))
        .sheet(isPresented: $editingValues) {
            ProductCorrectionEditor(product: product) { values in
                ProductCorrections.save(values, code: product.id, context: context)
                product = ProductCorrections.apply(values, to: product)
                Haptics.success()
            }
        }
    }

    /// GP-0355 (Video 10.12.): G20 Menge ganz oben zuerst, G21 ohne voreingestellte 100 g und ohne „Weniger / Passt /
    /// Mehr“ (Archiv), G22 belegte Haushaltsmaße direkt unter der Gramm-Eingabe, G23 darunter die Nährwerte, G24 keine
    /// USDA-Quelle auf dem Blatt (Profil → Rechtliches → „Quellen und Methoden“). Packungswerte nennen Open Food Facts
    /// weiter (Lizenz). Eintragen erst mit einer Menge.
    @ViewBuilder
    private var amountFirstSections: some View {
        Section {
            Text(product.displayName).font(GPText.section.font)
            HStack {
                Text(T("food.amount"))
                Spacer()
                TextField(T("gp355b.amount.placeholder"), value: $grams, format: .number.precision(.fractionLength(0)))
                    .keyboardType(.numberPad)
                    .multilineTextAlignment(.trailing)
                    .frame(width: 80)
                Text(product.unit.symbol).foregroundStyle(Color.surfaceSecondary)
            }
            let measures: [Z2Measures.Measure] = Z2Measures.forProduct(product)
            if !measures.isEmpty {
                Z2MeasurePicker(measures: measures, unitSymbol: product.unit.symbol, grams: $grams)
            }
            if archiveNudge {
                Z2NudgeRow(itemName: product.name, selected: Z2SearchAmount.selection(base: initialGrams, amount: grams),
                           enabled: initialGrams > 0) { pick in
                    Haptics.tick()
                    grams = Z2SearchAmount.amount(base: initialGrams, step: pick)
                }
                Z2ItemSumRow(sum: Z2SearchAmount.sum(product: product, amount: grams), showsNumbers: true,
                             unit: product.unit.symbol)
            }
        } header: {
            Text(T("gp355b.amount.title"))
        } footer: {
            if !Z2AmountFirst.canAdd(grams) {
                Text(T("gp355b.amount.first"))
            }
        }
        if archiveTools {
            P1AmountTools(itemID: product.id, servingGrams: product.servingGrams, unitSymbol: product.unit.symbol,
                          per100: Nutrients(kcal: product.kcal100, protein: product.protein100,
                                            carbs: product.carbs100, fat: product.fat100),
                          grams: $grams)
        }
        if Z2AmountFirst.canAdd(grams) {
            Section {
                Z2FoodDetailHeader(head: NewMealSummaryHeader(kcal: amount.kcal, protein: amount.protein, carbs: amount.carbs,
                                                              fat: amount.fat, isEstimate: false),
                                   micros: product.micros(amount: grams ?? 0), grams: grams,
                                   showsTargets: ProtectionGate.showsNumbers(.nutrients, GateState.current(plan: planStore?.plan)))
                    .listRowInsets(EdgeInsets(top: 12, leading: 16, bottom: 12, trailing: 16))
            } header: {
                Text(T("nutr.title", product.amountText(grams ?? 0)))
            }
            Z2MoreNutrientsLink {
                nutrientSection
                microSection
            }
        }
        if booking != nil {
            Section { BookingHeader() }
        }
        if Z2AmountFirst.showsSourceOnSheet(product) {
            P2ProductInfoSection(product: product)
        }
        Section {
            NavigationLink {
                OwnFoodEditor(food: nil, draft: OwnFoodDraft.from(product: product))
            } label: {
                Label(T("lib7.food.saveCopy"), systemImage: "square.and.arrow.down")
            }
        } footer: {
            Text(product.isFromLabel ? T("lib7.food.saveCopy.label") : T("lib7.food.saveCopy.footer"))
        }
    }

    /// Vitamine und Mineralstoffe, nur wenn die Daten welche nennen.
    @ViewBuilder
    private var microSection: some View {
        if !product.nutrients(in: .micro).isEmpty {
            Section(T("nutr.micro")) {
                ForEach(product.nutrients(in: .micro)) { n in row(n.label, n.text(amount: grams ?? 0), sub: false) }
            }
        }
    }

    /// Falsche Werte der Datenbank berichtigen, nur auf diesem iPhone (nichts wird gesendet).
    private var correctionSection: some View {
        Section {
            if product.isUserCorrected {
                Label(T("pcorr.mark"), systemImage: "pencil.circle")
                    .font(GPText.body.font)
                    .foregroundStyle(Color.surfaceSecondary)
            }
            Button {
                editingValues = true
            } label: {
                Label(T("pcorr.edit"), systemImage: "square.and.pencil")
            }
            if product.isUserCorrected {
                Button(T("pcorr.reset")) {
                    ProductCorrections.reset(code: product.id, context: context)
                    product = ProductCorrections.restored(product)
                }
            }
        } footer: {
            Text(T("pcorr.footer"))
        }
    }

    /// Alle Nährwerte für die gewählte Menge (Vorlage MacroFactor „Lebensmittel-Detail“). Nur Werte aus der Datenbank
    /// bzw. vom Etikett; was dort fehlt, steht hier nicht, statt geschätzt zu werden.
    private var nutrientSection: some View {
        let g = grams ?? 0
        let fromLabel = product.isFromLabel
        return Section {
            row(T("macro.kcal"), "\(Int(amount.kcal)) kcal", sub: false)
            row(T("macro.protein"), "\(Int(amount.protein)) g", sub: false)
            if !fromLabel || product.carbs100 > 0 {
                row(T("macro.carbs"), "\(Int(amount.carbs)) g", sub: false)
            }
            ForEach(product.nutrients(in: .carbs)) { n in row(n.label, n.text(amount: g), sub: true) }
            if !fromLabel || product.fat100 > 0 {
                row(T("macro.fat"), "\(Int(amount.fat)) g", sub: false)
            }
            ForEach(product.nutrients(in: .fat)) { n in row(n.label, n.text(amount: g), sub: true) }
            ForEach(product.nutrients(in: .other)) { n in row(n.label, n.text(amount: g), sub: false) }
        } header: {
            Text(T("nutr.title", product.amountText(g)))
        } footer: {
            // GP-0355 (G24): in Stufe 2 steht die USDA-Quelle im Profil, nicht auf dem Blatt.
            if product.isBasicFood && amountFirst {
                Text(T("gp355b.amount.basicNote"))
            } else {
                Text(product.isBasicFood ? T("p2.basic.nutrSource")
                     : (fromLabel ? T("nutr.sourceLabel") : (product.extras.isEmpty ? T("nutr.sourceNone") : T("nutr.source"))))
            }
        }
    }

    private func row(_ title: String, _ value: String, sub: Bool) -> some View {
        HStack {
            Text(title)
                .font(sub ? Font.subheadline : Font.body)
                .foregroundStyle(sub ? .secondary : .primary)
                .padding(.leading, sub ? 14 : 0)
            Spacer()
            Text(value)
                .font(sub ? Font.subheadline.monospacedDigit() : Font.body.monospacedDigit())
                .foregroundStyle(sub ? .secondary : .primary)
        }
        .accessibilityElement(children: .combine)
    }

    private func chip(_ title: String, _ value: Double) -> some View {
        Button { grams = value } label: {
            // D145: mindestens 44 Punkte hoch antippbar.
            Text(title).frame(minHeight: NewSurface.isOn ? QuickPickMetrics.minHeight : nil)
        }
            .buttonStyle(.bordered)
            .tint(grams == value ? (NewSurface.isOn ? SurfaceStyle.current.primaryText.color : theme.accent) : .secondary)
            .font(GPText.body.font)
            .accessibilityAddTraits(grams == value ? .isSelected : [])
    }
}

/// Licht beim Scannen (Abgleich MacroFactor Nr. 43): schaltet die Taschenlampe der Kamera an oder aus.
/// Ohne Licht am Gerät (Simulator, manche iPads) bleibt der Knopf weg.
enum ScannerTorch {
    static var isAvailable: Bool { AVCaptureDevice.default(for: .video)?.hasTorch ?? false }

    /// Gibt zurück, ob das Schalten geklappt hat.
    @discardableResult
    static func set(_ on: Bool) -> Bool {
        guard let device = AVCaptureDevice.default(for: .video), device.hasTorch else { return false }
        do {
            try device.lockForConfiguration()
            device.torchMode = on ? .on : .off
            device.unlockForConfiguration()
            return true
        } catch {
            return false
        }
    }
}

/// Knopf „Licht“ über dem Strichcode-Leser; beim Schließen geht das Licht aus.
struct TorchButton: View {
    @State private var on = false

    var body: some View {
        if ScannerTorch.isAvailable {
            Button {
                let next: Bool = !on
                on = ScannerTorch.set(next) ? next : false
            } label: {
                Label(on ? T("plan3.fix.torch.off") : T("plan3.fix.torch.on"),
                      systemImage: on ? "flashlight.on.fill" : "flashlight.off.fill")
                    .font(GPText.section.font)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(.regularMaterial, in: Capsule())
            }
            .buttonStyle(.plain)
            .padding(12)
            .onDisappear { ScannerTorch.set(false) }
        }
    }
}

/// Strichcode-Leser der Kamera (VisionKit). Auf Geräten ohne Unterstützung bleibt der Knopf weg.
struct BarcodeScanner: UIViewControllerRepresentable {
    let onCode: (String) -> Void

    @MainActor static var isAvailable: Bool {
        DataScannerViewController.isSupported && DataScannerViewController.isAvailable
    }

    func makeUIViewController(context: Context) -> DataScannerViewController {
        let controller = DataScannerViewController(
            recognizedDataTypes: [.barcode(symbologies: [.ean13, .ean8])],
            qualityLevel: .balanced,
            recognizesMultipleItems: false,
            isHighFrameRateTrackingEnabled: false,
            isHighlightingEnabled: true
        )
        controller.delegate = context.coordinator
        return controller
    }

    func updateUIViewController(_ controller: DataScannerViewController, context: Context) {
        if !controller.isScanning { try? controller.startScanning() }
    }

    func makeCoordinator() -> Coordinator { Coordinator(onCode: onCode) }

    @MainActor
    final class Coordinator: NSObject, DataScannerViewControllerDelegate {
        let onCode: (String) -> Void
        private var done = false

        init(onCode: @escaping (String) -> Void) { self.onCode = onCode }

        func dataScanner(_ dataScanner: DataScannerViewController, didAdd addedItems: [RecognizedItem], allItems: [RecognizedItem]) {
            guard !done else { return }
            for item in addedItems {
                if case .barcode(let barcode) = item, let code = barcode.payloadStringValue, OpenFoodFacts.isValidBarcode(code) {
                    done = true
                    dataScanner.stopScanning()
                    Haptics.tick()
                    onCode(code)
                    return
                }
            }
        }
    }
}

/// Nährwert-Etikett mit der Kamera lesen (Texterkennung auf dem iPhone, Vorbild MacroFactor). Kein Foto wird gesendet
/// oder gespeichert; sobald Kalorien und Eiweiß je 100 g erkannt sind, geht es mit der Menge weiter.
struct LabelScanner: UIViewControllerRepresentable {
    let onValues: (NutritionLabel.Values) -> Void

    func makeUIViewController(context: Context) -> DataScannerViewController {
        let controller = DataScannerViewController(
            recognizedDataTypes: [.text()],
            qualityLevel: .accurate,
            recognizesMultipleItems: true,
            isHighFrameRateTrackingEnabled: false,
            isHighlightingEnabled: true
        )
        controller.delegate = context.coordinator
        return controller
    }

    func updateUIViewController(_ controller: DataScannerViewController, context: Context) {
        if !controller.isScanning { try? controller.startScanning() }
    }

    func makeCoordinator() -> Coordinator { Coordinator(onValues: onValues) }

    @MainActor
    final class Coordinator: NSObject, DataScannerViewControllerDelegate {
        let onValues: (NutritionLabel.Values) -> Void
        private var done = false

        init(onValues: @escaping (NutritionLabel.Values) -> Void) { self.onValues = onValues }

        func dataScanner(_ dataScanner: DataScannerViewController, didAdd addedItems: [RecognizedItem], allItems: [RecognizedItem]) {
            check(dataScanner, allItems)
        }

        func dataScanner(_ dataScanner: DataScannerViewController, didUpdate updatedItems: [RecognizedItem], allItems: [RecognizedItem]) {
            check(dataScanner, allItems)
        }

        private func check(_ dataScanner: DataScannerViewController, _ items: [RecognizedItem]) {
            guard !done else { return }
            // Von oben nach unten lesen, damit „Eiweiß“ und sein Wert in der richtigen Reihenfolge stehen.
            let lines = items.compactMap { item -> (Double, Double, String)? in
                guard case .text(let text) = item else { return nil }
                return (Double(text.bounds.topLeft.y), Double(text.bounds.topLeft.x), text.transcript)
            }
            .sorted { abs($0.0 - $1.0) < 8 ? $0.1 < $1.1 : $0.0 < $1.0 }
            .flatMap { $0.2.components(separatedBy: .newlines) }
            // Paket P1: auch Werte je Portion und US-Etiketten, dazu Ballaststoffe, Zucker, Salz (`LabelReader`).
            guard let values = LabelReader.read(lines), values.protein != nil else { return }
            done = true
            dataScanner.stopScanning()
            Haptics.success()
            onValues(values)
        }
    }
}

extension FoodProduct {
    /// Weitere Nährwerte einer Gruppe, in der Reihenfolge der Liste.
    func nutrients(in group: NutrientGroup) -> [FoodNutrient] { extras.filter { $0.spec.group == group } }

    /// Werte vom Etikett als Produkt, damit dieselbe Mengen-Auswahl wie bei Strichcode und Suche folgt.
    /// Vom Etikett gelesen statt aus Open Food Facts (eigene Herkunft im Tagebuch).
    var isFromLabel: Bool { id.hasPrefix("label-") }

    static func fromLabel(_ v: NutritionLabel.Values) -> FoodProduct {
        FoodProduct(id: "label-\(UUID().uuidString)", name: T("label.product"), brand: "", kcal100: v.kcal,
                    protein100: v.protein ?? 0, carbs100: v.carbs ?? 0, fat100: v.fat ?? 0, servingGrams: v.servingGrams,
                    extras: LabelReader.extras(v))
    }
}
