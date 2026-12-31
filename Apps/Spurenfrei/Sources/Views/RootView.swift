import SwiftUI
import SwiftData
import Combine
import PhotoCore

struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @Environment(\.scenePhase) private var scenePhase
    @State private var tab = "check"
    @State private var showScan = false
    /// Gewählte Art: Zutatenliste, Gericht oder Speisekarte. Geht als Hinweis an die KI (Datenblatt in APP.md).
    @State private var scanMode: CheckKind = .label
    @Query private var checks: [Check]

    var body: some View {
        TabShell(
            tabs: [
                ShellTab(id: "check", title: T("tab.check"), systemImage: RootView.checkSymbol) {
                    // Lauf 12 (Aufräumen): `onShowShelf` entfällt (war ungenutzt); den Weg zu „Produkte“ öffnet jetzt
                    // das Antippen der Erinnerung (`ReminderTapRouter`).
                    ShieldView(onScan: { scan($0) }, onShowProfile: { tab = "profile" }, onShowCard: { tab = "card" })
                },
                ShellTab(id: "shelf", title: T("tab.shelf"), systemImage: RootView.shelfSymbol) {
                    ShelfView(onScan: { scan(.label) })
                },
                ShellTab(id: "card", title: T("tab.card"), systemImage: "person.text.rectangle") {
                    AllergyCardScreen()
                },
                ShellTab(id: "profile", title: T("tab.profile"), systemImage: "person.crop.circle") {
                    ProfileScreen()
                }
            ],
            selection: $tab,
            scanLabel: T("scan.button"),
            // Flache Leiste ohne Zusatzknopf: Die Kamera öffnet der Sucher auf „Prüfen“ (D1).
            hidesScanButtonOn: ["check", "shelf", "card", "profile"],
            onScan: { scan(.label) }
        )
        .badgeCelebration(store: badges)
        .onAppear {
            if let start = ScreenshotSupport.startTab { tab = start }
            ScreenshotSupport.seedIfRequested(context: context, badges: badges)
            if SpurenfreiStore.isTemporary { SaveNotice.shared.show(.store) }
            DataWipe.finishPending(in: context)
        }
        // An anderer Stelle weitergemacht: „Rückgängig“ hat ausgedient.
        .onChange(of: tab) { _, _ in UndoCenter.shared.clear() }
        .onChange(of: showScan) { _, open in if open { UndoCenter.shared.clear() } }
        .saveAlert(saveNotice, kind: SaveNotice.shared.kind)
        .fullScreenCover(isPresented: $showScan) {
            ScanGate(onClose: { showScan = false }) {
                ScanFlowView<AllergenAnalysis, CheckResultView>(
                    config: AppRecipe.scanConfig(mode: scanMode),
                    countsAsScan: { $0.isUsable },
                    onClose: { showScan = false }
                ) { scan in
                    CheckResultView(
                        images: scan.images, analysis: scan.output.cleaned, isDemo: scan.isDemo,
                        onRetake: scan.retake,
                        onShowCard: {
                            tab = "card"
                            scan.close()
                        },
                        onDone: scan.close
                    )
                }
            }
        }
        .reviewPrompt(core: core, isBusy: showScan)
        .onChange(of: checks.count, initial: true) { RecheckReminder.reschedule(checks: checks) }
        // Erlaubnis für Mitteilungen schon beim Start und bei jeder Rückkehr abgleichen, nicht erst im Profil (G7).
        .task { await syncReminder() }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                Task { await syncReminder() }
                openShelfIfReminderTapped()
            }
        }
        // Lauf 12 (Y1): Erinnerung angetippt → „Produkte“ (auch beim Kaltstart über den gemerkten Wunsch).
        .onAppear { openShelfIfReminderTapped() }
        .onReceive(NotificationCenter.default.publisher(for: ReminderTapRouter.openShelf)) { _ in
            openShelfIfReminderTapped()
        }
        .onChange(of: core.wantsImmediateScan, initial: true) { _, wants in
            guard wants else { return }
            core.wantsImmediateScan = false
            scan(.label)
        }
    }

    /// „Nicht gesichert“ erst zeigen, wenn die Kamera nicht mehr darüber liegt.
    private var saveNotice: Binding<Bool> {
        let isShown: Bool = SaveNotice.shared.isShown && !showScan
        return Binding(get: { isShown }, set: { SaveNotice.shared.isShown = $0 })
    }

    @MainActor
    private func syncReminder() async {
        await RecheckReminder.syncPermission(checks: checks)
    }

    private func scan(_ mode: CheckKind) {
        scanMode = mode
        showScan = true
    }

    /// Lauf 12 (Y1): gemerkten Wunsch abholen; eine offene Kamera bleibt offen (dort wird gerade geprüft).
    private func openShelfIfReminderTapped() {
        guard ReminderTapRouter.consumePending() else { return }
        if !showScan { tab = ReminderTapRouter.targetTab }
    }

    /// Lauf 12 (L8, App-Teil): flacher Stapel wie die anderen Umriss-Symbole der Leiste (vorher das höhere
    /// „square.stack.3d.up“, das tiefer und größer wirkte als Schild, Karte und Profil).
    static let shelfSymbol = "rectangle.stack"
    /// Alle Symbole der Menüleiste in Reihenfolge (getestet).
    static let tabSymbols: [String] = [checkSymbol, shelfSymbol, "person.text.rectangle", "person.crop.circle"]
    /// Lauf 22 (Y2, Sicherheit): Reiter „Prüfen“ mit Zutatenliste im Sucher statt Schild mit Häkchen (das Häkchen las
    /// sich als Freigabe). Gleiches Zeichen wie der Sucher (`AppRecipe.theme.scanSymbol`).
    static let checkSymbol = "text.viewfinder"
    /// Lauf 22 (Y2): Zeichen, die nicht als „Prüfen“-Zeichen stehen dürfen (wirken wie „freigegeben“).
    static let approvalSymbols: [String] = ["checkmark", "shield"]
}

