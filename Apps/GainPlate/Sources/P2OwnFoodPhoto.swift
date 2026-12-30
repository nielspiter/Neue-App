import SwiftUI
import PhotoCore

// Paket P2 (Nr. 14): eigenes Lebensmittel per KI aus Fotos (Vorderseite und Nährwert-Etikett). Derselbe Foto-Ablauf
// wie die anderen Foto-Arten (Zustimmung, Premium, faire Tagesgrenze); der Vermittler bekommt dazu nur die Art
// `scan_kind = own_food` (Rezept in `proxy/src/recipes/gainplate.ts`). Gespeichert wird nichts von selbst: Die Werte
// landen im Formular „Eigenes Lebensmittel“ und werden dort geprüft und erst mit „Sichern“ gespeichert.

enum OwnFoodPhoto {
    /// Art der Auswertung im Zusammenhang (`PhotoMode.contextKey`), Datenblatt in APP.md.
    static let scanKind = "own_food"
    /// Herkunft des eigenen Lebensmittels („Von der KI aus Fotos gelesen, bitte prüfen“).
    static let source = "photoAI"

    /// Zusammenhang an den Vermittler: nur die Art. Keine Tageswerte, kein Gewicht, kein Ziel, kein Tagebuch.
    static func analysisContext() -> [String: String] {
        [PhotoMode.contextKey: scanKind]
    }

    /// Erst die Vorderseite, dann (freiwillig, aber empfohlen) das Nährwert-Etikett; kleine Schrift, also 2048 Pixel.
    static func scanConfig() -> ScanFlowConfig {
        ScanFlowConfig(
            title: T("p2.ai.title"),
            tips: [T("p2.ai.tip")],
            analyzingSteps: [T("p2.ai.step1"), T("p2.ai.step2")],
            extraShots: [ExtraShot(title: T("p2.ai.label.title"), hint: T("p2.ai.label.hint"))],
            // GP-0388: Den Zugang prüft die App vor der Kamera (`PremiumGate.estimateStart`). Ohne diese Angabe zeigte der Kern
            // im Ablauf seine eigene Bezahlseite.
            isFreeOfCharge: true,
            sendsFineDetail: true,
            context: { analysisContext() },
            capturePrivacyLine: Z2CapturePrivacy.line(fineDetail: true),
            captureStyle: .framed(circle: false),
            capturePrivacyShort: Z2CapturePrivacy.short(fineDetail: true),
            consentGuide: Z2ConsentGuide.guide()
        )
    }

    /// Entwurf aus der Antwort: der erste Posten mit Menge und Kalorien, Werte auf 100 g (bzw. 100 ml) umgerechnet.
    /// Die Portion laut Packung steht im Feld `household_measure` (z. B. „1 Riegel (45 g)“). Ohne brauchbaren Posten nil.
    static func draft(from analysis: MealAnalysis) -> OwnFoodDraft? {
        guard analysis.isFood,
              let item = analysis.items.first(where: { $0.grams > 0 && $0.kcal > 0 }) else { return nil }
        let portion = Nutrients(kcal: item.kcal, protein: item.protein, carbs: item.carbs, fat: item.fat)
        let raw = OwnFoodMath.per100(fromPortion: portion, grams: item.grams)
        func r(_ v: Double) -> Double { (v * 10).rounded() / 10 }
        let per100 = Nutrients(kcal: raw.kcal.rounded(), protein: r(raw.protein), carbs: r(raw.carbs), fat: r(raw.fat))
        let named = item.name.trimmingCharacters(in: .whitespacesAndNewlines)
        let name = named.isEmpty ? analysis.mealName.trimmingCharacters(in: .whitespacesAndNewlines) : named
        let measure = item.household ?? ""
        let serving = OpenFoodFacts.servingGrams(measure) ?? 0
        let liquid = OpenFoodFacts.unit(servingSize: measure, quantity: nil) == .milliliters
        return OwnFoodDraft(name: name, per100: per100, servingGrams: serving,
                            servingName: serving > 0 ? servingName(measure) : "", isLiquid: liquid, source: source)
    }

    /// „1 Riegel (45 g)“ → „1 Riegel“; ohne Klammer der ganze Text ohne die Grammzahl am Ende.
    static func servingName(_ measure: String) -> String {
        let text = measure.trimmingCharacters(in: .whitespacesAndNewlines)
        if let open = text.firstIndex(of: "(") {
            return String(text[..<open]).trimmingCharacters(in: .whitespacesAndNewlines)
        }
        return ""
    }
}

