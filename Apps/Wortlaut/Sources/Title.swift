import Foundation
import NaturalLanguage

/// Titel aus dem Inhalt: die ein oder zwei Dinge, um die es am meisten ging („Blutwerte, Eisentabletten“), nie der
/// abgeschnittene erste Satz. Gerechnet wird nur auf dem iPhone. Findet sich nichts Eindeutiges, gilt `fallback` (das Datum).
enum TitleSuggestion {
    static let maxLength = 40

    static func make(from segments: [Segment], languageCode: String, fallback: String) -> String {
        let title = topics(in: segments, languageCode: languageCode).joined(separator: ", ")
        guard let first = title.first else { return fallback }
        return first.uppercased() + title.dropFirst()
    }

    /// Höchstens zwei Themen in der Reihenfolge, in der sie im Gespräch vorkommen.
    static func topics(in segments: [Segment], languageCode: String) -> [String] {
        let language = String(languageCode.prefix(2)).lowercased()
        var mentions: [Mention] = []
        var position = 0
        let tagger = NLTagger(tagSchemes: [.lexicalClass])
        for segment in segments {
            let found = language == "de" ? germanNouns(in: segment.text) : phrases(in: segment.text, language: language, tagger: tagger)
            mentions += found.map { Mention(text: $0.text, position: position + $0.position, isMarked: segment.marked, isCertain: $0.isCertain) }
            position += segment.text.split(whereSeparator: \.isWhitespace).count
            // Das Thema steht fest, lange bevor ein stundenlanges Gespräch ganz gelesen ist.
            if position > 6_000 { break }
        }
        let ranked = rank(mentions, words: position)
        guard let best = ranked.first, best.name.count <= maxLength else { return [] }
        let second = ranked.dropFirst().first { $0.score >= best.score * 0.4 && best.name.count + $0.name.count + 2 <= maxLength }
        return [best, second].compactMap { $0 }.sorted { $0.position < $1.position }.map(\.name)
    }

    // MARK: Gewichten

    struct Mention {
        var text: String
        /// Das wievielte Wort des Gesprächs.
        var position: Int
        /// Der Absatz ist vom Nutzer markiert.
        var isMarked: Bool
        /// Sicher ein Hauptwort. Am Satzanfang ist jedes Wort groß; das zählt nur, wenn es anderswo sicher vorkommt.
        var isCertain: Bool
    }

    struct Topic {
        var name: String
        var position: Int
        var score: Double
    }

    /// Oft genannt, früh genannt, markiert, eher lang als kurz. Verwandte Wörter zählen zusammen: „Eisen“ und „Tabletten“
    /// stützen „Eisentabletten“.
    static func rank(_ mentions: [Mention], words: Int) -> [Topic] {
        struct Entry {
            var text: String
            var key: String
            var count: Int
            var position: Int
            var isMarked: Bool
        }
        let certain = Set(mentions.filter(\.isCertain).map { $0.text.lowercased() })
        var entries: [String: Entry] = [:]
        for mention in mentions {
            let key = mention.text.lowercased()
            guard certain.contains(key) else { continue }
            var entry = entries[key] ?? Entry(text: mention.text, key: key, count: 0, position: mention.position, isMarked: false)
            entry.count += 1
            entry.isMarked = entry.isMarked || mention.isMarked
            entries[key] = entry
        }
        let frequent = entries.values.sorted { ($0.count, $1.position) > ($1.count, $0.position) }.prefix(80)
        // Lange Wörter zuerst: Sie nehmen die kurzen auf, die in ihnen stecken.
        var groups: [[Entry]] = []
        for entry in frequent.sorted(by: { ($0.key.count, $1.position) > ($1.key.count, $0.position) }) {
            if let index = groups.firstIndex(where: { contains($0[0].key, entry.key) }) {
                groups[index].append(entry)
            } else {
                groups.append([entry])
            }
        }
        let early = min(40, max(8, words / 5))
        return groups.map { group -> Topic in
            let name = group.max { ($0.count, $0.key.count) < ($1.count, $1.key.count) }?.text ?? ""
            let position = group.map(\.position).min() ?? 0
            var score = Double(group.reduce(0) { $0 + $1.count })
            if position < early { score += 1 }
            if name.count >= 8 { score += 0.5 }
            if group.contains(where: \.isMarked) { score += 1.5 }
            return Topic(name: name, position: position, score: score)
        }
        .sorted { $0.score != $1.score ? $0.score > $1.score : $0.position < $1.position }
    }

    private static func contains(_ long: String, _ short: String) -> Bool {
        short.count >= 4 && (long.hasPrefix(short) || long.hasSuffix(short))
    }

    // MARK: Hauptwörter finden

    typealias Found = (text: String, position: Int, isCertain: Bool)