/// Nur für automatische Bildschirmfotos in der CI (`-seedDemo YES -startTab shelf`).
@MainActor
enum ScreenshotSupport {
    static var startTab: String? { UserDefaults.standard.string(forKey: "startTab") }

    /// Läuft die App für Bildschirmfotos (Startargument `-seedDemo YES`)?
    static var isActive: Bool { UserDefaults.standard.bool(forKey: "seedDemo") }

    /// Selbst erzeugte Beispielfotos (Etikett bzw. Teller), damit Verlauf und Bericht echt aussehen.
    static func samplePhoto(_ name: String) -> Data? {
        let files = ["Knusper-Müsli Beere": "sample-muesli", "Hafer-Kekse": "sample-kekse", DemoProducts.padThaiName: "sample-padthai",
                     "Pesto alla Genovese": "sample-pesto", "Sesam-Cracker": "sample-cracker"]
        guard let file = files[name], let url = Bundle.main.url(forResource: file, withExtension: "jpg") else { return nil }
        return try? Data(contentsOf: url)
    }

    /// Nur für Bildschirmfotos von Start und Ergebnis: `-shotProfile leer` (keine Allergene), `viele` (sieben), `alle` (alle 14
    /// und Kiwi), `spur` (nur Spuren, keine schwere Allergie) oder `moeglich` (nur ein möglicher Treffer).
    static func startPerson(_ person: Person) -> Person {
        guard isActive, let wanted = UserDefaults.standard.string(forKey: "shotProfile") else { return person }
        var shown: Person = person
        if wanted == "leer" { shown.profile = AllergyProfile(allergens: []) }
        if wanted == "alle" { shown.profile = AllergyProfile(allergens: Allergen.allCases, custom: ["Kiwi"], severity: .severe) }
        if wanted == "spur" { shown.profile = AllergyProfile(allergens: [.peanuts, .sesame], severity: .allergy) }
        if wanted == "moeglich" { shown.profile = AllergyProfile(allergens: [.soy], severity: .allergy) }
        if wanted == "viele" {
            shown.profile = AllergyProfile(allergens: [.gluten, .eggs, .fish, .milk, .nuts, .celery], custom: ["Kiwi"], severity: .severe)
        }
        return shown
    }

