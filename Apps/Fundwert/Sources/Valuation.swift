import Foundation
import PhotoCore

/// Jahrhundert in der Schreibweise der Sprache: 19. Jahrhundert, 19th century, XIXe siècle, siglo XIX, XIX secolo, 19e eeuw, XIX wiek.
/// Der Text `era.century` ergänzt nur das Wort.
enum Jahrhundert {
    static func text(_ number: Int, language: String = FundLanguage.effective) -> String {
        switch language {
        case "en": return "\(number)" + ordinalEnding(number)
        case "fr": return roman(number) + (number == 1 ? "er" : "e")
        case "es", "it", "pt", "pl": return roman(number)
        case "nl": return "\(number)e"
        default: return "\(number)"
        }
    }

    private static func ordinalEnding(_ number: Int) -> String {
        if (11...13).contains(number % 100) { return "th" }
        switch number % 10 {
        case 1: return "st"
        case 2: return "nd"
        case 3: return "rd"
        default: return "th"
        }
    }

    static func roman(_ number: Int) -> String {
        guard number > 0 else { return "\(number)" }
        let steps: [(value: Int, sign: String)] = [(10, "X"), (9, "IX"), (5, "V"), (4, "IV"), (1, "I")]
        var rest = number
        var result = ""
        for step in steps {
            while rest >= step.value {
                result += step.sign
                rest -= step.value
            }
        }
        return result
    }
}

/// Währung der Schätzung je Land, gleich wie im Vermittler (`proxy/src/recipes/shared/price.ts`): Der Preis am Stand wird in
/// derselben Währung eingegeben, in der auch geschätzt wird. Unbekannte Länder: Euro.
enum Markt {
    static func currency(region: String = AppLanguage.region) -> String {
        let table = ["CH": "CHF", "GB": "GBP", "US": "USD", "CA": "CAD", "AU": "AUD"]
        return table[region.uppercased()] ?? "EUR"
    }

    /// Nur das Zeichen, z. B. „€“ oder „CHF“.
    static func symbol(region: String = AppLanguage.region) -> String {
        let text = Geld.format(0, currency: currency(region: region))
        let sign = text.filter { !$0.isNumber && !$0.isWhitespace }
        return sign.isEmpty ? currency(region: region) : sign
    }
}

/// Rechenlogik ohne Oberfläche (gut testbar): Flohmarkt-Urteil, Sammlungswert, Zeitstrahl, Fortschritt, Gutachter-Mappe.
enum Valuation {

    // MARK: Flohmarkt

    /// Wie gut ein verlangter Preis im Vergleich zur geschätzten Wertspanne ist.
    enum Verdict: String, CaseIterable {
        case bargain, fair, pricey, tooExpensive

        var title: String { T("verdict.\(rawValue)") }
        var detail: String { T("verdict.\(rawValue).d") }
        var symbol: String {
            switch self {
            case .bargain: return "star.circle.fill"
            case .fair: return "checkmark.circle.fill"
            case .pricey: return "exclamationmark.circle.fill"
            case .tooExpensive: return "xmark.circle.fill"
            }
        }
    }

    static func verdict(asking: Double, value: PriceEstimate) -> Verdict {
        let value = value.normalized
        if asking <= value.low { return .bargain }
        if asking <= value.typical { return .fair }
        if asking <= value.high { return .pricey }
        return .tooExpensive
    }

    /// Eine gemeinsame Aussage zum Preis für alle Ansichten (Urteil, Flohmarkt-Liste, Statistik, Abzeichen, Teilen),
    /// damit ein unsicherer Wert nirgends sicher wirkt (Messlatte Nr. 37). Grün nur bei belegter Echtheit:
    /// kein „lohnt sich“, solange im selben Kasten „Nachbau möglich“ stehen müsste.
    enum PriceCall: String, Equatable {
        /// Wert oder Bestimmung unklar: kein Kaufurteil.
        case unclear
        /// Preis passt und die Echtheit ist belegt (geringes Nachbau-Risiko, gut erkennbar, sicherer Wert).
        case worth
        /// Preis passt, aber erst eine Prüfung vor Ort (gelb).
        case worthIfGenuine
        /// Preis über dem, was solche Stücke typisch bringen.
        case leave

        var title: String { T("verdict.\(rawValue)") }
        var detail: String { T("verdict.\(rawValue).d") }
        var symbol: String {
            switch self {
            case .unclear: return "questionmark.circle.fill"
            case .worth: return "checkmark.seal.fill"
            case .worthIfGenuine: return "exclamationmark.magnifyingglass"
            case .leave: return "hand.raised.fill"
            }
        }
        /// Preis passt (grün oder gelb).
        var isGood: Bool { self == .worth || self == .worthIfGenuine }
    }

    /// Echtheit gilt nur als belegt, wenn alles drei passt: geringes Nachbau-Risiko, gut erkennbar, sicherer Wert.
    static func isAuthenticityProven(_ analysis: AntiqueAnalysis) -> Bool {
        analysis.reproductionRisk == "low"
            && analysis.identification?.confidence == Certainty.high.rawValue
            && analysis.valueConfidence == Certainty.high.rawValue
    }

    /// Die eine Prüfung, die jetzt am Stand zu tun ist: erstes Merkmal, das noch nicht gefunden wurde.
    static func checkNow(_ analysis: AntiqueAnalysis) -> String {
        guard let item = analysis.checklist.first(where: { $0.status != "found" }) ?? analysis.checklist.first else {
            return T("verdict.check.default")
        }
        return item.place.isEmpty ? item.title : "\(item.title) (\(item.place))"
    }

