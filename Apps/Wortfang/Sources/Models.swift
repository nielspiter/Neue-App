import Foundation
import CoreGraphics
import PhotoCore

/// Ein Wort in der Lernsprache mit allem, was zum Lernen gehört. Gespeichert nur auf dem iPhone.
struct WordCard: Codable, Identifiable, Hashable {
    var id = UUID()
    /// Lernsprache des Worts (ISO 639-1).
    var language: String
    var lemma: String
    /// Bestimmter Artikel in der Lernsprache; leer bei Nicht-Nomen und im Polnischen.
    var article: String
    /// Mehrzahl mit Artikel; leer, wenn es keine übliche gibt.
    var plural: String
    var example: String
    /// Beispielsatz in der Sprache der App.
    var exampleTranslation: String
    /// Übersetzung in die Sprache der App (mit Artikel).
    var translation: String
    /// Sicherheitsstufe der KI: "high", "medium", "low" (Startpaket: "high").
    var confidence: String
    /// „Bitte prüfen“: unsicher erkannt und noch nicht vom Nutzer bestätigt.
    var needsReview: Bool
    /// Stufe der Merktreppe: 0 = noch unten, 1 bis 5 = wartet gerade 1, 3, 7, 14 oder 30 Tage (`Wiederholung.abstaende`).
    var box = 0
    /// Ab diesem Zeitpunkt ist das Wort wieder dran.
    var due: Date
    var lastSeen: Date?
    var correct = 0
    var wrong = 0
    /// Kennung im Startpaket (z. B. "cafe.kaffee"), sonst `nil`.
    var starterID: String?
    /// Lage des Dings im eigenen Foto (Mitte, Anteil 0…1 von links und von oben), wenn die KI sie geliefert hat.
    var px: Double?
    var py: Double?
    /// Vom Nutzer bestätigt oder geändert (Astra P0: „geprüft“ nur dann). Fehlt in älteren Daten.
    var confirmed: Bool?
    /// Kalendertag des nächsten Termins („2026-12-14“), damit er in jeder Zeitzone derselbe Tag bleibt. Fehlt in älteren Daten.
    var dueDay: String?
    /// Größe des Dings im Foto (Anteil an Breite und Höhe): So weit hält das gesuchte Schild Abstand. Fehlt in älteren Daten.
    var pw: Double?
    var ph: Double?
    /// Geschlecht „m“, „f“ oder „n“, wo der Artikel es nicht verrät (l'uovo, el agua). Fehlt in älteren Daten.
    var gender: String?

    /// Geprüft: vom Nutzer bestätigt oder aus dem mitgelieferten Startpaket. Alles andere ist ein Vorschlag der KI.
    var istGeprueft: Bool { confirmed == true || starterID != nil }

    /// Darf in die Wiederholung: unsichere Vorschläge („bitte prüfen“) erst nach dem OK des Nutzers.
    var wiederholbar: Bool { !needsReview }

    /// Lage im Foto, falls bekannt; Startpaket: Lage im mitgelieferten Foto.
    var lage: CGPoint? {
        guard let px, let py, (0...1).contains(px), (0...1).contains(py) else { return StartBild.lage(starterID) }
        return CGPoint(x: px, y: py)
    }

    /// Größe des Dings im Foto; ohne Angabe ein mittlerer Wert.
    var umfang: CGSize {
        if pw == nil, let start = StartBild.umfang(starterID) { return start }
        return Dingmass.groesse(pw, ph)
    }

    /// Kurzes „m.“ oder „f.“, nur wo der Artikel das Geschlecht nicht zeigt; sonst `nil`.
    var geschlechtKurz: String? {
        Spickzettel.kurz(artikel: article, lemma: lemma, mehrzahl: plural, sprache: language, angabe: gender)
    }

    /// Tage, bis das Wort wieder dran ist (0 = heute oder überfällig).
    func tageBisDran(now: Date, calendar: Calendar = TextLanguage.calendar) -> Int {
        let kalender = Kalendertag.kalender(calendar)
        let tage = kalender.dateComponents([.day], from: kalender.startOfDay(for: now), to: kalender.startOfDay(for: due)).day ?? 0
        return max(tage, 0)
    }

    /// Erreichte Stufe der Merktreppe (0 = noch unten, 1 bis 5).
    var stufe: Int { min(max(box, 0), Wiederholung.hoechsteStufe) }

    /// Dreimal in Folge zum Termin gewusst: Das Schild im Foto klappt um, nur der Punkt bleibt.
    var sitzt: Bool { stufe >= Merktreppe.sitztAb }

    /// Wort mit Artikel, z. B. „la tazza“ oder „l'uscita“.
    var display: String { WordCard.join(article, lemma) }

    var trust: Confidence { Confidence(confidence) }

    /// Neu, wenn es noch nie in einer Runde vorkam.
    var isNew: Bool { lastSeen == nil }