    static func seedIfRequested(context: ModelContext, badges: BadgeStore) {
        let defaults = UserDefaults.standard
        guard defaults.bool(forKey: "seedDemo") else { return }
        // Für Bildschirmfotos ein Beispielprofil, falls der Fragebogen übersprungen wurde.
        if AllergyProfile.load().isEmpty {
            AllergyProfile(allergens: [.nuts, .peanuts, .sesame], custom: ["Kiwi"], severity: .severe).save()
        }
        // Mia ohne schwere Allergie, mit Erdnüssen: So zeigt das Bild `3-ergebnis-mia` Spuren gelb (D6).
        if Household.extras(from: defaults.data(forKey: Household.extrasKey) ?? Data()).isEmpty {
            Household.saveExtras([ExtraPerson(id: "mia", name: "Mia",
                                              profile: AllergyProfile(allergens: [.milk, .eggs, .peanuts], severity: .allergy))])
        }
        guard ((try? context.fetchCount(FetchDescriptor<Check>())) ?? 0) == 0,
              let url = Bundle.main.url(forResource: "DemoCheck", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let demo = try? JSONDecoder().decode(AllergenAnalysis.self, from: data).cleaned else { return }

        for sample in samples {
            let analysis = seededAnalysis(base: demo, sample: sample)
            let check = Check(analysis: analysis, photo: samplePhoto(sample.0))
            // Lauf 18 (G8): „Hafer-Kekse“ (Haselnüsse, Sesam-Spur) passt nicht für „Ich“ (Nüsse, Sesam), nur für Mia:
            // auf Mias Merkliste, nicht auf der von „Ich“.
            if sample.0 == DemoProducts.oatCookiesName { check.favoritePeople = DemoProducts.oatCookiesSavedFor }
            // Lauf 12 (Y8): Beispielprüfungen gelten als für „Ich“ gelesen.
            check.readForID = Person.meID
            check.packColorRGB = PackColor.rgb(photoData: check.photo)
            // Lauf 25 (AE3): Uhrzeit fest vor der Prüfzeit der Bildschirmfotos (9:41), Tage wie bisher.
            check.date = TextLanguage.calendar.date(byAdding: .day, value: -sample.2, to: CheckResultView.seedTime(now: .now)) ?? .now
            context.insert(check)
        }
        try? context.save()
        UserDefaults.standard.set(true, forKey: Keys.cardShown)
        Achievements.evaluate(context: context, badges: badges)
        badges.justUnlocked = nil
    }

    /// Erfundene Beispielprodukte: Name, Marke, Tage zurück, Zutaten, Spuren-Satz, Art, Sprache.
    /// Lauf 17 (R1, Sicherheit): „Hafer-Kekse“ kommt aus `DemoProducts` – derselbe Datensatz wie im Bericht
    /// (`CheckResultView.noHitSample`). Vorher stand das Produkt in „Produkte“ ohne Nüsse („Kein Treffer“), im Bericht
    /// mit Haselnüssen („Ich: nicht geeignet“).
    static let samples: [(String, String, Int, [String], String, CheckKind, String)] = [
            ("Knusper-Müsli Beere", "Hofgold", 0, [], "", .label, "de"),
            (DemoProducts.oatCookiesName, DemoProducts.oatCookiesBrand, 2, DemoProducts.oatCookiesIngredients,
             DemoProducts.oatCookiesTraces, .label, "de"),
            // Lauf 23 (Z3): Produkt ohne Treffer (Zeile „Kein Treffer – keine Garantie“ in der Liste).
            (DemoProducts.noHitName, DemoProducts.noHitBrand, DemoProducts.noHitDaysAgo, DemoProducts.noHitIngredients,
             "", .label, "de"),
            // Lauf 23 (Z2): Gericht aus `DemoProducts`, in der Liste als „Gericht“ gekennzeichnet.
            (DemoProducts.padThaiName, "", 5, [], "", DemoProducts.padThaiKind, ""),
            ("Pesto alla Genovese", "Sole Verde", 12, ["Basilico (45 %)", "Olio di girasole", "Formaggio Grana Padano", "Pinoli", "Sale"],
             "Può contenere tracce di frutta a guscio.", .label, "it"),
            // D27 (Lauf 4): ältere Fassung derselben Sorte (mehr als die Hälfte der Zutaten gleich), damit sie mit der
            // neuen in einer Zeile steht und "Rezeptur geändert" zeigt; vorher fielen beide als zwei Sorten auseinander.
            ("Knusper-Müsli Beere", "Hofgold", 120, ["Haferflocken", "Dinkelflakes", "Zucker", "Haselnüsse", "Fruchtmischung (Erdbeere, Himbeere)",
                                                     "Sonnenblumenöl", "Honig", "Speisesalz"],
             "Kann Spuren von Erdnüssen enthalten.", .label, "de"),
            ("Sesam-Cracker", "Kornkraft", 130, ["Weizenmehl", "Sesam (12 %)", "Rapsöl", "Salz"], "", .label, "de")
        ]

    /// Lauf 17 (R1): Gelesener Stand eines Beispielprodukts (vorher direkt in `seedIfRequested`; jetzt prüfbar).
    static func seededAnalysis(base demo: AllergenAnalysis,
                               sample: (String, String, Int, [String], String, CheckKind, String)) -> AllergenAnalysis {
        let translations = ["Basilico (45 %)": "Basilikum (45 %)", "Olio di girasole": "Sonnenblumenöl",
                            "Formaggio Grana Padano": "Käse Grana Padano", "Pinoli": "Pinienkerne", "Sale": "Salz"]
        // Englische Fassung fürs Abgleichen, wie sie der Dienst für fremdsprachige Etiketten liefert.
        let english = ["Basilico (45 %)": "basil (45 %)", "Olio di girasole": "sunflower oil",
                       "Formaggio Grana Padano": "Grana Padano cheese", "Pinoli": "pine nuts", "Sale": "salt"]
        var analysis = demo
        analysis.product = ProductInfo(name: sample.0, brand: sample.1)
        analysis.kind = sample.5
        analysis.labelLanguage = sample.6
        if sample.2 != 0 {
            analysis.ingredients = sample.3.map { Ingredient(text: $0, translation: translations[$0] ?? "", matchEN: english[$0]) }
            analysis.tracesEN = sample.6 == "it" ? "May contain traces of tree nuts." : nil
            analysis.tracesOriginal = sample.4
            analysis.tracesStatement = sample.4.isEmpty ? "" : (sample.6 == "it" ? "Kann Spuren von Schalenfrüchten enthalten." : sample.4)
            analysis.listReadable = sample.5 == .dish ? .partial : .full
            analysis.findings = sample.5 == .dish ? [Finding(allergen: .peanuts, status: .contains, evidence: "Erdnüsse auf dem Teller sichtbar")] : []
            analysis.note = ""
        }
        return analysis
    }
}

/// Lauf 17 (R1, Sicherheit): einzige Quelle des Beispielprodukts „Hafer-Kekse“ für „Produkte“ (`ScreenshotSupport`)
/// und den Bericht „Kein Treffer für Mia“ (`CheckResultView.noHitSample`). Das Beispielfoto `sample-kekse.jpg` zeigt
/// dieselbe Liste. Für Mia (Milch, Eier, Erdnüsse) kein Treffer, für „Ich“ (Nüsse, Sesam) schon.
enum DemoProducts {
    static let oatCookiesName = "Hafer-Kekse"
    static let oatCookiesBrand = "Backstube Nord"
    /// Lauf 18 (G8): Merkliste des Beispiels: nur Mia (für „Ich“ ein Treffer).
    static let oatCookiesSavedFor = "mia"
    static let oatCookiesIngredients: [String] = ["Haferflocken (48 %)", "Weizenmehl", "Zucker", "Haselnüsse (6 %)", "Kokosfett",
                                                  "Backtriebmittel: Natron", "Salz"]
    static let oatCookiesTraces = "Kann Spuren von Sesam enthalten."

    /// Lauf 23 (Z2, Sicherheit): „Pad Thai“ ist ein Gericht (Art `.dish`), keine Packung. Die Produktliste nennt die Art
    /// in der Zusatzzeile („Gericht · Geprüft am …“, `CheckRow.metaLine`).
    static let padThaiName = "Pad Thai"
    static let padThaiKind: CheckKind = .dish

    /// Lauf 23 (Z3, Sicherheit): ein Beispielprodukt ohne Treffer für beide Personen („Ich“: Nüsse, Erdnüsse, Sesam,
    /// Kiwi; Mia: Milch, Eier, Erdnüsse), damit die Liste die Zeile „Kein Treffer – keine Garantie“ zeigt. Drei Tage alt,
    /// steht also unter „Hafer-Kekse“ im ersten Bildschirm.
    static let noHitName = "Maiswaffeln Natur"
    static let noHitBrand = "Feldkorn"
    static let noHitIngredients: [String] = ["Mais (99 %)", "Meersalz"]
    static let noHitDaysAgo = 3
}
