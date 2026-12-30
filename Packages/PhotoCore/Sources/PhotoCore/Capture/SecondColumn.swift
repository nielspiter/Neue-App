import Foundation

/// Erkennt für die Schwärzung, ob Text rechts neben einem Feld sicher nicht dazugehört: Aufgabe, Betrag, Überschrift, Briefdatum.
/// Alles Unbekannte gilt als persönlich und bleibt unter dem Balken.
enum SecondColumn {
    enum Field {
        /// Anschrift, deren Eintrag erkannt ist.
        case address
        /// Nummer, die in derselben Zeile steht (Kundennummer 4711).
        case number
        case other
    }

    /// Kleinster Abstand zur zweiten Spalte, in Anteilen der Bildbreite.
    static let gap: CGFloat = 0.04

    // MARK: Feld

    static func isAddressField(_ text: String) -> Bool {
        has("(?<!\\p{L})(?i:anschrift|adres|address|wohnort|wohnhaft|straße|strasse|domicil|direcci[oó]n|indirizzo|residen[zc]|endere[cç]o|morada|woonplaats|ulica)", text)
            && !has("(?i:mail)", text)
    }

    static func isNumberField(_ text: String) -> Bool { has("(?:\\d[\\s./-]?){4,}", text) }

    // MARK: Eintrag

    /// Straße mit Hausnummer, auch mit Postleitzahl und Ort dahinter.
    static func isStreet(_ text: String) -> Bool {
        let number = "\\d{1,4}\\s?[a-zA-Z]?"
        let end = "(?:\\s*[,;/–-].*|\\s+\\d{4,5}\\s.*|\\s*\\.?)$"
        return wordCount(text) <= 8 && [
            "^\\W*(?:[\\p{L}.'’-]+\\s+){0,2}[\\p{L}-]*(?i:weg|straße|strasse|str\\.?|gasse|platz|allee|ufer|damm|steig|straat|laan|plein|gracht|kade)\\s+\(number)\(end)",
            "^\\W*(?i:via|viale|corso|piazza|calle|c/|avenida|av\\.|paseo|plaza|rua|travessa|praça|praca|ul\\.|ulica|al\\.|aleja|rue|avenue|boulevard|chemin)\\s*(?:[\\p{L}.'’-]+\\s+){1,4}\(number)\(end)",
            "^\\W*\(number),?\\s+(?i:rue|avenue|av\\.|boulevard|bd|chemin|place|impasse|allée|quai)\\s+\\p{L}",
            "^\\W*\(number),?\\s+(?:[\\p{L}.'’-]+\\s+){1,3}(?i:street|st|road|rd|lane|ln|avenue|ave|drive|dr|close|court|square|terrace|way)\\.?(?:\\s*,.*)?$"
        ].contains { has($0, text) }
    }

    /// Zeile einer Anschrift unter dem Feldwort: jede mit einer Zahl, die keine Aufgabe ist (Hausnummer, Postleitzahl, Stiege).
    static func isAddressLine(_ text: String) -> Bool {
        wordCount(text) <= 8 && has("\\d", text) && !isTask(text) && !isHeading(text)
    }

    // MARK: Zweite Spalte

    /// `names`: Wörter aus überdeckten Zeilen ohne Zahl, siehe `nameWords`.
    static func isUnrelated(_ text: String, to field: Field, year: Int, names: Set<String> = []) -> Bool {
        // Lange Nummern und Adressen im Netz sind nie sicher.
        if has("@|(?:\\d[\\s/-]?){6,}", text), !isLetterDate(text, beside: field, year: year, names: names) { return false }
        return isTask(text) || isAmount(text) || isHeading(text) || isLetterDate(text, beside: field, year: year, names: names)
    }

    private static let count = "^\\W*(?:\\d{1,2}\\s*[.)]|\\p{L}\\s*\\))?\\s*"
    private static let anyDate = "\\d{1,2}\\D{1,3}\\d{1,2}\\D{1,3}(?:19|20)?\\d{2}(?!\\d)|(?:19|20)\\d{2}"
    private static let namePair = "\\p{Lu}[\\p{L}'’-]*\\.?,?\\s+\\p{Lu}\\p{L}"

    private static let taskWord = "(?i:aufgabe|übung|uebung|beispiel|kapitel|lektion|exercise|task|question|problem|chapter|lesson|exercice|question|chapitre|leçon|ejercicio|pregunta|tarea|capítulo"
        + "|esercizio|domanda|compito|capitolo|exercício|exercicio|questão|tarefa|oefening|opgave|opdracht|vraag|hoofdstuk|zadanie|ćwiczenie|pytanie|rozdział)"