    /// Artikel und Wort zusammensetzen; nach Apostroph (l', d') ohne Leerzeichen.
    static func join(_ article: String, _ lemma: String) -> String {
        let a = article.trimmingCharacters(in: .whitespaces)
        if a.isEmpty { return lemma }
        if a.hasSuffix("'") || a.hasSuffix("’") { return a + lemma }
        return a + " " + lemma
    }
}

/// Eine Szene: ein eigenes Foto (oder eine Szene aus dem Startpaket) mit ihren Wörtern.
struct SceneEntry: Codable, Identifiable, Hashable {
    var id = UUID()
    var title: String
    var language: String
    var date: Date
    /// Dateiname des Fotos im Ordner der App (nur eigene Szenen).
    var photoFile: String?
    /// Kennung im Startpaket (z. B. "cafe"); der Titel kommt dann aus den Übersetzungen.
    var starterID: String?
    var symbol: String
    var words: [WordCard]
    /// Gehört zur Reise (Schalter „Für die Reise“); fehlt in älteren Daten.
    var trip: Bool?
    /// Anlass (Gliederung in „Fotos“, z. B. "essen"), vom Nutzer gewählt; sonst ermittelt (`Anlass.fuer`).
    var anlass: String?
    /// Gelesene Zeilen eines Text-Fotos mit Übersetzung (Speisekarte, Schild). Fehlt in älteren Daten.
    var zeilen: [TextLine]?
    /// Stellen im Foto, auf denen kein Schild stehen soll: [x, y, Breite, Höhe] als Anteile. Bisher nur in Beispielfotos.
    var frei: [[Double]]?

    var freieStellen: [CGRect] { Self.flaechen(frei) }

    static func flaechen(_ frei: [[Double]]?) -> [CGRect] {
        (frei ?? []).filter { $0.count == 4 }.map { CGRect(x: $0[0], y: $0[1], width: $0[2], height: $0[3]) }
    }

    /// Flächen der übrigen benannten Dinge im Foto (Anteile 0…1): Ein Schild soll sie nicht verdecken.
    func nachbarn(ohne gezeigt: Set<UUID>) -> [CGRect] {
        words.compactMap { word -> CGRect? in
            guard !gezeigt.contains(word.id), let lage = word.lage else { return nil }
            let umfang = word.umfang
            return CGRect(x: lage.x - umfang.width / 2, y: lage.y - umfang.height / 2, width: umfang.width, height: umfang.height)
        }
    }

    var isStarter: Bool { starterID != nil }

    /// Titel in der Sprache der App.
    var displayTitle: String {
        if let starterID { return T("starter.\(starterID)") }
        return title.isEmpty ? T("scene.untitled") : title
    }
}

/// Größe eines Dings im Foto (Anteile 0…1), großzügig gelesen.
enum Dingmass {
    static let ohneAngabe = CGSize(width: 0.18, height: 0.14)

    static func groesse(_ breite: Double?, _ hoehe: Double?) -> CGSize {
        guard let breite, let hoehe, breite > 0, hoehe > 0, breite <= 1, hoehe <= 1 else { return ohneAngabe }
        return CGSize(width: breite, height: hoehe)
    }
}

/// Antwort des Proxy-Rezepts `wortfang` (proxy/src/recipes/wortfang.ts). Großzügig gelesen: Fehlt ein Feld, gilt ein leerer Wert.
struct CaptureResult: Codable {
    var isUsable: Bool
    /// "objects", "text" oder "unusable".
    var kind: String
    var sceneTitle: String
    var items: [CaughtWord]
    var lines: [TextLine]
    var tip: String

    enum CodingKeys: String, CodingKey {
        case isUsable = "is_usable", kind, sceneTitle = "scene_title", items, lines, tip
    }

    init(isUsable: Bool, kind: String, sceneTitle: String, items: [CaughtWord], lines: [TextLine], tip: String) {
        self.isUsable = isUsable
        self.kind = kind
        self.sceneTitle = sceneTitle
        self.items = items
        self.lines = lines
        self.tip = tip
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        isUsable = (try? c.decode(Bool.self, forKey: .isUsable)) ?? false
        kind = (try? c.decode(String.self, forKey: .kind)) ?? "objects"
        sceneTitle = (try? c.decode(String.self, forKey: .sceneTitle)) ?? ""
        items = (try? c.decode([CaughtWord].self, forKey: .items)) ?? []
        lines = (try? c.decode([TextLine].self, forKey: .lines)) ?? []
        tip = (try? c.decode(String.self, forKey: .tip)) ?? ""
    }

    /// Brauchbar: erkannt und mindestens ein Wort mit Inhalt.
    var hasWords: Bool { isUsable && items.contains { !$0.lemma.trimmingCharacters(in: .whitespaces).isEmpty } }
    var isText: Bool { kind == "text" }
}