    static func priceCall(for analysis: AntiqueAnalysis, price: Double, klaerung: [Klaerung]? = nil) -> PriceCall {
        // Ist vorher etwas mit einer Behörde zu klären, gibt es auch keinen Kaufrat.
        if isValueUnclear(analysis) || !(klaerung ?? Klaerung.fuer(analysis)).isEmpty { return .unclear }
        if price > analysis.value.normalized.typical { return .leave }
        return isAuthenticityProven(analysis) ? .worth : .worthIfGenuine
    }

    /// Wie oben, aber mit dem selbst nachgesehenen Wert, falls der Besitzer einen eingetragen hat.
    static func priceCall(for find: Find) -> PriceCall? {
        guard let analysis = find.analysis, !find.beispiel else { return nil }
        if !Klaerung.fuer(find).isEmpty { return .unclear }
        let price = find.paidPrice > 0 ? find.paidPrice : find.askingPrice
        if find.checkedValue > 0 {
            if price > find.checkedValue { return .leave }
            return isAuthenticityProven(analysis) ? .worth : .worthIfGenuine
        }
        return priceCall(for: analysis, price: price, klaerung: [])
    }

    /// Gekauft unter der unteren Schätzung, und der Wert ist nicht unklar.
    static func boughtBelowEstimate(_ find: Find) -> Bool {
        guard find.paidPrice > 0, !find.beispiel, let analysis = find.analysis else { return false }
        if find.checkedValue > 0 { return find.paidPrice < find.checkedValue }
        guard !isValueUnclear(analysis) else { return false }
        return find.paidPrice < analysis.value.normalized.low
    }

    /// Vorschlag für das eigene Angebot: deutlich unter dem verlangten Preis, höchstens der schnelle Verkaufswert.
    static func offer(asking: Double, value: PriceEstimate) -> Double {
        let value = value.normalized
        let target = min(asking * 0.8, max(value.low, asking * 0.6))
        // Kleine Beträge abrunden: Aus 0,40 € darf nie ein Gebot von 1 € werden.
        guard target >= 5 else { return max(target, 0).rounded(.down) }
        return min(Money.roundedToFriendly(target), asking)
    }

    // MARK: Gleiche Zahlen bei gleichem Stück

    /// Feste Preisstufen: dasselbe Stück soll bei jedem Versuch dieselben Zahlen zeigen, auch wenn die KI leicht streut.
    static let priceSteps: [Double] = [1, 2, 3, 5, 10, 15, 20, 25, 30, 40, 50, 60, 80, 100, 120, 150, 200, 250, 300, 400, 500,
                                       600, 800, 1000, 1200, 1500, 2000, 2500, 3000, 4000, 5000]

    /// Rundet auf die nächste Stufe (unten ab, oben auf). Über 5.000 auf ganze Tausender.
    static func step(_ value: Double, up: Bool) -> Double {
        guard value.isFinite, value > 0 else { return 0 }
        if value > 5000 {
            return (up ? (value / 1000).rounded(.up) : (value / 1000).rounded(.down)) * 1000
        }
        if up { return priceSteps.first { $0 >= value } ?? 5000 }
        return priceSteps.last { $0 <= value } ?? 1
    }

    static func stepped(_ range: DealerPrice) -> DealerPrice {
        let low = step(min(range.low, range.high), up: false)
        return DealerPrice(low: low, high: max(step(max(range.low, range.high), up: true), low))
    }

    static func stepped(_ estimate: PriceEstimate) -> PriceEstimate {
        let value = estimate.normalized
        guard value.high > 0 else { return value }
        let range = stepped(DealerPrice(low: value.low, high: value.high))
        let typical = min(max(Money.roundedToFriendly(value.typical), range.low), range.high)
        return PriceEstimate(low: range.low, typical: typical, high: range.high, currency: value.currency)
    }

    /// Alle Preise eines Ergebnisses auf feste Stufen bringen (wird vor Anzeige und Speichern angewandt).
    static func stabilized(_ analysis: AntiqueAnalysis) -> AntiqueAnalysis {
        var result = analysis
        result.value = stepped(analysis.value)
        if let dealer = analysis.dealerPrice, dealer.high > 0 { result.dealerPrice = stepped(dealer) }
        if var ladder = analysis.valueByCondition, !ladder.isZero {
            ladder.veryGood = stepped(ladder.veryGood)
            ladder.used = stepped(ladder.used)
            ladder.damaged = stepped(ladder.damaged)
            result.valueByCondition = ladder
        }
        return result
    }

    /// Möbel auf denselben Stufen wie alle anderen Stücke.
    static func stabilized(_ analysis: FurnitureAppraisal) -> FurnitureAppraisal {
        var result = analysis
        result.value.asIs = stepped(analysis.value.asIs)
        result.value.refreshed = stepped(analysis.value.refreshed)
        result.value.restored = stepped(analysis.value.restored)
        result.value.dealerAsking = stepped(analysis.value.dealerAsking)
        result.channels = analysis.channels.map { quote in
            let range = stepped(PriceEstimate(low: quote.low, typical: quote.typical, high: quote.high, currency: analysis.currency))
            var copy = quote
            copy.low = range.low
            copy.typical = range.typical
            copy.high = range.high
            return copy
        }
        return result
    }

    /// Welche der drei Zustandsstufen zu diesem Stück passt.
    static func conditionStage(_ condition: ObjectCondition) -> String {
        switch condition.grade {
        case "excellent": return "very_good"
        case "poor": return "damaged"
        default: return "used"
        }
    }

    // MARK: Wert je Zustand

    /// Zustände von schlecht nach gut.
    static let stages = ["damaged", "used", "very_good"]

    /// Vergleich nur, wenn die Auswertung für alle drei Zustände eine Spanne nennt.
    static func hasStages(_ analysis: AntiqueAnalysis) -> Bool {
        guard let ladder = analysis.valueByCondition else { return false }
        return ladder.veryGood.high > 0 && ladder.used.high > 0 && ladder.damaged.high > 0
    }

