import SwiftUI
import SwiftData
import PhotoCore

// Entscheidungen des Inhabers vom 30.11.2026 (Streich-Kandidaten C): Profilname (34), Eintragen-Seite mit den
// Alkohol-Schaltern (33), weitere Foto-Arten (48, 49), Gericht aus Foto oder Text (80), Vorher-Nachher-Bild (164).

// MARK: - 34 Profilname (`AD-NAME`)

/// App und Daten › Dein Name: nur für die Anrede auf „Heute“, liegt nur auf diesem iPhone.
struct ProfileNameView: View {
    @AppStorage(ProfileName.storageKey) private var name = ""

    var body: some View {
        SimpleSettingsPage(page: .profileName) {
            Section {
                TextField(T("dec5.name.placeholder"), text: $name)
                    .textContentType(.givenName)
                    .autocorrectionDisabled()
                    .onChange(of: name) { _, new in
                        if new.count > ProfileName.maxLength { name = String(new.prefix(ProfileName.maxLength)) }
                    }
                if !ProfileName.clean(name).isEmpty {
                    Button(T("dec5.name.remove"), role: .destructive) { name = "" }
                }
            } footer: {
                Text(T("dec5.name.footer"))
            }
        }
    }
}

// MARK: - 33 Eintragen (`AD-EIN`)

/// App und Daten › Eintragen: Feld „Alkohol“ im Schnellwert (ab Werk aus) und Zeile „Alkohol“ in der Übersicht
/// (ab Werk an). Einzige Stelle für beide Schalter (D-33).
struct LogSettingsView: View {
    @AppStorage(NutrientPrefs.alcoholFieldKey) private var tracksAlcohol = false
    @AppStorage(NutrientPrefs.alcoholShownKey) private var showsAlcohol = true
    @State private var depthEnabled = DepthSetting.isEnabled()

    var body: some View {
        SimpleSettingsPage(page: .logSettings) {
            // Paket P1: Ablauf, Haushaltsmaße, Mikrofon, mehrere Fotos.
            P1EntrySettingsSections()
            Section {
                Toggle(T("dec5.log.alcoholField"), isOn: $tracksAlcohol)
                Toggle(T("dec5.log.alcoholShown"), isOn: $showsAlcohol)
            } header: {
                Text(T("dec5.log.alcohol"))
            } footer: {
                Text(T("dec5.log.alcohol.d"))
            }
            .id("alcohol")
            // Tiefensensor (Test), Entscheidung 2.12.2026: ab Werk aus, nur Teller-Fotos (`DepthSetting`).
            Section {
                Toggle(T("depth6.toggle"), isOn: $depthEnabled)
                    .onChange(of: depthEnabled) { _, on in
                        UserDefaults.standard.set(on, forKey: DepthSetting.storageKey)
                    }
            } header: {
                Text(T("depth6.header"))
            } footer: {
                Text(T("depth6.footer") + " " + DepthSetting.factoryNote)
            }
            .id(DepthSetting.routeKey)
            // Testprotokoll (nur Test-Fassung): je Foto mit oder ohne Tiefe, Schätzung und das gewogene Gewicht.
            if DepthTestLog.isAvailable {
                Section {
                    NavigationLink(T("dlog.title")) { DepthTestLogView() }
                } footer: {
                    Text(T("dlog.footer"))
                }
            }
        }
    }
}

// MARK: - 48/49 Speisekarte und Packungen (`EI` › Foto/KI)

/// „Weitere Foto-Arten“ unter dem Teller-Foto. Gebucht wird nur, was bestätigt ist, und nur über `onBook`
/// (das Blatt bucht über `Booking.commit`).
struct PhotoModeSection: View {
    @Environment(\.theme) private var theme
    @Environment(CoreServices.self) private var core
    let date: Date
    let onBook: ([Meal], Bool) -> Void
    /// Wege ohne KI (von Hand, Strichcode, Suche) auf der Tagesgrenze und der Premium-Erklärung.
    var onWay: ((NoEstimateWay) -> Void)? = nil

    @State private var mode: PhotoMode?
    /// Ohne Test und ohne Premium: Erklärung der Funktion statt Kamera (zentrale Prüfung `PremiumGate`).
    @State private var premiumInfo: PremiumFeature?
    /// Faire Tagesgrenze erreicht: neutraler Satz, kein Kaufhinweis.
    @State private var showCap = false
    /// Nur Bildschirmfotos (`-shotPhotoMode`): Ergebnis mit Beispiel-Treffern, ohne KI-Lauf.
    @State private var shotMode: PhotoMode?