/// Ein erkanntes Wort, bevor es gespeichert wird (in der Ergebnis-Ansicht änderbar).
struct CaughtWord: Codable, Identifiable, Hashable {
    var id = UUID()
    var lemma: String
    var article: String
    var plural: String
    var example: String
    var exampleTranslation: String
    var translation: String
    var confidence: String
    var note: String
    /// Mitte des Dings im Foto (0…1 von links / von oben); fehlt bei älteren Antworten.
    var x: Double?
    var y: Double?
    /// Größe des Dings im Foto (0…1), Geschlecht und das zweite mögliche Wort; fehlen bei älteren Antworten.
    var w: Double?
    var h: Double?
    var gender = ""
    var altArticle = ""
    var altLemma = ""
    var altTranslation = ""
    /// Vom Nutzer im Ergebnis geprüft (geändert oder bestätigt); wird nicht übertragen.
    var geprueft = false

    enum CodingKeys: String, CodingKey {
        case lemma, article, plural, example, exampleTranslation = "example_translation", translation, confidence, note, x, y, w, h, gender
        case altArticle = "alt_article", altLemma = "alt_lemma", altTranslation = "alt_translation"
    }

    init(lemma: String, article: String, plural: String, example: String, exampleTranslation: String,
         translation: String, confidence: String, note: String, x: Double? = nil, y: Double? = nil) {
        self.x = x
        self.y = y
        self.lemma = lemma
        self.article = article
        self.plural = plural
        self.example = example
        self.exampleTranslation = exampleTranslation
        self.translation = translation
        self.confidence = confidence
        self.note = note
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        func text(_ key: CodingKeys) -> String {
            ((try? c.decode(String.self, forKey: key)) ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        }
        lemma = text(.lemma)
        article = text(.article)
        plural = text(.plural)
        example = text(.example)
        exampleTranslation = text(.exampleTranslation)
        translation = text(.translation)
        confidence = text(.confidence)
        note = text(.note)
        x = try? c.decode(Double.self, forKey: .x)
        y = try? c.decode(Double.self, forKey: .y)
        w = try? c.decode(Double.self, forKey: .w)
        h = try? c.decode(Double.self, forKey: .h)
        gender = text(.gender)
        altArticle = text(.altArticle)
        altLemma = text(.altLemma)
        altTranslation = text(.altTranslation)
    }

    /// Lage im Foto, falls brauchbar.
    var lage: CGPoint? {
        guard let x, let y, (0...1).contains(x), (0...1).contains(y) else { return nil }
        return CGPoint(x: x, y: y)
    }

    var display: String { WordCard.join(article, lemma) }
    var trust: Confidence { Confidence(confidence) }

    /// Unsicher erkannt und noch nicht geprüft: kommt erst nach dem OK des Nutzers in die Wiederholung.
    var unsicher: Bool { !geprueft && trust != .high }

    /// Nennt die KI ein zweites mögliches Wort? Dann stehen beide direkt zur Wahl.
    var hatAlternative: Bool { !altLemma.isEmpty && !altTranslation.isEmpty && altLemma != lemma }

    /// Das zweite Wort, vom Nutzer gewählt. Satz und Mehrzahl gehörten zum ersten und fallen weg.
    var alsAlternative: CaughtWord {
        var wort = self
        wort.lemma = altLemma
        wort.article = altArticle
        wort.translation = altTranslation
        wort.plural = ""
        wort.example = ""
        wort.exampleTranslation = ""
        wort.gender = ""
        wort.note = ""
        wort.geprueft = true
        return wort
    }

    /// Das erste Wort, vom Nutzer bestätigt.
    var alsGeprueft: CaughtWord {
        var wort = self
        wort.note = ""
        wort.geprueft = true
        return wort
    }

    /// Artikel, Geschlecht und Mehrzahl widersprechen sich oder dem, was über das Wort feststeht.
    func widerspricht(sprache: String) -> Bool {
        !Artikelpruefung.stimmig(artikel: article, lemma: lemma, mehrzahl: plural, geschlecht: gender, uebersetzung: translation, sprache: sprache)
    }

    /// Wie `unsicher`, dazu Wörter mit verdächtigem Artikel. Ergebnis-Seite und Speicher fragen dieselbe Regel.
    func brauchtPruefung(sprache: String) -> Bool {
        unsicher || (!geprueft && widerspricht(sprache: sprache))
    }

    /// Als Lernwort speichern: unsichere Wörter (und solche mit verdächtigem Artikel) bleiben „bitte prüfen“, bis der Nutzer sie bestätigt oder ändert.
    func card(language: String, now: Date) -> WordCard {
        WordCard(language: language, lemma: lemma, article: article, plural: plural, example: example,
                 exampleTranslation: exampleTranslation, translation: translation, confidence: confidence,
                 needsReview: brauchtPruefung(sprache: language),
                 due: now, px: lage.map { Double($0.x) }, py: lage.map { Double($0.y) },
                 confirmed: geprueft ? true : nil, pw: w, ph: h, gender: gender.isEmpty ? nil : gender)
    }
}

/// Eine gelesene Zeile eines Text-Fotos (Speisekarte, Schild) mit Übersetzung.
struct TextLine: Codable, Hashable {
    var original: String
    var translation: String

    init(original: String, translation: String) {
        self.original = original
        self.translation = translation
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        original = (try? c.decode(String.self, forKey: .original)) ?? ""
        translation = (try? c.decode(String.self, forKey: .translation)) ?? ""
    }
}