    /// Spanne für einen Zustand. Für den Zustand des Stücks gilt immer die Hauptschätzung, damit dieselbe Zahl überall steht.
    static func range(for analysis: AntiqueAnalysis, stage: String) -> PriceEstimate {
        let value = analysis.value.normalized
        guard stage != conditionStage(analysis.condition), hasStages(analysis), let ladder = analysis.valueByCondition else { return value }
        let step: DealerPrice
        switch stage {
        case "very_good": step = ladder.veryGood
        case "damaged": step = ladder.damaged
        default: step = ladder.used
        }
        let low = min(step.low, step.high), high = max(step.low, step.high)
        return PriceEstimate(low: low, typical: (low + high) / 2, high: high, currency: value.currency)
    }

    /// Die Bretter des Vergleichs: alle drei Zustände oder nur der vom Foto.
    static func stufen(_ analysis: AntiqueAnalysis) -> [Brettstufe] {
        let ids = hasStages(analysis) ? stages : [conditionStage(analysis.condition)]
        return ids.map { Brettstufe(id: $0, titel: stufentitel($0, analysis.condition), wert: range(for: analysis, stage: $0)) }
    }

    /// Wort für einen Zustand. „Mit Gebrauchsspuren“ laut Foto heißt auch hier so und nicht „gut“.
    static func stufentitel(_ stage: String, _ condition: ObjectCondition) -> String {
        stage == "used" && condition.grade == "fair" ? T("vitrine.fair") : T("vitrine.\(stage)")
    }

    /// Ende der Skala: fest für alle Zustände, die nächste runde Zahl über dem höchsten Betrag.
    static func scaleMax(for analysis: AntiqueAnalysis, asking: Double = 0) -> Double {
        var top = max(analysis.value.normalized.high, asking * 1.1)
        if hasStages(analysis) { for stage in stages { top = max(top, range(for: analysis, stage: stage).high) } }
        return niceMax(top)
    }

    /// Nächste runde Zahl: 1, 2, 3, 4, 5, 6, 8 oder 10 mal Zehnerpotenz.
    static func niceMax(_ value: Double) -> Double {
        guard value.isFinite, value > 0 else { return 10 }
        let magnitude = pow(10, floor(log10(value)))
        for step in [1.0, 2, 3, 4, 5, 6, 8, 10] where step * magnitude >= value - 0.0001 { return step * magnitude }
        return 10 * magnitude
    }

    // MARK: Flohmarkt in einer Zeile

    /// Bis zu diesem Betrag lohnt sich der Kauf: der untere Wert; liegt der verlangte Preis schon darüber, der übliche Wert.
    static func fleaLimit(_ value: PriceEstimate, asking: Double) -> Double {
        let value = value.normalized
        return asking <= value.low ? value.low : value.typical
    }

    /// Das Urteil in einer Zeile.
    static func fleaHeadline(for analysis: AntiqueAnalysis, asking: Double, call: PriceCall, checkedValue: Double = 0) -> String {
        let currency = analysis.value.normalized.currency
        switch call {
        case .unclear: return T("verdict.unclear")
        case .worth, .worthIfGenuine:
            return T("flea.limit", Geld.format(checkedValue > 0 ? checkedValue : fleaLimit(analysis.value, asking: asking), currency: currency))
        case .leave:
            return T("flea.max", Geld.format(checkedValue > 0 ? checkedValue : analysis.value.normalized.typical, currency: currency))
        }
    }

    /// Vorgeschlagenes Gebot, nur wenn der Preis im Rahmen liegt und das Gebot wirklich darunter bleibt.
    /// Ein selbst nachgesehener Wert geht der Schätzung vor.
    static func fleaOffer(for analysis: AntiqueAnalysis, asking: Double, call: PriceCall, checkedValue: Double = 0) -> Double? {
        guard call == .worth || call == .worthIfGenuine else { return nil }
        let own = PriceEstimate(low: checkedValue, typical: checkedValue, high: checkedValue, currency: analysis.value.normalized.currency)
        let value = offer(asking: asking, value: checkedValue > 0 ? own : analysis.value)
        return value > 0 && value < asking ? value : nil
    }

    /// „45 € verlangt, biete 35 €“; ohne sinnvolles Gebot die Grenze.
    static func fleaDeal(for analysis: AntiqueAnalysis, asking: Double, call: PriceCall, checkedValue: Double = 0) -> String {
        guard let offer = fleaOffer(for: analysis, asking: asking, call: call, checkedValue: checkedValue) else {
            return fleaHeadline(for: analysis, asking: asking, call: call, checkedValue: checkedValue)
        }
        let currency = analysis.value.normalized.currency
        return T("flea.deal", Geld.format(asking, currency: currency), Geld.format(offer, currency: currency))
    }

    /// Die beiden Zeilen unter dem Brett am Stand: was herauskommt, wenn die Prüfung gut ausgeht (sonst, warum man prüft), und klein, was
    /// Gebot und neues Foto sind.
    static func fleaSatz(for analysis: AntiqueAnalysis, asking: Double, call: PriceCall, checkedValue: Double = 0,
                         pruefung: CheckItem?) -> (satz: String, klein: String) {
        let gebot = fleaOffer(for: analysis, asking: asking, call: call, checkedValue: checkedValue) != nil
        var satz = ""
        if gebot {
            let limit = checkedValue > 0 ? checkedValue : fleaLimit(analysis.value, asking: asking)
            let betrag = Geld.format(limit, currency: analysis.value.normalized.currency)
            satz = T(call == .worthIfGenuine ? "flea.genuine.limit" : "flea.limit", betrag) + (call == .worthIfGenuine ? "" : ".")
        } else if let pruefung {
            // Nur, wenn es in eine Zeile passt; ganz steht der Grund im gesicherten Stück.
            let grund = sentences(pruefung.why, 1)
            if grund.count <= 52 { satz = grund }
        }
        let klein = gebot && pruefung != nil ? T("flea.small") : gebot ? T("flea.offer.note") : pruefung != nil ? T("flea.task.hint") : ""
        return (satz, klein)
    }

