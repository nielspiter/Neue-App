import SwiftUI
import StoreKit
import PhotoCore

// Bezahlmodell (Entscheidung des Inhabers 30.11.2026, 23:08 UTC):
// - Für immer gratis ist nur, was nichts kostet: Tagebuch, Eintragen von Hand, Suche, Strichcode, Gewicht, Verlauf
//   und alles andere ohne KI-Aufruf (außer den unten genannten Planungs-Teilen von Premium).
// - Schätzungen per Foto und per Text nur im 14-Tage-Test und mit Premium. Keine Gratis-Fotos außerhalb des Tests.
// - Faire Tagesgrenze (Festlegung 2.12.2026, Auftrag des Inhabers „sinnvolle Annahmen zur Begrenzung der Kosten“):
//   im 14-Tage-Test höchstens 5, im Abo höchstens 8 Schätzungen am Tag, nur auf diesem iPhone gezählt.
//   Hinweis erst kurz vorher (Test ab der 4., Abo ab der 6.), freundlich, mit den kostenlosen Wegen daneben. Der Vermittler (proxy)
//   kennt keine Nutzer und speichert nichts.
// - Premium-Funktionen stehen sichtbar an ihrem Platz mit einem kleinen Zeichen. Keine Fenster, die von selbst
//   aufgehen, kein Zähler, kein „nur noch heute“. Im Schutzfall gar keine Kaufhinweise (`ProtectionGate.purchaseHints`),
//   nie ein Kaufhinweis nach Gewichtsverlust, verfehltem Ziel oder ausgelassener Mahlzeit.
// Der Test ist das Einführungsangebot von Apple: Wer testet, hat ein laufendes Abo, also `purchases.hasAccess`.

/// Alles, was Premium freischaltet: die zwei Versprechen „Bequemer erfassen“ und „Besser planen“.
enum PremiumFeature: String, CaseIterable, Identifiable {
    case photoEstimate, textEstimate, menuPhoto, recipeFromPhoto
    // Widgets sind gratis (Entscheidung des Inhabers 2.12.2026): kein Premium-Fall „Alle Widgets“ mehr.
    case weekPlan, weeklyAdjust, deepInsights

    var id: String { rawValue }

    enum Promise: String { case capture, plan }

    var promise: Promise {
        switch self {
        case .photoEstimate, .textEstimate, .menuPhoto, .recipeFromPhoto: return .capture
        case .weekPlan, .weeklyAdjust, .deepInsights: return .plan
        }
    }

    /// Ruft die KI auf (kostet je Aufruf Geld) und zählt deshalb zur Tagesgrenze.
    var callsAI: Bool { promise == .capture }

    var title: String {
        switch self {
        case .photoEstimate: return T("pay5.f.photoEstimate")
        case .textEstimate: return T("pay5.f.textEstimate")
        case .menuPhoto: return T("pay5.f.menuPhoto")
        case .recipeFromPhoto: return T("pay5.f.recipeFromPhoto")
        case .weekPlan: return T("pay5.f.weekPlan")
        case .weeklyAdjust: return T("pay5.f.weeklyAdjust")
        case .deepInsights: return T("pay5.f.deepInsights")
        }
    }

    /// Ein Satz, was die Funktion tut.
    var purpose: String {
        switch self {
        case .photoEstimate: return T("pay5.f.photoEstimate.d")
        case .textEstimate: return T("pay5.f.textEstimate.d")
        case .menuPhoto: return T("pay5.f.menuPhoto.d")
        case .recipeFromPhoto: return T("pay5.f.recipeFromPhoto.d")
        case .weekPlan: return T("pay5.f.weekPlan.d")
        case .weeklyAdjust: return T("pay5.f.weeklyAdjust.d")
        case .deepInsights: return T("pay5.f.deepInsights.d")
        }
    }