    /// Deutsch verrät Hauptwörter durch den großen Anfang.
    static func germanNouns(in text: String) -> [Found] {
        var result: [Found] = []
        var startsSentence = true
        var followsAddress = false
        for (index, raw) in text.split(whereSeparator: \.isWhitespace).enumerated() {
            let word = raw.trimmingCharacters(in: edges)
            let key = word.lowercased()
            let isAddress = addresses.contains(key)
            let isName = followsAddress
            if !isAddress, !isName, isTopic(word, key: key) {
                result.append((text: word, position: index, isCertain: !startsSentence))
            }
            followsAddress = isAddress
            startsSentence = !isAddress && (raw.last.map { ".!?:…".contains($0) } ?? false)
        }
        return result
    }

    private static func isTopic(_ word: String, key: String) -> Bool {
        guard let first = word.first, first.isUppercase, word.allSatisfy({ $0.isLetter || $0 == "-" }), !generic.contains(key) else { return false }
        // Abkürzungen wie MRT dürfen kurz sein.
        return word.count >= 4 || (word.count >= 2 && word.allSatisfy(\.isUppercase))
    }

    /// Andere Sprachen: Hauptwörter nach Apples Wortarten auf dem Gerät, mit ihren Verbindungen („comprimés de fer“,
    /// „iron tablets“). Kennt das iPhone die Wortarten einer Sprache nicht, bleibt die Liste leer.
    static func phrases(in text: String, language: String, tagger: NLTagger) -> [Found] {
        guard !text.isEmpty else { return [] }
        tagger.string = text
        let whole = text.startIndex..<text.endIndex
        tagger.setLanguage(NLLanguage(rawValue: language), range: whole)
        var result: [Found] = []
        var parts: [String] = []
        var link: String?
        var start = 0
        var index = 0
        var followsAddress = false
        func flush() {
            if !parts.isEmpty { result.append((text: parts.joined(separator: " "), position: start, isCertain: true)) }
            parts = []
            link = nil
        }
        tagger.enumerateTags(in: whole, unit: .word, scheme: .lexicalClass, options: [.omitWhitespace]) { tag, range in
            let word = String(text[range])
            let key = word.lowercased().trimmingCharacters(in: CharacterSet(charactersIn: "."))
            defer {
                followsAddress = addresses.contains(key) || (followsAddress && tag == .sentenceTerminator && word == ".")
                index += 1
            }
            if tag == .noun, key.count >= 3, key.first?.isLetter == true, !followsAddress, !addresses.contains(key), !generic.contains(key) {
                if parts.count == 3 { flush() }
                if parts.isEmpty { start = index }
                if let joint = link { parts[parts.count - 1] += " " + joint }
                link = nil
                parts.append(word)
            } else if !parts.isEmpty, link == nil, links[language]?.contains(key) == true {
                link = key
            } else {
                flush()
            }
            return true
        }
        flush()
        return result.filter { $0.text.count >= 4 }
    }

    private static let edges = CharacterSet.punctuationCharacters.union(.symbols).union(.whitespaces)

    /// Danach folgt ein Name, kein Thema.
    private static let addresses: Set<String> = [
        "herr", "herrn", "frau", "dr", "prof", "doktor", "professor", "mr", "mrs", "ms", "doctor", "mme", "docteur", "sr", "sra",
        "dra", "señor", "señora", "sig", "dott", "dott.ssa", "signor", "signora", "senhor", "senhora", "mevr", "mevrouw", "meneer", "pani", "pan"
    ]

    /// Kleine Wörter, die zwei Hauptwörter zu einem Begriff verbinden.
    private static let links: [String: Set<String>] = [
        "fr": ["de", "du", "des"], "es": ["de", "del"], "it": ["di", "del", "della", "dei"], "pt": ["de", "do", "da", "dos"]
    ]