    // MARK: Kurze Texte

    /// Höchstens `count` Sätze, damit unter dem Preis nie ein Textblock steht. Der volle Text bleibt in der ganzen Einschätzung.
    static func sentences(_ text: String, _ count: Int = 2) -> String {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        var result: [String] = []
        trimmed.enumerateSubstrings(in: trimmed.startIndex..., options: .bySentences) { part, _, _, stop in
            if let part { result.append(part.trimmingCharacters(in: .whitespacesAndNewlines)) }
            if result.count >= count { stop = true }
        }
        return result.isEmpty ? trimmed : result.joined(separator: " ")
    }

    /// „Woran erkannt“: sichtbare Merkmale, dann die Datierung.
    static func whyText(_ analysis: AntiqueAnalysis) -> String {
        let parts = [analysis.identification?.reason ?? "", analysis.periodReason ?? ""].filter { !$0.isEmpty }
        let text = parts.map { sentences($0, 1) }.joined(separator: " ")
        return text.isEmpty ? T("short.why.none") : text
    }

    /// „Was fehlt zur Sicherheit“: die wichtigste offene Prüfung mit Grund.
    static func missingText(_ analysis: AntiqueAnalysis) -> String {
        guard let item = analysis.checklist.first(where: { $0.status != "found" }) else { return T("auth.disclaimer") }
        return sentences(item.title, 1).trimmingCharacters(in: CharacterSet(charactersIn: ".")) + ". " + sentences(item.why, 1)
    }

    /// Bei einem Hinweis nennt die KI absichtlich keinen Verkaufsweg. Hebt der Mensch ihn auf, darf daraus kein „behalten“ werden.
    static func ohneVerkaufsweg(_ analysis: AntiqueAnalysis) -> Bool {
        !(analysis.clarify ?? []).isEmpty && analysis.selling.bestChannel == "keep"
    }

    /// „So verkaufen“: ein klarer Weg, ein Satz dazu.
    static func sellText(_ analysis: AntiqueAnalysis, klaerung: [Klaerung]? = nil) -> String {
        if !(klaerung ?? Klaerung.fuer(analysis)).isEmpty { return T("clear.lead") }
        let first: String
        if appraisalAdvised(analysis) {
            let who = analysis.appraisal.expert == "none" ? T("expert.certified_appraiser") : analysis.appraisal.expertTitle
            first = T("rec.expert", who)
        } else if ohneVerkaufsweg(analysis) {
            return T("clear.sell.open")
        } else if analysis.selling.bestChannel == "keep" {
            first = T("rec.keep")
        } else {
            first = T("rec.sell", analysis.selling.channelTitle)
        }
        return first + ". " + sentences(analysis.selling.note, 1)
    }

    // MARK: Verkaufstext

    /// Ehrlicher Verkaufstext zum Einfügen in eine Anzeige: was es ist, Zeit, Material, Zustand mit Mängeln.
    /// Keine Echtheitsbehauptung, Hersteller nur, wenn eine Marke lesbar ist.
    /// `klaerung`: was für das gesicherte Stück noch offen ist; ohne Angabe wird es hier ermittelt.
    static func listingText(for analysis: AntiqueAnalysis, ownerFacts: String = "", klaerung: [Klaerung]? = nil) -> String {
        // Kein Anzeigentext, solange etwas mit der zuständigen Behörde zu klären ist.
        if !(klaerung ?? Klaerung.fuer(analysis, eigenes: [ownerFacts])).isEmpty { return T("clear.lead") }
        var lines: [String] = [analysis.object.title]
        var facts: [String] = []
        if !analysis.period.label.isEmpty { facts.append(T("listing.period", analysis.period.label)) }
        if !analysis.object.material.isEmpty { facts.append(T("listing.material", analysis.object.material)) }
        if !analysis.object.style.isEmpty { facts.append(T("listing.style", analysis.object.style)) }
        if !facts.isEmpty { lines.append(facts.joined(separator: ". ") + ".") }
        if let mark = analysis.marks.first {
            lines.append(T("listing.mark", mark.name, mark.location))
        }
        var condition = T("listing.condition", analysis.condition.title)
        if !analysis.condition.damages.isEmpty {
            condition += " " + T("listing.damages", analysis.condition.damages.joined(separator: ", "))
        }
        lines.append(condition)
        let owner = ownerFacts.trimmingCharacters(in: .whitespacesAndNewlines)
        if !owner.isEmpty { lines.append(owner) }
        lines.append(T("listing.disclaimer"))
        return lines.joined(separator: "\n")
    }