    /// Ein greifbares Beispiel, das beim Tippen auf das Zeichen erscheint.
    var example: String {
        switch self {
        case .photoEstimate: return T("pay5.f.photoEstimate.ex")
        case .textEstimate: return T("pay5.f.textEstimate.ex")
        case .menuPhoto: return T("pay5.f.menuPhoto.ex")
        case .recipeFromPhoto: return T("pay5.f.recipeFromPhoto.ex")
        case .weekPlan: return T("pay5.f.weekPlan.ex")
        case .weeklyAdjust: return T("pay5.f.weeklyAdjust.ex")
        case .deepInsights: return T("pay5.f.deepInsights.ex")
        }
    }

    var symbol: String {
        switch self {
        case .photoEstimate: return "camera.fill"
        case .textEstimate: return "text.bubble"
        case .menuPhoto: return "menucard"
        case .recipeFromPhoto: return "book.pages"
        case .weekPlan: return "calendar"
        case .weeklyAdjust: return "arrow.triangle.2.circlepath"
        case .deepInsights: return "chart.xyaxis.line"
        }
    }
}

/// Was beim Start einer Schätzung (Foto, Text, Speisekarte, Rezept) passiert.
enum EstimateStart: Equatable {
    case allowed
    /// Ohne Test und ohne Premium: Erklärung mit Beispiel statt Kamera.
    case premiumNeeded
    /// Premium, aber die faire Tagesgrenze ist erreicht: neutraler Satz, kein Kaufhinweis.
    case dailyCapReached
}

/// Die eine Stelle, die über Premium entscheidet. Liest den Zugang aus dem Kern (`Purchases`), ändert ihn nie.
enum PremiumGate {
    /// Faire Obergrenze im Abo: Schätzungen per Foto oder Text je Kalendertag.
    static let dailyCap = 8
    /// Faire Obergrenze im 14-Tage-Test.
    static let trialDailyCap = 5
    /// Ab so vielen schon gemachten Schätzungen erscheint der Hinweis auf die Grenze.
    static let capHintFrom = 6
    static let trialCapHintFrom = 4

    static func cap(inTrial: Bool) -> Int { inTrial ? trialDailyCap : dailyCap }

    /// Hinweis auf die Tagesgrenze nur kurz vorher, nie vorher.
    static func showsCapHint(usedToday: Int, inTrial: Bool) -> Bool {
        usedToday >= (inTrial ? trialCapHintFrom : capHintFrom)
    }
    /// Gratis-Schätzungen außerhalb des Tests. Der Kern braucht dafür `AppConfig(freeScans: 0)`.
    static let freeEstimates = 0

    static func isUnlocked(_ feature: PremiumFeature, hasAccess: Bool) -> Bool {
        hasAccess
    }

    static func estimateStart(hasAccess: Bool, usedToday: Int, inTrial: Bool = false) -> EstimateStart {
        guard hasAccess else { return .premiumNeeded }
        return usedToday >= cap(inTrial: inTrial) ? .dailyCapReached : .allowed
    }

    /// Kaufhinweise (Zeichen, „Premium ansehen“, Gutschein) nur ohne Schutzfall.
    static func showsPurchaseHints(_ gate: GateState) -> Bool {
        ProtectionGate.shows(.purchaseHints, gate)
    }

    /// Kleines „Premium“-Zeichen an einer Funktion: nur ohne Zugang und ohne Schutzfall.
    static func showsMark(hasAccess: Bool, gate: GateState) -> Bool {
        !hasAccess && showsPurchaseHints(gate)
    }

    /// Wochen-Abgleich: ein Hinweis auf Premium nur, wenn die Woche nach Plan oder besser lief. Nie nach
    /// Gewichtsverlust oder einem verfehlten Ziel.
    static func allowsHintInWeeklyCheck(actualPerWeek: Double, plannedPerWeek: Double, gate: GateState) -> Bool {
        guard showsPurchaseHints(gate) else { return false }
        return actualPerWeek >= 0 && actualPerWeek >= plannedPerWeek
    }

