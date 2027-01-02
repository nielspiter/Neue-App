import SwiftUI
import PhotoCore

/// Der Prüfbericht als Beleg (Lauf 5, Entwurf „Beleg“): weißes Papier mit Zackenkante, oben ein Kopf in Monoschrift
/// (Spurenfrei · Prüfbeleg, Datum, für wen), dann das Urteil groß, die gelesene Zutatenliste als Fließtext mit
/// Markierungen (enthalten = rosa Fläche mit rotem Unterstrich, Spur bei schwerer Allergie = rot gestrichelt, sonst
/// gelb) und darunter je Treffer eine Abgleich-Zeile mit Punktlinie und Ergebnis. Jede Aussage steht nur einmal im
/// Text und einmal als Zeile. Wird im Ergebnis direkt nach dem Foto und im Verlauf genutzt.
struct CheckReport: View {
    @Environment(\.theme) private var theme
    @ScaledMetric(relativeTo: .caption) private var monoSize: CGFloat = ReceiptFont.monoSize
    let analysis: AllergenAnalysis
    let profile: AllergyProfile
    let productName: String
    let brand: String
    let photos: [UIImage]
    /// Unterschiede zur letzten Prüfung desselben Produkts (nil = keine frühere Prüfung).
    let changes: [RecipeChange]?
    let previousDate: Date?
    /// Name der Person, wenn nicht "ich".
    var personName: String? = nil
    /// Berichtigung des gelesenen Texts (nil = nicht möglich).
    var onCorrect: (() -> Void)? = nil
    /// Zeitpunkt der Prüfung für den Beleg-Kopf.
    var date: Date? = nil
    /// Direkt nach dem Foto: Der Beleg läuft einmal wie frisch gedruckt heraus (`ReceiptPrint`).
    var printSlot = false
    /// Lauf 9: Urteil derselben Liste für die anderen Personen (Querverweis bei „Kein Treffer“).
    var others: [CrossCheck] = []
    /// Lauf 9: Person wechseln (Querverweis antippen); nil = nur anzeigen.
    var onSwitchPerson: ((String) -> Void)? = nil
    /// Lauf 12 (Y8): gespeicherte Person einer alten Prüfung für den Vermerk (nil = die gewählte Person).
    var readFor: ReadFor? = nil
    /// Neue Gestaltung: Teller mit Urteil und Warnungen auf der Seite, alles Gelesene in der zweiten Ebene. Der Beleg der
    /// bisherigen Gestaltung zeigt immer alles.
    enum Part { case answer, details }
    var part: Part = .answer
    @ScaledMetric(relativeTo: .footnote) private var footSize: CGFloat = ReceiptFont.footSize

    @State private var showTranslations = true
    @State private var spot: SpotRequest?
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    private var isBold: Bool { LookVariant.isBold(lookRaw, dynamicTypeSize) }
    private var cardFill: Color { isBold ? BoldLook.fill : Palette.paper }
    private var cardLine: Color { isBold ? Color.clear : Palette.dots }

    private var verdict: Verdict { AllergenCheck.verdict(for: analysis, profile: profile) }

    static let ingredientsID = "ingredients"
    /// Lauf 24 (AB2): Ziel des Hinweises „Weitere Begründungen ↓“ und Name des sichtbaren Bereichs (ScrollView).
    static let reasonsID = "reasons"
    static let scrollSpace = "reportScroll"
    /// Lauf 28 (AK3/AK4): Ziel von „Weiterer Inhalt ↓“ (Ende des Inhalts).
    static let contentEndID = "contentEnd"
    /// D18 (Lauf 4): gedrängter Prüfbericht. Zeilenabstand im Fließtext 2 pt, Wörter oben/unten 1 pt
    /// (mit 17-pt-Schrift ergibt das rund 24 pt Zeilenhöhe, Wahl Punkt 2).
    static let lineSpacing: CGFloat = 2
    static let wordVerticalPadding: CGFloat = 1
    /// Innenabstand des Papiers (Entwurf B: innen 22/20).
    static let paperPadding: CGFloat = 20

    @ViewBuilder
    private var pageContent: some View {
        if !isBold {
            classicReport
        } else if part == .answer {
            boldAnswer
        } else {
            boldDetails
        }
    }

    private var classicReport: some View {
        VStack(alignment: .leading, spacing: 22) {
            // Lauf 11 (H2): zuerst das Urteil, die geänderte Rezeptur darunter als Bernstein-Warnung (vorher über dem
            // Beleg). "Gleiche Allergene wie am …" nur, wenn die frühere Prüfung an einem anderen Tag war (Lauf 2).
            // Lauf 12 (Y5): die neutrale Karte „gleich wie am …“ nur bei gelesener Marke.
            ForEach(CheckReport.leadSections(changes: changes, previousDate: previousDate,
                                             hasBrand: !Matching.key(brand).isEmpty), id: \.self) { section in
                switch section {
                case .receipt:
                    receipt.modifier(ReceiptPrint(isFresh: printSlot))
                case .changes: changeCard(changes ?? [])
                case .same: changeCard([])
                }
            }
            if !photos.isEmpty && analysis.ingredients.isEmpty { photoStrip }
            if analysis.kind == .menu && !analysis.dishes.isEmpty { dishesSection }
            if let claims = analysis.claims, !claims.isEmpty { claimsLine(claims) }
            let others = AllergenCheck.others(in: analysis, profile: profile)
            if !others.isEmpty { othersSection(others) }
            notes
        }
    }