    /// Fertige Anfrage an ein Auktionshaus: was es ist, was sichtbar ist, was offen ist. Keine Wertangabe,
    /// damit das Haus unvoreingenommen schätzt; ohne Echtheitsbehauptung.
    static func auctionInquiry(for analysis: AntiqueAnalysis, ownerFacts: String = "", klaerung: [Klaerung]? = nil) -> String {
        if !(klaerung ?? Klaerung.fuer(analysis, eigenes: [ownerFacts])).isEmpty { return T("clear.lead") }
        var lines: [String] = [T("inquiry.greeting"), "", T("inquiry.intro", analysis.object.title)]
        var facts: [String] = []
        if !analysis.period.label.isEmpty { facts.append(T("listing.period", analysis.period.label)) }
        if !analysis.object.material.isEmpty { facts.append(T("listing.material", analysis.object.material)) }
        if let mark = analysis.marks.first { facts.append(T("listing.mark", mark.name, mark.location)) }
        facts.append(T("listing.condition", analysis.condition.title))
        if !analysis.condition.damages.isEmpty {
            facts.append(T("listing.damages", analysis.condition.damages.joined(separator: ", ")))
        }
        lines += facts.map { "• " + $0 }
        let owner = ownerFacts.trimmingCharacters(in: .whitespacesAndNewlines)
        if !owner.isEmpty { lines.append("• " + owner) }
        let open = analysis.checklist.filter { $0.status != "found" }.map(\.title)
        if !open.isEmpty { lines.append(""); lines.append(T("inquiry.open", open.joined(separator: ", "))) }
        lines.append("")
        lines.append(T("inquiry.ask"))
        lines.append(T("inquiry.photos"))
        lines.append("")
        lines.append(T("inquiry.thanks"))
        return lines.joined(separator: "\n")
    }

    // MARK: Gutachter

    /// Ab diesem oberen Schätzwert lohnt sich ein Blick vom Fachmann fast immer.
    static let appraisalThreshold: Double = 500

    /// „Am besten: ein Auktionshaus“ ist auch ein Verkaufsweg: nicht nennen, solange etwas mit einer Behörde zu klären ist.
    static func nenntGutachter(_ analysis: AntiqueAnalysis, klaerung: [Klaerung]) -> Bool { klaerung.isEmpty && appraisalAdvised(analysis) }

    static func appraisalAdvised(_ analysis: AntiqueAnalysis) -> Bool {
        let high = analysis.value.normalized.high
        return analysis.appraisal.recommended
            || high >= appraisalThreshold
            || (analysis.reproductionRisk == "high" && high >= 150)
            || (analysis.valueConfidence == Certainty.low.rawValue && high >= 100)
    }

    /// Wert ist laut KI unklar oder das Stück nicht bestimmt: zählt nicht zur Summe, keine Kaufempfehlung.
    static func isValueUnclear(_ analysis: AntiqueAnalysis) -> Bool {
        analysis.valueConfidence == Certainty.low.rawValue || isUndetermined(analysis)
    }

    /// Bestimmung unsicher: keine Wertspanne zeigen, erst ein weiteres Foto („noch nicht bestimmt“).
    static func isUndetermined(_ analysis: AntiqueAnalysis) -> Bool {
        analysis.identification?.confidence == Certainty.low.rawValue || analysis.value.isZero
    }

    /// Ein eigener Wert (Gutachten oder selbst nachgesehen) ersetzt die Schätzung.
    static func ownValue(_ find: Find) -> Double {
        find.appraisedValue > 0 ? find.appraisedValue : find.checkedValue
    }

    /// Flohmarkt: bis zu diesem Bereich lohnt sich der Kauf (schneller bis realistischer Verkaufswert).
    static func worthUpTo(_ value: PriceEstimate) -> PriceEstimate {
        let value = value.normalized
        return PriceEstimate(low: value.low, typical: (value.low + value.typical) / 2, high: value.typical, currency: value.currency)
    }

    // MARK: Empfehlung

    /// Genau ein Hauptschritt je Ergebnis.
    enum Recommendation: Equatable {
        case buyUpTo(PriceEstimate)
        case dontBuyUnclear
        case leave
        case askExpert(String)
        /// Ort oder Aufgabe; `mark` = Gesucht ist eine Marke, Signatur oder ein Stempel, der Text ist der Ort dafür.
        case takePhoto(String, mark: Bool = false)
        case keep
        case sell(String)

        var symbol: String {
            switch self {
            case .buyUpTo: return "cart.fill"
            case .dontBuyUnclear: return "questionmark.circle.fill"
            case .leave: return "figure.walk"
            case .askExpert: return "building.columns.fill"
            case .takePhoto: return "camera.fill"
            case .keep: return "house.fill"
            case .sell: return "arrow.triangle.branch"
            }
        }

        var title: String {
            switch self {
            case .buyUpTo(let range): return T("rec.buyUpTo", Geld.range(range))
            case .dontBuyUnclear: return T("rec.unclear")
            case .leave: return T("rec.leave")
            case .askExpert(let who): return T("rec.expert", who)
            case .takePhoto(let what, let mark): return mark ? T("rec.photo.maker", what) : T("rec.photo", what)
            case .keep: return T("rec.keep")
            case .sell(let channel): return T("rec.sell", channel)
            }
        }
    }

    /// Die eine Empfehlung oben im Ergebnis. Keine, solange etwas mit einer Behörde zu klären ist (das sagt der Hinweis darunter)
    /// oder die Einschätzung absichtlich keinen Verkaufsweg nennt.
    static func headline(for analysis: AntiqueAnalysis, klaerung: [Klaerung]) -> Recommendation? {
        guard klaerung.isEmpty else { return nil }
        let step = recommendation(for: analysis, asking: 0)
        if step == .keep, ohneVerkaufsweg(analysis) { return nil }
        return step
    }

    /// „Unterseite des Fußes“ allein sagt nicht, was dort zu suchen ist. Bei Marke, Signatur und Stempel steht es deshalb dabei;
    /// ohne Ort nennt es schon der Titel der Prüfung.
    static func fotohinweis(_ item: CheckItem) -> Recommendation {
        guard !item.place.isEmpty else { return .takePhoto(item.title) }
        let marken: Set<String> = ["maker_mark", "signature", "hallmark"]
        return .takePhoto(item.place, mark: marken.contains(item.id))
    }

