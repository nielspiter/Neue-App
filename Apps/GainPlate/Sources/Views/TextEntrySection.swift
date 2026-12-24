import SwiftUI
import SwiftData
import PhotoCore

/// Eintragen per Text ohne Foto („2 Scheiben Brot mit Käse und ein Glas Milch“), Vorlage MacroFactor/Yazio „Beschreiben“.
/// Nutzt den Text-Modus des Kerns; Zustimmung und Bezahlschranke gelten wie beim Foto.
struct TextEntrySection: View {
    @Environment(\.theme) private var theme
    @Environment(CoreServices.self) private var core
    @Environment(PlanStore.self) private var planStore
    @Environment(BookingDraft.self) private var booking: BookingDraft?
    let remainingKcal: Double
    let remainingProtein: Double
    /// Gericht aus Link (Entscheidung des Inhabers 2.12.2026): statt einer Beschreibung ein Link zu einem Rezept oder
    /// Gericht. Hinaus geht nur die bereinigte Adresse (`RecipeLink`), keine Tageswerte; der Vermittler öffnet sie nicht.
    var link: Bool = false
    /// Wege ohne KI (von Hand, Strichcode, Suche): nach einem Fehler, bei der Tagesgrenze und ohne Zugang.
    var onWay: ((NoEstimateWay) -> Void)? = nil
    let onAdd: (MealAnalysis, String) -> Void

    @State private var text = ""
    @State private var isLoading = false
    @State private var result: MealAnalysis?
    @State private var failed = false
    @State private var showPaywall = false
    /// Zustand K (V1): Schätzungen für diesen Zeitraum genutzt; neutral, kein Zähler.
    @State private var showLimit = false
    /// Bezahlmodell 30.11.2026: Text-Schätzung nur im Test und mit Premium; faire Tagesgrenze (`PremiumGate`).
    @State private var showPremium = false
    @State private var showCap = false
    /// Paket P7: Text kommt als Diktat von der Apple Watch.
    @State private var fromWatch = false
    @FocusState private var focused: Bool

    static let maxLength = 200
    /// Eingefügte Links dürfen länger sein; gesendet wird nur die gekürzte, bereinigte Adresse.
    static let maxLinkLength = 1000

    private var trimmed: String { text.trimmingCharacters(in: .whitespacesAndNewlines) }

    private var fieldLimit: Int { link ? Self.maxLinkLength : Self.maxLength }

    /// Darf „Schätzen“ gedrückt werden? Beim Link nur mit erkennbarer Web-Adresse.
    private var canEstimate: Bool {
        if link { return RecipeLink.url(in: trimmed) != nil }
        return trimmed.count >= 3
    }

