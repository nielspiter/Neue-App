import SwiftUI
import PhotoCore

// MARK: - Ansichten

/// Kleines, ruhiges Zeichen neben einer Premium-Funktion.
struct PremiumMark: View {
    @Environment(\.theme) private var theme

    var body: some View {
        Text(T("pay5.mark"))
            .font(GPText.caption.font)
            .foregroundStyle(Color.surfaceSecondary)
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
                    .foregroundStyle(Color.surfaceSecondary)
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
    /// GP-0345: nach dem Teststart aus StoreKit gelesen, ob der Zugang der Test ist (für die Bestätigung).
    @State private var accessInTrial: Bool?

    private var hints: Bool { PremiumGate.showsPurchaseHints(GateState.current(plan: planStore.plan)) }
    private var access: Bool { PremiumGate.hasAccess(core) }

    private var trialLine: String? {
        let days: Int = core.purchases.config.trialDays
        guard days > 0, core.purchases.eligibleForTrial else { return nil }
        return T("pay5.trial", days)
    }

    private var exampleImage: UIImage? {
        guard feature == .photoEstimate || feature == .menuPhoto || feature == .recipeFromPhoto else { return nil }
        guard let path = Bundle.main.path(forResource: "demo-teller", ofType: "jpg") else { return nil }
        return UIImage(contentsOfFile: path)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 8) {
                Image(systemName: feature.symbol)
                    .foregroundStyle(Color.surfaceSecondary)
                    .accessibilityHidden(true)
                Text(feature.title)
                    .font(GPText.title.font)
                if hints && !access { PremiumMark() }
            }
            if access {
                // GP-0345: Test gestartet oder gekauft: ruhige Bestätigung statt „Premium ansehen“; das Blatt schließt sich
                // gleich selbst (`PremiumExplainSheet`, `Z2TrialStart`).
                accessConfirmation
            } else if hints {
                Text(feature.purpose)
                    .font(GPText.body.font)
                    .fixedSize(horizontal: false, vertical: true)
                exampleBox
                if let trialLine {
                    Text(trialLine)
                        .font(GPText.caption.font)
                        .foregroundStyle(Color.surfaceSecondary)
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
                    .foregroundStyle(Color.surfaceSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                // Schutzfall: kein Kaufhinweis, nur der Weg ohne KI.
                Text(T("pay5.calm"))
                    .font(GPText.body.font)
                    .foregroundStyle(Color.surfaceSecondary)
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
            Z2PaywallSheet { showPaywall = false }
                .environment(core)
        }
        .task(id: access) {
            guard access else { return }
            await TrialStatus.refresh()
            accessInTrial = TrialStatus.isInTrial
        }
    }

    private var accessConfirmation: some View {
        Label(Z2TrialStart.confirmation(inTrial: accessInTrial ?? TrialStatus.isInTrial), systemImage: "checkmark.circle.fill")
            .font(GPText.section.font)
            .foregroundStyle(.primary)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var exampleBox: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(T("pay5.example"))
                .font(GPText.caption.font)
                .foregroundStyle(Color.surfaceSecondary)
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
    @Environment(CoreServices.self) private var core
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
        // GP-0345: Test gestartet oder gekauft: Bestätigung ansagen, kurz stehen lassen, dann selbst schließen (statt weiter
        // „Premium ansehen“). `task` endet von selbst, wenn das Blatt vorher von Hand geschlossen wird.
        .task(id: core.purchases.hasAccess) {
            guard Z2TrialStart.closesSheet(hasAccess: core.purchases.hasAccess, open: feature) else { return }
            await TrialStatus.refresh()
            UIAccessibility.post(notification: .announcement, argument: Z2TrialStart.confirmation(inTrial: TrialStatus.isInTrial))
            do {
                try await Task.sleep(nanoseconds: Z2TrialStart.closeDelayNanoseconds)
            } catch {
                return
            }
            dismiss()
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
    @Environment(CoreServices.self) private var core
    @Environment(\.dismiss) private var dismiss
    @Environment(\.theme) private var theme
    var onManual: (() -> Void)? = nil
    /// Alle Wege ohne KI (von Hand, Strichcode, Suche) direkt auf dem Blatt; ersetzt dann die einzelne Taste.
    var onWay: ((NoEstimateWay) -> Void)? = nil

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 16) {
                Image(systemName: Z2ErrorStates.symbol(missingService ? .notConfigured : .dailyLimit))
                    .font(.largeTitle)
                    .foregroundStyle(Color.surfaceSecondary)
                    .accessibilityHidden(true)
                // GP-0103 (D273): in Stufe 2 Karte mit Überschrift und einem ehrlichen Satz (`Z2ErrorStates`), sonst wie bisher.
                if missingService || Z2ErrorStates.isOn() {
                    // GP-0143 (D297): Stufe 2 als Karte mit Schatten, Sätze unverändert.
                    VStack(alignment: .leading, spacing: SurfaceStyle.current.spacing.s) {
                        Text(T(missingService ? Z2ErrorStates.titleKey(.notConfigured) : Z2ErrorStates.titleKey(.dailyLimit)))
                            .font(GPText.section.font)
                            .foregroundColor(SurfaceStyle.current.primaryText.color)
                            .fixedSize(horizontal: false, vertical: true)
                            .accessibilityAddTraits(.isHeader)
                        Text(T(missingService ? Z2ErrorStates.bodyKey(.notConfigured) : Z2ErrorStates.bodyKey(.dailyLimit)))
                            .font(GPText.body.font)
                            .foregroundColor(SurfaceStyle.current.secondaryText.color)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .surfaceCard()
                } else {
                    Text(T("pay5.cap"))
                        .font(GPText.body.font)
                        .fixedSize(horizontal: false, vertical: true)
                }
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

    /// Nachprüfung 28.12. (N1): Dasselbe Blatt nennt den wahren Grund, wenn gar keine Auswertung hinterlegt ist.
    private var missingService: Bool { !PremiumGate.canAnswer(core.analysis) }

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
                PurposeRow(title: T("pay5.overview"), purpose: T("pay5.overview.d"), systemImage: "creditcard")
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
            Z2PaywallSheet { showPaywall = false }
                .environment(core)
        }
    }

    private func featureRow(_ feature: PremiumFeature) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Label(feature.title, systemImage: feature.symbol)
                .font(GPText.section.font)
            Text(feature.purpose)
                .font(GPText.caption.font)
                .foregroundStyle(Color.surfaceSecondary)
                .fixedSize(horizontal: false, vertical: true)
            Text(feature.example)
                .font(GPText.caption.font)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.vertical, 2)
    }
}