/// Abschnitt im Formular „Eigenes Lebensmittel“: Knopf „Aus Fotos lesen (KI)“ mit Prüfung von Premium und Tagesgrenze.
struct OwnFoodPhotoSection: View {
    @Environment(CoreServices.self) private var core
    let onDraft: (OwnFoodDraft) -> Void

    @State private var showScan = false
    @State private var showPremium = false
    @State private var showCap = false

    var body: some View {
        Section {
            button
        } footer: {
            Text(T("p2.ai.footer"))
        }
    }

    /// Knopf mit seinen Blättern (am Knopf, nicht am Abschnitt, damit jedes Blatt genau einmal erscheint).
    private var button: some View {
        Button {
            start()
        } label: {
            Label(T("p2.ai.button"), systemImage: "camera.viewfinder")
        }
        .fullScreenCover(isPresented: $showScan) {
            ScanFlowView<MealAnalysis, OwnFoodPhotoResultView>(
                config: OwnFoodPhoto.scanConfig(),
                countsAsScan: { analysis in
                    // Faire Tagesgrenze: nur eine brauchbare Auswertung zählt, nur auf diesem iPhone (`EstimateQuota`).
                    let counts: Bool = OwnFoodPhoto.draft(from: analysis) != nil
                    if counts { EstimateQuota.standard.record() }
                    return counts
                },
                rejection: { analysis in
                    OwnFoodPhoto.draft(from: analysis) == nil
                        ? ScanRejection(title: T("dec5.mode.none.title"), tip: T("p2.ai.none")) : nil
                },
                onClose: { showScan = false }
            ) { scan in
                OwnFoodPhotoResultView(scan: scan) { draft in onDraft(draft) }
            }
        }
        .sheet(isPresented: $showPremium) {
            PremiumExplainSheet(feature: .photoEstimate)
        }
        .sheet(isPresented: $showCap) {
            DailyCapSheet()
        }
    }

    /// Vor jedem KI-Aufruf: Premium und faire Tagesgrenze an der einen Stelle (`PremiumGate`).
    private func start() {
        switch PremiumGate.estimateStart(core) {
        case .premiumNeeded:
            showPremium = true
        case .dailyCapReached, .notConfigured:
            showCap = true
        case .allowed:
            showScan = true
        }
    }
}

/// Ergebnis: gelesener Name und Werte je 100 g, „Übernehmen und prüfen“ oder neues Foto.
struct OwnFoodPhotoResultView: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.theme) private var theme
    let scan: ScanResult<MealAnalysis>
    let onTake: (OwnFoodDraft) -> Void

    var body: some View {
        NavigationStack {
            List {
                if let draft = OwnFoodPhoto.draft(from: scan.output) {
                    Section {
                        Text(draft.name.isEmpty ? T("lib7.food.defaultName") : draft.name).font(.headline)
                        LabeledContent(T("p2.ai.per100", draft.isLiquid ? "ml" : "g"),
                                       value: T("log.macros", draft.per100.kcal.whole, draft.per100.protein.whole,
                                                draft.per100.fat.whole, draft.per100.carbs.whole))
                            .monospacedDigit()
                        if draft.servingGrams > 0 {
                            LabeledContent(T("lib7.food.serving"),
                                           value: "\(draft.servingGrams.whole) \(draft.isLiquid ? "ml" : "g")")
                        }
                        if scan.isDemo {
                            Text(T("dec5.mode.demo")).font(.caption).foregroundStyle(Color.surfaceSecondary)
                        }
                    } footer: {
                        Text(T("p2.ai.check"))
                    }
                    Section {
                        Button {
                            onTake(draft)
                            scan.close()
                        } label: {
                            Text(T("p2.ai.take"))
                                .font(.body.weight(.semibold))
                                .frame(maxWidth: .infinity, minHeight: 44)
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(theme.accent)
                        .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                        Button(T("dec5.mode.retake")) { PremiumGate.retake(core, retake: scan.retake, close: scan.close) }
                    }
                }
            }
            .navigationTitle(T("p2.ai.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { scan.close() } }
            }
        }
    }
}