    var body: some View {
        pageContent
        .sheet(item: $spot) { request in
            PhotoSpotView(image: request.image, term: request.term, reason: request.reason, title: request.title,
                          status: request.status, stage: request.stage, tracesMatter: request.tracesMatter)
        }
        .onAppear {
            // Nur für Bildschirmfotos: `-shotSpot YES` öffnet die Stelle des ersten Treffers im Foto.
            if UserDefaults.standard.bool(forKey: "shotSpot"), spot == nil, let photo = photos.first,
               let first = LabelMarking.make(analysis, profile: profile, translated: false).ingredients.first(where: { $0.status != nil }) {
                let reason = CheckReport.spotReason(term: first.term, verdict: verdict)
                let title = CheckReport.spotTitle(term: first.term, verdict: verdict)
                let status = CheckReport.spotStatus(term: first.term, verdict: verdict)
                let stage = CheckReport.spotStage(term: first.term, verdict: verdict)
                let tracesMatter = verdict.tracesMatter
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
                    spot = SpotRequest(image: photo, term: first.term, reason: reason, title: title, status: status,
                                       stage: stage, tracesMatter: tracesMatter)
                }
            }
        }
    }

    /// Lauf 11 (H2): Teile oben im Bericht, in dieser Reihenfolge. Das Urteil (Beleg) steht immer zuerst.
    enum LeadSection: Hashable { case receipt, changes, same }

    /// Lauf 12 (Y5): ohne Marke keine neutrale „gleich“-Karte (die frühere Prüfung kann von einem anderen Hersteller
    /// mit gleichem Namen sein); eine Änderung wird weiter gezeigt (Warnung, nie Entwarnung).
    static func leadSections(changes: [RecipeChange]?, previousDate: Date?, hasBrand: Bool = true,
                             now: Date = Date()) -> [LeadSection] {
        guard let changes else { return [.receipt] }
        if !changes.isEmpty { return [.receipt, .changes] }
        guard hasBrand else { return [.receipt] }
        return showsSameCard(previousDate: previousDate, now: now) ? [.receipt, .same] : [.receipt]
    }

    /// Lauf 11 (H1): Reihenfolge bei „Kein Treffer“ unter der Begründung: zuerst der Garantie-Hinweis (ohne Scrollen
    /// ganz sichtbar), dann die Suchwörter.
    enum NoHitPart: Hashable { case guarantee, searched }
    static let noHitParts: [NoHitPart] = [.guarantee, .searched]

    /// Zeigt der Beleg die gelesene Zutatenliste?
    private var showsLabel: Bool { analysis.kind == .label || !analysis.ingredients.isEmpty }

    /// Hauptschritt nur, wenn er etwas Neues sagt (bei "enthält" steht alles schon im Urteil, bei "kein Treffer"
    /// sagt es der Kasten "Kein Versprechen").
    private var showsNextStep: Bool {
        verdict.level == .unclear || analysis.kind != .label
    }

    // MARK: Beleg

    /// Lauf 9 (Küchenbeleg): zwei Teile eines Bons. Oben, bis zur gestrichelten Trennlinie, getönt nach Stärke
    /// (Übernahme 1): Kopf, Urteil, Begründung, Treffer-Zusammenfassung mit Chips (ohne Scrollen sichtbar, F2) bzw.
    /// bei „Kein Treffer“ „Gesucht: …“ und der Kasten „Das ist keine Garantie …“. Unten auf Papier: Zutatenliste,
    /// Legende in einer Zeile, Begründungen, Querverweis auf andere Personen, Fuß. Zackenrand oben und unten
    /// (Verbesserung 8) statt des Innenschattens (`printSlot` bleibt nur als Parameter).
    private var receipt: some View {
        let tone = VerdictTone.of(verdict)
        let flagged = CrossCheck.flagged(others, below: verdict.level)
        return VStack(alignment: .leading, spacing: 0) {
            topPart
                .padding(.horizontal, CheckReport.paperPadding)
                .padding(.top, CheckReport.Dense.topPadding)
                .padding(.bottom, CheckReport.Dense.topBottomPadding)
                .frame(maxWidth: .infinity, alignment: .leading)
                .receiptPaper(fill: tone.tint, top: true, bottom: false)
            // Lauf 20 (U1, Sicherheit): der Hinweis auf andere Personen („Ich: nicht geeignet“) steht nicht mehr in
            // der getönten Kopfkarte der gewählten Person, sondern als eigener Block mit Überschrift direkt darunter
            // auf Papier. Das Urteil der gewählten Person bleibt die Hauptaussage; der Block ist ohne Scrollen sichtbar.
            if !flagged.isEmpty {
                crossCheckBlock(flagged)
                    .padding(.horizontal, CheckReport.paperPadding)
                    .padding(.top, CheckReport.crossBlockTop)
                    .padding(.bottom, CheckReport.crossBlockBottom)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .receiptPaper(fill: Palette.paper, top: false, bottom: false)
            }
            bottomPart
                .padding(.horizontal, CheckReport.paperPadding)
                .padding(.bottom, CheckReport.paperPadding)
                .frame(maxWidth: .infinity, alignment: .leading)
                .receiptPaper(fill: Palette.paper, top: false, bottom: true)
        }
    }

    /// Lauf 26 (AG2, Sicherheit): verdichtete Abstände, damit im ersten Bild möglichst alle Treffer belegt sind.
    /// Gemessen (Bild 3-ergebnis, Lauf 25, 1 pt ≈ 1 px): Zutatenliste endet y ≈ 715, der Spurenhinweis (Erdnüsse, Sesam)
    /// läge bei y ≈ 735–782, die Leiste beginnt bei y 745 (Verlauf ab 721) → ≈ 61 pt fehlen. Gewonnen: Legende eine Zeile
    /// (≈ 19), Kopf 12 → 8 (4 Lücken, 16), Ränder oben/unten 10/18 → 8/12 (8), Beleg unten 14/8/12 → 10/6/8 (12),
    /// Seite 18/8 → 12/4 (10), Leiste 12/10 → 8/6 (8) ≈ 73 pt.
    enum Dense {
        static let topSpacing: CGFloat = 8
        static let topPadding: CGFloat = 8
        static let topBottomPadding: CGFloat = 12
        static let bottomSpacing: CGFloat = 10
        static let listSpacing: CGFloat = 6
        static let labelSpacing: CGFloat = 8
        /// Vorher (Lauf 25) gemessene Summe der Abstände, die jetzt verdichtet sind (getestet: kleiner).
        static let before: CGFloat = 12 * 4 + 10 + 18 + 14 + 8 * 2 + 12
        static var now: CGFloat {
            topSpacing * 4 + topPadding + topBottomPadding + bottomSpacing + listSpacing * 2 + labelSpacing
        }
    }

    private var topPart: some View {
        VStack(alignment: .leading, spacing: CheckReport.Dense.topSpacing) {
            receiptHead
            // Lauf 12 (L2): bei „Kein Treffer“ steht der Vermerk erst unter dem Querverweis, damit ein roter Treffer
            // für eine andere Person direkt unter der Überschrift sichtbar ist (vorher ganz unten am Verlauf).
            VerdictHeader(verdict: verdict, personName: personName, date: date ?? Date(), readFor: readFor,
                          includesReadNote: false)
            // Lauf 20 (U1): der Querverweis auf andere Personen steht jetzt unter der Kopfkarte (`crossCheckBlock`).
            // Lauf 17 (R5): der Vermerk nur, wenn er etwas Neues sagt (für eine andere Person gelesen); „Gelesen für
            // Mia“ unter „Kein Treffer für Mia“ wiederholte nur die Überschrift.
            if CheckReport.showsReadNote(verdict, readFor: readFor) {
                // Lauf 16 (Q3): ohne zweite Uhrzeit – sie steht schon rechts im Kopf.
                ReadNote(personName: personName, date: date ?? Date(), readFor: readFor,
                         showsTime: CheckReport.readNoteShowsTime)
            }
            // Lauf 12 (Y2): geänderte Rezeptur schon im oberen Bon-Teil ankündigen (die Karte steht unter dem Beleg).
            if CheckReport.showsChangeNotice(changes) { changeNotice }
            if let reason = CheckReport.reason(verdict, profile: profile, personName: personName, theme: theme) {
                Text(reason)
                    .font(theme.font(.body))
                    .foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if CheckReport.showsSummary(verdict) {
                HitSummary(verdict: verdict, readLine: CheckReport.readDone(analysis))
            }
            // Lauf 17 (R4, Sicherheit): auch bei Treffern „keine Garantie“ im ersten Bildschirm (bei „Kein Treffer“
            // steht es in der Überschrift).
            if CheckReport.showsHitGuarantee(verdict) { hitGuaranteeLine }
            if verdict.level == .nothingFound {
                ForEach(CheckReport.noHitParts, id: \.self) { part in
                    switch part {
                    case .guarantee: guaranteeBox
                    case .searched: searchedLine
                    }
                }
            }
            if showsNextStep { nextStepLine }
            if CheckReport.showsIncompleteHint(verdict: verdict, analysis: analysis) { incompleteLine }
            // FM1 (Sicherheit): Nach einem einzigen Foto kann der Spurenhinweis auf einer anderen Seite stehen. Das wird gesagt.
            if CheckReport.showsNoTracesHint(verdict: verdict, analysis: analysis) { noTracesLine }
        }
    }

    private var bottomPart: some View {
        // Lauf 16 (Q1, Sicherheit): je gezähltem Treffer eine eigene Zeile, auch für Spuren (vorher nur Zeilen mit
        // Begründung: „4 Treffer“, aber zwei Zeilen).
        let reasons = CheckReport.reasonRows(verdict: verdict, analysis: analysis, profile: profile)
        return VStack(alignment: .leading, spacing: CheckReport.Dense.bottomSpacing) {
            DashedRule()
            if showsLabel {
                VStack(alignment: .leading, spacing: CheckReport.Dense.listSpacing) {
                    listHead
                    // Lauf 11 (H8): Legende über der Liste (vorher darunter, dort verschwand sie unter dem Verlauf).
                    // AL2 (Sicherheit): feste Legende mit allen vier Zeichen, auf jedem Bildschirm gleich.
                    ReceiptLegend(tracesMatter: profile.severity.tracesMatter)
                    // Entwurf D: bei „Kein Treffer“ ohne Markierung. Lauf 20 (U14): ohne die 3-pt-Leiste links (Schiefer,
                    // im Dunkeln violett) – sie hatte keine Bedeutung.
                    labelSection
                }
                .id(CheckReport.ingredientsID)
            }
            if !reasons.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    ForEach(reasons) { row in
                        // Lauf 23 (Z4): Name in derselben Schrift und Stärke wie im Kärtchen oben.
                        let status = verdict.hits.first(where: { $0.id == row.id })?.status ?? .contains
                        ReceiptLine(label: row.label, value: row.value, valueColor: row.color, detail: row.detail,
                                    nameWeight: ReceiptLine.nameWeight(for: status, tracesMatter: verdict.tracesMatter))
                            // Lauf 24 (AB2, Sicherheit): Unterkante jeder Begründung melden – liegt sie unter der
                            // sichtbaren Kante, zeigt die Leiste darunter „Weitere Begründungen ↓“ (`ReasonEdgeHint`,
                            // Lauf 25: in der Leiste statt über dem Inhalt, ohne Zahl).
                            .background(
                                GeometryReader { geo in
                                    Color.clear.preference(
                                        key: ReasonBottomsKey.self,
                                        value: [row.id: geo.frame(in: .named(CheckReport.scrollSpace)).maxY])
                                }
                            )
                    }
                }
                .id(CheckReport.reasonsID)
            }
            // Lauf 12 (L2): der Querverweis steht jetzt oben unter der Überschrift (`crossCheckAlerts`).
            ForEach(CheckReport.endParts, id: \.self) { part in
                switch part {
                case .correct:
                    if let onCorrect {
                        Button(action: onCorrect) { Label(T("report.correct"), systemImage: "pencil.line").tapArea(12) }
                            .font(theme.font(.subheadline, weight: .semibold))
                            .tint(theme.accent)
                    }
                case .foot:
                    DashedRule()
                    receiptFoot
                }
            }
        }
    }

    /// Lauf 27 (AH2): Reihenfolge am Ende des Belegs. „Gelesenen Text berichtigen“ steht direkt unter Liste und
    /// Begründungen, der Fuß („Abgleich auf deinem iPhone …“) danach. Gemessen (Bild 3-ergebnis-mia-kein-treffer,
    /// Lauf 26): der Knopf lag als Letztes bei y ≈ 776–792, die Linie der Leiste bei y 791 – halb verdeckt. Vor dem
    /// Fuß (≈ 70 pt hoch) liegt er ≈ 70 pt höher, ganz über der Linie.
    enum EndPart: Hashable { case correct, foot }
    static let endParts: [EndPart] = [.correct, .foot]

    /// Lauf 9: Treffer-Zusammenfassung, sobald es Treffer gibt (vorher nur ohne Zutatenliste).
    static func showsSummary(_ verdict: Verdict) -> Bool { !verdict.hits.isEmpty }

    /// Lauf 17 (R5): Vermerk „Gelesen für …“ im Bericht nur bei „Kein Treffer“ und nur, wenn die gespeicherte
    /// Prüfung für eine andere Person gelesen wurde als die jetzt gewählte („· jetzt für dich bewertet“).
    static func showsReadNote(_ verdict: Verdict, readFor: ReadFor?) -> Bool {
        VerdictHeader.showsReadNote(verdict) && readFor?.nowFor != nil
    }

    /// Lauf 17 (R4, Sicherheit): kurze Zeile „Keine Garantie: Rezepturen ändern sich.“ im oberen Bon-Teil bei jedem
    /// Urteil außer „Kein Treffer“ (dort steht „keine Garantie“ schon in der Überschrift).
    static func showsHitGuarantee(_ verdict: Verdict) -> Bool { verdict.level != .nothingFound }

    /// Lauf 23 (Z1, Sicherheit): ohne „i“ – das Zeichen steht nur noch für den Status „Kein Treffer“.
    private var hitGuaranteeLine: some View {
        Text(T("bon.noguarantee"))
            .font(theme.font(.footnote, weight: .semibold))
            .foregroundStyle(Palette.ink)
            .fixedSize(horizontal: false, vertical: true)
    }

    /// Lauf 9: Satz unter dem Urteil. Mit Treffern die Unterzeile mit Namen ("Laut Zutatenliste nicht für Mia
    /// geeignet."). Lauf 11 (H3): bei „Kein Treffer“ "Gesucht und nicht gefunden: Milch, Eier, Erdnüsse" – eine
    /// Aufzählung nach dem Doppelpunkt, in keiner Sprache gebeugt (vorher "Nichts von Milch, Eier und Erdnüsse …").
    static func reason(_ verdict: Verdict, profile: AllergyProfile, personName: String?, theme: Theme) -> String? {
        if verdict.level == .nothingFound {
            let names = searchedNames(profile: profile)
            return names.isEmpty ? nil : T("verdict.none.searched", names.joined(separator: ", "))
        }
        // "Unklar" erklärt der nächste Schritt darunter schon.
        if verdict.level == .unclear && verdict.kind != .label { return nil }
        let subtitle = VerdictStyle.subtitle(verdict, personName: personName, theme: theme)
        // Lauf 21 (W1): die Schwere einmal im Kopf, nicht an jeder Spur-Zeile.
        return showsSevereNote(verdict) ? subtitle + " " + T("bon.severe.note") : subtitle
    }

    /// Rechts über den Chips: "8 Zutaten gelesen" (bzw. "Gelesen: teilweise"); ohne Zutatenliste leer.
    static func readDone(_ analysis: AllergenAnalysis) -> String {
        guard analysis.kind == .label || !analysis.ingredients.isEmpty else { return "" }
        if analysis.listReadable == .full { return T("bon.read.done", analysis.ingredients.count) }
        return T("bon.read") + ": " + readValue(analysis)
    }

    /// Verbesserung 5: tatsächliche Suchwörter des Abgleichs (`AllergenTable.entries`), je Allergen der Name und die
    /// ersten Wörter der Liste, eigene Einträge mit ihrem Namen. Deutsch: Wörter, die im Wort gefunden werden.
    /// Lauf 10 (V4): zuerst jeder Allergen-Name und jeder eigene Eintrag (vorher fehlten spätere Allergene, wenn die
    /// ersten schon 9 Wörter füllten), danach Beispiele reihum je Allergen. Ist die App nicht deutsch, nur die Namen
    /// (in der Sprache der App) – die Suchwörter der Tabelle sind deutsch oder englisch und passten nicht zur App.
    static func searchedWords(profile: AllergyProfile, german: Bool, perAllergen: Int = 3) -> [String] {
        var out: [String] = []
        var seen = Set<String>()
        func add(_ word: String) {
            let trimmed = word.trimmingCharacters(in: .whitespaces)
            let key = trimmed.lowercased()
            guard !trimmed.isEmpty, !seen.contains(key) else { return }
            seen.insert(key)
            out.append(String(trimmed.prefix(1)).uppercased() + String(trimmed.dropFirst()))
        }
        for name in searchedNames(profile: profile) { add(name) }
        guard german else { return out }
        let pools: [[String]] = profile.allergens.map { allergen -> [String] in
            let entry = AllergenTable.entries[allergen] ?? AllergenTable.Entry()
            return Array((entry.anywhere + entry.exact).prefix(perAllergen))
        }
        let depth = pools.map(\.count).max() ?? 0
        for index in 0..<depth {
            for pool in pools where index < pool.count { add(pool[index]) }
        }
        return out
    }

    /// Lauf 10 (V4): alle Namen, die immer in „Gesucht“ stehen (Allergene, dann eigene Einträge).
    static func searchedNames(profile: AllergyProfile) -> [String] {
        profile.allergens.map(\.shortTitle) + profile.customTitles
    }

    /// Höchstens so viele Suchwörter in der Zeile, danach "…". Lauf 10 (V4): die Namen stehen immer alle da, auch
    /// wenn es mehr als 9 sind; gekürzt werden nur Beispiele.
    static let searchedLimit = 9

    /// Lauf 17 (R2, Sicherheit): Suchwörter je Eintrag des Profils – Name, Beispiele in der Zeile, Zahl der übrigen
    /// Wörter und alle Wörter (für die ganze Liste zum Antippen).
    struct SearchedGroup: Equatable {
        let name: String
        let examples: [String]
        /// Wörter dieses Eintrags, die nicht in der Zeile stehen (weder als Name noch als Beispiel).
        let hidden: Int
        /// Alle sicheren Suchwörter dieses Eintrags. Lauf 18 (G7): wirklich alle, die der Abgleich nutzt – auch die
        /// fremdsprachigen (`AllergenTable.foreign`), die Wortverbindungen trotz Ausnahme (`overrides`) und bei
        /// Laktose alle Milch-Wörter, die mitzählen.
        let all: [String]
        /// Lauf 18 (G7): Wörter, die nur „möglich“ ergeben (Lecithin, Eiweiß, Pesto, Brühen; Fruktose: Fruchtsaft).
        var possible: [String] = []

        /// Lauf 18 (G7): Zahl aller Suchwörter (sicher und „möglich“), wie in der ganzen Liste.
        var count: Int { all.count + possible.count }
    }

    /// Lauf 18 (G7): sichere Suchwörter eines Hauptallergens, wie `Detector.find` sie nutzt (beide Tabellen).
    static func sureWords(of allergen: Allergen) -> [String] {
        let entry = AllergenTable.combined[allergen] ?? AllergenTable.Entry()
        return AliasLookupView.pretty(entry.anywhere + entry.wordStart + entry.exact + entry.overrides)
    }

    /// Lauf 18 (G7): Wörter eines Hauptallergens, die nur „möglich“ ergeben (beide Tabellen).
    static func possibleWords(of allergen: Allergen) -> [String] {
        AliasLookupView.unsureNames(AllergenTable.combined[allergen] ?? AllergenTable.Entry())
    }

    /// Lauf 17 (R2): Beispiele je Allergen, damit jedes gewählte Allergen in der Zeile vertreten ist: 9 Wörter
    /// verteilt (höchstens 3, mindestens 1 je Allergen).
    static func examplesPerAllergen(count: Int) -> Int {
        guard count > 0 else { return 0 }
        return min(3, max(1, searchedLimit / count))
    }

    /// Lauf 17 (R2, Sicherheit): Suchwörter nach Allergen gruppiert. Deutsch: je Allergen Beispiele aus der Tabelle
    /// (ohne den Namen selbst); sonst nur die Namen (die Tabellenwörter sind deutsch/englisch). Eigene Einträge mit
    /// ihren Wörtern (fertige Gruppe wie Laktose) bzw. dem Eintrag selbst.
    static func searchedGroups(profile: AllergyProfile, german: Bool) -> [SearchedGroup] {
        let perAllergen = examplesPerAllergen(count: profile.allergens.count)
        var out: [SearchedGroup] = []
        for allergen in profile.allergens {
            let entry = AllergenTable.entries[allergen] ?? AllergenTable.Entry()
            // Lauf 18 (G7): alle Wörter beider Tabellen; die Beispiele kommen weiter aus der deutsch-englischen.
            let all = sureWords(of: allergen)
            let possible = possibleWords(of: allergen)
            let nameKey = Matching.key(allergen.shortTitle)
            var examples: [String] = []
            var exampleKeys: [String] = []
            if german {
                // Zuerst deutsche Wörter (irgendwo im Wort, ganzes Wort), dann englische am Wortanfang – so hat auch
                // Sellerie („celery“) ein Beispiel.
                for word in entry.anywhere + entry.exact + entry.wordStart {
                    if examples.count >= perAllergen { break }
                    let key = Matching.key(word)
                    if key.isEmpty || key == nameKey || exampleKeys.contains(key) { continue }
                    exampleKeys.append(key)
                    examples.append(String(word.prefix(1)).uppercased() + String(word.dropFirst()))
                }
            }
            let shown = Set(exampleKeys + [nameKey])
            // Lauf 18 (G7): Die Zahl „… und N weitere“ zählt auch die „möglich“-Wörter mit.
            let hidden = all.filter { !shown.contains(Matching.key($0)) }.count + possible.count
            out.append(SearchedGroup(name: allergen.shortTitle, examples: examples, hidden: hidden, all: all,
                                     possible: possible))
        }
        for raw in profile.custom {
            let title = AllergyProfile.displayName(raw)
            var all = [title]
            var possible: [String] = []
            if let group = IntoleranceGroup.group(for: raw) {
                // Lauf 18 (G7): mit den Wortverbindungen trotz Ausnahme und den Wörtern des Hauptallergens, die mitzählen
                // (Laktose: alle Milch-Wörter); „möglich“ getrennt (Fruktose: Fruchtsaft).
                let main = group.allergen.map { sureWords(of: $0) } ?? []
                all = AliasLookupView.pretty(group.terms + group.overrides + main)
                possible = AliasLookupView.pretty(group.unsure)
            }
            let hidden = all.filter { Matching.key($0) != Matching.key(title) }.count + possible.count
            out.append(SearchedGroup(name: title, examples: [], hidden: hidden, all: all, possible: possible))
        }
        return out
    }

    /// Lauf 17 (R2, Sicherheit): Zeile unter „Kein Treffer“ in zwei Teilen: „Beispiele für Suchwörter: Milch (Butter,
    /// Sahne, Rahm) · Eier (…) · Erdnüsse (…)“ und, antippbar, „… und 160 weitere“. Ohne Beispiele (App nicht deutsch)
    /// nur „Alle 160 Suchwörter ansehen“. Vorher „Suchwörter: Milch, Eier, …, Arachis“ ohne Zeichen der Kürzung – das
    /// wirkte wie die ganze Liste (Molke, Laktose, Kasein fehlten).
    static func searchedParts(profile: AllergyProfile, german: Bool) -> (main: String, more: String) {
        let groups = searchedGroups(profile: profile, german: german)
        let hidden = groups.reduce(0) { $0 + $1.hidden }
        guard groups.contains(where: { !$0.examples.isEmpty }) else {
            return ("", hidden > 0 ? T("bon.searched.all", hidden) : "")
        }
        let body = groups.map { group -> String in
            group.examples.isEmpty ? group.name : group.name + " (" + group.examples.joined(separator: ", ") + ")"
        }
        .joined(separator: " · ")
        return (T("bon.searched.examples", body), hidden > 0 ? T("bon.searched.more", hidden) : "")
    }

    /// Ganze Zeile als Text (getestet).
    static func searchedText(profile: AllergyProfile, german: Bool) -> String {
        let parts = searchedParts(profile: profile, german: german)
        return [parts.main, parts.more].filter { !$0.isEmpty }.joined(separator: " ")
    }

    @ScaledMetric(relativeTo: .footnote) private var searchedSize: CGFloat = ReceiptFont.searchedSize
    @State private var showsAllSearched = false

    /// Lauf 26 (AG7): Zahl aller Suchwörter (sicher und „möglich“) über alle Einträge, wie in der ganzen Liste.
    static func searchedTotal(profile: AllergyProfile, german: Bool) -> Int {
        searchedGroups(profile: profile, german: german).reduce(0) { $0 + $1.count }
    }

    /// Lauf 26 (AG7): Kein-Treffer-Kopf entlastet – statt vier dichter Zeilen Suchwort-Beispiele nur der Verweis
    /// „Alle 283 Suchwörter ansehen ›“ (die Namen stehen schon in „Gesucht und nicht gefunden: …“). Nichts gekürzt: der
    /// Verweis öffnet die ganze Liste. nil = keine Suchwörter.
    static func searchedLink(profile: AllergyProfile, german: Bool) -> String? {
        let total = searchedTotal(profile: profile, german: german)
        return total > 0 ? T("bon.searched.all", total) : nil
    }
    /// Lauf 26 (AG7): Suchwort-Beispiele stehen nicht mehr im Kopf (getestet).
    static let showsSearchedExamples = false

    @ViewBuilder
    private var searchedLine: some View {
        let german = AllergenAnalysis.appLanguage.lowercased().hasPrefix("de")
        if let link = CheckReport.searchedLink(profile: profile, german: german) {
            Button {
                showsAllSearched = true
            } label: {
                // Lauf 22 (Y6): Verweis in Petrol halbfett (≥ 4,5:1 auf der Tönung). Lauf 26 (AG7): ohne Beispiele.
                HStack(spacing: 4) {
                    Text(link)
                    Image(systemName: "chevron.right")
                        .font(.system(size: searchedSize - 2, weight: .semibold))
                        .accessibilityHidden(true)
                }
                .font(.system(size: searchedSize, weight: .semibold))
                .foregroundStyle(Color(uiColor: ReceiptFont.searchedMoreColorUI))
                .frame(maxWidth: .infinity, minHeight: 32, alignment: .leading)
                .tapArea(6)
            }
            .buttonStyle(.plain)
            .accessibilityHint(T("bon.searched.hint"))
            .sheet(isPresented: $showsAllSearched) {
                SearchedWordsView(groups: CheckReport.searchedGroups(profile: profile, german: german))
            }
        }
    }

    /// Hinweis bei „Kein Treffer“. Lauf 15 (O4): nur noch ein kurzer Hinweis direkt auf der Schiefer-Tönung, ohne
    /// eigenen Papier-Kasten (vorher drei Flächenfarben übereinander) und ohne erneutes „keine Garantie“ – das steht
    /// schon in der Überschrift. Steht ohne Scrollen sichtbar direkt unter der Begründung.
    /// Lauf 23 (Z1, Sicherheit): ohne „i“ davor – es stand gleich neben dem „i“ des Status „Kein Treffer“.
    private var guaranteeBox: some View {
        VStack(alignment: .leading, spacing: 4) {
            ForEach(Array(CheckReport.promiseLines.enumerated()), id: \.offset) { _, line in
                Text(line)
                    .font(theme.font(.subheadline, weight: .semibold))
                    .foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    /// Lauf 15 (O4): der Hinweis hat keine eigene Fläche mehr (getestet).
    static let promiseHasBox = false

    /// Mono-Kopf über der Liste: "ZUTATENLISTE" bzw. "ZUTATENLISTE · NACH MILCH DURCHSUCHT"; rechts der Sprachwechsel.
    /// Lauf 12 (Y3): „Zutatenliste · Gesucht: Milch, Eier, Erdnüsse“ – Aufzählung nach dem Doppelpunkt, in keiner
    /// Sprache gebeugt (vorher „nach Milch, Eier und Erdnüsse durchsucht“).
    /// Lauf 17 (R5): immer nur „ZUTATENLISTE“ – „Gesucht: Milch, Eier, Erdnüsse“ steht schon oben in der Begründung
    /// („Gesucht und nicht gefunden: …“) und stand hier ein drittes Mal.
    static func listTitle(verdict: Verdict, profile: AllergyProfile) -> String {
        T("bon.list.head")
    }

    private var listHead: some View {
        let hasTranslation = analysis.ingredients.contains { $0.shownTranslation != nil }
        let title = CheckReport.listTitle(verdict: verdict, profile: profile)
        return HStack(alignment: .firstTextBaseline) {
            Text(title.uppercased())
                .font(.system(size: monoSize, weight: .medium, design: .monospaced))
                .tracking(ReceiptFont.monoTracking)
                .foregroundStyle(Palette.mono)
            Spacer(minLength: 8)
            if hasTranslation {
                Button {
                    showTranslations.toggle()
                } label: {
                    Text(showTranslations ? T("report.original") : T("report.translate")).tapArea(14)
                }
                .font(theme.font(.footnote, weight: .semibold))
                .tint(theme.accent)
            }
        }
    }

    /// Lauf 9 (Entwurf D, Bild 3): bei „Kein Treffer“ je weitere Person mit Treffern eine Zeile
    /// "Für dich: Nicht für dich · 4 Treffer" mit besorgtem Gesicht; Tippen wechselt die Person. Lauf 10 (V6): auch
    /// Personen mit „unklar“ ohne Treffer (neutrales Gesicht, ohne Trefferzahl).
    /// Lauf 12 (L2): steht direkt unter der Überschrift als getöntes Feld in der Farbe ihrer Stärke (Rot = meiden,
    /// Bernstein = Vorsicht) mit Rand und Zeichen – vorher eine Zeile ganz unten im Beleg, verdeckt vom Verlauf über
    /// „Fertig“.
    /// Lauf 20 (U1, Sicherheit): eigener Block unter der Kopfkarte mit Mono-Überschrift „Für andere Personen“, darunter
    /// je Person das getönte Feld (vorher steckte es in der Kopfkarte und war lauter als deren Überschrift).
    private func crossCheckBlock(_ flagged: [CrossCheck]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(T("bon.others.head").uppercased())
                .font(.system(size: monoSize, weight: .medium, design: .monospaced))
                .tracking(ReceiptFont.monoTracking)
                .foregroundStyle(Palette.mono)
                .accessibilityAddTraits(.isHeader)
            crossCheckAlerts(flagged)
        }
    }

    @ViewBuilder
    private func crossCheckAlerts(_ flagged: [CrossCheck]) -> some View {
        if !flagged.isEmpty {
            VStack(alignment: .leading, spacing: 8) {
                ForEach(flagged) { other in
                    let shape = RoundedRectangle(cornerRadius: CheckReport.alertCorner, style: .continuous)
                    Button {
                        onSwitchPerson?(other.id)
                    } label: {
                        HStack(spacing: 10) {
                            FaceView(isMe: other.isMe, mood: other.mood, size: 26)
                            // Lauf 22 (Y5): kein Urteils-Zeichen mehr zwischen Gesicht und Text – jede Treffer-Zeile
                            // darunter trägt ihr eigenes Zeichen (so passt „Ich: nicht geeignet · 2 Treffer“ in eine Zeile).
                            // Nur „unklar“ ohne Treffer behält es (dort gibt es keine Treffer-Zeile).
                            if other.showsHeadSymbol {
                                Image(systemName: other.symbol)
                                    .font(.system(size: 15, weight: .bold))
                                    .foregroundStyle(other.color)
                                    .accessibilityHidden(true)
                            }
                            // Lauf 16 (Q3): eine Zeile „Ich: nicht geeignet · 2 Treffer“; passt sie nicht, steht die
                            // Trefferzahl ganz in einer zweiten Zeile (vorher brach „(2 / Treffer)“ mitten um).
                            VStack(alignment: .leading, spacing: 2) {
                                ViewThatFits(in: .horizontal) {
                                    crossLine(other, includesCount: true)
                                        .fixedSize()
                                    VStack(alignment: .leading, spacing: 1) {
                                        crossLine(other, includesCount: false)
                                            .fixedSize(horizontal: false, vertical: true)
                                        if other.hitCount > 0 {
                                            Text(other.countText)
                                                .font(theme.font(.subheadline, weight: .bold))
                                                .foregroundStyle(Palette.ink)
                                                .fixedSize(horizontal: false, vertical: true)
                                        }
                                    }
                                }
                                // Lauf 19 (T3, Sicherheit): welche Treffer – „enthalten: Nüsse · Spuren: Sesam“.
                                // Lauf 22 (Y5): je Stufe eine eigene Zeile mit Zeichen wie in „Produkte“ (vorher eine
                                // Zeile, die „Spuren:“ und „Sesam“ auseinanderbrach).
                                ForEach(Array(other.stages.enumerated()), id: \.offset) { _, stage in
                                    HStack(alignment: .firstTextBaseline, spacing: 4) {
                                        Image(systemName: stage.symbol)
                                            .font(.system(size: CheckRow.stageSymbolSize - 1, weight: .semibold))
                                            .foregroundStyle(stage.color)
                                            .accessibilityHidden(true)
                                        Text(stage.text)
                                            .font(theme.font(.footnote, weight: .semibold))
                                            .foregroundStyle(Palette.ink)
                                            .fixedSize(horizontal: false, vertical: true)
                                    }
                                }
                            }
                            Spacer(minLength: 4)
                            if onSwitchPerson != nil {
                                Image(systemName: "chevron.right")
                                    .font(.footnote.weight(.semibold))
                                    .foregroundStyle(Palette.secondaryInk)
                                    .accessibilityHidden(true)
                            }
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 8)
                        .background(other.tone.tint, in: shape)
                        .overlay(shape.strokeBorder(other.color, lineWidth: CheckReport.alertBorder))
                        .contentShape(shape)
                    }
                    .buttonStyle(.plain)
                    .disabled(onSwitchPerson == nil)
                    .accessibilityElement(children: .combine)
                }
            }
        }
    }

    /// Lauf 16 (Q3): „Ich: nicht geeignet“ und, wenn gewünscht, „ · 2 Treffer“ als ein Text.
    private func crossLine(_ other: CrossCheck, includesCount: Bool) -> Text {
        (Text(other.title + ": ").foregroundColor(Palette.ink)
            + Text(other.headline).foregroundColor(other.color)
            + Text(includesCount ? other.countSuffix : "").foregroundColor(Palette.ink))
            .font(theme.font(.subheadline, weight: .bold))
    }

    /// Lauf 12 (L2): Teile oben im Beleg bei „Kein Treffer“, von oben nach unten (getestet).
    enum TopPart: String, CaseIterable { case head, verdict, crossCheck, readNote, changeNotice, reason, guarantee, searched }
    /// Lauf 20 (U1): ohne `.crossCheck` – der Querverweis steht nicht mehr in der Kopfkarte.
    static let noHitTopOrder: [TopPart] = [.head, .verdict, .readNote, .changeNotice, .reason, .guarantee, .searched]
    /// Lauf 20 (U1, Sicherheit): Teile des Belegs von oben: getönte Kopfkarte der gewählten Person, eigener Block für
    /// andere Personen (nur wenn es einen gibt), dann Zutatenliste und Begründungen.
    enum ReceiptPart: String, CaseIterable { case head, others, list }
    static let receiptOrder: [ReceiptPart] = [.head, .others, .list]
    /// Lauf 20 (U1): Steht der Querverweis in der Kopfkarte? Nein.
    static let crossCheckInHead = false
    static let crossBlockTop: CGFloat = 14
    static let crossBlockBottom: CGFloat = 4
    /// Lauf 20 (U14): keine farbige Leiste links an der Zutatenliste bei „Kein Treffer“.
    static let noHitListBar = false
    /// Lauf 16 (Q3): Der Vermerk „Gelesen für Mia“ im Bericht ohne Datum/Uhrzeit (steht im Kopf).
    static let readNoteShowsTime = false
    static let alertCorner: CGFloat = 10
    static let alertBorder: CGFloat = 1.5

    /// Lauf 12 (Y2): Hinweis im oberen Bon-Teil, wenn sich die Rezeptur geändert hat.
    static func showsChangeNotice(_ changes: [RecipeChange]?) -> Bool {
        !(changes ?? []).isEmpty
    }

    /// Lauf 12 (Y2): Bernstein-Zeile „Rezeptur geändert – Details unten“ (Warndreieck wie die Karte darunter).
    private var changeNotice: some View {
        Label(T("bon.changed.below"), systemImage: CheckReport.changeSymbol)
            .font(theme.font(.subheadline, weight: .semibold))
            .foregroundStyle(Palette.amberInk)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(Palette.tintCaution, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 8, style: .continuous).strokeBorder(Palette.traceLine, lineWidth: 1))
    }

    /// Lauf 7 (D43): Legende nur, wenn die Zutatenliste gelesen und markiert dasteht.
    static func showsLegend(_ analysis: AllergenAnalysis) -> Bool {
        !analysis.ingredients.isEmpty
    }

    /// Lauf 9: Kopf in Monoschrift (12 pt medium, +0,5): "Hofgold · Knusper-Müsli Beere" links, rechts die echte
    /// Prüfzeit (heute nur Uhrzeit, sonst Datum und Uhrzeit). Ohne Produktnamen "Spurenfrei · Prüfbeleg".
    /// Lauf 27 (AH6): eine Zeile Text statt zweier Spalten – „Hofgold · Knusper-Müsli Beere · 29.12.2026“. Vorher stand
    /// das Datum ohne Trenner rechts („… Beere 29.12. · 9:41“, Bild 3-ergebnis y ≈ 203), lange Namen stießen daran.
    private var receiptHead: some View {
        // Lauf 25 (AE3): der Produktname wird nie gekürzt („Knusper-Müsli Bee…“), er bricht in eine zweite Zeile um.
        Text(CheckReport.headText(productName: productName, brand: brand, date: date ?? Date()))
            .lineLimit(CheckReport.headTitleLineLimit)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .font(.system(size: monoSize, weight: .medium, design: .monospaced))
            .foregroundStyle(Palette.mono)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(CheckReport.headLine(date: date ?? Date(), personName: personName))
    }

    /// Lauf 25 (AE3): keine Zeilengrenze für Marke und Produktname im Belegkopf (nil = so viele Zeilen wie nötig).
    static let headTitleLineLimit: Int? = nil

    static func headTitle(productName: String, brand: String) -> String {
        let parts = [brand, productName].filter { !$0.isEmpty }
        return parts.isEmpty ? T("bon.head") : parts.joined(separator: " · ")
    }

    /// Lauf 19 (T6): immer Datum und Uhrzeit („29.12. · 09:41“). Vorher heute nur „0:57“ – las sich wie eine Dauer.
    /// Lauf 27 (AH3, Sicherheit/Vertrauen): nur das Datum, genau wie die Zeile in „Produkte“ (`CheckDate.day`, eine
    /// Quelle, ein Format). Die Uhrzeit ist weg: sie stand nur hier und machte Liste und Bericht verschieden.
    static func headTime(_ date: Date, now: Date = Date(), calendar: Calendar = TextLanguage.calendar) -> String {
        CheckDate.day(date)
    }

    /// Lauf 27 (AH6): Belegkopf als ein Text mit Trenner „·“ vor dem Datum.
    static func headText(productName: String, brand: String, date: Date) -> String {
        headTitle(productName: productName, brand: brand) + headSeparator + headTime(date)
    }

    /// Lauf 27 (AH6): Trenner zwischen Produkt und Datum (wie zwischen Marke und Produkt).
    static let headSeparator = " · "

    /// "29.12.2026 · für mich" bzw. "… · für Mia". Lauf 27 (AH3): Datum wie überall (`CheckDate.day`).
    static func headLine(date: Date, personName: String?) -> String {
        let who = personName.map { T("bon.for", $0) } ?? T("bon.for.me")
        return CheckDate.day(date) + " · " + who
    }

    /// Lauf 6 (M8): Bei schwerer Allergie bleibt "Spuren" bei unvollständiger Liste "meiden" (rot). Dazu der Hinweis,
    /// dass die Liste nicht ganz geprüft ist: Im ungeprüften Teil kann das Allergen auch als Zutat stehen.
    static func showsIncompleteHint(verdict: Verdict, analysis: AllergenAnalysis) -> Bool {
        verdict.level == .traces && verdict.tracesMatter
            && AllergenCheck.listIncomplete(analysis, untranslated: verdict.untranslated, unmatched: verdict.unmatched)
    }

    /// Kein Treffer auf einer Packung und kein Spurenhinweis gelesen: nie so tun, als gäbe es keinen.
    static func showsNoTracesHint(verdict: Verdict, analysis: AllergenAnalysis) -> Bool {
        guard verdict.level == .nothingFound, analysis.kind == .label else { return false }
        let read: String = analysis.tracesOriginal + analysis.tracesStatement
        return read.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private var noTracesLine: some View {
        Label(T("report.noTraces"), systemImage: "exclamationmark.magnifyingglass")
            .font(theme.font(.subheadline, weight: .semibold))
            .foregroundStyle(Palette.ink)
            .fixedSize(horizontal: false, vertical: true)
    }

    private var incompleteLine: some View {
        Label(T("report.incomplete"), systemImage: "text.badge.xmark")
            .font(theme.font(.subheadline, weight: .semibold))
            .foregroundStyle(Palette.ink)
            .fixedSize(horizontal: false, vertical: true)
    }

    private var nextStepLine: some View {
        Text(AllergenCheck.nextStep(verdict, personName: personName))
            .font(theme.font(.body))
            .foregroundStyle(Palette.ink)
            .fixedSize(horizontal: false, vertical: true)
    }

    // MARK: Angestrichenes Etikett

    private var labelSection: some View {
        let marking = LabelMarking.make(analysis, profile: profile, translated: showTranslations)
        return VStack(alignment: .leading, spacing: CheckReport.Dense.labelSpacing) {
            if marking.ingredients.isEmpty {
                Text(analysis.listReadable == .none ? T("report.unreadable.none") : T("report.unreadable.partial"))
                    .font(theme.font(.body))
                    .foregroundStyle(Palette.ink)
            } else {
                WordFlow(lineSpacing: CheckReport.lineSpacing) {
                    Text(T("bon.ingredients") + " ")
                        .font(.body.weight(.bold))
                        .foregroundStyle(Palette.ink)
                        .padding(.vertical, CheckReport.wordVerticalPadding)
                    ForEach(marking.ingredients) { word in wordView(word) }
                    if analysis.listReadable != .full { gapView }
                }
            }
            if !marking.traces.isEmpty {
                WordFlow(lineSpacing: CheckReport.lineSpacing) {
                    ForEach(marking.traces) { word in wordView(word) }
                }
            }
        }
    }

    /// D12: Die Markierung umfasst nur das Wort (3 pt Innenabstand, Ecke 3 pt); Satzzeichen und Leerzeichen stehen
    /// unmarkiert daneben. Punkt 2: SF Pro 17 pt, markierte Wörter fett.
    @ViewBuilder
    private func wordView(_ word: MarkedWord) -> some View {
        if let status = word.status {
            let tone = status.tone(tracesMatter: profile.severity.tracesMatter)
            let pad = CheckReport.markPadding(lead: word.lead, tail: word.tail)
            HStack(spacing: 0) {
                if !word.lead.isEmpty { plainText(word.lead) }
                Button {
                    if let photo = photos.first {
                        spot = SpotRequest(image: photo, term: word.term,
                                           reason: CheckReport.spotReason(term: word.term, verdict: verdict),
                                           title: CheckReport.spotTitle(term: word.term, verdict: verdict),
                                           status: CheckReport.spotStatus(term: word.term, verdict: verdict),
                                           stage: CheckReport.spotStage(term: word.term, verdict: verdict),
                                           tracesMatter: verdict.tracesMatter)
                    }
                } label: {
                    Text(word.text)
                        .font(.body.weight(tone.weight))
                        .foregroundStyle(tone.onFill)
                        .padding(.vertical, CheckReport.wordVerticalPadding)
                        .padding(.leading, pad.leading)
                        .padding(.trailing, pad.trailing)
                        // Lauf 26 (AG1): „möglich“ wellig, Spur gestrichelt, enthalten Fläche.
                        .background(MarkFill(tone: tone, wavy: status.markShape == .wavy))
                }
                .buttonStyle(.plain)
                .accessibilityLabel(T("report.mark.a11y", word.term, status.title))
                .accessibilityHint(photos.isEmpty ? "" : T("report.mark.hint"))
                plainText(word.tail)
                    .accessibilityHidden(true)
            }
        } else {
            plainText(word.full)
        }
    }

    /// Innenabstand der Markierung links und rechts (Lauf 6, D30): 3 pt, aber 0 pt zu einem Satzzeichen direkt daneben,
    /// damit kein Leerraum vor Komma oder Klammer entsteht ("Kiwi ," → "Kiwi,").
    static func markPadding(lead: String, tail: String) -> (leading: CGFloat, trailing: CGFloat) {
        func touches(_ character: Character?) -> Bool {
            guard let character else { return false }
            return !character.isWhitespace && !character.isLetter && !character.isNumber
        }
        return (touches(lead.last) ? 0 : 3, touches(tail.first) ? 0 : 3)
    }

    private func plainText(_ text: String) -> some View {
        Text(text)
            .font(.body)
            .foregroundStyle(Palette.ink)
            .padding(.vertical, CheckReport.wordVerticalPadding)
    }

    /// Nicht gelesene Stelle als schraffierte Lücke im Text.
    private var gapView: some View {
        Text(T("report.gap"))
            .font(.footnote.weight(.semibold))
            .foregroundStyle(Palette.ink)
            .padding(.horizontal, 8)
            .padding(.vertical, 6)
            .background(Hatching().clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous)))
            .overlay(RoundedRectangle(cornerRadius: 4, style: .continuous).strokeBorder(Palette.rest.opacity(0.6), lineWidth: 1))
            .accessibilityLabel(T("report.gap.a11y"))
    }

    // MARK: Abgleich-Zeilen (Lauf 9: im Beleg nur noch die Zeilen mit Begründung, die Chips zeigen den Rest)

    /// Eine Abgleich-Zeile: links was, rechts das Ergebnis in der Farbe des Befunds.
    struct Row: Identifiable, Equatable {
        let id: String
        let label: String
        let value: String
        let color: Color
        /// Begründung darunter (D25: nur bei Decknamen, Klammer-Zutat oder KI-Vermutung, nie bei Spuren).
        let detail: String?
    }

    /// Die Zeilen des Abgleichs (getestet): "Gelesen ··· 8 Zutaten", dann je Treffer "Nüsse ··· enthalten" bzw.
    /// "Erdnüsse ··· Spur" (Lauf 21: ohne „· schwer“, rot bei schwerer Allergie). Ohne Treffer
    /// "Erdnüsse, Nüsse, Sesam ··· 0" in Blaugrau.
    static func rows(verdict: Verdict, analysis: AllergenAnalysis, profile: AllergyProfile) -> [Row] {
        var out: [Row] = []
        if analysis.kind == .label || !analysis.ingredients.isEmpty {
            out.append(Row(id: "read", label: T("bon.read"), value: readValue(analysis), color: Palette.ink, detail: nil))
        }
        for hit in verdict.hits {
            // Lauf 20 (U3): derselbe kurze Name wie im Abzeichen („Nüsse“, nicht „Schalenfrüchte (Nüsse)“).
            out.append(Row(id: hit.id, label: HitList.shortName(hit), value: statusWord(hit.status, tracesMatter: verdict.tracesMatter),
                           color: hit.status.ink(tracesMatter: verdict.tracesMatter), detail: detail(for: hit)))
        }
        if verdict.level == .nothingFound {
            let names = profile.allergens.map(\.shortTitle) + profile.customTitles
            if !names.isEmpty {
                out.append(Row(id: "zero", label: names.joined(separator: ", "), value: "0", color: Palette.blueGrey, detail: nil))
            }
        }
        return out
    }

    /// Lauf 16 (Q1, Sicherheit): Begründungszeilen im Beleg – genau eine je gezähltem Treffer (Zahl der Zeilen =
    /// „4 Treffer“). Spuren bekommen „Im Spurenhinweis des Herstellers genannt“, eine Zutat, die das Allergen selbst
    /// ist, „Steht als Zutat in der Liste“; sonst die Begründung aus `detail(for:)`.
    static func reasonRows(verdict: Verdict, analysis: AllergenAnalysis, profile: AllergyProfile) -> [Row] {
        let hitIDs = Set(verdict.hits.map(\.id))
        let hitRows = rows(verdict: verdict, analysis: analysis, profile: profile).filter { hitIDs.contains($0.id) }
        return hitRows.map { row in
            guard row.detail == nil, let hit = verdict.hits.first(where: { $0.id == row.id }) else { return row }
            return Row(id: row.id, label: row.label, value: row.value, color: row.color, detail: fallbackDetail(for: hit))
        }
    }

    /// Lauf 17 (R7): Begründung für „Stelle im Foto“: der Treffer, zu dem das angetippte Wort gehört („Treffer für
    /// Nüsse: enthalten“). Passt kein Treffer sicher, keine Zeile (nil).
    /// Lauf 18 (G5): zuerst über das Wort selbst, über alle Treffer (gefundenes Wort oder das Allergen steckt im
    /// angetippten Wort): In „Vollmilchschokolade (Zucker, Haselnüsse)“ gehört „Haselnüsse“ zu Nüsse, nicht zu Milch.
    /// Passen mehrere Treffer (ganze Zutat in der Übersetzungsansicht), stehen alle da, je eine Zeile. Erst wenn kein
    /// Treffer zum Wort passt, zählt die Zutat (Rückfall wie bisher).
    /// Lauf 20 (U3): mit dem kurzen Namen wie im Abzeichen („Treffer für Nüsse: enthalten“).
    static func spotReason(term: String, verdict: Verdict) -> String? {
        let fitting = spotHits(term: term, verdict: verdict)
        guard !fitting.isEmpty else { return nil }
        return fitting.map { hit -> String in
            T("spot.reason", HitList.shortName(hit), statusWord(hit.status, tracesMatter: verdict.tracesMatter))
        }
        .joined(separator: "\n")
    }

    /// Lauf 20 (U3): Titel des Blatts „Stelle im Foto“: der Oberbegriff des Treffers („Nüsse“), nicht das gefundene
    /// Wort („Haselnüsse“ steht im Foto umrandet und im gelesenen Text hervorgehoben). Ohne passenden Treffer nil.
    static func spotTitle(term: String, verdict: Verdict) -> String? {
        let names = spotHits(term: term, verdict: verdict).map { HitList.shortName($0) }
        return names.isEmpty ? nil : names.joined(separator: ", ")
    }

    /// Lauf 26 (AG4): Stufe für den Titel des Blatts („Nüsse · enthalten“) – nur wenn alle passenden Treffer dieselbe
    /// Stufe haben; sonst nil, und das Blatt zeigt wie bisher je Treffer eine Begründungszeile.
    static func spotStatus(term: String, verdict: Verdict) -> String? {
        let words = spotHits(term: term, verdict: verdict).map { statusWord($0.status, tracesMatter: verdict.tracesMatter) }
        guard let first = words.first, words.allSatisfy({ $0 == first }) else { return nil }
        return first
    }

    /// Lauf 28 (AK2, Sicherheit): Stufe für Zeichen und Farbe im Titel des Blatts – nur wenn alle passenden Treffer
    /// dieselbe Stufe haben (wie `spotStatus`); sonst nil.
    static func spotStage(term: String, verdict: Verdict) -> FindingStatus? {
        let stages = spotHits(term: term, verdict: verdict).map(\.status)
        guard let first = stages.first, stages.allSatisfy({ $0 == first }) else { return nil }
        return first
    }

    /// Lauf 18 (G5) / Lauf 20: Treffer, zu denen das angetippte Wort gehört (Logik unverändert aus `spotReason`).
    static func spotHits(term: String, verdict: Verdict) -> [Hit] {
        let key = Matching.key(term)
        guard !key.isEmpty else { return [] }
        var fitting: [Hit] = verdict.hits.filter { (hit: Hit) -> Bool in
            let hitKey = Matching.key(hit.term)
            if !hitKey.isEmpty && (key.contains(hitKey) || hitKey.contains(key)) { return true }
            if let allergen = hit.allergen, Detector.find(allergen, in: term) != nil { return true }
            return false
        }
        if fitting.isEmpty, let hit = verdict.hits.first(where: { (hit: Hit) -> Bool in
            let sourceKey = Matching.key(hit.source)
            return !sourceKey.isEmpty && sourceKey.contains(key)
        }) {
            fitting = [hit]
        }
        return fitting
    }

    /// Lauf 16 (Q1): kurze Begründung, wo `detail(for:)` keine gibt (Spur, Zutat = Allergen).
    /// Lauf 25 (AE5): Wortlaut wie „gefunden als …“ („gefunden im Spurenhinweis …“, „gefunden in der Zutatenliste“).
    static func fallbackDetail(for hit: Hit) -> String {
        switch hit.status {
        case .traces: return T("bon.reason.trace")
        case .contains: return T("bon.reason.listed")
        case .possible: return hit.reason.isEmpty ? T("bon.reason.possible") : hit.reason
        }
    }

    static func readValue(_ analysis: AllergenAnalysis) -> String {
        switch analysis.listReadable {
        case .full: return T("bon.read.full", analysis.ingredients.count)
        case .partial: return T("bon.read.partial")
        case .none: return T("bon.read.none")
        }
    }

    /// Ergebnis-Wort rechts: enthalten / Spur / möglich.
    /// Lauf 21 (W1, Sicherheit): ein Treffer heißt in Abzeichen und Begründung gleich („Spur“, nicht einmal „Spur“
    /// und einmal „Spur · schwer“). Die Schwere zeigt die Farbe (rot bei schwerer Allergie) und einmal der Satz im
    /// Kopf („Bei schwerer Allergie zählen auch Spuren.“, `severeNote`). `tracesMatter` bleibt für die Aufrufer.
    static func statusWord(_ status: FindingStatus, tracesMatter: Bool) -> String {
        switch status {
        case .contains: return T("bon.contains")
        case .traces: return T("bon.traces")
        case .possible: return T("bon.possible")
        }
    }

    /// Lauf 21 (W1): Steht im Kopf einmal „Bei schwerer Allergie zählen auch Spuren.“? Ja bei schwerer Allergie mit
    /// Spur-Treffern – außer beim Urteil „Spuren“, dessen Satz die Schwere schon nennt („Bei schwerer Allergie bitte
    /// meiden.“).
    static func showsSevereNote(_ verdict: Verdict) -> Bool {
        verdict.tracesMatter && !verdict.traces.isEmpty && verdict.level != .traces && verdict.level != .nothingFound
    }

    /// D25: Begründung nur, wo sie etwas erklärt (Deckname, Klammer-Zutat, KI-Vermutung); Spuren-Zeilen ohne,
    /// die gestrichelte bzw. gelbe Markierung im Text zeigt sie schon.
    /// Lauf 6 (D25-Rest): auch keine Begründung, wenn die Zutat das Allergen selbst ist ("Sesam (12 %)" bei Sesam,
    /// "Kiwi" bei Kiwi); "Haselnussmark" bei Schalenfrüchten behält sie.
    /// Lauf 20 (U3): Bei Hauptallergenen statt „Haselnüsse: Teil der Gruppe Schalenfrüchte (Nüsse)“ (dritter Name
    /// für denselben Treffer) die Fundstelle „Fundstelle: „Haselnüsse““ – der Oberbegriff „Nüsse“ steht links in der
    /// Zeile. Nur für die beiden Standard-Begründungen (`reason.contains`, `reason.unsure`); andere Begründungen
    /// (z. B. KI hat eine Spur als Zutat gelesen) bleiben ganz stehen.
    static func detail(for hit: Hit) -> String? {
        if !hit.fromText { return hit.reason + " · " + T("report.fromAI") }
        if hit.status == .traces { return nil }
        if isSelfEvident(hit) { return nil }
        if let found = foundDetail(for: hit) { return found }
        return hit.reason
    }

    /// Lauf 20 (U3): „Fundstelle: „Haselnüsse““ bzw. bei „möglich“ „Fundstelle: „Lecithine“ – Herkunft steht nicht
    /// da“; nil, wenn die Begründung keine der beiden Standard-Begründungen ist.
    /// Lauf 21 (W1): Wortlaut „gefunden als „Haselnüsse““ – verbindet den Namen links („Nüsse“) mit dem markierten
    /// Wort in der Zutatenliste, einmal je Treffer.
    /// Lauf 25 (AE5): auch eigene Einträge (Kiwi) mit derselben Formel – vorher „Steht in der Zutat: …“ neben
    /// „gefunden als …“. Nur die Anzeige ändert sich; die Begründung des Abgleichs (`hit.reason`) bleibt.
    static func foundDetail(for hit: Hit) -> String? {
        guard hit.fromText, !hit.source.isEmpty else { return nil }
        let found = AllergenCheck.shownName(hit.source)
        guard !found.trimmingCharacters(in: .whitespaces).isEmpty else { return nil }
        guard let allergen = hit.allergen else {
            switch hit.status {
            case .contains:
                return hit.reason == T("reason.custom", found) ? T("bon.found", found) : nil
            case .possible:
                return hit.reason == T("reason.custom.possible", found) ? T("bon.found.part", found) : nil
            case .traces:
                return nil
            }
        }
        switch hit.status {
        case .contains:
            return hit.reason == T("reason.contains", found, allergen.title) ? T("bon.found", found) : nil
        case .possible:
            return hit.reason == T("reason.unsure", found, allergen.title) ? T("bon.found.possible", found) : nil
        case .traces:
            return nil
        }
    }

    /// Ist die Zutat nur der Name des Allergens oder das gefundene Suchwort (ohne Prozentangabe)?
    static func isSelfEvident(_ hit: Hit) -> Bool {
        guard hit.status == .contains, !hit.source.isEmpty else { return false }
        let ingredient = Detector.normalize(AllergenCheck.shownName(hit.source))
        guard !ingredient.isEmpty else { return false }
        var names: [String] = [hit.title, hit.term]
        if let allergen = hit.allergen { names += [allergen.title, allergen.shortTitle] }
        let keys = names.map { Detector.normalize($0) }.filter { !$0.isEmpty }
        return keys.contains { $0 == ingredient || Detector.foldedUmlauts($0) == Detector.foldedUmlauts(ingredient) }
    }

    /// Lauf 6 (M3): Der Warnsatz "Das ist keine Garantie …" steht im Beleg wieder sichtbar, zuerst und in Tinte.
    /// Lauf 15 (O4): ein kurzer Hinweis „Bei schwerer Allergie das Etikett immer selbst lesen. Rezepturen ändern
    /// sich.“ – „keine Garantie“ steht jetzt in der Überschrift (vorher hier ein zweites Mal).
    static var promiseLines: [String] { [T("verdict.none.hint")] }

    /// Lauf 6 (M3): "Bei schwerer Allergie immer das Etikett selbst lesen …" steht bei jedem Urteil, auch bei "kein Treffer".
    static func showsAskSource(_ verdict: Verdict) -> Bool { true }

    static let promiseCorner: CGFloat = 12
    static let promisePadding: CGFloat = 16

    /// Fuß: womit abgeglichen wurde. Lauf 7 (D43/D44): die Legende steht jetzt unter der Zutatenliste; der Fuß in
    /// SF Pro 13 pt, #5E6370 (≥ 4,5:1) statt Monoschrift grau.
    private var receiptFoot: some View {
        Text(T("report.matching", AllergenTable.stand))
            .font(.system(size: footSize))
            .foregroundStyle(ReceiptFont.detailColor)
            .fixedSize(horizontal: false, vertical: true)
    }

    // MARK: Fotos (Gericht, Speisekarte)

    private var photoStrip: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(Array(photos.enumerated()), id: \.offset) { _, image in
                    Image(uiImage: image)
                        .resizable().scaledToFill()
                        .frame(width: 64, height: 64)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
            }
        }
        .accessibilityHidden(true)
    }

    // MARK: Rezeptur geändert?

    /// Lauf 11 (H2): geänderte Rezeptur als Bernstein-Warnung unter dem Urteil: „Rezeptur geändert – Etikett selbst
    /// prüfen“ mit Warndreieck, darunter „Frühere Prüfung: 20. Dez. 2026“ (ohne „deiner“ – die frühere Prüfung gehört
    /// zum Produkt, nicht zu einer Person) und je Allergen „vorher → jetzt“. Keine Pfeile nach oben/unten mehr: ein
    /// Pfeil nach unten las sich als Entwarnung. Jede Änderung heißt: Etikett selbst lesen.
    private func changeCard(_ changes: [RecipeChange]) -> some View {
        let shape = RoundedRectangle(cornerRadius: 12, style: .continuous)
        return VStack(alignment: .leading, spacing: 8) {
            if changes.isEmpty {
                Label(T("report.same", previousText), systemImage: "equal.circle")
                    .font(theme.font(.subheadline, weight: .semibold))
                    .foregroundStyle(Palette.ink)
            } else {
                Label(T("report.changed.title"), systemImage: CheckReport.changeSymbol)
                    .font(theme.font(.headline, weight: .semibold))
                    .foregroundStyle(Palette.amberInk)
                    .fixedSize(horizontal: false, vertical: true)
                if !previousText.isEmpty {
                    Text(T("report.changed.since", previousText))
                        .font(theme.font(.footnote, weight: .medium))
                        .foregroundStyle(Palette.ink)
                }
                ForEach(changes) { change in
                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        Text(change.title)
                            .font(theme.font(.subheadline, weight: .semibold))
                            .foregroundStyle(Palette.ink)
                        Spacer(minLength: 8)
                        Text(CheckReport.changeLine(change))
                            .font(theme.font(.footnote))
                            .foregroundStyle(Palette.ink)
                            .multilineTextAlignment(.trailing)
                    }
                    .accessibilityElement(children: .combine)
                }
                Text(T("report.changed.hint"))
                    .font(theme.font(.footnote))
                    .foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(changes.isEmpty ? cardFill : Palette.tintCaution, in: shape)
        .overlay(shape.strokeBorder(changes.isEmpty ? Color.clear : Palette.traceLine, lineWidth: 1.5))
    }

    /// Lauf 11 (H2): Zeichen der Änderungskarte (Warndreieck in Bernstein, kein Pfeil).
    static let changeSymbol = "exclamationmark.triangle.fill"

    /// Lauf 11 (H2): "Spuren → nicht gefunden" (waagrechter Pfeil, keine Richtung nach oben oder unten).
    static func changeLine(_ change: RecipeChange) -> String {
        (change.before?.title ?? T("status.none")) + " → " + (change.after?.title ?? T("status.none"))
    }

    /// Lauf 11 (H2): Datum der früheren Prüfung; am selben Tag mit Uhrzeit, sonst nur das Datum.
    static func previousDateText(_ date: Date, now: Date = Date(), calendar: Calendar = TextLanguage.calendar) -> String {
        calendar.isDate(date, inSameDayAs: now)
            ? date.formatted(Date.FormatStyle(date: .abbreviated, time: .shortened).inAppCalendar)
            : date.formatted(Date.FormatStyle(date: .abbreviated, time: .omitted).inAppCalendar)
    }

    /// "Gleiche Allergene wie bei deiner Prüfung am …" nur, wenn diese Prüfung an einem anderen Tag war als heute
    /// (am selben Tag wirkt die Karte leer: "wie am heute").
    static func showsSameCard(previousDate: Date?, now: Date = Date(), calendar: Calendar = TextLanguage.calendar) -> Bool {
        guard let previousDate else { return false }
        return !calendar.isDate(previousDate, inSameDayAs: now)
    }

    private var previousText: String {
        previousDate.map { CheckReport.previousDateText($0) } ?? ""
    }

    /// Was der Hersteller selbst angibt (z. B. "glutenfrei"). Information, du entscheidest selbst.
    private func claimsLine(_ claims: [String]) -> some View {
        Label(T("report.claims", claims.joined(separator: ", ")), systemImage: "tag")
            .font(theme.font(.footnote))
            .foregroundStyle(Color.readableSecondary)
    }

    // MARK: Speisekarte

    private var dishesSection: some View {
        let flagged = analysis.dishes.filter { !AllergenCheck.personalHits($0, profile: profile).isEmpty }
        let rest = analysis.dishes.filter { AllergenCheck.personalHits($0, profile: profile).isEmpty }
        return VStack(alignment: .leading, spacing: 10) {
            if !flagged.isEmpty {
                SectionHeader(T("report.dishes.flagged"), trailing: "\(flagged.count)")
                ForEach(flagged, id: \.self) { dish in dishRow(dish, hits: AllergenCheck.personalHits(dish, profile: profile)) }
            }
            if !rest.isEmpty {
                SectionHeader(T("report.dishes.rest"), trailing: "\(rest.count)")
                ForEach(rest, id: \.self) { dish in dishRow(dish, hits: []) }
                Text(T("report.dishes.ask")).font(theme.font(.footnote)).foregroundStyle(Color.readableSecondary)
            }
        }
    }

    private func dishRow(_ dish: MenuDish, hits: [String]) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .firstTextBaseline) {
                Text(dish.name).font(theme.font(.headline, weight: .semibold))
                Spacer()
                HStack(spacing: 3) {
                    ForEach(dish.allergens, id: \.self) { allergen in
                        AllergenLetter(allergen: allergen, tint: profile.contains(allergen) ? Palette.red : Palette.rest,
                                       filled: profile.contains(allergen))
                    }
                }
            }
            if !hits.isEmpty {
                Text(T("report.dish.hits", hits.joined(separator: ", ")))
                    .font(theme.font(.subheadline, weight: .semibold))
                    .foregroundStyle(Palette.redInk)
            }
            if !dish.note.isEmpty {
                Text(dish.note).font(theme.font(.footnote)).foregroundStyle(Color.readableSecondary)
            }
            Divider().padding(.top, 4)
        }
        .accessibilityElement(children: .combine)
    }

    // MARK: Weitere Allergene

    /// Lauf 16 (Q4, Sicherheit): nicht mehr zugeklappt – Überschrift und jede Zeile stehen immer da (eine
    /// zugeklappte Liste kürzte eine Allergenliste).
    private func othersSection(_ others: [OtherFinding]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(T("report.others", others.count))
                .font(theme.font(.subheadline, weight: .semibold))
                .foregroundStyle(Palette.ink)
                .accessibilityAddTraits(.isHeader)
            ForEach(others) { other in
                HStack(spacing: 10) {
                    AllergenLetter(allergen: other.allergen, tint: Palette.rest, filled: false)
                    Text(other.allergen.title)
                        .font(theme.font(.subheadline))
                        .foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 8)
                    Text(other.detection.status.title).font(theme.font(.footnote)).foregroundStyle(Color.readableSecondary)
                }
                .accessibilityElement(children: .combine)
            }
            Text(T("report.others.hint"))
                .font(theme.font(.footnote))
                .foregroundStyle(Color.readableSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        // Lauf 15 (O8): eigene Karte auf Papier (vorher lose auf dem Leinen zwischen Beleg und Hinweisen).
        .padding(CheckReport.othersPadding)
        .background(cardFill, in: RoundedRectangle(cornerRadius: CheckReport.othersCorner, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: CheckReport.othersCorner, style: .continuous)
            .strokeBorder(cardLine, lineWidth: 1))
    }

    /// Lauf 15 (O8): „Weitere Allergene im Produkt“ als eigene Karte.
    static let othersInCard = true
    /// Lauf 16 (Q4): „Weitere Allergene“ ist nie zugeklappt (getestet).
    static let othersCollapsible = false
    static let othersPadding: CGFloat = 14
    static let othersCorner: CGFloat = 14

    // MARK: Hinweise

    private var notes: some View {
        VStack(alignment: .leading, spacing: 10) {
            if !analysis.note.isEmpty {
                Text(analysis.note)
                    .font(theme.font(.footnote))
                    .foregroundStyle(Color.readableSecondary)
            }
            if !analysis.tip.isEmpty {
                Label(analysis.tip, systemImage: "lightbulb")
                    .font(theme.font(.footnote))
                    .foregroundStyle(Color.readableSecondary)
            }
            if profile.severity == .severe {
                Label(T("report.severe"), systemImage: "cross.case")
                    .font(theme.font(.footnote, weight: .semibold))
                    .foregroundStyle(Palette.ink)
            }
            if CheckReport.showsAskSource(verdict) {
                Label(T("report.ask.source"), systemImage: "person.fill.questionmark")
                    .font(theme.font(.footnote))
                    .foregroundStyle(Color.readableSecondary)
            }
            mistakeButton
            MedicalDisclaimer(text: T("report.disclaimer"))
        }
    }

    /// "Fehler melden": Mail an die Support-Adresse, solange keine eingetragen ist derselbe Text zum Teilen.
    @ViewBuilder
    private var mistakeButton: some View {
        // Lauf 6 (K3-Rest): Urteil mit Namen der Person wie im Beleg ("Nicht für Mia").
        // Lauf 26 (AG6): „Für Mia · Nicht geeignet“.
        let title = VerdictStyle.namedHeadline(verdict, personName: personName, theme: theme)
        let report = MistakeReport.body(analysis: analysis, verdict: verdict, verdictTitle: title,
                                        productName: productName, brand: brand)
        let subject = MistakeReport.subject(productName: productName)
        if let url = MistakeReport.mailURL(subject: subject, body: report) {
            Link(destination: url) {
                Label(T("report.wrong"), systemImage: "envelope")
                    .font(theme.font(.footnote, weight: .semibold))
                    .tapArea(13)
            }
            .tint(theme.accent)
        } else {
            VStack(alignment: .leading, spacing: 4) {
                ShareLink(item: report, subject: Text(subject)) {
                    Label(T("report.share"), systemImage: "square.and.arrow.up")
                        .font(theme.font(.footnote, weight: .semibold))
                        .tapArea(13)
                }
                .tint(theme.accent)
                Text(T("report.share.hint")).font(theme.font(.caption)).foregroundStyle(Color.readableSecondary)
            }
        }
    }
}