    var body: some View {
        Section {
            modeButton(.menu)
            modeButton(.products)
        } header: {
            Text(T("dec5.mode.header"))
        } footer: {
            Text(T("dec5.mode.footer"))
        }
        .fullScreenCover(item: $mode) { chosen in
            PhotoModeFlow(mode: chosen, date: date, onBook: onBook) { mode = nil }
        }
        .sheet(item: $shotMode) { shown in
            PhotoPickList(analysis: PhotoModeSamples.analysis(shown), isDemo: false, mode: shown, date: date,
                          close: { shotMode = nil }, retake: {}, onBook: { _, _ in })
        }
        .sheet(item: $premiumInfo) { feature in
            PremiumExplainSheet(feature: feature, onManual: manualAction, onWay: onWay)
        }
        .sheet(isPresented: $showCap) {
            DailyCapSheet(onWay: onWay)
        }
        .task {
            if let shot = ScreenshotSupport.photoModeShot, shot != .recipe { shotMode = shot }
        }
    }

    /// „Von Hand eintragen“ als eigener Weg; `nil`, wenn das Blatt keine Wege ohne KI kennt.
    private var manualAction: (() -> Void)? {
        guard let onWay else { return nil }
        return { onWay(.manual) }
    }

    /// Vor jedem KI-Aufruf: Premium und faire Tagesgrenze an der einen Stelle (`PremiumGate`), wie beim Teller-Foto.
    private func start(_ item: PhotoMode) {
        switch PremiumGate.estimateStart(core) {
        case .premiumNeeded:
            premiumInfo = item.premiumFeature
        case .dailyCapReached, .notConfigured:
            showCap = true
        case .allowed:
            mode = item
        }
    }

