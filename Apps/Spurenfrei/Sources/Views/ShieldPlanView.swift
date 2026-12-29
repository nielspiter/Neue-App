import SwiftUI
import PhotoCore

/// Nach dem Fragebogen: der eigene Schutzplan. Zeigt, worauf Spurenfrei achtet, wie Spuren gewertet werden und wie
/// man richtig prüft. Danach geht es in die App; die Bezahlseite kommt erst nach dem ersten Ergebnis.
struct ShieldPlanView: View {
    @Environment(\.theme) private var theme
    let onContinue: () -> Void
    private let profile: AllergyProfile

    init(profile: AllergyProfile, onContinue: @escaping () -> Void) {
        self.onContinue = onContinue
        // Nur für Bildschirmfotos (`-seedDemo YES`): Beispielprofil, damit die Seite wie nach dem Fragebogen aussieht.
        if profile.isEmpty && UserDefaults.standard.bool(forKey: "seedDemo") {
            self.profile = AllergyProfile(allergens: [.peanuts, .nuts, .sesame], severity: .severe)
        } else {
            self.profile = profile
        }
    }

    /// Die drei Schritte (Titel, Text). Eigene Zeilen statt der Kern-Karten (D10): keine ausgegrauten "kommenden"
    /// Schritte, denn alle drei gelten gleich.
    static var steps: [(title: String, detail: String)] {
        [
            (T("plan.step1"), T("plan.step1.d")),
            (T("plan.step2"), T("plan.step2.d")),
            (T("plan.step3"), T("plan.step3.d"))
        ]
    }

    /// Lauf 7 (D49): Symbol je Schritt (Foto, Vergleich, Karte).
    static let stepSymbols: [String] = ["camera.viewfinder", "text.magnifyingglass", "person.text.rectangle"]
    /// Lauf 7 (D49): Seitenrand 24 pt (vorher 20, im Bild 21 px gegenüber 25 px der Karte).
    static let edge: CGFloat = 24
    /// Lauf 7 (D49): Fortschritt, der Fragebogen (3 Schritte) ist fertig.
    static let progressSegments = 3