// MARK: Neue Gestaltung

/// Ergebnis der neuen Gestaltung. Seite (`boldAnswer`): Urteil, ein Hauptsatz, dann die Felder mit den Treffern, ohne Treffer
/// zuerst die Warnungen zu anderen Personen, dann Kreis oder Feld. Die übrigen Schutzsätze stehen in der Leiste (`SafetyFoot`). Zweite Ebene
/// (`boldDetails`, hinter der Produktzeile): gelesene Liste, Fundstellen, weitere Allergene, Suchwörter, berichtigen, lange Hinweise.
private extension CheckReport {
    var boldAnswer: some View {
        let flagged: [CrossCheck] = CrossCheck.flagged(others, below: verdict.level)
        let plate: ResultPlate = ResultPlate.of(verdict)
        // Ein einzelner Treffer oder keiner: Die Teile stehen luftiger, statt alles oben und unten ein Loch.
        let isLight: Bool = verdict.hits.count < 2 && !BoldLook.isSmallPhone
        let people: [PersonLine] = PersonLine.list(verdict, personName: personName, flagged: flagged)
        let space: CGFloat = isLight ? (BoldLook.isTallPhone ? 28 : 20) : (people.isEmpty ? 12 : 10)
        return VStack(alignment: .leading, spacing: space) {
            boldHead(people)
            // Mit Treffern geben die Felder die Antwort. Ohne Treffer kommen Warnungen zuerst und das Bild danach: Auf dem
            // kleinen iPhone lag „Für dich: nicht geeignet“ sonst unter der Leiste, und das Bild wirkte wie eine Entwarnung.
            if plate == .foods { FoodPlate(verdict: verdict) }
            // Bei „unklar“ ist der nächste Schritt schon der Hauptsatz.
            if showsNextStep && !verdict.hits.isEmpty && verdict.level != .unclear { nextStepLine }
            if let open = CheckReport.openListText(verdict: verdict, analysis: analysis) { boldOpenList(open) }
            if CheckReport.showsNoTracesHint(verdict: verdict, analysis: analysis) { noTracesLine }
            if people.isEmpty {
                ForEach(flagged) { other in
                    OtherPersonCard(other: other, onSwitch: switchAction(to: other.id))
                }
            }
            if CheckReport.showsChangeNotice(changes) { changeCard(changes ?? []) }
            boldCircle(plate)
            if analysis.kind == .menu && !analysis.dishes.isEmpty { dishesSection }
        }
    }