    /// Das fehlende Foto in der neuen Gestaltung: kurz, was zu fotografieren ist, und wo man es findet.
    struct Fotowunsch: Equatable {
        let titel: String
        /// Kurz, nur bis zum ersten Komma; leer, wenn kein Ort genannt ist.
        let ort: String
        /// Der ganze Ort, vorgelesen.
        let ganzerOrt: String
    }

    static func fotowunsch(for analysis: AntiqueAnalysis) -> Fotowunsch {
        guard let item = analysis.checklist.first(where: { $0.status == "not_visible" }) else {
            return Fotowunsch(titel: T("rec.photo.row.other"), ort: "", ganzerOrt: "")
        }
        return fotowunsch(item)
    }

    static func fotowunsch(_ item: CheckItem) -> Fotowunsch {
        let ganz: String = item.place.trimmingCharacters(in: .whitespacesAndNewlines)
        let teil: String = ganz.split(separator: ",").first.map { String($0) } ?? ganz
        let kurz: String = teil.trimmingCharacters(in: .whitespacesAndNewlines)
        switch item.id {
        case "maker_mark", "signature", "hallmark":
            return Fotowunsch(titel: T("rec.photo.row.\(item.id)"), ort: kurz, ganzerOrt: ganz)
        default:
            // Ohne Ort sagt der Titel der Prüfung, worum es geht.
            return Fotowunsch(titel: T("rec.photo.row.other"), ort: ganz.isEmpty ? item.title : kurz, ganzerOrt: ganz.isEmpty ? item.title : ganz)
        }
    }

    static func recommendation(for analysis: AntiqueAnalysis, asking: Double) -> Recommendation {
        let value = analysis.value.normalized
        if isUndetermined(analysis) {
            let missing = analysis.checklist.first(where: { $0.status != "found" })
            return missing.map { fotohinweis($0) } ?? .takePhoto(T("rec.photo.mark"))
        }
        if asking > 0 {
            if isValueUnclear(analysis) { return .dontBuyUnclear }
            return asking <= value.typical ? .buyUpTo(worthUpTo(value)) : .leave
        }
        if appraisalAdvised(analysis) {
            return .askExpert(analysis.appraisal.expert == "none" ? T("expert.certified_appraiser") : analysis.appraisal.expertTitle)
        }
        if Certainty(analysis.valueConfidence) != .high,
           let missing = analysis.checklist.first(where: { $0.status == "not_visible" }) {
            return fotohinweis(missing)
        }
        if analysis.selling.bestChannel == "keep" { return .keep }
        return .sell(analysis.selling.channelTitle)
    }

    // MARK: Sammlung

    struct Totals: Equatable {
        var count = 0
        var low: Double = 0
        var typical: Double = 0
        var high: Double = 0
        var appraisedCount = 0
        /// Stücke mit unklarem Wert ohne Gutachten: nicht in der Summe, werden genannt.
        var unclearCount = 0
        /// Stücke, die in einer anderen Währung geschätzt sind (z. B. nach einem Umzug): nicht in der Summe, werden genannt.
        var foreignCount = 0
        /// Deren Währungen, alphabetisch.
        var foreignCurrencies: [String] = []
        /// Gesicherte Beispiele früherer Fassungen: nie in der Summe, werden genannt.
        var exampleCount = 0
        var currency = "EUR"

        /// Alles, was in der Summe fehlt.
        var missingCount: Int { unclearCount + foreignCount + exampleCount }

        var estimate: PriceEstimate { PriceEstimate(low: low, typical: typical, high: high, currency: currency) }
    }

    /// Gesamtwert der Sammlung. Ein eingetragenes Gutachten ersetzt die Schätzung des Stücks.
    /// Beträge verschiedener Währungen werden nie zusammengezählt; es gilt die häufigste.
    static func totals(of finds: [Find]) -> Totals {
        var totals = Totals()
        let counted = finds.filter { find in
            guard find.inCollection, !find.beispiel, find.decision != .sold, let analysis = find.analysis else { return false }
            return ownValue(find) > 0 || !isValueUnclear(analysis)
        }
        totals.currency = mainCurrency(counted.compactMap { $0.analysis?.value.normalized.currency })
        for find in finds where find.inCollection && find.decision != .sold {
            if find.beispiel {
                totals.exampleCount += 1
                continue
            }
            guard let analysis = find.analysis else { continue }
            let value = analysis.value.normalized
            let own = ownValue(find)
            if own <= 0 && isValueUnclear(analysis) {
                totals.unclearCount += 1
                continue
            }
            guard value.currency == totals.currency else {
                totals.foreignCount += 1
                totals.foreignCurrencies = Array(Set(totals.foreignCurrencies + [value.currency])).sorted()
                continue
            }
            totals.count += 1
            if own > 0 {
                totals.appraisedCount += 1
                totals.low += own
                totals.typical += own
                totals.high += own
            } else {
                totals.low += value.low
                totals.typical += value.typical
                totals.high += value.high
            }
        }
        return totals
    }

    /// Die Summe in Worten für Bestandsliste und Bericht. Ohne ein gezähltes Stück steht nie „0 €“ da.
    static func sumLines(_ sum: Totals) -> [String] {
        var lines = [sum.count > 0 ? TZ("inventory.total", sum.count, Money.span(sum.estimate), sum.count) : T("inventory.nototal")]
        if sum.unclearCount > 0 { lines.append(TZ("collection.unclear", sum.unclearCount, sum.unclearCount)) }
        if sum.foreignCount > 0 {
            lines.append(TZ("collection.foreign", sum.foreignCount, sum.foreignCount) + " (" + sum.foreignCurrencies.joined(separator: ", ") + ")")
        }
        if sum.exampleCount > 0 { lines.append(TZ("collection.example", sum.exampleCount, sum.exampleCount)) }
        return lines
    }

