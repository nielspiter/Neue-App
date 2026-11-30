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
    @FocusState private var focused: Bool

    static let maxLength = 200

    private var trimmed: String { text.trimmingCharacters(in: .whitespacesAndNewlines) }

    var body: some View {
        Section {
            TextField(T("text.placeholder"), text: $text, axis: .vertical)
                .lineLimit(2...4)
                .focused($focused)
                .onChange(of: text) { _, new in
                    if new.count > Self.maxLength { text = String(new.prefix(Self.maxLength)) }
                    result = nil
                    failed = false
                }
            if !core.hasAIConsent {
                // Ein Satz vor dem Knopf, der Rest auf Wunsch (Urteil Runde 1, Punkt 8); nichts geht ohne Tipp hinaus.
                Text(T("text.consent.short")).font(.footnote).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                DisclosureGroup(T("text.consent.more")) {
                    Text(T("kern.consent.details")).font(.footnote).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .font(.footnote)
            }
            Button {
                Task { await estimate() }
            } label: {
                HStack {
                    Label(core.hasAIConsent ? T("text.estimate") : T("text.agreeEstimate"), systemImage: "sparkles")
                    if isLoading { Spacer(); ProgressView() }
                }
            }
            .disabled(trimmed.count < 3 || isLoading)

            if failed {
                Text(T("text.error")).font(.footnote).foregroundStyle(.secondary)
            }
            if let result {
                if result.isFood {
                    resultRow(result)
                } else {
                    Text(T("text.notFood")).font(.footnote).foregroundStyle(.secondary)
                }
            }
        } header: {
            HStack(spacing: 6) {
                Text(T("text.title"))
                if PremiumGate.showsMark(hasAccess: PremiumGate.hasAccess(core), gate: GateState.current(plan: planStore.plan)) {
                    PremiumMark()
                }
            }
        } footer: {
            Text(T("text.footer"))
        }
        .sheet(isPresented: $showPaywall) {
            PaywallView(content: core.paywall) { showPaywall = false }
        }
        .sheet(isPresented: $showLimit) {
            PhotoLimitSheet(showsPurchase: CameraGate.showsPurchaseHint(plan: planStore.plan),
                            onManual: {}, onPurchase: { showPaywall = true })
        }
        .sheet(isPresented: $showPremium) {
            PremiumExplainSheet(feature: .textEstimate)
        }
        .sheet(isPresented: $showCap) {
            DailyCapSheet()
        }
    }

    @ViewBuilder
    private func resultRow(_ r: MealAnalysis) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(r.mealName).font(theme.font(.headline, weight: .semibold))
            // Gleiche Spanne und Stufe wie nach einem Foto; ins Tagebuch geht sie mit (Lehre 1 der Prüfungen).
            let span = MealEstimate.span(for: r)
            let protein = MealEstimate.proteinSpan(for: r)
            Text("\(T("kcal.span", span.low.whole, span.high.whole)) · \(T("protein.span", protein.low.whole, protein.high.whole)) \(T("macro.proteinShort"))")
                .font(.subheadline.weight(.semibold).monospacedDigit())
            ConfidenceBadge(span.shown, reason: r.confidenceReason.isEmpty ? nil : r.confidenceReason)
            // Eiweiß mit eigener Stufe, gleiche Regel wie nach einem Foto.
            let proteinLevel: Confidence = MealEstimate.plateSpan(for: r).proteinShown
            Label(T("est6.protein.level", proteinLevel.title), systemImage: proteinLevel.systemImage)
                .font(.caption).foregroundStyle(.secondary)
            Label(T("origin.text", span.shown.title), systemImage: "sparkles")
                .font(.caption).foregroundStyle(.secondary)
            if !r.items.isEmpty {
                Text(r.items.map { "\($0.name) (\($0.grams.whole) g)" }.joined(separator: ", "))
                    .font(.caption).foregroundStyle(.secondary)
            }
            if !r.note.isEmpty {
                Text(r.note).font(.caption).foregroundStyle(.secondary)
            }
            Text(T("text.check")).font(.caption).foregroundStyle(.secondary)
        }
        Button(BookingLabel.confirm(booking, fallback: T("quick.add"))) { onAdd(r, trimmed) }
            .fontWeight(.semibold)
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
        isLoading = true
        defer { isLoading = false }
        do {
            let r = try await core.analysis.analyze(
                MealAnalysis.self,
                text: trimmed,
                context: Recipe.analysisContext(remainingKcal: remainingKcal, remainingProtein: remainingProtein, isText: true)
            )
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