    /// Hauptwörter und Anreden, die in jedem Gespräch vorkommen und nichts über sein Thema sagen.
    private static let generic: Set<String> = [
        // Deutsch
        "sie", "ihr", "ihre", "ihrem", "ihren", "ihrer", "ihres", "ihnen", "der", "die", "das", "dem", "den", "des", "ein", "eine", "und", "aber",
        "hallo", "guten", "morgen", "abend", "mittag", "nachmittag", "vormittag", "nacht", "dank", "danke", "bitte", "wiedersehen", "ordnung",
        "tag", "tage", "tagen", "woche", "wochen", "monat", "monate", "monaten", "jahr", "jahre", "jahren", "stunde", "stunden", "minute", "minuten",
        "sekunde", "sekunden", "uhr", "zeit", "mal", "moment", "ende", "anfang", "heute", "gestern", "kalenderwoche",
        "montag", "dienstag", "mittwoch", "donnerstag", "freitag", "samstag", "sonntag", "januar", "februar", "märz", "april", "mai", "juni", "juli",
        "august", "september", "oktober", "november", "dezember", "frage", "fragen", "antwort", "thema", "themen", "beispiel", "sache", "sachen", "ding",
        "dinge", "punkt", "punkte", "fall", "teil", "seite", "leute", "menschen", "mann", "hause", "haus", "grund", "art", "weise", "bisschen", "paar",
        "prozent", "euro", "problem", "möglichkeit", "eindruck", "gefühl", "ahnung", "lust", "recht", "gespräch", "aufnahme",
        // English
        "day", "days", "week", "weeks", "month", "months", "year", "years", "hour", "hours", "minute", "minutes", "time", "times", "morning", "evening",
        "afternoon", "night", "today", "tomorrow", "yesterday", "monday", "tuesday", "wednesday", "thursday", "friday", "saturday", "sunday", "thing",
        "things", "lot", "bit", "way", "people", "question", "questions", "example", "part", "note", "home", "something", "anything", "everything", "half",
        "thanks", "hello", "problem", "point", "kind", "guy", "guys", "okay", "moment", "end",
        // Français
        "jour", "jours", "semaine", "semaines", "mois", "année", "années", "heure", "heures", "matin", "soir", "bonjour", "bonsoir", "merci", "fois",
        "chose", "choses", "temps", "lundi", "mardi", "mercredi", "jeudi", "vendredi", "samedi", "dimanche", "demi-heure", "question", "exemple", "maison",
        "gens", "madame", "monsieur", "accord", "problème",
        // Español
        "día", "días", "semana", "semanas", "mes", "meses", "año", "años", "hora", "horas", "minutos", "mañana", "tarde", "noche", "buenos", "buenas",
        "gracias", "vez", "veces", "cosa", "cosas", "tiempo", "lunes", "martes", "miércoles", "jueves", "viernes", "sábado", "domingo", "pregunta",
        "ejemplo", "casa", "gente", "favor", "acuerdo", "problema",
        // Italiano
        "giorno", "giorni", "settimana", "settimane", "mese", "mesi", "anno", "anni", "ora", "ore", "minuti", "mattina", "mattino", "sera", "buongiorno",
        "buonasera", "grazie", "volta", "volte", "cose", "tempo", "lunedì", "martedì", "mercoledì", "giovedì", "venerdì", "sabato", "domenica", "domanda",
        "esempio", "mezz'ora", "mezz’ora",
        // Português
        "dia", "dias", "mês", "ano", "anos", "manhã", "noite", "bom", "boa", "obrigado", "obrigada", "vezes", "coisa", "coisas", "segunda", "terça",
        "quarta", "quinta", "sexta", "segunda-feira", "terça-feira", "quarta-feira", "quinta-feira", "sexta-feira", "pergunta", "exemplo",
        // Nederlands
        "dag", "dagen", "weken", "maand", "maanden", "jaar", "uur", "uren", "minuten", "tijd", "keer", "goedemorgen", "goedemiddag", "goedenavond",
        "bedankt", "maandag", "dinsdag", "woensdag", "donderdag", "vrijdag", "zaterdag", "zondag", "vraag", "voorbeeld", "ding", "dingen", "mensen", "thuis",
        // Polski
        "dzień", "dni", "dobry", "tydzień", "tygodnie", "tygodni", "miesiąc", "miesiące", "miesięcy", "rok", "lata", "lat", "godzina", "godziny", "godzin",
        "minuty", "minut", "rano", "wieczór", "czas", "raz", "razy", "rzecz", "rzeczy", "poniedziałek", "wtorek", "środa", "czwartek", "piątek", "sobota",
        "niedziela", "pytanie", "przykład", "dom", "domu", "ludzie", "porządku"
    ]
}

/// Titel vom Sprachmodell auf dem iPhone (ab iOS 26 mit Apple Intelligence). Übernommen wird er nur, wenn er kurz ist und
/// seine Wörter im Gespräch vorkommen; sonst bleibt der Vorschlag aus `TitleSuggestion`.
enum OnDeviceTitle {
    static func write(_ paragraphs: [String], languageCode: String, ask: OnDeviceSummary.Ask = OnDeviceSummary.askModel) async -> String? {
        guard let text = OnDeviceSummary.split(paragraphs, limit: OnDeviceSummary.sectionLength).first else { return nil }
        let language = OnDeviceSummary.languageName(languageCode)
        let instructions = "Write a title of 2 to 5 words that says what this conversation is about, like a label on a folder. Use words from the text. No greeting, no sentence, no quotation marks. Answer in \(language) with the title only."
        guard let answer = try? await ask(instructions, text) else { return nil }
        return accepted(answer, for: text)
    }

    static func accepted(_ answer: String, for text: String) -> String? {
        let line = answer.split(whereSeparator: \.isNewline).first.map(String.init) ?? ""
        let title = line.trimmingCharacters(in: CharacterSet(charactersIn: " \t\"'„“”«»‚‘’*#.:-–—"))
        let words = title.split { !$0.isLetter && !$0.isNumber }.map(String.init)
        guard (4...48).contains(title.count), (1...7).contains(words.count) else { return nil }
        func has(_ part: String) -> Bool { text.range(of: part, options: [.caseInsensitive, .diacriticInsensitive]) != nil }
        // Erfundene Zahlen und Themen fallen durch.
        guard words.filter({ $0.contains(where: \.isNumber) }).allSatisfy(has) else { return nil }
        let content = words.filter { $0.count >= 4 }
        guard !content.isEmpty, content.filter({ has(String($0.prefix(5))) }).count * 2 >= content.count else { return nil }
        return title
    }
}