    /// Zugang jetzt: Test oder Abo (aus dem Kern). Bildschirmfotos zeigen Premium, außer mit `-shotFree YES`.
    @MainActor
    static func hasAccess(_ core: CoreServices) -> Bool {
        core.purchases.hasAccess || premiumForShots
    }

    /// Start einer Schätzung mit dem Zähler dieses iPhones.
    @MainActor
    static func estimateStart(_ core: CoreServices, quota: EstimateQuota = .standard, now: Date = .now) -> EstimateStart {
        estimateStart(hasAccess: hasAccess(core), usedToday: quota.usedToday(now: now), inTrial: TrialStatus.isInTrial)
    }

    /// Grenze, die heute für dieses iPhone gilt.
    static var currentCap: Int { cap(inTrial: TrialStatus.isInTrial) }

    // MARK: Nur für Bildschirmfotos

    static var premiumForShots: Bool {
        let defaults = UserDefaults.standard
        return defaults.object(forKey: "shotStage") != nil && !defaults.bool(forKey: "shotFree")
    }

    /// `-shotPremiumInfo photoEstimate|weekPlan|…`: Erklärung gleich öffnen.
    static var shotInfo: PremiumFeature? {
        PremiumFeature(rawValue: UserDefaults.standard.string(forKey: "shotPremiumInfo") ?? "")
    }

    /// `-shotDailyCap YES`: Satz zur Tagesgrenze zeigen.
    static var shotDailyCap: Bool { UserDefaults.standard.bool(forKey: "shotDailyCap") }
}

/// Ob das laufende Abo gerade im kostenlosen Test ist (Einführungsangebot von Apple). Liest nur StoreKit auf diesem
/// iPhone und merkt sich das Ergebnis; ohne Antwort gilt „kein Test“ (die höhere Grenze, nie strenger als nötig).
enum TrialStatus {
    static let key = "gain.premium.inTrial"

    static var isInTrial: Bool { UserDefaults.standard.bool(forKey: key) }

    @MainActor
    static func refresh() async {
        var trial = false
        for await result in StoreKit.Transaction.currentEntitlements {
            guard case .verified(let transaction) = result else { continue }
            guard transaction.productID.hasPrefix("gainplate.premium") else { continue }
            if isIntroductory(transaction) { trial = true }
        }
        UserDefaults.standard.set(trial, forKey: key)
    }

    private static func isIntroductory(_ transaction: StoreKit.Transaction) -> Bool {
        if #available(iOS 17.2, *) {
            return transaction.offer?.type == .introductory
        }
        return transaction.offerType == .introductory
    }
}

/// Zählt Schätzungen per Foto und Text je Kalendertag, nur auf diesem iPhone. Kein Server, keine Kennung.
struct EstimateQuota {
    static let dayKey = "gain.premium.estimateDay"
    static let countKey = "gain.premium.estimateCount"
    static let standard = EstimateQuota(defaults: .standard)

    let defaults: UserDefaults
    var calendar: Calendar = .current

    func usedToday(now: Date = .now) -> Int {
        let today: Double = calendar.startOfDay(for: now).timeIntervalSince1970
        let stored: Double = defaults.double(forKey: Self.dayKey)
        guard stored == today else { return 0 }
        return defaults.integer(forKey: Self.countKey)
    }

    /// Nach einer gelungenen Schätzung aufrufen. Ein neuer Tag beginnt bei null.
    func record(now: Date = .now) {
        let today: Double = calendar.startOfDay(for: now).timeIntervalSince1970
        let used: Int = usedToday(now: now)
        defaults.set(today, forKey: Self.dayKey)
        defaults.set(used + 1, forKey: Self.countKey)
    }
}

// MARK: - Ansichten

/// Kleines, ruhiges Zeichen neben einer Premium-Funktion.
struct PremiumMark: View {
    @Environment(\.theme) private var theme