    /// Häufigste Währung; bei Gleichstand die alphabetisch erste, damit die Summe nicht springt. Ohne Angabe Euro.
    static func mainCurrency(_ codes: [String]) -> String {
        let counts = Dictionary(codes.map { ($0, 1) }, uniquingKeysWith: +)
        return counts.max { lhs, rhs in lhs.value != rhs.value ? lhs.value < rhs.value : lhs.key > rhs.key }?.key ?? "EUR"
    }

    /// Jahrhundert einer Jahreszahl, z. B. 1885 → 19.
    static func century(of year: Int) -> Int { (year - 1) / 100 + 1 }

    struct Era: Identifiable {
        /// Jahrhundert (z. B. 19); 0 = ohne Datierung.
        let century: Int
        let finds: [Find]
        var id: Int { century }
        var title: String { century == 0 ? T("era.unknown") : T("era.century", Jahrhundert.text(century)) }
    }

    /// Sammlung als Zeitstrahl nach Jahrhunderten, älteste zuerst, undatierte Stücke am Ende.
    static func eras(of finds: [Find]) -> [Era] {
        var buckets: [Int: [Find]] = [:]
        for find in finds {
            let year = find.analysis?.period.midYear
            buckets[year.map(century(of:)) ?? 0, default: []].append(find)
        }
        return buckets.keys.sorted { lhs, rhs in
            if lhs == 0 || rhs == 0 { return rhs == 0 && lhs != 0 }
            return lhs < rhs
        }.map { key in
            Era(century: key, finds: buckets[key]!.sorted { ($0.analysis?.period.midYear ?? 0) < ($1.analysis?.period.midYear ?? 0) })
        }
    }

    // MARK: Suchen und Regale

    /// Alle Regalnamen der Sammlung, alphabetisch.
    static func shelves(of finds: [Find]) -> [String] {
        Array(Set(finds.map(\.shelf).filter { !$0.isEmpty })).sorted { $0.localizedStandardCompare($1) == .orderedAscending }
    }

    /// Filter nach Regal (leer = alle) und Suchtext (Titel, Material, Stil, Hersteller, Notizen, Regal).
    static func filtered(_ finds: [Find], shelf: String, search: String) -> [Find] {
        let query = search.trimmingCharacters(in: .whitespacesAndNewlines)
        return finds.filter { find in
            if !shelf.isEmpty && find.shelf != shelf { return false }
            guard !query.isEmpty else { return true }
            let object = find.analysis?.object
            let haystack = [find.title, object?.material ?? "", object?.style ?? "", object?.maker ?? "",
                            find.notes, find.shelf, find.analysis?.period.label ?? ""].joined(separator: " ")
            return haystack.localizedStandardContains(query)
        }
    }

    // MARK: Sortieren

    enum SortOrder: String, CaseIterable, Identifiable {
        case newest, value, name, age
        var id: String { rawValue }
        var title: String { T("sort.\(rawValue)") }
    }

    /// Sortiert Fundstücke: neueste zuerst, höchster Wert (Gutachten zählt vor Schätzung), Name, älteste zuerst.
    static func sorted(_ finds: [Find], by order: SortOrder) -> [Find] {
        switch order {
        case .newest:
            return finds.sorted { $0.createdAt > $1.createdAt }
        case .value:
            // Unklare Werte stehen am Ende: Sie sollen nicht wie die wertvollsten Stücke aussehen.
            func worth(_ find: Find) -> Double {
                if find.beispiel { return -1 }
                if ownValue(find) > 0 { return ownValue(find) }
                guard let analysis = find.analysis, !isValueUnclear(analysis) else { return -1 }
                return analysis.value.normalized.typical
            }
            return finds.sorted { worth($0) > worth($1) }
        case .name:
            return finds.sorted { $0.title.localizedStandardCompare($1.title) == .orderedAscending }
        case .age:
            func year(_ find: Find) -> Int { find.analysis?.period.midYear ?? Int.max }
            return finds.sorted { year($0) < year($1) }
        }
    }

    // MARK: Fortschritt je Stück

    /// Anteil der abgehakten Merkmale (0 bis 1).
    static func checkProgress(_ find: Find) -> Double {
        let ids = Set(find.analysis?.checklist.map(\.id) ?? [])
        guard !ids.isEmpty else { return 1 }
        return Double(ids.intersection(find.checked).count) / Double(ids.count)
    }

    /// Wie viele Belegfotos eine vollständige Mappe braucht.
    static func evidenceNeeded(_ find: Find) -> Int {
        min(2, find.analysis?.checklist.count ?? 0)
    }

    /// Stufe aus dem, was der Besitzer schon erledigt hat. Gespeicherte Stufe zählt, wenn sie weiter ist (z. B. übersprungen).
    static func stage(of find: Find) -> FindStage {
        var derived = FindStage.estimated
        if checkProgress(find) >= 1 { derived = .checked }
        if derived == .checked && find.evidence.count >= evidenceNeeded(find) { derived = .documented }
        if find.appraisedValue > 0 { derived = max(derived, .appraised) }
        if find.decision != nil { derived = .decided }
        return max(derived, find.stage)
    }

    /// Gutachten eintragen oder (0) entfernen. Entfernen macht den Schritt „Fachmann fragen“ wieder offen.
    static func setAppraisal(_ value: Double, for find: Find) {
        find.appraisedValue = max(value, 0)
        if find.appraisedValue > 0 {
            find.stage = max(find.stage, .appraised)
        } else if find.decision == nil {
            find.stage = min(find.stage, .documented)
        }
    }