    /// Nur Befehlsformen, die kein Name sind („Mark“, „Bill“, „Lee“ fehlen mit Absicht).
    private static let taskVerb = "(?i:rechne|berechne|nenne|beschreibe|erkläre|ergänze|schreibe?|lies|löse|zeichne|vergleiche|ordne|unterstreiche|kreuze|bestimme|begründe|verbinde|setze|übersetze|beantworte|kürze"
        + "|calculate|describe|explain|complete|write|solve|draw|compare|underline|answer|translate|choose|fill"
        + "|calcule|décris|explique|complète|écris|résous|dessine|compare|souligne|réponds|traduis|entoure|relie"
        + "|calcula|completa|escribe|explica|resuelve|dibuja|subraya|responde|traduce|rodea|une"
        + "|scrivi|spiega|risolvi|disegna|sottolinea|rispondi|traduci|collega|confronta|leggi"
        + "|completa|escreve|resolve|desenha|sublinha|traduz|liga|lê"
        + "|bereken|beschrijf|leg|vul|schrijf|teken|vergelijk|onderstreep|beantwoord|vertaal|kies|lees"
        + "|oblicz|opisz|wyjaśnij|uzupełnij|napisz|rozwiąż|narysuj|porównaj|podkreśl|odpowiedz|przetłumacz|wymień|przeczytaj)"

    private static let questionWord = "(?i:wie|was|wer|wo|wann|warum|welche[rsnm]?|wieviel|how|what|which|where|when|why|who|combien|quel(?:le)?s?|que|qui|où|quand|pourquoi|comment|cuánt[oa]s?|cuál(?:es)?|qué|quién|dónde"
        + "|quant[oaie]|quale|quali|che|chi|dove|perché|come|qual|quais|onde|porquê|hoe|wat|welke?|waar|wanneer|waarom|ile|jak|jaki|jaka|jakie|która|który|co|kto|gdzie|dlaczego)"

    /// Rechnung, Aufgabe mit Nummer, Arbeitsauftrag oder Frage.
    static func isTask(_ text: String) -> Bool {
        if isCalculation(text) { return true }
        if has(count + taskWord + "\\s*(?i:nr\\.?|no\\.?|nº|n°)?\\s*\\d{1,3}\\s?[a-h]?\\s*[.:)]?\\s*$", text) { return true }
        // Ein Name, ein Datum oder etwas Eingetragenes hinter dem Doppelpunkt: im Zweifel persönlich.
        guard !has(anyDate, text) else { return false }
        if let rest = after(count + taskWord + "\\s*(?i:nr\\.?|no\\.?|nº|n°)?\\s*\\d{1,3}\\s?[a-h]?\\s*[.:)–-]\\s*", in: text) {
            return !has(namePair + "|:\\s*\\S", rest) && has("(?<!\\p{L})\\p{Ll}{3,}", rest)
        }
        if let rest = after(count + taskVerb + "(?=\\s+(?:\\p{Ll}|\\d))", in: text) { return !has(namePair + "|:\\s*\\S", rest) }
        if has("\\?\\s*$", text), wordCount(text) >= 3, let rest = after(count + questionWord + "(?!\\p{L})", in: text) { return !has(namePair, rest) }
        return false
    }

    /// Zahlen mit Rechenzeichen; dazwischen höchstens Maße und einzelne Buchstaben (x, y).
    private static func isCalculation(_ text: String) -> Bool {
        // „3·5·2010“ ist ein schlecht gelesenes Datum.
        guard has("\\d\\s*=|=\\s*\\d|\\d\\s*[+−×÷·]\\s*\\d|\\d\\s+[x:]\\s+\\d", text), !has("^\\D*\\d{1,2}\\D{1,3}\\d{1,2}\\D{1,3}(?:19|20)?\\d{2}\\D*$", text) || text.contains("=") else { return false }
        let units = "(?<!\\p{L})(?:mm|cm|dm|km|mg|kg|ml|cl|dl|ha|min)(?!\\p{L})"
        return !has("\\p{L}{2,}", text.replacingOccurrences(of: units, with: " ", options: .regularExpression))
    }

    /// Betrag mit Währung, allenfalls mit einem Wort wie „Summe“ davor.
    private static func isAmount(_ text: String) -> Bool {
        let word = "(?:(?i:rechnungsbetrag|betrag|summe|gesamt|gesamtbetrag|total|amount|amount due|montant|importe|importo|totale|valor|bedrag|totaal|kwota|razem|suma)\\s*:?\\s*)?"
        let sum = "\\d[\\d.,' ]*"
        return has("^\\W*\(word)(?:[€$£]\\s*\(sum)|\(sum)\\s*(?:[€$£]|(?i:euro?|eur|cent|chf|pln|zł)(?!\\p{L})))\\s*$", text)
    }