    var body: some View {
        Text(T("pay5.mark"))
            .font(GPText.caption.font)
            .foregroundStyle(.secondary)
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .background(Color(uiColor: .tertiarySystemFill), in: RoundedRectangle(cornerRadius: GPRadius.tag, style: .continuous))
            .accessibilityLabel(T("pay5.mark.a11y"))
    }
}

/// „Gutschein einlösen“: Apples Blatt für Angebotscodes (z. B. ein Monat Premium gratis). Wirkt erst, wenn in
/// App Store Connect Angebotscodes angelegt sind.
struct GiftCodeButton: View {
    @Environment(CoreServices.self) private var core
    @State private var redeem = false

    var body: some View {
        Button {
            redeem = true
        } label: {
            // Ehrlich, ohne festen Codenamen: Der Code kommt von Apple und ersetzt den Test (App Store Connect).
            VStack(alignment: .leading, spacing: 2) {
                Label(T("pay5.code"), systemImage: "giftcard")
                Text(T("pay5.code.d"))
                    .font(GPText.caption.font)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .offerCodeRedemption(isPresented: $redeem) { _ in
            Task { await core.purchases.refreshEntitlements() }
        }
    }
}

/// Erklärung einer Premium-Funktion mit Beispiel. Kaufknopf und Gutschein nur ohne Schutzfall.
struct PremiumExplainView: View {
    @Environment(CoreServices.self) private var core
    @Environment(PlanStore.self) private var planStore
    @Environment(\.theme) private var theme
    let feature: PremiumFeature
    /// „Von Hand eintragen“ (bei Foto und Text).
    var onManual: (() -> Void)? = nil
    /// Weitere Wege ohne KI (Strichcode, Suche), gleich unter „Von Hand eintragen“.
    var onWay: ((NoEstimateWay) -> Void)? = nil

    @State private var showPaywall = false

    private var hints: Bool { PremiumGate.showsPurchaseHints(GateState.current(plan: planStore.plan)) }

    private var trialLine: String? {
        let days: Int = core.purchases.config.trialDays
        guard days > 0, core.purchases.eligibleForTrial else { return nil }
        return T("pay5.trial", days)
    }

    private var exampleImage: UIImage? {
        guard feature == .photoEstimate || feature == .menuPhoto || feature == .recipeFromPhoto else { return nil }
        guard let path = Bundle.main.path(forResource: "demo-scan", ofType: "jpg") else { return nil }
        return UIImage(contentsOfFile: path)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 8) {
                Image(systemName: feature.symbol)
                    .foregroundStyle(.secondary)
                    .accessibilityHidden(true)
                Text(feature.title)
                    .font(GPText.title.font)
                if hints { PremiumMark() }
            }
            if hints {
                Text(feature.purpose)
                    .font(GPText.body.font)
                    .fixedSize(horizontal: false, vertical: true)
                exampleBox
                if let trialLine {
                    Text(trialLine)
                        .font(GPText.caption.font)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Button {
                    showPaywall = true
                } label: {
                    Text(T("pay5.open"))
                        .font(GPText.section.font)
                        .frame(maxWidth: .infinity, minHeight: 48)
                }
                .buttonStyle(.primary)
                if let onManual {
                    Button(action: onManual) {
                        Text(T("pay5.manual")).frame(maxWidth: .infinity, minHeight: 44)
                    }
                    .buttonStyle(.bordered).tint(Color.primary)
                }
                if let onWay {
                    NoEstimateWaysView(ways: [.barcode, .search], onWay: onWay)
                }
                GiftCodeButton()
                    .font(.footnote.weight(.semibold))
                Text(T("pay5.free.short"))
                    .font(GPText.caption.font)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                // Schutzfall: kein Kaufhinweis, nur der Weg ohne KI.
                Text(T("pay5.calm"))
                    .font(GPText.body.font)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                if let onManual {
                    Button(action: onManual) {
                        Text(T("pay5.manual"))
                            .font(GPText.section.font)
                            .frame(maxWidth: .infinity, minHeight: 48)
                    }
                    .buttonStyle(.primary)
                }
                if let onWay {
                    NoEstimateWaysView(ways: [.barcode, .search], onWay: onWay)
                }
            }
        }
        .sheet(isPresented: $showPaywall) {
            PaywallView(content: core.paywall) { showPaywall = false }
                .environment(core)
        }
    }

    private var exampleBox: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(T("pay5.example"))
                .font(GPText.caption.font)
                .foregroundStyle(.secondary)
            HStack(alignment: .top, spacing: 12) {
                if let image = exampleImage {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 72, height: 72)
                        .clipShape(RoundedRectangle(cornerRadius: GPRadius.control, style: .continuous))
                        .accessibilityHidden(true)
                }
                Text(feature.example)
                    .font(GPText.body.font)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(GPSpace.outer)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.cardBackground, in: RoundedRectangle(cornerRadius: GPRadius.card, style: .continuous))
    }
}