    private func modeButton(_ item: PhotoMode) -> some View {
        Button {
            start(item)
        } label: {
            Label {
                VStack(alignment: .leading, spacing: 2) {
                    Text(item.title).foregroundStyle(Color.primary)
                    Text(item.purpose).font(.caption).foregroundStyle(Color.surfaceSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            } icon: {
                Image(systemName: item.symbol).foregroundStyle(theme.accent)
            }
        }
    }
}

/// Foto-Ablauf des Kerns für Speisekarte oder Packungen, Ergebnis zum Bestätigen.
private struct PhotoModeFlow: View {
    let mode: PhotoMode
    let date: Date
    let onBook: ([Meal], Bool) -> Void
    let onClose: () -> Void

    var body: some View {
        ScanFlowView<MealAnalysis, PhotoPickResultView>(
            config: Recipe.scanConfig(mode: mode),
            countsAsScan: { analysis in
                // Faire Tagesgrenze: nach einer gelungenen Auswertung zählen, nur auf diesem iPhone (`EstimateQuota`).
                let counts: Bool = analysis.isFood && !analysis.items.isEmpty
                if counts { EstimateQuota.standard.record() }
                return counts
            },
            rejection: { analysis in
                if analysis.isFood && !analysis.items.isEmpty { return nil }
                return ScanRejection(title: T("dec5.mode.none.title"), tip: T("dec5.mode.\(mode.rawValue).none"))
            },
            onClose: onClose
        ) { scan in
            PhotoPickResultView(scan: scan, mode: mode, date: date, onBook: onBook)
        }
    }
}

/// Ergebnis des Foto-Ablaufs: gibt Auswertung, Schließen und „Neues Foto“ an die Liste weiter.
struct PhotoPickResultView: View {
    @Environment(CoreServices.self) private var core
    let scan: ScanResult<MealAnalysis>
    let mode: PhotoMode
    let date: Date
    let onBook: ([Meal], Bool) -> Void

    var body: some View {
        PhotoPickList(analysis: scan.output, isDemo: scan.isDemo, mode: mode, date: date,
                      close: scan.close, retake: { PremiumGate.retake(core, retake: scan.retake, close: scan.close) }, onBook: onBook)
    }
}

/// Treffer einzeln bestätigen. Ab Werk ist nichts gewählt; die Speisekarte ist nur ein Vorschlag.
struct PhotoPickList: View {
    @Environment(\.theme) private var theme
    @Environment(PlanStore.self) private var planStore
    let analysis: MealAnalysis
    let isDemo: Bool
    let mode: PhotoMode
    let date: Date
    let close: () -> Void
    let retake: () -> Void
    let onBook: ([Meal], Bool) -> Void

    @State private var picks: [PhotoPick] = []
    @State private var booked = false

    private var showsValues: Bool {
        ProtectionGate.showsNumbers(.entryValues, GateState.current(plan: planStore.plan))
    }

    private var chosenCount: Int { picks.filter(\.confirmed).count }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Text(T("dec5.mode.\(mode.rawValue).result"))
                        .font(.subheadline)
                        .fixedSize(horizontal: false, vertical: true)
                    if isDemo {
                        Text(T("dec5.mode.demo")).font(.caption).foregroundStyle(Color.surfaceSecondary)
                    }
                }
                Section {
                    ForEach($picks) { $pick in
                        Toggle(isOn: $pick.confirmed) {
                            row(pick.item)
                        }
                    }
                } header: {
                    Text(T("dec5.mode.pick.header"))
                } footer: {
                    Text(T("dec5.mode.pick.footer"))
                }
                Section {
                    Button {
                        book()
                    } label: {
                        Text(chosenCount == 0 ? T("dec5.mode.pick.none") : T("dec5.mode.pick.book", "\(chosenCount)"))
                            .font(.body.weight(.semibold))
                            .frame(maxWidth: .infinity, minHeight: 44)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(theme.accent)
                    .disabled(chosenCount == 0 || booked)
                    .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                    Button(T("dec5.mode.retake")) { retake() }
                }
            }
            .navigationTitle(mode.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.close")) { close() }
                }
            }
        }
        .tint(theme.accent)
        .onAppear {
            if picks.isEmpty {
                var made: [PhotoPick] = PhotoPicks.make(from: analysis)
                // Nur Bildschirmfotos (`-shotPhotoMode menu`): der zweite Treffer ist angehakt.
                if ScreenshotSupport.photoModeShot != nil, made.count > 1 { made[1].confirmed = true }
                picks = made
            }
        }
    }

    private func row(_ item: MealItem) -> some View {
        let one: MealAnalysis = PhotoPicks.single(item, from: analysis)
        // Eine Zahl mit „ca.“ statt einer Spanne (Entscheidung Niels 2.12.2026).
        let kcalPart: String = ApproxDisplay.kcalText(one.total.kcal)
        let grams: String = item.grams > 0 ? " · \(item.grams.whole) g" : ""
        return VStack(alignment: .leading, spacing: 2) {
            Text(item.name).fixedSize(horizontal: false, vertical: true)
            if showsValues {
                Text(kcalPart + grams)
                    .font(.caption.monospacedDigit()).foregroundStyle(Color.surfaceSecondary)
            }
        }
    }

    private func book() {
        guard !booked else { return }
        let meals: [Meal] = PhotoPicks.meals(picks, from: analysis, date: date)
        guard !meals.isEmpty else { return }
        booked = true
        // Packungen auf einem Foto gehören zu einer Mahlzeit; Gerichte von der Karte einzeln.
        onBook(meals, mode == .products && meals.count > 1)
        close()
    }
}

// MARK: - 80 Gericht aus Foto oder Text (`PL-EIG` › Neu)