    /// Ein einzelnes Wort über dem Blatt oder Brief.
    private static func isHeading(_ text: String) -> Bool {
        has("^\\W*(?:\\p{L}*(?i:rechnen|rechnung|rechnungen|mahnung|rechtschreibung|aufgaben|übungen)"
            + "|(?i:invoice|facture|factura|fattura|fatura|factuur|faktura|exercises|exercices|ejercicios|esercizi|exercícios|oefeningen|zadania"
            + "|mathematik|mathematics|maths|mathématiques|matemáticas|matematica|matemática|wiskunde|matematyka))\\W*$", text)
    }

    private static let month = "(?i:jan|feb|fév|mär|mar|mrt|apr|avr|abr|mai|may|maj|mag|mei|jun|juin|giu|cze|jul|juil|lug|lip|aug|aoû|ago|sie|sep|set|wrz|okt|oct|out|ott|paź|nov|lis|dez|dec|déc|dic|gru|ene|gen|sty|lut|kwi)\\p{L}*\\.?"
    private static let link = "(?i:den|am|on|the|le|el|il|lì|em|op|dnia)"

    /// Briefdatum: ein Tag aus diesem oder dem vorigen Jahr. Ein Geburtsdatum liegt fast immer weiter zurück; bleibt ein Zweifel, ist es keins:
    /// Mit „Datum“ davor neben jedem Feld, mit Ort und „den“ auch neben einer Nummer, mit Ort oder „den“ neben einer Anschrift.
    /// Ein bloßes „03.05.2026“ kann das Geburtsdatum eines Säuglings sein und bleibt schwarz.
    private static func isLetterDate(_ text: String, beside field: Field, year: Int, names: Set<String>) -> Bool {
        let years = "(?:\(year - 1)|\(year))"
        let day = "(?:\\d{1,2}\\s?[./-]\\s?\\d{1,2}\\s?[./-]\\s?\(years)|\(years)-\\d{2}-\\d{2}"
            + "|\\d{1,2}(?:\\.|er|st|nd|rd|th|º)?\\s+(?:de\\s+|of\\s+)?\(month),?\\s+(?:de\\s+|del\\s+)?\(years)|\(month)\\s+\\d{1,2}(?:st|nd|rd|th)?,?\\s+\(years))\\s*(?:r\\.?)?\\s*$"
        let place = "(?:(?:Bad|Sankt|St\\.|San|New|Den)\\s+)?\\p{Lu}[\\p{L}-]+"
        if has("^\\W*(?i:datum|date|fecha|data)\\s*:?\\s*" + day, text) { return true }
        // „Muster, 3. Mai 2026“: Steht das Wort vor dem Datum auch im überdeckten Namen, ist es kein Ort.
        if !names.isDisjoint(with: words(String(text.prefix { !$0.isNumber }))) { return false }
        switch field {
        case .address: return has("^\\W*(?:\(place)\\s*,\\s*(?:(?:\(link)|a)\\s+)?|\(link)\\s+)" + day, text)
        case .number: return has("^\\W*\(place)\\s*,?\\s+\(link)\\s+" + day, text)
        case .other: return false
        }
    }

    /// Wörter, die ein Name sein können. Zeilen mit einer Zahl zählen nicht: „1010 Wien“ würde sonst jeden Brief aus dem eigenen Ort schwärzen.
    static func nameWords(_ lines: [String]) -> Set<String> {
        Set(lines.filter { !has("\\d", $0) }.flatMap(words))
    }

    private static func words(_ text: String) -> [String] {
        text.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: Locale(identifier: "en"))
            .split { !$0.isLetter }.map(String.init)
            .filter { $0.count > 1 && !["den", "am", "on", "the", "le", "el", "il", "li", "em", "op", "dnia", "bad", "sankt", "st", "san", "new"].contains($0) }
    }

    // MARK: Hilfen

    private static func has(_ pattern: String, _ text: String) -> Bool { Redaction.matches(pattern, text) }
    private static func wordCount(_ text: String) -> Int { text.split(whereSeparator: \.isWhitespace).count }

    private static func after(_ pattern: String, in text: String) -> String? {
        text.range(of: pattern, options: .regularExpression).map { String(text[$0.upperBound...]) }
    }
}