/// Blatt mit der Erklärung (z. B. nach dem Tipp auf den Foto-Knopf ohne Test und ohne Premium).
struct PremiumExplainSheet: View {
    @Environment(\.dismiss) private var dismiss
    let feature: PremiumFeature
    var onManual: (() -> Void)? = nil
    /// Strichcode und Suche als weitere Wege ohne KI (`NoEstimateWay`).
    var onWay: ((NoEstimateWay) -> Void)? = nil

    var body: some View {
        NavigationStack {
            ScrollView {
                PremiumExplainView(feature: feature, onManual: manual, onWay: way)
                    .padding(GPSpace.outer)
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.close")) { dismiss() }
                }
            }
        }
        .presentationDetents([.large])
    }

    private var manual: (() -> Void)? {
        guard let onManual else { return nil }
        return {
            dismiss()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { onManual() }
        }
    }

    /// Erst das Blatt schließen, dann den Weg öffnen (sonst geht das zweite Blatt verloren).
    private var way: ((NoEstimateWay) -> Void)? {
        guard let onWay else { return nil }
        return { (chosen: NoEstimateWay) in
            dismiss()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { onWay(chosen) }
        }
    }
}

/// Faire Tagesgrenze erreicht: neutral, kein Zähler, kein Kaufhinweis.
struct DailyCapSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.theme) private var theme
    var onManual: (() -> Void)? = nil
    /// Alle Wege ohne KI (von Hand, Strichcode, Suche) direkt auf dem Blatt; ersetzt dann die einzelne Taste.
    var onWay: ((NoEstimateWay) -> Void)? = nil

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 16) {
                Image(systemName: "moon.stars")
                    .font(.largeTitle)
                    .foregroundStyle(.secondary)
                    .accessibilityHidden(true)
                Text(T("pay5.cap"))
                    .font(GPText.body.font)
                    .fixedSize(horizontal: false, vertical: true)
                if let onWay {
                    NoEstimateWaysView { (chosen: NoEstimateWay) in
                        dismiss()
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { onWay(chosen) }
                    }
                } else if let onManual {
                    Button {
                        dismiss()
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { onManual() }
                    } label: {
                        Text(T("pay5.manual"))
                            .font(GPText.section.font)
                            .frame(maxWidth: .infinity, minHeight: 48)
                    }
                    .buttonStyle(.primary)
                }
                Spacer(minLength: 0)
            }
            .padding(GPSpace.outer)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.close")) { dismiss() }
                }
            }
        }
        // Mit drei Wegen braucht das Blatt etwas mehr Höhe.
        .presentationDetents(detents)
        // Paket P7 (Nr. 37): auf dem iPad ein kompaktes Formular in der Mitte statt einer großen Seite.
        .gpFormSheet()
    }

    private var detents: Set<PresentationDetent> {
        if onWay == nil { return [.medium] }
        return [.medium, .large]
    }
}