/// Rezept fotografieren oder beschreiben, Zutaten und Mengen prüfen, dann als eigenes Gericht speichern.
struct RecipeImportView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(CoreServices.self) private var core
    @Environment(PlanStore.self) private var planStore

    @State private var draft: RecipeDraft?
    @State private var text = ""
    @State private var showScan = false
    @State private var isLoading = false
    @State private var shotApplied = false
    @State private var failed = false
    @State private var notRecipe = false
    @State private var showPaywall = false
    @State private var showLimit = false
    @State private var showPremium = false
    @State private var showCap = false
    @FocusState private var focused: Bool

    static let maxLength = 600

    private var trimmed: String { text.trimmingCharacters(in: .whitespacesAndNewlines) }

    var body: some View {
        List {
            Section {
                PurposeHeader(text: T("dec5.recipe.purpose"))
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets(top: 0, leading: 4, bottom: 0, trailing: 4))
            }
            if let current = draft {
                editor(current)
            } else {
                sources
            }
        }
        .tint(theme.accent)
        .navigationTitle(T("dec5.recipe.title"))
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            // Nur Bildschirmfotos (`-shotRecipe YES`): Entwurf aus dem Beispiel, wie nach einem Rezept-Foto.
            if ScreenshotSupport.showsRecipeDraft, !shotApplied {
                shotApplied = true
                draft = RecipeImport.draft(from: PhotoModeSamples.analysis(.recipe))
            }
        }
        .fullScreenCover(isPresented: $showScan) {
            ScanFlowView<MealAnalysis, RecipeScanResultView>(
                config: Recipe.scanConfig(mode: .recipe),
                countsAsScan: { analysis in
                    let counts: Bool = RecipeImport.draft(from: analysis) != nil
                    if counts { EstimateQuota.standard.record() }
                    return counts
                },
                rejection: { analysis in
                    RecipeImport.draft(from: analysis) == nil
                        ? ScanRejection(title: T("dec5.mode.none.title"), tip: T("dec5.mode.recipe.none")) : nil
                },
                onClose: { showScan = false }
            ) { scan in
                RecipeScanResultView(scan: scan) { analysis in
                    draft = RecipeImport.draft(from: analysis)
                }
            }
        }
        .sheet(isPresented: $showPaywall) {
            Z2PaywallSheet { showPaywall = false }
        }
        .sheet(isPresented: $showLimit) {
            PhotoLimitSheet(showsPurchase: CameraGate.showsPurchaseHint(plan: planStore.plan),
                            onManual: {}, onPurchase: { showPaywall = true })
        }
        .sheet(isPresented: $showPremium) {
            PremiumExplainSheet(feature: .recipeFromPhoto)
        }
        .sheet(isPresented: $showCap) {
            DailyCapSheet()
        }
    }

    /// Vor jedem KI-Aufruf (Foto oder Text): Premium und faire Tagesgrenze an der einen Stelle (`PremiumGate`).
    private func premiumAllows() -> Bool {
        switch PremiumGate.estimateStart(core) {
        case .premiumNeeded:
            showPremium = true
            return false
        case .dailyCapReached, .notConfigured:
            showCap = true
            return false
        case .allowed:
            return true
        }
    }

    // Foto oder Text

    @ViewBuilder
    private var sources: some View {
        Section {
            Button {
                if premiumAllows() { showScan = true }
            } label: {
                Label(T("dec5.recipe.photo"), systemImage: "camera.fill")
                    .font(.body.weight(.semibold))
                    .frame(maxWidth: .infinity, minHeight: 44)
            }
            .buttonStyle(.borderedProminent)
            .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
        } footer: {
            Text(T("dec5.recipe.photo.d"))
        }
        Section {
            TextField(T("dec5.recipe.text.placeholder"), text: $text, axis: .vertical)
                .lineLimit(3...8)
                .focused($focused)
                .onChange(of: text) { _, new in
                    if new.count > Self.maxLength { text = String(new.prefix(Self.maxLength)) }
                    failed = false
                    notRecipe = false
                }
            if !core.hasAIConsent {
                Text(T("text.consent.short")).font(.footnote).foregroundStyle(Color.surfaceSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                DisclosureGroup(T("text.consent.more")) {
                    ConsentDetails(sections: Z2ConsentGuide.pageSections())
                }
                .font(.footnote)
            }
            Button {
                Task { await estimate() }
            } label: {
                HStack {
                    Label(core.hasAIConsent ? T("dec5.recipe.text.go") : T("text.agreeEstimate"), systemImage: "fork.knife")
                    if isLoading { Spacer(); ProgressView() }
                }
            }
            .disabled(trimmed.count < 3 || isLoading)
            if failed {
                Text(T("text.error")).font(.footnote).foregroundStyle(Color.surfaceSecondary)
            }
            if notRecipe {
                Text(T("dec5.mode.recipe.none")).font(.footnote).foregroundStyle(Color.surfaceSecondary)
            }
        } header: {
            Text(T("dec5.recipe.text"))
        }
    }

    // Prüfen und speichern

    @ViewBuilder
    private func editor(_ current: RecipeDraft) -> some View {
        Section {
            TextField(T("dec5.recipe.name"), text: nameBinding)
            Stepper(T("dec5.recipe.portions", "\(current.portions)"), value: portionsBinding,
                    in: 1...RecipeImport.maxPortions)
        } footer: {
            Text(T("dec5.recipe.check"))
        }
        Section {
            ForEach(Array(current.items.enumerated()), id: \.offset) { pair in
                ingredientRow(index: pair.offset, item: pair.element)
            }
        } header: {
            Text(T("dec5.recipe.ingredients"))
        } footer: {
            Text(T("dec5.recipe.ingredients.d"))
        }
        Section {
            Button {
                save(current)
            } label: {
                Text(T("dec5.recipe.save"))
                    .font(.body.weight(.semibold))
                    .frame(maxWidth: .infinity, minHeight: 44)
            }
            .buttonStyle(.borderedProminent)
            .disabled(!RecipeImport.canSave(current))
            .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
            Button(T("dec5.recipe.discard"), role: .destructive) { draft = nil }
        }
    }

    private func ingredientRow(index: Int, item: MealItem) -> some View {
        HStack {
            Text(item.name).fixedSize(horizontal: false, vertical: true)
            Spacer()
            TextField("0", value: gramsBinding(index), format: .number.precision(.fractionLength(0)))
                .keyboardType(.numberPad)
                .multilineTextAlignment(.trailing)
                .frame(width: 70)
            Text("g").foregroundStyle(Color.surfaceSecondary)
        }
    }

    private var nameBinding: Binding<String> {
        Binding(get: { draft?.name ?? "" }, set: { new in draft?.name = new })
    }

    private var portionsBinding: Binding<Int> {
        Binding(get: { draft?.portions ?? 1 }, set: { new in draft?.portions = new })
    }

    private func gramsBinding(_ index: Int) -> Binding<Double> {
        Binding(
            get: {
                guard let items = draft?.items, items.indices.contains(index) else { return 0 }
                return items[index].grams
            },
            set: { new in
                guard let current = draft else { return }
                draft = RecipeImport.setting(grams: new, of: index, in: current)
            }
        )
    }

    private func save(_ current: RecipeDraft) {
        guard RecipeImport.canSave(current) else { return }
        EntryService(context: context).addAndSave(RecipeImport.dish(from: current))
        Haptics.success()
        dismiss()
    }

    private func estimate() async {
        focused = false
        // Premium und Tagesgrenze vor Zustimmung und Senden (der Kern prüft den Text-Weg nicht).
        guard premiumAllows() else { return }
        if !core.hasAIConsent { core.giveAIConsent() }
        guard core.gate.canScan else { showLimit = true; return }
        isLoading = true
        defer { isLoading = false }
        do {
            let r = try await core.analysis.analyze(
                MealAnalysis.self,
                text: trimmed,
                context: Recipe.analysisContext(mode: .recipe, isText: true)
            )
            // Jede beantwortete Anfrage zählt zur Tagesgrenze (sie hat die KI aufgerufen), wie bei `TextEntrySection`.
            EstimateQuota.standard.record()
            if let made = RecipeImport.draft(from: r) {
                core.gate.recordSuccessfulScan()
                Haptics.success()
                draft = made
            } else {
                notRecipe = true
                Haptics.warning()
            }
        } catch {
            failed = true
            Haptics.warning()
        }
    }
}