    /// Mit `people` stehen statt der großen Überschrift alle Urteile in gleichen Zeilen: „Kein Treffer für Mia“ groß über einem roten
    /// „Für dich: nicht geeignet“ war zu verwechseln.
    func boldHead(_ people: [PersonLine]) -> some View {
        let words: BoldWords = CheckReport.boldWords(verdict, profile: profile, personName: personName, theme: theme)
        // Bei vielen Personen rückt der Warnsatz nach oben, sonst rutscht er auf kleinen iPhones unter die Leiste.
        let warnsFirst: Bool = people.count > 2
        return VStack(alignment: .leading, spacing: 4) {
            if warnsFirst, let main = words.main { BigWarning(text: main) }
            if people.isEmpty {
                VerdictHeader(verdict: verdict, personName: personName, date: date ?? Date(), readFor: readFor,
                              includesReadNote: false, showsSymbol: verdict.level != .nothingFound)
            } else {
                PersonVerdicts(lines: people, isSmall: BoldLook.isSmallPhone, onSwitch: onSwitchPerson)
                    .padding(.bottom, BoldLook.isSmallPhone ? 4 : 14)
            }
            if CheckReport.showsReadNote(verdict, readFor: readFor) {
                ReadNote(personName: personName, date: date ?? Date(), readFor: readFor,
                         showsTime: CheckReport.readNoteShowsTime)
            }
            if CheckReport.showsChangeNotice(changes) { changeNotice }
            if !warnsFirst, let main = words.main { BigWarning(text: main) }
            if let reason = words.reason {
                Text(reason)
                    .font(theme.font(.body))
                    .foregroundStyle(BoldLook.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 8)
    }

    @ViewBuilder
    func boldCircle(_ plate: ResultPlate) -> some View {
        switch plate {
        case .foods: EmptyView()
        case .question: QuestionCircle(tone: VerdictTone.of(verdict))
        case .noHit: SearchedFoods(items: FoodItem.all(profile))
        }
    }

    func switchAction(to id: String) -> (() -> Void)? {
        guard let onSwitchPerson else { return nil }
        return { onSwitchPerson(id) }
    }

    func boldOpenList(_ text: String) -> some View {
        Label(text, systemImage: "text.badge.xmark")
            .font(theme.font(.subheadline, weight: .semibold))
            .foregroundStyle(BoldLook.ink)
            .fixedSize(horizontal: false, vertical: true)
    }

    // MARK: Zweite Ebene

    var boldDetails: some View {
        let reasons: [Row] = CheckReport.reasonRows(verdict: verdict, analysis: analysis, profile: profile)
        let more: [OtherFinding] = AllergenCheck.others(in: analysis, profile: profile)
        let lead: [LeadSection] = CheckReport.leadSections(changes: changes, previousDate: previousDate,
                                                           hasBrand: !Matching.key(brand).isEmpty)
        return VStack(alignment: .leading, spacing: 20) {
            boldProduct
            if !photos.isEmpty && analysis.ingredients.isEmpty { photoStrip }
            if showsLabel { labelSection }
            if !reasons.isEmpty {
                VStack(alignment: .leading, spacing: 12) {
                    ForEach(reasons) { row in boldReason(row) }
                }
            }
            if let onCorrect {
                Button(action: onCorrect) { Label(T("report.correct"), systemImage: "pencil.line").tapArea(12) }
                    .font(theme.font(.subheadline, weight: .semibold))
                    .tint(theme.accent)
            }
            if verdict.level == .nothingFound { searchedLine }
            if !more.isEmpty { othersSection(more) }
            if lead.contains(.same) { changeCard([]) }
            if let claims = analysis.claims, !claims.isEmpty { claimsLine(claims) }
            notes
            Text(T("report.matching", AllergenTable.stand))
                .font(theme.font(.footnote))
                .foregroundStyle(BoldLook.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Produkt, Marke und Datum, dazu wie viel gelesen wurde und der Wechsel zur Übersetzung.
    var boldProduct: some View {
        let hasTranslation: Bool = analysis.ingredients.contains { $0.shownTranslation != nil }
        let name: String = productName.isEmpty ? T("bon.ingredients") : productName
        let parts: [String] = [brand, CheckReport.headTime(date ?? Date()), CheckReport.readDone(analysis)]
        let meta: String = parts.filter { !$0.isEmpty }.joined(separator: " · ")
        return HStack(alignment: .firstTextBaseline, spacing: 8) {
            VStack(alignment: .leading, spacing: 2) {
                Text(name)
                    .font(theme.font(.headline, weight: .bold))
                    .foregroundStyle(BoldLook.ink)
                    .accessibilityAddTraits(.isHeader)
                Text(meta)
                    .font(theme.font(.subheadline))
                    .foregroundStyle(BoldLook.muted)
            }
            .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 8)
            if hasTranslation {
                Button {
                    showTranslations.toggle()
                } label: {
                    Text(showTranslations ? T("report.original") : T("report.translate")).tapArea(14)
                }
                .font(theme.font(.footnote, weight: .semibold))
                .tint(theme.accent)
            }
        }
    }

    /// Eine Begründung (Fundstelle) je Treffer.
    func boldReason(_ row: Row) -> some View {
        VStack(alignment: .leading, spacing: 1) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(row.label).foregroundStyle(BoldLook.ink)
                Spacer(minLength: 8)
                Text(row.value).foregroundStyle(row.color)
            }
            .font(theme.font(.subheadline, weight: .bold))
            if let detail = row.detail {
                Text(detail)
                    .font(theme.font(.subheadline))
                    .foregroundStyle(BoldLook.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .accessibilityElement(children: .combine)
    }
}

extension CheckReport {
    /// Satz unter dem Urteil in der neuen Gestaltung. „Kein Treffer“: keiner, die gesuchten Lebensmittel stehen im Kreis. Zählen
    /// bei schwerer Allergie auch Spuren, sagt das der Satz; dass es nicht passt, steht direkt darüber.
    static func boldReasonText(_ verdict: Verdict, profile: AllergyProfile, personName: String?, theme: Theme) -> String? {
        if verdict.level == .nothingFound { return nil }
        if showsSevereNote(verdict) && verdict.avoid { return T("bon.severe.note") }
        return reason(verdict, profile: profile, personName: personName, theme: theme)
    }

    /// Rangfolge der Schutzsätze, jeder im vollen Wortlaut: ein Hauptsatz unter dem Urteil, bei „unklar“ ohne Treffer darunter der
    /// Grund, alles Übrige in der Leiste (`SafetyFoot`), wo es auch beim Rollen stehen bleibt.
    static func boldWords(_ verdict: Verdict, profile: AllergyProfile, personName: String?, theme: Theme) -> BoldWords {
        if verdict.level == .nothingFound {
            let parts: (lead: String, rest: String) = BoldWords.split(T("verdict.none.warning"))
            return BoldWords(main: parts.lead, reason: nil, quiet: parts.rest.isEmpty ? [] : [parts.rest])
        }
        let reason: String? = boldReasonText(verdict, profile: profile, personName: personName, theme: theme)
        let guarantee: [String] = showsHitGuarantee(verdict) ? [T("result.noguarantee")] : []
        guard verdict.level == .unclear else { return BoldWords(main: reason, reason: nil, quiet: guarantee) }
        let step: String = AllergenCheck.nextStep(verdict, personName: personName)
        if verdict.hits.isEmpty { return BoldWords(main: step, reason: reason, quiet: guarantee) }
        // „Packung genau lesen: Soja ist möglich.“ steht schon groß da, derselbe Rat folgt in der Leiste nicht noch einmal.
        let isSaid: Bool = verdict.kind == .label && verdict.readable == .full
        let quiet: String? = isSaid ? reason.map { BoldWords.split($0).lead } : reason
        return BoldWords(main: step, reason: nil, quiet: [quiet].compactMap { $0 } + guarantee)
    }

    /// Treffer, aber die Liste ist nicht ganz geprüft: Es kann mehr drin sein. Die Lücke im Text steht erst in der zweiten Ebene,
    /// darum sagt es die Seite selbst. Bei „unklar“ sagt es schon der nächste Schritt.
    static func openListText(verdict: Verdict, analysis: AllergenAnalysis) -> String? {
        guard !verdict.hits.isEmpty, verdict.level != .unclear, analysis.kind == .label else { return nil }
        if showsIncompleteHint(verdict: verdict, analysis: analysis) { return T("report.incomplete") }
        switch analysis.listReadable {
        case .none: return T("report.unreadable.none")
        case .partial: return T("report.unreadable.partial")
        case .full:
            let isOpen: Bool = AllergenCheck.listIncomplete(analysis, untranslated: verdict.untranslated, unmatched: verdict.unmatched)
            return isOpen ? T("report.incomplete") : nil
        }
    }
}

/// Lauf 9: Urteil einer anderen Person für dieselbe Liste ("Für dich: Nicht für dich · 4 Treffer").
struct CrossCheck: Identifiable {
    let id: String
    let isMe: Bool
    /// "Für dich" / "Für Mia".
    let title: String
    /// "Nicht für dich" usw.
    let headline: String
    let hitCount: Int
    /// Farbe des Urteils nach Stärke.
    let color: Color
    /// Lauf 10 (V6): Stufe des Urteils dieser Person (für „unklar“ ohne Treffer).
    let level: VerdictLevel
    /// Lauf 12 (L2): Stärke für Tönung und Rand des Feldes unter der Überschrift.
    let tone: VerdictTone
    /// Lauf 12 (L2): Zeichen wie vor dem Urteil dieser Person (Achteck, Dreieck, Raute).
    let symbol: String
    /// Lauf 19 (T3, Sicherheit): die Treffer dieser Person mit Namen („enthalten: Nüsse · Spuren: Sesam“); ohne
    /// Treffer leer. Vorher stand nur „2 Treffer“ da.
    var hitNames: String = ""
    /// Lauf 22 (Y5): dieselben Treffer je Stufe als eigene Zeile mit Zeichen („✕ enthalten: Nüsse“, „◌ Spuren: Sesam“).
    var stages: [HitList.Stage] = []

    /// Lauf 22 (Y5): Zeichen vor dem Urteil nur ohne Treffer-Zeilen (sonst stünde es doppelt).
    var showsHeadSymbol: Bool { stages.isEmpty }

    static func make(person: Person, analysis: AllergenAnalysis, theme: Theme) -> CrossCheck {
        let verdict = AllergenCheck.verdict(for: analysis, profile: person.profile)
        let tone = VerdictTone.of(verdict)
        // Lauf 15 (O4): „Ich: nicht geeignet (2 Treffer) ›“ statt „Für dich: Nicht für dich · 2 Treffer“ (holprig,
        // brach um). Links der Name wie im Personen-Umschalter, dann ein kurzes Urteil in der Farbe der Stärke.
        return CrossCheck(id: person.id, isMe: person.isMe,
                          title: person.isMe ? T("person.me") : person.name,
                          headline: status(for: verdict),
                          hitCount: verdict.hits.count,
                          color: tone.headline,
                          level: verdict.level,
                          tone: tone,
                          symbol: symbol(for: verdict),
                          hitNames: HitList.text(verdict),
                          stages: HitList.stages(verdict))
    }

    /// Lauf 12 (L2): wie `VerdictHeader.symbol(for:)`, hier ohne View-Aufruf (CrossCheck ist kein MainActor-Typ).
    static func symbol(for verdict: Verdict) -> String {
        // Lauf 24 (AB1): Achteck aus `FindingStatus.symbol` (eine Quelle für das Zeichen „enthalten“).
        switch verdict.level {
        case .contains: return FindingStatus.contains.symbol
        case .traces: return verdict.tracesMatter ? FindingStatus.contains.symbol : "exclamationmark.triangle.fill"
        // Lauf 22 (Y1, Sicherheit): wie überall das Zeichen für „möglich/unklar“, keine Raute.
        case .unclear: return FindingStatus.possible.symbol
        case .nothingFound: return NoHitMark.symbol
        }
    }

    /// Lauf 15 (O4): kurzes Urteil im Querverweis: meiden → „nicht geeignet“, Spur ohne schwere Allergie →
    /// „Vorsicht, Spuren“, sonst „unklar“. Nie ein beruhigendes Wort (bei „Kein Treffer“ steht die Person nicht da).
    static func status(for verdict: Verdict) -> String {
        switch VerdictTone.of(verdict) {
        case .avoid: return T("cross.status.avoid")
        case .caution: return verdict.level == .traces ? T("cross.status.traces") : T("cross.status.unclear")
        case .clear, .neutral: return T("cross.status.unclear")
        }
    }

    /// Lauf 10 (V6): Zeigt der Querverweis bei „Kein Treffer“ diese Person? Ja bei Treffern und auch bei „unklar“
    /// ohne Treffer (vorher nur mit Treffern – „unklar“ für eine andere Person blieb unsichtbar).
    var shownOnNoHit: Bool { hitCount > 0 || level != .nothingFound }

    /// Lauf 10 (V6): Zeilen des Querverweises unter einem Urteil.
    /// Lauf 18 (G9): Ist das Urteil der gewählten Person gelb (Spur oder unklar), stehen die Personen da, für die das
    /// Produkt rot ist („Mia: nicht geeignet“) – vorher nur bei „Kein Treffer“. Bei „enthält“ bleibt es leer.
    static func flagged(_ others: [CrossCheck], below level: VerdictLevel) -> [CrossCheck] {
        switch level {
        case .nothingFound: return others.filter(\.shownOnNoHit)
        case .traces, .unclear: return others.filter { $0.tone == .avoid }
        case .contains: return []
        }
    }

    /// Lauf 10 (V6): Gesicht der Zeile: besorgt bei Treffern, neutral bei „unklar“ ohne Treffer.
    var mood: FaceArt.Mood { hitCount > 0 ? .sorry : .ok }

    /// Lauf 10 (V6): „· 4 Treffer“ nur mit Treffern (sonst stünde „0 Treffer“ neben „unklar“).
    /// Text wie `HitSummary.countLine`, hier ohne View-Aufruf (CrossCheck ist kein MainActor-Typ).
    /// Lauf 15 (O4): in Klammern „(2 Treffer)“ statt „· 2 Treffer“.
    /// Lauf 16 (Q3): wieder „ · 2 Treffer“ (kürzer als „ (2 Treffer)“, keine Klammer, die umbricht).
    var countSuffix: String {
        guard hitCount > 0 else { return "" }
        return " · " + countText
    }

    /// Lauf 16 (Q3): „2 Treffer“ allein (zweite Zeile, wenn die erste nicht passt); ohne Treffer leer.
    var countText: String {
        guard hitCount > 0 else { return "" }
        return hitCount == 1 ? T("bon.hits.one") : T("bon.hits.many", hitCount)
    }
}

/// Lauf 27 (AH3, Sicherheit/Vertrauen): ein Datumsformat für gespeicherte Prüfungen – Belegkopf im Bericht und Zeile
/// in „Produkte“ („Geprüft am 27.12.2026“, „7× geprüft · zuletzt 29.12.2026“). Kurz und mit Jahr, damit der Kopf meist
/// in eine Zeile passt und alte Prüfungen eindeutig sind.
enum CheckDate {
    static func day(_ date: Date) -> String {
        date.formatted(Date.FormatStyle(date: .numeric, time: .omitted).inAppCalendar)
    }
}

/// Lauf 9: gestrichelte Trennlinie des Belegs (1,5 pt, Strich 5 / Lücke 4, #E3D8C8).
struct DashedRule: View {
    var body: some View {
        UnderlineShape()
            .stroke(Palette.dots, style: StrokeStyle(lineWidth: 1.5, dash: [5, 4]))
            .frame(height: 1.5)
            .accessibilityHidden(true)
    }
}

/// Lauf 24 (AB2, Sicherheit): Unterkante (y im sichtbaren Bereich `CheckReport.scrollSpace`) je Begründungszeile.
struct ReasonBottomsKey: PreferenceKey {
    static let defaultValue: [String: CGFloat] = [:]
    static func reduce(value: inout [String: CGFloat], nextValue: () -> [String: CGFloat]) {
        value.merge(nextValue()) { _, new in new }
    }
}

/// Lauf 24 (AB2, Sicherheit): Liegen Begründungen des Berichts unter der sichtbaren Kante, steht an der Kante
/// „2 weitere Begründungen ↓“; Tippen scrollt zu den Begründungen. Gemessen (Bilder Lauf 23, 1 pt ≈ 1 px): bei Mia
/// endet die zweite Begründung bei y ≈ 815, die Kante (Verlauf über „Fertig“) liegt bei y ≈ 762 – ein kompakterer
/// Kopf bringt höchstens ≈ 10 pt (bei „Ich“ fehlen ≈ 190 pt), darum der Hinweis statt weiterer Verdichtung.
/// Lauf 25 (AE1, Sicherheit): der Hinweis schwebt nicht mehr über dem Inhalt (er lag auf „Kann Spuren von Erdnüssen“
/// und verdeckte genau das Spur-Wort, Bild 3-ergebnis y ≈ 732). Dieser Modifier misst nur noch und meldet über
/// `hasMore`, ob eine Begründung nicht ganz lesbar ist; den Knopf zeigt die Leiste selbst (`ReasonMoreButton`: in
/// der Fertig-Leiste über dem Knopf, im Verlauf als eigene Leiste unten) – außerhalb des Inhalts.
/// Lauf 25 (AE2, Sicherheit): ohne Zahl. „2 weitere Begründungen“ stand da, obwohl eine davon schon halb sichtbar war
/// (Bild 3-ergebnis-mia y ≈ 746); wo die Grenze liegt, ist bei halb sichtbaren Zeilen unsicher. Jetzt neutral
/// „Weitere Begründungen ↓“, solange mindestens eine Begründung nicht ganz lesbar ist.
/// Lauf 28 (AK3/AK4, Sicherheit): Der Hinweis gilt für jeden Inhalt unter der Leiste, nicht nur für Begründungen.
/// Gemessen (Bilder Lauf 27): Kein-Treffer-Bericht für Mia, Fußtext „…29.12.2026). Dein Profil wird nicht
/// verschickt.“ bei y ≈ 775–792 unter der Linie (y ≈ 790) ohne Hinweis; 3-ergebnis-zutaten „Weitere Allergene (3)“
/// halb unter der Leiste (y ≈ 740). Jetzt zeigt die Leiste „Weiterer Inhalt ↓“, sobald der Inhalt unter ihr weitergeht.
struct ReasonEdgeHint: ViewModifier {
    /// Lauf 28 (AK3/AK4): Was unter der Kante liegt – Begründungen (Vorrang), sonst anderer Inhalt, sonst nichts.
    enum More: Equatable { case nothing, reasons, content }

    /// Lauf 25 (AE1): gemeldet an die Leiste, die den Knopf zeigt. Lauf 28: welche Art (statt nur ja/nein).
    @Binding var more: More
    /// Unten nicht ganz lesbarer Streifen (Verlauf über der Knopfleiste).
    var fade: CGFloat = 0
    /// Neue Gestaltung: gemessene Oberkante der Leiste auf dem Bildschirm; ohne Angabe zählt der untere Sicherheitsabstand.
    var barTop: CGFloat? = nil

    @State private var bottoms: [String: CGFloat] = [:]
    @State private var contentEnd: CGFloat = 0
    @State private var visibleBottom: CGFloat = .greatestFiniteMagnitude

    func body(content: Content) -> some View {
        let state = ReasonEdgeHint.state(bottoms: Array(bottoms.values), contentEnd: contentEnd,
                                         visibleBottom: visibleBottom, fade: fade)
        return content
            .coordinateSpace(name: CheckReport.scrollSpace)
            .onPreferenceChange(ReasonBottomsKey.self) { value in bottoms = value }
            .onPreferenceChange(ContentEndKey.self) { value in contentEnd = value }
            .background(
                GeometryReader { geo in
                    // Inhalt und Leiste im selben Maß (Bildschirm), sonst kann „Weiterer Inhalt ↓“ erscheinen,
                    // obwohl alles zu sehen ist (kleines iPhone, Bild vom 1.1.).
                    let bottom: CGFloat = barTop ?? (geo.size.height - geo.safeAreaInsets.bottom)
                    Color.clear
                        .onAppear { visibleBottom = bottom }
                        .onChange(of: bottom) { _, new in visibleBottom = new }
                }
            )
            .onChange(of: state, initial: true) { _, new in more = new }
    }

    /// Lauf 28 (AK3/AK4): Begründungen nicht ganz lesbar → `.reasons`; sonst endet der Inhalt unter der Linie der
    /// Leiste → `.content`; sonst `.nothing`.
    static func state(bottoms: [CGFloat], contentEnd: CGFloat, visibleBottom: CGFloat, fade: CGFloat) -> More {
        if hasMore(bottoms: bottoms, visibleBottom: visibleBottom, fade: fade) { return .reasons }
        return contentEnd > visibleBottom + contentTolerance ? .content : .nothing
    }

    /// Lauf 28 (AK3/AK4): Rundung beim Messen (1 pt); alles, was mehr als das unter der Linie liegt, zählt.
    static let contentTolerance: CGFloat = 1

    /// Lauf 28 (AK3/AK4): Text je Art – „Weitere Begründungen ↓“ bzw. „Weiterer Inhalt ↓“.
    static func hintText(for more: More) -> String {
        more == .content ? T("bon.content.more") : T("bon.reasons.more")
    }

    /// Zahl der Begründungen, deren Unterkante unter der lesbaren Kante liegt (sichtbare Unterkante minus Verlauf).
    /// Halb sichtbare Zeilen zählen mit (nicht ganz lesbar); darum zeigt der Hinweis seit Lauf 25 keine Zahl.
    static func hiddenCount(bottoms: [CGFloat], visibleBottom: CGFloat, fade: CGFloat) -> Int {
        let limit = visibleBottom - fade
        return bottoms.filter { $0 > limit }.count
    }

    /// Lauf 25 (AE2): Ist mindestens eine Begründung nicht ganz lesbar? Dann steht der Hinweis da.
    static func hasMore(bottoms: [CGFloat], visibleBottom: CGFloat, fade: CGFloat) -> Bool {
        hiddenCount(bottoms: bottoms, visibleBottom: visibleBottom, fade: fade) > 0
    }

    /// Lauf 25 (AE2): „Weitere Begründungen ↓“ – ohne Zahl (vorher „1 weitere Begründung ↓“ / „n weitere …“).
    static var text: String { T("bon.reasons.more") }

    /// Lauf 25 (AE1): Mindesthöhe des Knopfs in der Leiste.
    static let buttonHeight: CGFloat = 32
}

/// Lauf 25 (AE1, Sicherheit): Knopf „Weitere Begründungen ↓“ in der Leiste unter dem Inhalt (nie über dem Text);
/// Tippen scrollt zu den Begründungen.
/// Lauf 28 (AK3/AK4): auch für anderen Inhalt („Weiterer Inhalt ↓“ scrollt ans Ende des Inhalts).
struct ReasonMoreButton: View {
    let proxy: ScrollViewProxy
    var more: ReasonEdgeHint.More = .reasons
    /// Neue Gestaltung: als kleine Taste statt als lose Zeile. Sie erscheint nur bei langem Inhalt.
    var isBold = false

    var body: some View {
        Button {
            withAnimation(.easeInOut(duration: 0.3)) {
                if more == .content {
                    proxy.scrollTo(CheckReport.contentEndID, anchor: .bottom)
                } else {
                    proxy.scrollTo(CheckReport.reasonsID, anchor: .center)
                }
            }
        } label: {
            Text(ReasonEdgeHint.hintText(for: more))
                .font(.footnote.weight(.semibold))
                .foregroundStyle(isBold ? BoldLook.ink : Palette.ink)
                .padding(.horizontal, isBold ? 16 : 0)
                .frame(minHeight: ReasonEdgeHint.buttonHeight)
                .background(Capsule().fill(isBold ? BoldLook.fill : Color.clear))
                .frame(maxWidth: .infinity)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityHint(T(more == .content ? "bon.content.more.hint" : "bon.reasons.more.hint"))
    }
}

/// Lauf 28 (AK3/AK4): Unterkante des ganzen Inhalts (y im sichtbaren Bereich `CheckReport.scrollSpace`).
struct ContentEndKey: PreferenceKey {
    static let defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) { value = max(value, nextValue()) }
}

extension View {
    /// Meldet die Oberkante einer Leiste auf dem Bildschirm (für `ReasonEdgeHint.barTop`).
    func reportsTop(_ top: Binding<CGFloat?>) -> some View {
        background(
            GeometryReader { geo in
                let minY: CGFloat = geo.frame(in: .global).minY
                Color.clear
                    .onAppear { top.wrappedValue = minY }
                    .onChange(of: minY) { _, new in top.wrappedValue = new }
            }
        )
    }

    /// Lauf 28 (AK3/AK4): meldet die Unterkante dieses Inhalts an `ReasonEdgeHint` und ist das Ziel von
    /// „Weiterer Inhalt ↓“. `onScreen`: auf dem Bildschirm gemessen, passend zu `ReasonEdgeHint.barTop`.
    func reportsContentEnd(onScreen: Bool = false) -> some View {
        background(
            GeometryReader { geo in
                let space: CoordinateSpace = onScreen ? .global : .named(CheckReport.scrollSpace)
                Color.clear.preference(key: ContentEndKey.self, value: geo.frame(in: space).maxY)
            }
        )
        .id(CheckReport.contentEndID)
    }
}

/// Welche Stelle im Foto gezeigt werden soll.
struct SpotRequest: Identifiable {
    let id = UUID()
    let image: UIImage
    let term: String
    /// Lauf 17 (R7): Begründung unter dem Foto („Treffer für Nüsse: enthalten“); nil = keine.
    var reason: String? = nil
    /// Lauf 20 (U3): Titel des Blatts („Nüsse“); nil = das gefundene Wort.
    var title: String? = nil
    /// Lauf 26 (AG4): Stufe im Titel („Nüsse · enthalten“); nil = keine eindeutige Stufe (dann die Begründungszeile).
    var status: String? = nil
    /// Lauf 28 (AK2, Sicherheit): Stufe für Zeichen und Farbe im Titel des Blatts; nil = keine eindeutige Stufe.
    var stage: FindingStatus? = nil
    /// Lauf 28 (AK2): Stärke der Person (Farbe von Spur/möglich wie im Chip).
    var tracesMatter = false
}

/// Lauf 17 (R2, Sicherheit): alle Suchwörter des Abgleichs je Eintrag des Profils – öffnet sich aus der Zeile
/// „… und N weitere“ unter „Kein Treffer“. Nichts gekürzt.
struct SearchedWordsView: View {
    @Environment(\.dismiss) private var dismiss
    let groups: [CheckReport.SearchedGroup]

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Text(T("searched.intro", AllergenTable.stand))
                        .font(.footnote)
                        .foregroundStyle(Color.readableSecondary)
                }
                ForEach(Array(groups.enumerated()), id: \.offset) { _, group in
                    Section {
                        Text(group.all.joined(separator: " · "))
                            .font(.subheadline)
                            .fixedSize(horizontal: false, vertical: true)
                            .textSelection(.enabled)
                        // Lauf 18 (G7): auch die Wörter, die nur „möglich“ ergeben.
                        if !group.possible.isEmpty {
                            Text(T("lookup.unsure", group.possible.joined(separator: ", ")))
                                .font(.footnote)
                                .foregroundStyle(Color.readableSecondary)
                                .fixedSize(horizontal: false, vertical: true)
                                .textSelection(.enabled)
                        }
                    } header: {
                        Text(group.name + " · " + String(group.count))
                    }
                }
            }
            .navigationTitle(T("searched.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.close")) { dismiss() }
                }
            }
        }
    }
}