/// Premium-Bereich an seinem Platz: mit Zugang der Inhalt, sonst die Erklärung mit Beispiel (kein Fenster von selbst).
struct PremiumLocked<Content: View>: View {
    @Environment(CoreServices.self) private var core
    let feature: PremiumFeature
    @ViewBuilder let content: () -> Content

    var body: some View {
        if PremiumGate.isUnlocked(feature, hasAccess: PremiumGate.hasAccess(core)) {
            content()
        } else {
            ScrollView {
                PremiumExplainView(feature: feature)
                    .padding(GPSpace.outer)
            }
            .navigationTitle(feature.title)
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

/// App und Daten › Abo: was Premium enthält, Stand und „Gutschein einlösen“. Steht direkt über dem Abo-Block des Kerns
/// (Kaufen, Wiederherstellen, Kündigen). Im Schutzfall ohne Kaufhinweise.
struct PremiumSubscriptionSection: View {
    @Environment(CoreServices.self) private var core
    @Environment(PlanStore.self) private var planStore

    var body: some View {
        let access: Bool = PremiumGate.hasAccess(core)
        let hints: Bool = PremiumGate.showsPurchaseHints(GateState.current(plan: planStore.plan))
        Section {
            NavigationLink {
                PremiumOverviewView()
            } label: {
                PurposeRow(title: T("pay5.overview"), purpose: T("pay5.overview.d"), systemImage: "sparkles")
            }
            if access || hints {
                GiftCodeButton()
            }
        } header: {
            Text(T("pay5.section"))
        } footer: {
            Text(access ? T("pay5.section.footer.access", PremiumGate.currentCap) : T("pay5.free.short"))
        }
    }
}

/// Übersicht: die zwei Versprechen mit je einem Beispiel und was immer gratis bleibt.
struct PremiumOverviewView: View {
    @Environment(CoreServices.self) private var core
    @Environment(PlanStore.self) private var planStore
    @State private var showPaywall = false

    // Speisekarte und Rezept per Foto sind gebaut (`PhotoModes`) und stehen darum mit in der Übersicht.
    private let shown: [PremiumFeature] = [.photoEstimate, .textEstimate, .menuPhoto, .recipeFromPhoto,
                                           .weekPlan, .weeklyAdjust, .deepInsights]

    var body: some View {
        let access: Bool = PremiumGate.hasAccess(core)
        let hints: Bool = PremiumGate.showsPurchaseHints(GateState.current(plan: planStore.plan))
        List {
            Section {
                PurposeHeader(text: T("pay5.overview.d"))
                    .listRowBackground(Color.clear)
            }
            Section(T("pay5.promise.capture")) {
                ForEach(shown.filter { $0.promise == .capture }) { featureRow($0) }
            }
            Section(T("pay5.promise.plan")) {
                ForEach(shown.filter { $0.promise == .plan }) { featureRow($0) }
            }
            Section {
                Text(T("pay5.free.long"))
                    .font(GPText.body.font)
                    .fixedSize(horizontal: false, vertical: true)
            } header: {
                Text(T("pay5.free.title"))
            } footer: {
                Text(T("pay5.cap.note", PremiumGate.trialDailyCap, PremiumGate.dailyCap))
            }
            if !access && hints {
                Section {
                    Button(T("pay5.open")) { showPaywall = true }
                        .fontWeight(.semibold)
                    GiftCodeButton()
                }
            }
        }
        .navigationTitle(T("pay5.overview"))
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showPaywall) {
            PaywallView(content: core.paywall) { showPaywall = false }
                .environment(core)
        }
    }

    private func featureRow(_ feature: PremiumFeature) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Label(feature.title, systemImage: feature.symbol)
                .font(GPText.section.font)
            Text(feature.purpose)
                .font(GPText.caption.font)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            Text(feature.example)
                .font(GPText.caption.font)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.vertical, 2)
    }
}