    var body: some View {
        Section {
            TextField((link ? T("rlink.placeholder") : T("text.placeholder")), text: $text, axis: .vertical)
                .lineLimit(2...4)
                .focused($focused)
                .keyboardType(link ? UIKeyboardType.URL : UIKeyboardType.default)
                .textInputAutocapitalization(link ? TextInputAutocapitalization.never : TextInputAutocapitalization.sentences)
                .autocorrectionDisabled(link)
                .onChange(of: text) { _, new in
                    let limit: Int = fieldLimit
                    if new.count > limit { text = String(new.prefix(limit)) }
                    result = nil
                    failed = false
                }
            // Paket P1 Nr. 8: eigener Mikrofon-Knopf, Spracherkennung nur auf dem iPhone (`OnDeviceDictation`).
            if !link { DictationButton(text: $text, limit: Self.maxLength) }
            if fromWatch {
                Label(T("p7.voice.fromWatch"), systemImage: "applewatch")
                    .font(GPText.caption.font).foregroundStyle(Color.surfaceSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if !core.hasAIConsent {
                // Ein Satz vor dem Knopf, der Rest auf Wunsch (Urteil Runde 1, Punkt 8); nichts geht ohne Tipp hinaus.
                Text(T("text.consent.short")).font(GPText.caption.font).foregroundStyle(Color.surfaceSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                DisclosureGroup(T("text.consent.more")) {
                    Text(T("kern.consent.details")).font(GPText.caption.font).foregroundStyle(Color.surfaceSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .font(GPText.caption.font)
            }
            Button {
                Task { await estimate() }
            } label: {
                HStack {
                    Label(core.hasAIConsent ? T("text.estimate") : T("text.agreeEstimate"), systemImage: "fork.knife")
                    if isLoading { Spacer(); ProgressView() }
                }
            }
            .disabled(!canEstimate || isLoading)

            if failed {
                // Kein Netz oder Zeitüberschreitung: nichts gezählt, nichts eingetragen; „Schätzen“ geht erneut.
                Text(T("text.error")).font(GPText.caption.font).foregroundStyle(Color.surfaceSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                Text(T("rob.error.notCounted")).font(GPText.caption.font).foregroundStyle(Color.surfaceSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                if let onWay {
                    Button {
                        onWay(.manual)
                    } label: {
                        Label(T("pay5.manual"), systemImage: NoEstimateWay.manual.symbol)
                    }
                }
            }
            if let result {
                if result.isFood {
                    resultRow(result)
                } else {
                    Text((link ? T("rlink.notFood") : T("text.notFood"))).font(GPText.caption.font).foregroundStyle(Color.surfaceSecondary)
                }
            }
        } header: {
            HStack(spacing: 6) {
                Text((link ? T("rlink.title") : T("text.title")))
                if PremiumGate.showsMark(hasAccess: PremiumGate.hasAccess(core), gate: GateState.current(plan: planStore.plan)) {
                    PremiumMark()
                }
            }
        } footer: {
            Text((link ? T("rlink.footer") : T("text.footer")))
        }
        .sheet(isPresented: $showPaywall) {
            PaywallView(content: core.paywall) { showPaywall = false }
        }
        .task { await takeWatchText() }
        .sheet(isPresented: $showLimit) {
            PhotoLimitSheet(showsPurchase: CameraGate.showsPurchaseHint(plan: planStore.plan),
                            onManual: { onWay?(.manual) }, onPurchase: { showPaywall = true })
        }
        .sheet(isPresented: $showPremium) {
            PremiumExplainSheet(feature: .textEstimate, onManual: manualAction, onWay: onWay)
        }
        .sheet(isPresented: $showCap) {
            DailyCapSheet(onWay: onWay)
        }
    }

    /// „Von Hand eintragen“ als eigener Weg; `nil`, wenn das Blatt keine Wege ohne KI kennt.
    private var manualAction: (() -> Void)? {
        guard let onWay else { return nil }
        return { onWay(.manual) }
    }

    @ViewBuilder
    private func resultRow(_ r: MealAnalysis) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(r.mealName).font(GPText.section.font)
            // Eine Zahl mit „ca.“ wie nach einem Foto (Entscheidung Niels 2.12.2026); die Spanne geht intern mit ins
            // Tagebuch. Keine Stufe, bei „niedrig“ der Hinweis „Sehr grobe Schätzung“.
            let plate: PlateSpan = MealEstimate.plateSpan(for: r)
            let kcalPart: String = ApproxDisplay.kcalText(MealEstimate.rounded(r.total.kcal))
            let proteinPart: String = ApproxDisplay.gramsText(r.total.protein)
            Text("\(kcalPart) · \(proteinPart) \(T("macro.proteinShort"))")
                .font(GPText.section.font.monospacedDigit())
            // Absicherung K: unter 300 angezeigten kcal immer „Sehr grobe Schätzung“ und der Hinweis ohne „ein Viertel bis
            // ein Drittel“; „Von Hand eintragen“ steht als Weg darunter, keine Pflichtfrage.
            let shownKcal: Double = MealEstimate.rounded(r.total.kcal)
            if ApproxDisplay.showsVeryRough(shown: plate.shown, kcal: shownKcal) {
                Label(T("one.rough"), systemImage: "exclamationmark.circle")
                    .font(GPText.caption.font).foregroundStyle(Color.surfaceSecondary)
            }
            if !r.confidenceReason.isEmpty {
                Text(r.confidenceReason).font(GPText.caption.font).foregroundStyle(Color.surfaceSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Text(ApproxDisplay.textHint(kcal: shownKcal)).font(GPText.caption.font).foregroundStyle(Color.surfaceSecondary)
                .fixedSize(horizontal: false, vertical: true)
            Label(T("origin.short.textEstimate"), systemImage: "text.bubble")
                .font(GPText.caption.font).foregroundStyle(Color.surfaceSecondary)
            if !r.items.isEmpty {
                Text(r.items.map { "\($0.name) (\($0.grams.whole) g)" }.joined(separator: ", "))
                    .font(GPText.caption.font).foregroundStyle(Color.surfaceSecondary)
            }
            if !r.note.isEmpty {
                Text(r.note).font(GPText.caption.font).foregroundStyle(Color.surfaceSecondary)
            }
            Text((link ? T("rlink.check") : T("text.check"))).font(GPText.caption.font).foregroundStyle(Color.surfaceSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        Button(BookingLabel.confirm(booking, fallback: T("quick.add"))) { onAdd(r, trimmed) }
            .fontWeight(.semibold)
        if r.isFood && ApproxDisplay.isSmallShown(MealEstimate.rounded(r.total.kcal)), let onWay {
            Button {
                onWay(.manual)
            } label: {
                Label(T("one.rough.amount"), systemImage: NoEstimateWay.manual.symbol)
            }
        }
    }

    /// Paket P7: wartendes Diktat von der Uhr ins Feld übernehmen. Mit schon gegebener Zustimmung zur KI gleich schätzen
    /// (wie ein Tipp auf „Schätzen“, mit denselben Prüfungen); ohne Zustimmung wartet der Text auf den Tipp.
    /// Eingetragen wird erst mit „Eintragen“, wie bei getipptem Text.
    private func takeWatchText() async {
        guard !link, booking?.mode != .pick, text.isEmpty, let note = WatchVoiceInbox.take() else { return }
        text = String(note.text.prefix(Self.maxLength))
        fromWatch = true
        guard core.hasAIConsent, canEstimate, !P7Shots.voice else { return }
        // Erst das Feld zeigen, dann schätzen (sonst setzt die Textänderung das Ergebnis zurück).
        try? await Task.sleep(nanoseconds: 300_000_000)
        guard !Task.isCancelled, !isLoading, result == nil else { return }
        await estimate()
    }

    private func estimate() async {
        focused = false
        // Der Kern prüft den Text-Weg nicht: Premium und Tagesgrenze hier, vor Zustimmung und Senden.
        switch PremiumGate.estimateStart(core) {
        case .premiumNeeded:
            showPremium = true
            return
        case .dailyCapReached:
            showCap = true
            return
        case .allowed:
            break
        }
        if !core.hasAIConsent { core.giveAIConsent() }
        guard core.gate.canScan else { showLimit = true; return }
        // Neuer Versuch: alter Fehler und altes Ergebnis weg, damit nie zwei Ergebnisse zum Eintragen dastehen.
        failed = false
        result = nil
        isLoading = true
        defer { isLoading = false }
        let message: String
        let context: [String: String]
        if link {
            // Nur die bereinigte Adresse und ein kurzer Titel; ohne erkennbare Adresse geht nichts hinaus.
            guard let linkText = RecipeLink.message(from: trimmed) else { failed = true; return }
            message = linkText
            context = RecipeLink.analysisContext()
        } else {
            message = trimmed
            context = Recipe.analysisContext(remainingKcal: remainingKcal, remainingProtein: remainingProtein, isText: true)
        }
        do {
            let r = try await core.analysis.analyze(MealAnalysis.self, text: message, context: context)
            result = r
            // Jede beantwortete Anfrage zählt zur Tagesgrenze (sie hat die KI aufgerufen).
            EstimateQuota.standard.record()
            if r.isFood { core.gate.recordSuccessfulScan(); Haptics.success() } else { Haptics.warning() }
        } catch {
            failed = true
            Haptics.warning()
        }
    }
}
