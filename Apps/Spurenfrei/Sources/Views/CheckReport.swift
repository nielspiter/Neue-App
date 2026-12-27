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
    /// Lauf 7 (D45): Innenschatten oben im Beleg (frisch gedruckt, direkt nach dem Foto).
    var printSlot = false
    @ScaledMetric(relativeTo: .footnote) private var footSize: CGFloat = ReceiptFont.footSize

    @State private var showOthers = false
    @State private var showTranslations = true
    @State private var spot: SpotRequest?

    private var verdict: Verdict { AllergenCheck.verdict(for: analysis, profile: profile) }

    static let ingredientsID = "ingredients"
    /// D18 (Lauf 4): gedrängter Prüfbericht. Zeilenabstand im Fließtext 2 pt, Wörter oben/unten 1 pt
    /// (mit 17-pt-Schrift ergibt das rund 24 pt Zeilenhöhe, Wahl Punkt 2).
    static let lineSpacing: CGFloat = 2
    static let wordVerticalPadding: CGFloat = 1
    /// Innenabstand des Papiers (Entwurf B: innen 22/20).
    static let paperPadding: CGFloat = 20

    var body: some View {
        VStack(alignment: .leading, spacing: 22) {
            // Geänderte Rezeptur ist eine Warnung und steht über dem Beleg. "Gleiche Allergene wie am …" steht darunter
            // und nur, wenn die frühere Prüfung an einem anderen Tag war (Design-Prüfung Lauf 2).
            if let changes, !changes.isEmpty { changeCard(changes) }
            receipt
            if let changes, changes.isEmpty, CheckReport.showsSameCard(previousDate: previousDate) { changeCard(changes) }
            if !photos.isEmpty && analysis.ingredients.isEmpty { photoStrip }
            if analysis.kind == .menu && !analysis.dishes.isEmpty { dishesSection }
            if let claims = analysis.claims, !claims.isEmpty { claimsLine(claims) }
            let others = AllergenCheck.others(in: analysis, profile: profile)
            if !others.isEmpty { othersSection(others) }
            notes
        }
        .sheet(item: $spot) { request in
            PhotoSpotView(image: request.image, term: request.term)
        }
        .onAppear {
            // Nur für Bildschirmfotos: `-shotSpot YES` öffnet die Stelle des ersten Treffers im Foto.
            if UserDefaults.standard.bool(forKey: "shotSpot"), spot == nil, let photo = photos.first,
               let first = LabelMarking.make(analysis, profile: profile, translated: false).ingredients.first(where: { $0.status != nil }) {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { spot = SpotRequest(image: photo, term: first.term) }
            }
        }
    }

    /// Zeigt der Beleg die gelesene Zutatenliste?
    private var showsLabel: Bool { analysis.kind == .label || !analysis.ingredients.isEmpty }

    /// Hauptschritt nur, wenn er etwas Neues sagt (bei "enthält" steht alles schon im Urteil, bei "kein Treffer"
    /// sagt es der Kasten "Kein Versprechen").
    private var showsNextStep: Bool {
        verdict.level == .unclear || analysis.kind != .label
    }

    // MARK: Beleg

    private var receipt: some View {
        VStack(alignment: .leading, spacing: 14) {
            receiptHead
            DottedRule()
            VerdictHeader(verdict: verdict, personName: personName, productName: productName, brand: brand,
                          showsSummary: !showsLabel)
            if showsNextStep { nextStepLine }
            if CheckReport.showsIncompleteHint(verdict: verdict, analysis: analysis) { incompleteLine }
            if showsLabel {
                DottedRule()
                labelSection.id(CheckReport.ingredientsID)
                // Lauf 7 (D43): eine Legende für alle, direkt unter der Zutatenliste (vorher im Fuß, je Person anders).
                if CheckReport.showsLegend(analysis) { ReceiptLegend() }
            }
            DottedRule()
            matchLines
            if verdict.level == .nothingFound { promiseBox }
            DottedRule()
            receiptFoot
            if let onCorrect {
                Button(action: onCorrect) { Label(T("report.correct"), systemImage: "pencil.line") }
                    .font(theme.font(.subheadline, weight: .semibold))
                    .tint(theme.accent)
            }
        }
        .padding(.horizontal, CheckReport.paperPadding)
        .padding(.top, 22)
        .padding(.bottom, CheckReport.paperPadding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .receiptPaper()
        .overlay(alignment: .top) {
            if printSlot { PrintSlotShade() }
        }
    }

    /// Lauf 7 (D43): Legende nur, wenn die Zutatenliste gelesen und markiert dasteht.
    static func showsLegend(_ analysis: AllergenAnalysis) -> Bool {
        !analysis.ingredients.isEmpty
    }

    /// Kopf in Monoschrift: "Spurenfrei · Prüfbeleg", darunter Datum · Uhrzeit · für wen. Rechts der Sprachwechsel.
    private var receiptHead: some View {
        let hasTranslation = analysis.ingredients.contains { $0.shownTranslation != nil }
        return VStack(alignment: .leading, spacing: 2) {
            HStack(alignment: .firstTextBaseline) {
                Text(T("bon.head"))
                Spacer(minLength: 8)
                if hasTranslation {
                    Button(showTranslations ? T("report.original") : T("report.translate")) {
                        showTranslations.toggle()
                    }
                    .font(theme.font(.footnote, weight: .semibold))
                    .tint(theme.accent)
                }
            }
            Text(CheckReport.headLine(date: date ?? Date(), personName: personName))
        }
        .font(.system(size: monoSize, design: .monospaced))
        .foregroundStyle(Palette.mono)
    }

    /// "27.12.26, 09:41 · für mich" bzw. "… · für Mia".
    static func headLine(date: Date, personName: String?) -> String {
        let who = personName.map { T("bon.for", $0) } ?? T("bon.for.me")
        return date.formatted(date: .numeric, time: .shortened) + " · " + who
    }

    /// Lauf 6 (M8): Bei schwerer Allergie bleibt "Spuren" bei unvollständiger Liste "meiden" (rot). Dazu der Hinweis,
    /// dass die Liste nicht ganz geprüft ist: Im ungeprüften Teil kann das Allergen auch als Zutat stehen.
    static func showsIncompleteHint(verdict: Verdict, analysis: AllergenAnalysis) -> Bool {
        verdict.level == .traces && verdict.tracesMatter
            && AllergenCheck.listIncomplete(analysis, untranslated: verdict.untranslated, unmatched: verdict.unmatched)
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
        return VStack(alignment: .leading, spacing: 12) {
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
                    if let photo = photos.first { spot = SpotRequest(image: photo, term: word.term) }
                } label: {
                    Text(word.text)
                        .font(.body.weight(tone.weight))
                        .foregroundStyle(tone.onFill)
                        .padding(.vertical, CheckReport.wordVerticalPadding)
                        .padding(.leading, pad.leading)
                        .padding(.trailing, pad.trailing)
                        .background(MarkFill(tone: tone))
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

    // MARK: Abgleich-Zeilen

    private var matchLines: some View {
        VStack(alignment: .leading, spacing: 8) {
            ForEach(CheckReport.rows(verdict: verdict, analysis: analysis, profile: profile)) { row in
                ReceiptLine(label: row.label, value: row.value, valueColor: row.color, detail: row.detail)
            }
        }
    }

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
    /// "Erdnüsse ··· Spur · schwer". Ohne Treffer "Erdnüsse, Nüsse, Sesam ··· 0" in Blaugrau.
    static func rows(verdict: Verdict, analysis: AllergenAnalysis, profile: AllergyProfile) -> [Row] {
        var out: [Row] = []
        if analysis.kind == .label || !analysis.ingredients.isEmpty {
            out.append(Row(id: "read", label: T("bon.read"), value: readValue(analysis), color: Palette.ink, detail: nil))
        }
        for hit in verdict.hits {
            out.append(Row(id: hit.id, label: hit.title, value: statusWord(hit.status, tracesMatter: verdict.tracesMatter),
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

    static func readValue(_ analysis: AllergenAnalysis) -> String {
        switch analysis.listReadable {
        case .full: return T("bon.read.full", analysis.ingredients.count)
        case .partial: return T("bon.read.partial")
        case .none: return T("bon.read.none")
        }
    }

    /// Ergebnis-Wort rechts: enthalten / Spur · schwer / Spur / möglich.
    static func statusWord(_ status: FindingStatus, tracesMatter: Bool) -> String {
        switch status {
        case .contains: return T("bon.contains")
        case .traces: return tracesMatter ? T("bon.traces.severe") : T("bon.traces")
        case .possible: return T("bon.possible")
        }
    }

    /// D25: Begründung nur, wo sie etwas erklärt (Deckname, Klammer-Zutat, KI-Vermutung); Spuren-Zeilen ohne,
    /// die gestrichelte bzw. gelbe Markierung im Text zeigt sie schon.
    /// Lauf 6 (D25-Rest): auch keine Begründung, wenn die Zutat das Allergen selbst ist ("Sesam (12 %)" bei Sesam,
    /// "Kiwi" bei Kiwi); "Haselnussmark" bei Schalenfrüchten behält sie.
    static func detail(for hit: Hit) -> String? {
        if !hit.fromText { return hit.reason + " · " + T("report.fromAI") }
        if hit.status == .traces { return nil }
        if isSelfEvident(hit) { return nil }
        return hit.reason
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

    /// "Kein Versprechen" (Wahl Punkt 5): gerader Kasten, 1 pt gestrichelt #8A97A6, Ecke 12, innen 16.
    private var promiseBox: some View {
        let shape = RoundedRectangle(cornerRadius: CheckReport.promiseCorner, style: .continuous)
        return VStack(alignment: .leading, spacing: 4) {
            Text(T("bon.promise.title"))
                .font(theme.font(.headline, weight: .bold))
                .foregroundStyle(Palette.blueGrey)
            ForEach(Array(CheckReport.promiseLines.enumerated()), id: \.offset) { index, line in
                Text(line)
                    .font(theme.font(.subheadline, weight: index == 0 ? .semibold : .regular))
                    .foregroundStyle(index == 0 ? Palette.ink : Palette.blueGrey)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(CheckReport.promisePadding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(shape.strokeBorder(Palette.promise, style: StrokeStyle(lineWidth: 1, dash: [4, 3])))
        .accessibilityElement(children: .combine)
    }

    /// Lauf 6 (M3): Der Warnsatz "Das ist keine Garantie …" steht im Beleg wieder sichtbar, zuerst und in Tinte.
    static var promiseLines: [String] { [T("verdict.none.sub"), T("next.none")] }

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

    private func changeCard(_ changes: [RecipeChange]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            if changes.isEmpty {
                Label(T("report.same", previousText), systemImage: "equal.circle")
                    .font(theme.font(.subheadline, weight: .semibold))
                    .foregroundStyle(Palette.ink)
            } else {
                Label(T("report.changed", previousText), systemImage: "arrow.triangle.2.circlepath")
                    .font(theme.font(.headline, weight: .semibold))
                    .foregroundStyle(Palette.ink)
                ForEach(changes) { change in
                    HStack(spacing: 8) {
                        Image(systemName: change.isWorse ? "arrow.up" : "arrow.down")
                            .foregroundStyle(change.isWorse ? Palette.redInk : Color.readableSecondary)
                        Text(change.title).font(theme.font(.subheadline, weight: .semibold))
                        Spacer()
                        Text("\(change.before?.title ?? T("status.none")) → \(change.after?.title ?? T("status.none"))")
                            .font(theme.font(.footnote))
                            .foregroundStyle(Color.readableSecondary)
                    }
                    .accessibilityElement(children: .combine)
                }
                Text(T("report.changed.hint")).font(theme.font(.footnote)).foregroundStyle(Color.readableSecondary)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Palette.paper, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    /// "Gleiche Allergene wie bei deiner Prüfung am …" nur, wenn diese Prüfung an einem anderen Tag war als heute
    /// (am selben Tag wirkt die Karte leer: "wie am heute").
    static func showsSameCard(previousDate: Date?, now: Date = Date(), calendar: Calendar = .current) -> Bool {
        guard let previousDate else { return false }
        return !calendar.isDate(previousDate, inSameDayAs: now)
    }

    private var previousText: String {
        previousDate?.formatted(date: .abbreviated, time: .omitted) ?? ""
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

    private func othersSection(_ others: [OtherFinding]) -> some View {
        DisclosureGroup(isExpanded: $showOthers) {
            VStack(alignment: .leading, spacing: 8) {
                ForEach(others) { other in
                    HStack(spacing: 10) {
                        AllergenLetter(allergen: other.allergen, tint: Palette.rest, filled: false)
                        Text(other.allergen.title).font(theme.font(.subheadline))
                        Spacer()
                        Text(other.detection.status.title).font(theme.font(.footnote)).foregroundStyle(Color.readableSecondary)
                    }
                }
                Text(T("report.others.hint")).font(theme.font(.footnote)).foregroundStyle(Color.readableSecondary)
            }
            .padding(.top, 8)
        } label: {
            Text(T("report.others", others.count)).font(theme.font(.subheadline, weight: .semibold))
        }
        .tint(theme.accent)
    }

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
        let title = VerdictStyle.headline(verdict, personName: personName, theme: theme)
        let report = MistakeReport.body(analysis: analysis, verdict: verdict, verdictTitle: title,
                                        productName: productName, brand: brand)
        let subject = MistakeReport.subject(productName: productName)
        if let url = MistakeReport.mailURL(subject: subject, body: report) {
            Link(destination: url) {
                Label(T("report.wrong"), systemImage: "envelope")
                    .font(theme.font(.footnote, weight: .semibold))
            }
            .tint(theme.accent)
        } else {
            VStack(alignment: .leading, spacing: 4) {
                ShareLink(item: report, subject: Text(subject)) {
                    Label(T("report.share"), systemImage: "square.and.arrow.up")
                        .font(theme.font(.footnote, weight: .semibold))
                }
                .tint(theme.accent)
                Text(T("report.share.hint")).font(theme.font(.caption)).foregroundStyle(Color.readableSecondary)
            }
        }
    }
}

/// Welche Stelle im Foto gezeigt werden soll.
struct SpotRequest: Identifiable {
    let id = UUID()
    let image: UIImage
    let term: String
}