/// Ergebnis des Rezept-Fotos: kurze Vorschau, dann „Prüfen“ übernimmt den Entwurf in den Editor.
struct RecipeScanResultView: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.theme) private var theme
    let scan: ScanResult<MealAnalysis>
    let onTake: (MealAnalysis) -> Void

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Text(scan.output.mealName).font(.headline)
                    Text(T("dec5.recipe.found", "\(scan.output.items.count)"))
                        .font(.subheadline).foregroundStyle(Color.surfaceSecondary)
                    if scan.isDemo {
                        Text(T("dec5.mode.demo")).font(.caption).foregroundStyle(Color.surfaceSecondary)
                    }
                }
                Section {
                    Button {
                        onTake(scan.output)
                        scan.close()
                    } label: {
                        Text(T("dec5.recipe.take"))
                            .font(.body.weight(.semibold))
                            .frame(maxWidth: .infinity, minHeight: 44)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(theme.accent)
                    .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                    Button(T("dec5.mode.retake")) { PremiumGate.retake(core, retake: scan.retake, close: scan.close) }
                }
            }
            .navigationTitle(T("dec5.recipe.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.close")) { scan.close() }
                }
            }
        }
    }
}

// MARK: - 164 Vorher-Nachher-Bild (`FS-FOTO`)