    /// Lauf 7 (D49): Schritte je eine Zeile mit Symbol (vorher drei dichte Absätze).
    /// Lauf 12 (L15): nummeriert (1, 2, 3 im Kreis) mit Unterzeile – vorher nur der Titel, die Erklärung hörte nur
    /// VoiceOver.
    private var stepRows: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(ShieldPlanView.steps.enumerated()), id: \.offset) { index, step in
                // Lauf 25 (AE10): keine Trennlinien mehr zwischen den Schritten. Sie begannen bei x ≈ 70 direkt über
                // den Zahlenkreisen (Bild 1-schutzplan y ≈ 615 und 690) und berührten sie; die nummerierten Kreise
                // trennen die Schritte schon (`showsStepDividers`).
                HStack(alignment: .top, spacing: 14) {
                    Text(ShieldPlanView.stepNumber(index))
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(theme.onAccent)
                        .frame(width: ShieldPlanView.numberSize, height: ShieldPlanView.numberSize)
                        .background(Circle().fill(theme.accent))
                        .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: 3) {
                        Label {
                            Text(step.title)
                                .font(.headline)
                                .foregroundStyle(Palette.ink)
                        } icon: {
                            Image(systemName: ShieldPlanView.stepSymbols[index % ShieldPlanView.stepSymbols.count])
                                .foregroundStyle(theme.accent)
                        }
                        Text(step.detail)
                            .font(theme.font(.subheadline))
                            .foregroundStyle(Palette.secondaryInk)
                            .lineLimit(ShieldPlanView.detailLines)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Spacer(minLength: 0)
                }
                .padding(.vertical, ShieldPlanView.stepPadding)
                .accessibilityElement(children: .combine)
            }
        }
    }

    /// Lauf 12 (L15): Nummer im Kreis.
    static func stepNumber(_ index: Int) -> String { String(index + 1) }
    static let numberSize: CGFloat = 28
    /// Lauf 25 (AE10): Trennlinien zwischen den Schritten entfernt (berührten die Zahlenkreise).
    static let showsStepDividers = false
    /// Lauf 12 (L15): Unterzeile höchstens drei Zeilen.
    static let detailLines = 3

    /// Lauf 7 (D49): Schrittanzeige wie im Fragebogen, alle drei Abschnitte voll: „Fertig eingerichtet“.
    /// Lauf 12 (L15): kräftiger (6 pt hoch, 30 pt breit, Schrift in Tinte), vorher blass.
    /// Lauf 19 (T19): dieselbe Zählweise wie der Fragebogen davor („1 von 3“, „2 von 3“ …): hier „3 von 3 · Fragebogen
    /// fertig“. Vorher drei Striche – zwei Zählweisen hintereinander.
    private var progress: some View {
        HStack(spacing: 8) {
            Text(ShieldPlanView.counterText)
                .font(theme.font(.subheadline, weight: .semibold))
                .foregroundStyle(Color.readableSecondary)
                .monospacedDigit()
            Label(T("plan.progress"), systemImage: "checkmark")
                .font(theme.font(.subheadline, weight: .semibold))
                .foregroundStyle(Palette.ink)
        }
        // Lauf 23 (Z12): mittig und auf der Höhe des Zählers im Fragebogen davor (Kern: 12 pt oben, 40 pt hohe Zeile).
        .frame(maxWidth: .infinity, minHeight: ShieldPlanView.progressRowHeight, alignment: .center)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(ShieldPlanView.counterText + ", " + T("plan.progress"))
    }

    /// Lauf 19 (T19): „3 von 3“ wie der Zähler im Fragebogen.
    static var counterText: String { T("plan.counter", progressSegments, progressSegments) }
    /// Lauf 19 (T19): keine Striche mehr (getestet).
    static let showsSegments = false

    static let progressWidth: CGFloat = 30
    static let progressHeight: CGFloat = 6

    /// Lauf 12 (L15): Vorschau des ersten Prüfberichts – ein kleiner Bon mit dem ersten eigenen Allergen als Treffer,
    /// damit man sieht, was nach dem Foto kommt. Deutlich als Beispiel bezeichnet.
    @ViewBuilder
    private var reportPreview: some View {
        if let first = profile.allergens.first {
            let tone = FindingStatus.contains.tone(tracesMatter: profile.severity.tracesMatter)
            VStack(alignment: .leading, spacing: 10) {
                Text(T("plan.preview").uppercased())
                    .font(.system(size: 12, weight: .medium, design: .monospaced))
                    .tracking(ReceiptFont.monoTracking)
                    .foregroundStyle(Palette.mono)
                HStack(spacing: 8) {
                    // Lauf 24 (AB1): Zeichen „enthalten“ aus `FindingStatus.symbol` wie überall.
                    Image(systemName: FindingStatus.contains.symbol)
                        .font(.system(size: 20, weight: .bold))
                        .foregroundStyle(Palette.hitLine)
                        .accessibilityHidden(true)
                    // Lauf 26 (AG6): dasselbe Urteil wie im Bericht („Nicht geeignet“).
                    Text(VerdictStyle.unsuitableHeadline)
                        .font(.system(size: 22, weight: .heavy))
                        .foregroundStyle(Palette.hitLine)
                }
                HStack(spacing: 0) {
                    Text(T("bon.ingredients") + " ").font(.subheadline.weight(.bold))
                    Text(T("plan.preview.before"))
                    Text(first.shortTitle)
                        .font(.subheadline.weight(tone.weight))
                        .foregroundStyle(tone.onFill)
                        .padding(.horizontal, 3)
                        .background(MarkFill(tone: tone))
                    Text(T("plan.preview.after"))
                }
                .font(.subheadline)
                .foregroundStyle(Palette.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .receiptPaper(fill: Palette.tintAvoid, top: true, bottom: true)
            .accessibilityElement(children: .combine)
        }
    }

    /// Lauf 12 (L15): Teile der Seite von oben nach unten (getestet).
    enum Part: String, CaseIterable { case progress, title, watch, steps, preview, footer }
    static let parts: [Part] = [.progress, .title, .watch, .steps, .preview, .footer]

    var body: some View {
        ScrollView {
            // Lauf 16 (Q9): Abstände 14 statt 20 pt, oben 8 statt 16 pt, Schritte 8 statt 12 pt oben/unten – Schritt 3
            // rückt rund 62 pt höher; was dann noch fehlt, zeigt der Rollbalken beim Öffnen (`scrollIndicatorsFlash`).
            VStack(alignment: .leading, spacing: ShieldPlanView.sectionSpacing) {
                progress
                    .padding(.top, ShieldPlanView.topPadding)
                VStack(alignment: .leading, spacing: 6) {
                    Text(T("plan.title")).font(theme.font(.largeTitle, weight: .bold))
                    // D16: lesbares Grau (≥ 4,5:1) statt .secondary.
                    Text(T("plan.sub")).font(theme.font(.body)).foregroundStyle(Color.readableSecondary)
                }

                Card(padding: 18) {
                    VStack(alignment: .leading, spacing: 12) {
                        Text(T("plan.watch"))
                            .font(theme.font(.footnote, weight: .semibold))
                            .foregroundStyle(Color.readableSecondary)
                        let names = ShieldPlanView.watchNames(profile: profile)
                        if names.isEmpty {
                            Text(T("plan.watch.empty")).font(theme.font(.subheadline)).foregroundStyle(Color.readableSecondary)
                        } else {
                            // Allergene als Text, nicht als Pillen (Prüfrunde 26.12., D1). Lauf 15 (O11): eigene
                            // Einträge (z. B. Kiwi) stehen mit da – vorher fehlten sie hier.
                            Text(names.formatted(.list(type: .and)))
                                .font(theme.font(.title3, weight: .semibold))
                                .foregroundStyle(Palette.ink)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        // Lauf 16 (Q9): „Nüsse heißt alle Schalenfrüchte: Mandeln, …“ – fachlich vollständig.
                        if let nuts = ShieldPlanView.nutsBreakdown(profile: profile,
                                                                    appLanguage: AllergenAnalysis.appLanguage) {
                            Text(nuts)
                                .font(theme.font(.footnote))
                                .foregroundStyle(Color.readableSecondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        // Lauf 15 (O11): ohne eigene Einträge ein Hinweis, wo man sie ergänzt.
                        if ShieldPlanView.showsCustomHint(profile: profile) {
                            Text(T("plan.watch.custom"))
                                .font(theme.font(.footnote))
                                .foregroundStyle(Color.readableSecondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        Divider()
                        Label(profile.severity.tracesMatter ? T("plan.traces.severe") : T("plan.traces"),
                              systemImage: profile.severity.symbol)
                            .font(theme.font(.subheadline))
                    }
                }

                SectionHeader(T("plan.how"))
                stepRows

                reportPreview

                Text(T("plan.footer")).font(theme.font(.footnote)).foregroundStyle(Color.readableSecondary)
            }
            .padding(.horizontal, ShieldPlanView.edge)
            // Lauf 15 (O11): ≥ 32 pt Luft zwischen dem letzten Inhalt und dem Knopf (vorher 24 + 10, im Bild 18 px).
            .padding(.bottom, ShieldPlanView.contentBottom)
        }
        // Lauf 16 (Q9): Rollbalken sichtbar und beim Öffnen kurz eingeblendet – es geht weiter unten weiter.
        .scrollIndicators(.visible)
        .scrollIndicatorsFlash(onAppear: true)
        // Lauf 7 (D49): Knopf fest unten mit Abstand zum Home-Balken (vorher bis y≈897 im Inhalt).
        .safeAreaInset(edge: .bottom) {
            Button(action: onContinue) {
                Text(T("plan.continue")).frame(maxWidth: .infinity)
            }
            .buttonStyle(.primary)
            .padding(.horizontal, ShieldPlanView.edge)
            .padding(.top, ShieldPlanView.buttonTop)
            .padding(.bottom, ShieldPlanView.buttonBottomInset)
            .background(Palette.linen)
            // Lauf 15 (O11): weicher Übergang über dem Knopf, damit Text nicht hart am Knopf endet.
            .background(alignment: .top) {
                LinearGradient(colors: [Palette.linen.opacity(0), Palette.linen], startPoint: .top, endPoint: .bottom)
                    .frame(height: ShieldPlanView.fadeHeight)
                    .offset(y: -ShieldPlanView.fadeHeight)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            }
        }
        .linenBackground()
    }

    /// Unterer Innenabstand des Knopfs innerhalb der sicheren Fläche: mit dem Home-Balken (34 pt) zusammen mehr als
    /// 34 pt Luft; ohne Home-Balken (Touch-ID-Geräte) mindestens 12 pt.
    static let buttonBottomInset: CGFloat = 12
    /// Lauf 15 (O11): Abstand unter dem letzten Inhalt (vorher 24) und über dem Knopf (vorher 10): zusammen ≥ 32 pt.
    static let contentBottom: CGFloat = 32
    static let buttonTop: CGFloat = 12
    /// Lauf 15 (O11): Verlauf über dem Knopf. Lauf 17 (R16): 16 statt 24 pt – der Verlauf lag über Schritt 3.
    static let fadeHeight: CGFloat = 16
    /// Lauf 17 (R16): Unterzeilen der Schritte 1 und 2 sind kürzer (je eine Zeile weniger), damit Schritt 3 auf dem
    /// iPhone 15/16 ganz über dem Knopf steht. Höchstzahl Zeichen je Unterzeile in jeder Sprache (getestet).
    static let stepDetailMaxLength = 85
    /// Lauf 16 (Q9): engere Seite (vorher 20 / 16 / 12).
    /// Lauf 23 (Z12): Abstände 12 statt 14 und Schritte 6 statt 8 pt – gleicht die 24 pt aus, die die mittige
    /// Schrittanzeige auf Fragebogen-Höhe mehr braucht (12 + 40 statt 8 + 20), Schritt 3 bleibt über dem Knopf.
    static let sectionSpacing: CGFloat = 12
    static let topPadding: CGFloat = 12
    static let stepPadding: CGFloat = 6
    /// Lauf 23 (Z12): Höhe der Zeile mit „3 von 3“ wie die Kopfzeile des Fragebogens (Zurück-Knopf 40 pt).
    static let progressRowHeight: CGFloat = 40
    /// Lauf 23 (Z12): „3 von 3“ steht mittig wie der Zähler im Fragebogen.
    static let progressCentered = true
    /// Lauf 16 (Q9): Rollbalken beim Öffnen einblenden (getestet).
    static let flashesScrollIndicator = true

    /// Lauf 15 (O11): Was unter „Darauf achtet Spurenfrei“ steht: Hauptallergene, dann eigene Einträge (vorher fehlte
    /// z. B. Kiwi).
    /// Lauf 16 (Q9): kurze Namen wie überall sonst („Nüsse“ statt „Schalenfrüchte (Nüsse)“); was „Nüsse“ umfasst,
    /// steht darunter (`nutsBreakdown`).
    static func watchNames(profile: AllergyProfile) -> [String] {
        profile.allergens.map(\.shortTitle) + profile.customTitles
    }

    /// Lauf 16 (Q9): Aufschlüsselung der Nüsse (alle acht Schalenfrüchte nach EU-Anhang II, wie auf der Karte), nur
    /// wenn Nüsse gewählt sind. Liste aus den Kartentexten in der Sprache der App, sonst `allergen.nuts.ex`.
    static func nutsBreakdown(profile: AllergyProfile, appLanguage: String) -> String? {
        guard profile.contains(.nuts) else { return nil }
        let examples = CardLanguage.find(appLanguage).flatMap { CardLanguage.split($0.label(for: .nuts)).examples }
        return T("plan.watch.nuts", examples ?? T("allergen.nuts.ex"))
    }

    /// Lauf 15 (O11): Hinweis „Eigene Zutaten wie Kiwi fügst du im Profil hinzu.“ nur ohne eigene Einträge.
    static func showsCustomHint(profile: AllergyProfile) -> Bool {
        profile.custom.isEmpty
    }
}