    /// Entscheidung treffen, ändern oder (`nil`) zurücknehmen, z. B. nach einem falschen Tipp auf „Verkauft“.
    static func setDecision(_ decision: FindDecision?, for find: Find) {
        find.decision = decision
        find.stage = decision == nil ? min(find.stage, .appraised) : .decided
    }

    /// Das Stück, an dem als Nächstes etwas zu tun ist: noch nicht entschieden, am weitesten fortgeschritten, sonst das neueste.
    static func nextUp(_ finds: [Find]) -> Find? {
        finds.filter { $0.inCollection && !$0.beispiel && stage(of: $0) < .decided }.max { lhs, rhs in
            let l = stage(of: lhs), r = stage(of: rhs)
            if l != r { return l < r }
            return lhs.createdAt < rhs.createdAt
        }
    }

    /// Stücke der Sammlung mit mindestens einem noch nicht abgehakten Merkmal (Reihenfolge bleibt).
    static func openChecks(_ finds: [Find]) -> [Find] {
        finds.filter { $0.inCollection && !$0.beispiel && $0.decision != .sold && nextCheck($0) != nil }
    }

    /// Erstes Merkmal, das noch nicht abgehakt ist.
    static func nextCheck(_ find: Find) -> CheckItem? {
        find.analysis?.checklist.first { !find.checked.contains($0.id) }
    }

    // MARK: Mappe für den Gutachter

    /// Text zum Teilen mit Gutachter, Auktionshaus oder Versicherung.
    static func dossier(for find: Find) -> String {
        guard let analysis = find.analysis else { return find.title }
        let object = analysis.object
        var lines: [String] = [find.title]
        let facts: [(String, String)] = [
            (T("dossier.category"), object.categoryTitle),
            (T("dossier.period"), analysis.period.label),
            (T("dossier.maker"), object.maker),
            (T("dossier.style"), object.style),
            (T("dossier.origin"), object.origin),
            (T("dossier.material"), object.material),
            (T("dossier.condition"), analysis.condition.title)
        ]
        lines.append("")
        lines += facts.filter { !$0.1.isEmpty }.map { "\($0.0): \($0.1)" }
        if !analysis.condition.damages.isEmpty {
            lines.append(T("dossier.damages") + ": " + analysis.condition.damages.joined(separator: "; "))
        }
        if !analysis.marks.isEmpty {
            lines.append("")
            lines.append(T("dossier.marks"))
            lines += analysis.marks.map { "• \($0.name) (\($0.location))" }
        }
        let checked = analysis.checklist.filter { find.checked.contains($0.id) }
        if !checked.isEmpty {
            lines.append("")
            lines.append(T("dossier.checked"))
            lines += checked.map { "• \($0.title)" }
        }
        if !find.ownerFacts.isEmpty {
            lines.append("")
            lines.append(T("dossier.ownerFacts") + ": " + find.ownerFacts)
        }
        if !find.notes.isEmpty {
            lines.append("")
            lines.append(T("dossier.notes") + ": " + find.notes)
        }
        lines.append("")
        // Ein Gutachten oder eigener Wert geht vor; unklare und nicht bestimmte Stücke bekommen keine sichere Spanne.
        if find.beispiel || ownValue(find) > 0 || isValueUnclear(analysis) {
            lines.append(valueLine(for: find))
        } else {
            lines.append(T("dossier.estimate", Geld.range(analysis.value.normalized)))
        }
        lines.append(T("dossier.footer"))
        return lines.joined(separator: "\n")
    }

    /// Bestandsliste der ganzen Sammlung zum Teilen (immer frei, auch ohne Abo).
    /// Trennt geschätzte und begutachtete Werte, nennt Kauf- und Flohmarktpreis.
    static func inventory(of finds: [Find], furniture: [Piece] = []) -> String {
        let pieces = finds.filter { $0.inCollection }
        let date = Datum.lang(.now)
        var lines: [String] = [T("inventory.title", date), ""]
        for (index, find) in pieces.enumerated() {
            guard let analysis = find.analysis else { continue }
            let currency = analysis.value.normalized.currency
            var line = "\(index + 1). \(find.title)"
            if !analysis.period.label.isEmpty { line += " · \(analysis.period.label)" }
            lines.append(line)
            if find.beispiel {
                lines.append("   " + T("export.example"))
                continue
            }
            if find.appraisedValue > 0 {
                lines.append("   " + T("inventory.appraised", Geld.format(find.appraisedValue, currency: currency)))
            } else if find.checkedValue > 0 {
                lines.append("   " + T("inventory.checked", Geld.format(find.checkedValue, currency: currency)))
            } else if isUndetermined(analysis) {
                lines.append("   " + T("inventory.undetermined"))
            } else {
                lines.append("   " + T("inventory.estimated", Geld.range(analysis.value.normalized)))
                if isValueUnclear(analysis) { lines.append("   " + T("inventory.unclear")) }
            }
            if find.paidPrice > 0 {
                lines.append("   " + T("inventory.paid", Geld.format(find.paidPrice, currency: currency)))
            }
            lines.append("   " + T("inventory.added", Datum.kurz(find.createdAt)))
            if let decision = find.decision { lines.append("   " + decision.title) }
        }
        let sum = Valuation.totals(of: pieces)
        lines.append("")
        if !pieces.isEmpty { lines += sumLines(sum) }
        if !furniture.isEmpty {
            lines.append("")
            lines.append(T("collection.furniture"))
            for (index, piece) in furniture.enumerated() {
                lines.append("\(index + 1). \(piece.title)")
                lines.append("   " + Selling.valueLine(for: piece))
                if piece.decision != .open { lines.append("   " + piece.decision.title) }
            }
        }
        lines.append("")
        lines.append(T("inventory.footer"))
        return lines.joined(separator: "\n")
    }
}