/// Erstes und letztes Fortschrittsfoto nebeneinander als ein Bild. Entsteht nur auf dem iPhone; geteilt wird nur über
/// „Teilen“ mit Vorschau. Gewicht ab Werk nicht im Bild. Nie im Schutzfall (`BeforeAfter.allowed`).
struct BeforeAfterSheet: View {
    @Environment(\.theme) private var theme
    @Environment(\.dismiss) private var dismiss
    @Environment(PlanStore.self) private var planStore
    let before: ProgressPhoto
    let after: ProgressPhoto
    let beforeKg: Double?
    let afterKg: Double?
    let files: ProgressPhotoFiles

    @State private var withWeight = false
    @State private var rendered: Image?

    /// Schutzprüfung auch im offenen Blatt (falls sich der Zustand ändert, während es offen ist).
    private var gate: GateState { GateState.current(plan: planStore.plan) }
    private var allowed: Bool { BeforeAfter.allowed(gate) }
    /// Gewicht im Bild nur nach Wahl und nur, wenn der Zustand Zahlen zeigt (nicht zahlenarm).
    private var weightShown: Bool { withWeight && BeforeAfter.showsWeight(gate) }

    var body: some View {
        NavigationStack {
            ScrollView {
                if allowed {
                    content
                } else {
                    Text(T("est6.ba.blocked"))
                        .font(.subheadline)
                        .foregroundStyle(Color.surfaceSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding()
                }
            }
            .navigationTitle(T("dec5.ba.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.close")) { dismiss() }
                }
            }
        }
        .tint(theme.accent)
        .onAppear { render() }
        .onChange(of: withWeight) { _, _ in render() }
        .onChange(of: gate.refreshKey) { _, _ in render() }
    }

    private var content: some View {
        VStack(alignment: .leading, spacing: 16) {
            composed
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            if beforeKg != nil && afterKg != nil && BeforeAfter.showsWeight(gate) {
                Toggle(T("dec5.ba.weight"), isOn: $withWeight)
            }
            Text(T("dec5.ba.private")).font(.footnote).foregroundStyle(Color.surfaceSecondary)
                .fixedSize(horizontal: false, vertical: true)
            if let rendered {
                ShareLink(item: rendered, preview: SharePreview(T("dec5.ba.title"), image: rendered)) {
                    Label(T("dec5.ba.share"), systemImage: "square.and.arrow.up")
                        .frame(maxWidth: .infinity, minHeight: 44)
                }
                .buttonStyle(.bordered).tint(Color.primary)
            }
        }
        .padding()
    }

    private var composed: some View {
        HStack(spacing: 4) {
            half(before, title: T("photos.first"), kg: beforeKg)
            half(after, title: T("photos.last"), kg: afterKg)
        }
        .frame(width: 360, height: 300)
        .background(Color.black)
    }

    private func half(_ photo: ProgressPhoto, title: String, kg: Double?) -> some View {
        ZStack(alignment: .bottomLeading) {
            if let data = files.load(photo.fileName), let image = UIImage(data: data) {
                Image(uiImage: image).resizable().scaledToFill()
                    .frame(width: 178, height: 300).clipped()
            } else {
                Color.gray.frame(width: 178, height: 300)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.caption.weight(.bold))
                Text(caption(photo, kg: kg)).font(.caption2)
            }
            .foregroundStyle(.white)
            .padding(6)
            .background(Color.black.opacity(0.45), in: RoundedRectangle(cornerRadius: 6))
            .padding(6)
        }
    }

    private func caption(_ photo: ProgressPhoto, kg: Double?) -> String {
        let date: String = photo.date.shown(date: .abbreviated, time: .omitted)
        guard weightShown, let kg else { return date }
        return date + " · " + Units.massText(kg)
    }

    @MainActor
    private func render() {
        // Im Schutzfall entsteht kein Bild, auch nicht zum Teilen.
        guard allowed else {
            rendered = nil
            return
        }
        let renderer = ImageRenderer(content: composed)
        renderer.scale = 2
        if let image = renderer.uiImage {
            rendered = Image(uiImage: image)
        } else {
            rendered = nil
        }
    }
}
