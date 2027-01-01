import Foundation
import Observation
import UIKit
import PhotoCore

/// Eine angefangene Tagesrunde: welche Wörter heute noch offen sind.
struct AngefangeneRunde: Codable, Equatable {
    var tag: String
    var sprache: String
    var offen: [UUID]
    /// Mindestens ein Wort ist beantwortet.
    var begonnen: Bool
}

/// Alle Daten von Pictolex, nur auf dem iPhone: Szenen, Wörter, Lernstand und die Tage mit Runde (JSON-Datei im Ordner
/// „Application Support“ der App), Fotos als JPEG daneben. Nichts davon wird übertragen.
@Observable
final class WortSpeicher {
    private(set) var scenes: [SceneEntry] = []
    /// Tage mit abgeschlossener Tagesrunde („2026-12-14“), je Runde ein Eintrag. Als Tag gespeichert, nicht als Zeitpunkt:
    /// sonst verschiebt eine Reise in eine andere Zeitzone die Serie.
    private(set) var rundenTage: [String] = []
    /// Lernsprache je Eintrag in `rundenTage`; leer = unbekannt (Runden aus älteren Fassungen), zählt dann für jede Sprache.
    private(set) var rundenSprachen: [String] = []
    /// Angefangene Tagesrunden, höchstens eine je Lernsprache.
    private(set) var angefangen: [AngefangeneRunde] = []
    /// Wörter des Startpakets, die eine Lernsprache schon bekommen hat, auch die inzwischen gelöschten: Gelöschtes kommt nicht zurück.
    private(set) var geliefert: [String: Set<String>] = [:]
    /// Der heutige Tag; ändert er sich (Mitternacht, andere Zeitzone), zeichnen sich alle Ansichten neu, die `jetzt` lesen.
    private(set) var tag: String
    /// Letztes Sichern misslungen (z. B. Speicher voll): Die App sagt es, statt still Daten zu verlieren.
    private(set) var speicherfehler = false
    /// Die Datei war unlesbar und liegt jetzt als Sicherung daneben.
    private(set) var beschaedigt = false

    @ObservationIgnored private let folder: URL
    /// Erst nach geglücktem Lesen darf gesichert werden: Sonst überschriebe ein leerer Stand die echten Daten.
    @ObservationIgnored private var gelesen = false
    /// Nach „Alle Daten löschen“ legt erst der nächste Start des Hauptbereichs das Startpaket wieder an.
    @ObservationIgnored private var geloescht = false
    @ObservationIgnored private let bilder = NSCache<NSString, UIImage>()
    /// Das letzte Sichern ist misslungen; der Stand liegt nur im Arbeitsspeicher, bis `nachholen` es schafft.
    @ObservationIgnored private var ungesichert = false
    /// Fotos, die sich nicht schreiben ließen, je Szene.
    @ObservationIgnored private var offeneFotos: [UUID: Data] = [:]
    /// Fotos gelöschter Szenen: Sie gehen mit dem nächsten geglückten Sichern.
    @ObservationIgnored private var alteFotos: Set<String> = []

    private var file: URL { folder.appendingPathComponent("wortfang.json") }
    private var photoFolder: URL { folder.appendingPathComponent("Fotos", isDirectory: true) }

    private struct Ablage: Codable {
        var scenes: [SceneEntry]
        /// Ältere Fassung: Zeitpunkte statt Tage.
        var rounds: [Date]?
        var rundenTage: [String]?
        /// Fehlt in älteren Dateien.
        var rundenSprachen: [String]?
        var angefangen: [AngefangeneRunde]?
        /// Fehlt in Dateien aus der Zeit, als das Startpaket nur 72 Wörter hatte.
        var geliefert: [String: [String]]?
    }

    /// `folder`: nur für Tests ein eigener Ordner.
    init(folder: URL? = nil) {
        let base = folder ?? (FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? FileManager.default.temporaryDirectory).appendingPathComponent("Wortfang", isDirectory: true)
        self.folder = base
        self.tag = Kalendertag.text(CoreClock.now)
        try? FileManager.default.createDirectory(at: base, withIntermediateDirectories: true)
        load()
    }

    // MARK: Tag

    /// Jetzt; wer dies in einer Ansicht liest, wird beim Tageswechsel neu gezeichnet.
    var jetzt: Date {
        _ = tag
        return CoreClock.now
    }

    /// Beim Öffnen der App, um Mitternacht und nach einem Wechsel der Zeitzone: Tag und Termine an den jetzigen Ort anpassen.
    func aktualisiere(now: Date = CoreClock.now, calendar: Calendar = TextLanguage.calendar) {
        if !gelesen { load() }
        verankere(calendar: calendar)
        let heute = Kalendertag.text(now, calendar: calendar)
        if heute != tag { tag = heute }
    }

    /// Bei der Rückkehr in die App: noch einmal sichern, was vorher nicht ging (der Nutzer hat vielleicht Platz geschaffen).
    func nachholen() {
        guard gelesen, ungesichert || !offeneFotos.isEmpty else { return }
        for (id, data) in offeneFotos {
            guard let index = scenes.firstIndex(where: { $0.id == id }) else { offeneFotos[id] = nil; continue }
            guard let name = schreibeFoto(data) else { continue }
            scenes[index].photoFile = name
            offeneFotos[id] = nil
        }
        save()
        if !offeneFotos.isEmpty { speicherfehler = true }
    }

    /// Name der Datei; `nil`, wenn das iPhone sie nicht schreiben konnte.
    private func schreibeFoto(_ data: Data) -> String? {
        let name = UUID().uuidString + ".jpg"
        do {
            try FileManager.default.createDirectory(at: photoFolder, withIntermediateDirectories: true)
            try data.write(to: photoFolder.appendingPathComponent(name), options: .atomic)
            return name
        } catch {
            return nil
        }
    }

    private func verankere(calendar: Calendar = TextLanguage.calendar) {
        for s in scenes.indices {
            for w in scenes[s].words.indices {
                let neu = Wiederholung.amOrt(scenes[s].words[w], calendar: calendar)
                if neu != scenes[s].words[w] { scenes[s].words[w] = neu }
            }
        }
    }

    // MARK: Lesen

    /// Tage mit Runde als Datum (Mittag am jetzigen Ort).
    var rounds: [Date] { rundenTage.compactMap { Kalendertag.mittag($0) } }

    /// Szenen der Lernsprache, eigene zuerst (neueste oben), dann das Startpaket.
    func sceneList(language: String) -> [SceneEntry] {
        let mine = scenes.filter { $0.language == language && !$0.isStarter }.sorted { $0.date > $1.date }
        let starter = scenes.filter { $0.language == language && $0.isStarter }
        return mine + starter
    }

    /// Alle Wörter einer Lernsprache in der Reihenfolge der Szenen.
    func words(language: String) -> [WordCard] {
        sceneList(language: language).flatMap(\.words)
    }

    func scene(id: UUID) -> SceneEntry? { scenes.first { $0.id == id } }

    func scene(containing wordID: UUID) -> SceneEntry? {
        scenes.first { $0.words.contains { $0.id == wordID } }
    }

    /// Eigenes Foto der Szene.
    func photo(for scene: SceneEntry) -> UIImage? {
        guard let name = scene.photoFile else { return nil }
        if let fertig = bilder.object(forKey: name as NSString) { return fertig }
        guard let bild = UIImage(contentsOfFile: photoFolder.appendingPathComponent(name).path) else { return nil }
        bilder.setObject(bild, forKey: name as NSString)
        return bild
    }

    /// Bild der Szene: eigenes Foto oder das Foto des Startpakets.
    func bild(for scene: SceneEntry) -> UIImage? {
        photo(for: scene) ?? scene.starterID.flatMap { StartBild.bild($0) }
    }

    /// Bild der Szene, aus der ein Wort stammt.
    func bild(word: WordCard) -> UIImage? { scene(containing: word.id).flatMap { bild(for: $0) } }

    /// Stellen im Foto dieses Worts, die frei bleiben sollen (Gesicht).
    func frei(word: WordCard) -> [CGRect] { scene(containing: word.id)?.freieStellen ?? [] }

    /// Andere benannte Dinge im Foto dieses Worts.
    func nachbarn(word: WordCard) -> [CGRect] { scene(containing: word.id)?.nachbarn(ohne: [word.id]) ?? [] }

    // MARK: Ändern

    /// So viele neue Wörter des Startpakets liegen mindestens bereit (drei Runden); sonst kommen von selbst weitere Szenen dazu.
    static let mindestVorrat = 24
    /// So viele Szenen kommen auf einmal dazu.
    static let nachschub = 4

    /// Startpaket für die Lernsprache anlegen und aus einer neueren Fassung nachliefern. Vorhandene Wörter und ihr Lernstand bleiben, Gelöschtes
    /// kommt nicht zurück. Freigegeben sind die Szenen des Niveaus (`niveau`), vor einer Reise auch die Reise-Szenen; die übrigen kommen zu je
    /// vier dazu, sobald die meisten Wörter geübt sind.
    func ensureStarterPack(language: String, native: String, niveau: String = "beginner", reise: Bool = false, now: Date = CoreClock.now) {
        guard gelesen, !geloescht, let pack = Startpaket.laden(), pack.hat(language) else { return }
        var geaendert = false
        if geliefert[language] == nil {
            // Ältere Datei: Die 72 Wörter der ersten Fassung sind schon angekommen, auch wenn manche inzwischen gelöscht sind.
            let alt = scenes.contains { $0.language == language && $0.isStarter }
            geliefert[language] = alt ? Set(pack.scenes.flatMap(\.words).filter { $0.ab == nil }.map(\.id)) : []
            geaendert = true
        }
        let paket = pack.szenen(lernsprache: language, muttersprache: native, now: now)
        if ergaenzeWoerter(paket, language: language) { geaendert = true }
        let stufe = Startpaket.stufe(niveau: niveau)
        let eigene = Set(pack.scenes.filter { ($0.stufe ?? 1) == stufe }.map(\.id))
        if liefere(paket.filter { eigene.contains($0.starterID ?? "") }, language: language, vorn: true) { geaendert = true }
        if reise, liefere(paket.filter { Reise.startszenen.contains($0.starterID ?? "") }, language: language) { geaendert = true }
        while neueStartwoerter(language: language) < Self.mindestVorrat {
            guard liefere(naechste(pack, paket, niveau: niveau, language: language), language: language) else { break }
            geaendert = true
        }
        if geaendert { save() }
    }

    /// Szenen des Startpakets, die noch nicht dabei sind.
    func ausstehend(language: String) -> Int {
        guard let pack = Startpaket.laden(), pack.hat(language) else { return 0 }
        return pack.scenes.filter { !istDa($0.id, $0.words.map(\.id), language: language) }.count
    }

    /// Auf Wunsch die nächsten Szenen holen, bevor die vorhandenen geübt sind.
    func holeWeitere(language: String, native: String, niveau: String, now: Date = CoreClock.now) {
        guard gelesen, let pack = Startpaket.laden(), pack.hat(language) else { return }
        let paket = pack.szenen(lernsprache: language, muttersprache: native, now: now)
        if liefere(naechste(pack, paket, niveau: niveau, language: language), language: language) { save() }
    }

    private func neueStartwoerter(language: String) -> Int {
        scenes.filter { $0.language == language && $0.isStarter }.flatMap(\.words).filter(\.isNew).count
    }

    /// Schon geliefert: Die Szene steht da, oder eines ihrer Wörter kam schon einmal an.
    private func istDa(_ id: String, _ woerter: [String], language: String) -> Bool {
        if scenes.contains(where: { $0.language == language && $0.starterID == id }) { return true }
        let schon = geliefert[language] ?? []
        return woerter.contains { schon.contains($0) }
    }

    private func naechste(_ pack: Startpaket, _ paket: [SceneEntry], niveau: String, language: String) -> [SceneEntry] {
        let offen = pack.reihenfolge(niveau: niveau).compactMap { id in paket.first { $0.starterID == id } }
            .filter { !istDa($0.starterID ?? "", $0.words.compactMap(\.starterID), language: language) }
        return Array(offen.prefix(Self.nachschub))
    }

    /// Szenen anfügen, die noch nie da waren. `vorn`: vor die übrigen Szenen des Startpakets, damit das neue Niveau zuerst drankommt.
    private func liefere(_ neue: [SceneEntry], language: String, vorn: Bool = false) -> Bool {
        let fehlende = neue.filter { !istDa($0.starterID ?? "", $0.words.compactMap(\.starterID), language: language) }.map { szene -> SceneEntry in
            var szene = szene
            szene.words = mitStand(szene.words, language: language)
            return szene
        }
        guard !fehlende.isEmpty else { return false }
        let erste = vorn ? scenes.firstIndex { $0.language == language && $0.isStarter } : nil
        scenes.insert(contentsOf: fehlende, at: erste ?? scenes.endIndex)
        geliefert[language, default: []].formUnion(fehlende.flatMap(\.words).compactMap(\.starterID))
        return true
    }

    /// Neue Wörter für Szenen, die es schon gibt. Sie stehen am Ende, damit die gewohnte Reihenfolge bleibt.
    private func ergaenzeWoerter(_ paket: [SceneEntry], language: String) -> Bool {
        var geaendert = false
        for szene in paket {
            guard let s = scenes.firstIndex(where: { $0.language == language && $0.starterID == szene.starterID }) else { continue }
            let schon = geliefert[language] ?? []
            let neue = szene.words.filter { wort in wort.starterID.map { !schon.contains($0) } ?? false }
            guard !neue.isEmpty else { continue }
            scenes[s].words += mitStand(neue, language: language)
            geliefert[language, default: []].formUnion(neue.compactMap(\.starterID))
            geaendert = true
        }
        return geaendert
    }

    /// Wer ein Wort schon lernt, behält seinen Stand, statt es noch einmal von vorn zu üben.
    private func mitStand(_ words: [WordCard], language: String) -> [WordCard] {
        let bekannt = self.words(language: language).filter { !$0.isNew }
        return words.map { wort -> WordCard in
            let schluessel = Eingabe.schluessel(wort)
            guard let zwilling = bekannt.first(where: { Eingabe.schluessel($0) == schluessel }) else { return wort }
            return Self.uebernimm(zwilling, in: wort)
        }
    }

    /// Der Hauptbereich ist (wieder) offen: Nach dem Löschen darf ein neues Startpaket kommen.
    func hauptbereichOffen() { geloescht = false }

    /// Eine neue Szene aus einem Foto speichern. Gibt die Szene zurück.
    /// Wer ein Wort schon lernt, behält seinen Stand, statt es noch einmal von vorn zu üben.
    @discardableResult
    func addScene(title: String, language: String, words: [WordCard], image: UIImage?, zeilen: [TextLine] = [],
                  frei: [[Double]]? = nil, now: Date = CoreClock.now) -> SceneEntry {
        var photoName: String?
        var offen: Data?
        if let image, let data = Self.jpeg(image) {
            photoName = schreibeFoto(data)
            if photoName == nil { offen = data }
        }
        let scene = SceneEntry(title: title.trimmingCharacters(in: .whitespacesAndNewlines), language: language, date: now,
                               photoFile: photoName, symbol: "camera", words: mitStand(words, language: language),
                               zeilen: zeilen.isEmpty ? nil : zeilen, frei: frei)
        scenes.append(scene)
        save()
        // Erst nach dem Sichern melden: Das geglückte Sichern der Wörter nähme die Meldung sonst gleich wieder weg.
        if let offen {
            offeneFotos[scene.id] = offen
            speicherfehler = true
        }
        return scene
    }

    func renameScene(_ id: UUID, title: String) {
        guard let index = scenes.firstIndex(where: { $0.id == id }) else { return }
        scenes[index].title = title.trimmingCharacters(in: .whitespacesAndNewlines)
        save()
    }

    /// Szene für die Reise vormerken oder ausnehmen (Schalter „Für die Reise“).
    func setTrip(_ id: UUID, _ trip: Bool) {
        guard let index = scenes.firstIndex(where: { $0.id == id }) else { return }
        scenes[index].trip = trip
        save()
    }

    /// Anlass einer Szene festlegen (Gliederung im Startpaket); `nil` = wieder automatisch ermitteln.
    func setAnlass(_ id: UUID, _ anlass: String?) {
        guard let index = scenes.firstIndex(where: { $0.id == id }) else { return }
        scenes[index].anlass = anlass
        save()
    }

    /// Vorschlag bestätigen („Stimmt so“): gilt als geprüft und darf ab jetzt in die Wiederholung.
    func bestaetige(_ wordID: UUID) {
        guard let (s, w) = stelle(wordID) else { return }
        let wort = scenes[s].words[w]
        scenes[s].words[w].needsReview = false
        scenes[s].words[w].confirmed = true
        scenes[s].words[w].gender = Artikelpruefung.bereinigt(wort.gender, artikel: wort.article, lemma: wort.lemma, mehrzahl: wort.plural, sprache: wort.language)
        save()
    }

    /// Erklärsprache gewechselt (oder beim Start abweichend): Übersetzungen des Startpakets neu setzen, Lernstand bleibt.
    /// Wörter, die der Nutzer selbst geändert hat, bleiben, wie sie sind.
    func uebersetzeStartpaket(native: (String) -> String) {
        guard gelesen, scenes.contains(where: \.isStarter), let pack = Startpaket.laden() else { return }
        var geaendert = false
        for sprache in Set(scenes.filter(\.isStarter).map(\.language)) {
            var neu: [String: WordCard] = [:]
            for scene in pack.szenen(lernsprache: sprache, muttersprache: native(sprache), now: CoreClock.now) {
                for word in scene.words {
                    if let id = word.starterID { neu[id] = word }
                }
            }
            for s in scenes.indices where scenes[s].language == sprache && scenes[s].isStarter {
                for w in scenes[s].words.indices {
                    let alt = scenes[s].words[w]
                    guard alt.confirmed != true, let id = alt.starterID, let frisch = neu[id] else { continue }
                    guard alt.translation != frisch.translation || alt.exampleTranslation != frisch.exampleTranslation
                        || alt.gender != frisch.gender else { continue }
                    scenes[s].words[w].translation = frisch.translation
                    scenes[s].words[w].gender = frisch.gender
                    scenes[s].words[w].exampleTranslation = frisch.exampleTranslation
                    geaendert = true
                }
            }
        }
        if geaendert { save() }
    }

    func deleteScene(_ id: UUID) {
        guard let index = scenes.firstIndex(where: { $0.id == id }) else { return }
        let foto = scenes[index].photoFile
        scenes.remove(at: index)
        offeneFotos[id] = nil
        // Das Foto geht erst, wenn die Szene wirklich weg ist: Sonst käme sie beim nächsten Öffnen ohne Foto zurück.
        if let foto { alteFotos.insert(foto) }
        save()
    }

    /// Nach geglücktem Sichern. Gehört ein Foto doch wieder zu einer Szene, bleibt es.
    private func raeumeFotos() {
        guard !alteFotos.isEmpty else { return }
        let gebraucht = Set(scenes.compactMap(\.photoFile))
        for foto in alteFotos.subtracting(gebraucht) {
            try? FileManager.default.removeItem(at: photoFolder.appendingPathComponent(foto))
            bilder.removeObject(forKey: foto as NSString)
        }
        alteFotos = []
    }

    /// Wort ändern (z. B. nach „bitte prüfen“). Steht dasselbe Wort in mehreren Fotos, gilt eine Korrektur für alle.
    func update(_ word: WordCard) {
        guard let (s, w) = stelle(word.id) else { return }
        let vorher = scenes[s].words[w]
        let andere = kopien(von: word.id).filter { $0 != word.id }
        scenes[s].words[w] = word
        let gleich = vorher.lemma == word.lemma && vorher.article == word.article && vorher.plural == word.plural
            && vorher.gender == word.gender && vorher.translation == word.translation
        if !gleich {
            for id in andere {
                guard let (a, b) = stelle(id) else { continue }
                let alt = scenes[a].words[b]
                var neu = alt
                neu.lemma = word.lemma
                neu.article = word.article
                neu.translation = word.translation
                neu = neu.berichtigt(aus: alt)
                neu.plural = word.plural
                neu.gender = word.gender
                if word.confirmed == true {
                    neu.confirmed = true
                    neu.needsReview = false
                }
                scenes[a].words[b] = neu
            }
        }
        save()
    }

    /// Dasselbe Wort in allen Fotos, das genannte mit dabei.
    func kopien(von id: UUID) -> [UUID] {
        guard let (s, w) = stelle(id) else { return [] }
        let schluessel = Eingabe.schluessel(scenes[s].words[w])
        return words(language: scenes[s].words[w].language).filter { Eingabe.schluessel($0) == schluessel }.map(\.id)
    }

    /// Wort löschen, auf Wunsch in allen Fotos: Sonst stünde die Kopie sofort wieder an derselben Stelle der Liste.
    func deleteWord(_ id: UUID, ueberall: Bool) {
        let weg = Set(ueberall ? kopien(von: id) : [id])
        for s in scenes.indices {
            scenes[s].words.removeAll { weg.contains($0.id) }
        }
        save()
    }

    /// Wort mit seinem Platz, damit „Rückgängig“ es genau dorthin zurücklegt.
    struct GeloeschtesWort: Equatable {
        let szene: UUID
        let stelle: Int
        let wort: WordCard
    }

    /// Ein Wort nur aus diesem Foto löschen (Wischen): ohne Rückfrage, dafür zurückzuholen.
    func loescheMitRueckweg(_ id: UUID) -> GeloeschtesWort? {
        guard let (s, w) = stelle(id) else { return nil }
        let weg = GeloeschtesWort(szene: scenes[s].id, stelle: w, wort: scenes[s].words[w])
        scenes[s].words.remove(at: w)
        save()
        return weg
    }

    func holeZurueck(_ weg: GeloeschtesWort) {
        guard let s = scenes.firstIndex(where: { $0.id == weg.szene }), stelle(weg.wort.id) == nil else { return }
        scenes[s].words.insert(weg.wort, at: min(weg.stelle, scenes[s].words.count))
        save()
    }

    /// Antwort in der Runde in den Plan übernehmen. Steht dasselbe Wort in mehreren Szenen, gilt der Stand für alle.
    func answer(_ id: UUID, correct: Bool, now: Date = CoreClock.now) {
        guard let (s, w) = stelle(id) else { return }
        let word = scenes[s].words[w]
        let neu = correct ? Wiederholung.richtig(word, now: now) : Wiederholung.falsch(word, now: now)
        let schluessel = Eingabe.schluessel(word)
        for a in scenes.indices where scenes[a].language == word.language {
            for b in scenes[a].words.indices where Eingabe.schluessel(scenes[a].words[b]) == schluessel {
                scenes[a].words[b] = Self.uebernimm(neu, in: scenes[a].words[b])
            }
        }
        for stelle in angefangen.indices where angefangen[stelle].offen.contains(id) {
            angefangen[stelle].offen.removeAll { $0 == id }
            angefangen[stelle].begonnen = true
        }
        save()
    }

    /// Tagesrunde beginnt: Ihre Wörter werden gemerkt, damit nach einem Abbruch nur der Rest fehlt.
    func beginneRunde(_ woerter: [UUID], language: String, now: Date = CoreClock.now, calendar: Calendar = TextLanguage.calendar) {
        let begonnen = !offeneWoerter(language: language, now: now, calendar: calendar).isEmpty
        angefangen.removeAll { $0.sprache == language }
        angefangen.append(AngefangeneRunde(tag: Kalendertag.text(now, calendar: calendar), sprache: language, offen: woerter, begonnen: begonnen))
        save()
    }

    /// Was in der heute abgebrochenen Runde noch offen ist. Leer, solange kein Wort beantwortet ist: Dann gilt die normale Auswahl.
    func offeneWoerter(language: String, now: Date = CoreClock.now, calendar: Calendar = TextLanguage.calendar) -> [UUID] {
        let heute = Kalendertag.text(now, calendar: calendar)
        return angefangen.first { $0.sprache == language && $0.tag == heute && $0.begonnen }?.offen ?? []
    }

    /// Runde abgeschlossen. `now` ist der Beginn der Runde: Wer um 23:58 anfängt, hat für diesen Tag geübt.
    func finishRound(language: String = "", now: Date = CoreClock.now, calendar: Calendar = TextLanguage.calendar) {
        rundenTage.append(Kalendertag.text(now, calendar: calendar))
        rundenSprachen.append(language)
        angefangen.removeAll { $0.sprache == language }
        save()
    }

    /// Runden an diesem Tag: mit `language` nur in dieser Lernsprache, sonst alle (Erinnerung). Die Serie zählt immer alle.
    func roundsToday(language: String? = nil, now: Date = CoreClock.now, calendar: Calendar = TextLanguage.calendar) -> Int {
        let heute = Kalendertag.text(now, calendar: calendar)
        return zip(rundenTage, rundenSprachen).filter { tag, sprache in
            tag == heute && (language == nil || sprache.isEmpty || sprache == language)
        }.count
    }

    /// Heute in Zahlen: dieselbe Rechnung für „Heute“, „Fotos“, „Wörter“, die Runde und ihren Abschluss.
    func stand(language: String, minuten: Int, now: Date? = nil) -> Tagesstand {
        let zeit = now ?? jetzt
        return Tagesstand.berechne(szenen: sceneList(language: language), now: zeit, gemacht: roundsToday(language: language, now: zeit),
                                   ziel: Tagesziel.runden(minuten: minuten), reise: Reise.datum(),
                                   angefangen: offeneWoerter(language: language, now: zeit))
    }

    func streak(now: Date = CoreClock.now) -> Int {
        Serie.laenge(runden: rounds, heute: now)
    }

    /// Alles löschen: Szenen, Lernstand, Fotos und beiseitegelegte Dateien.
    func deleteAll() {
        scenes = []
        rundenTage = []
        rundenSprachen = []
        angefangen = []
        geliefert = [:]
        offeneFotos = [:]
        alteFotos = []
        ungesichert = false
        bilder.removeAllObjects()
        let inhalt = (try? FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil)) ?? []
        for datei in inhalt { try? FileManager.default.removeItem(at: datei) }
        gelesen = true
        geloescht = true
        beschaedigt = false
        speicherfehler = false
        // Ließ sich die Datei nicht entfernen, wird sie wenigstens geleert.
        if FileManager.default.fileExists(atPath: file.path) { save() }
        // Fotos oder Sicherungen liegen noch da: Das sagt die App.
        let rest = (try? FileManager.default.contentsOfDirectory(atPath: folder.path)) ?? []
        if rest.contains(where: { $0 != file.lastPathComponent }) { speicherfehler = true }
    }

    /// Nur für Bildschirmfotos: Tage mit Runde nachtragen.
    func seedRounds(_ dates: [Date]) {
        rundenTage = dates.map { Kalendertag.text($0) }
        rundenSprachen = rundenTage.map { _ in "" }
        angefangen = []
        save()
    }

    /// Nur für Bildschirmfotos: Das Startpaket gilt wieder als ungeübt.
    func vergissStartpaketStand() {
        for s in scenes.indices where scenes[s].isStarter {
            for w in scenes[s].words.indices {
                scenes[s].words[w].box = 0
                scenes[s].words[w].due = Date(timeIntervalSince1970: 0)
                scenes[s].words[w].dueDay = nil
                scenes[s].words[w].lastSeen = nil
                scenes[s].words[w].correct = 0
                scenes[s].words[w].wrong = 0
            }
        }
        save()
    }

    func hinweisGelesen() {
        speicherfehler = false
        beschaedigt = false
    }

    private func stelle(_ wordID: UUID) -> (Int, Int)? {
        for s in scenes.indices {
            if let w = scenes[s].words.firstIndex(where: { $0.id == wordID }) { return (s, w) }
        }
        return nil
    }

    /// Lernstand von einem Wort auf dasselbe Wort in einer anderen Szene übertragen.
    private static func uebernimm(_ quelle: WordCard, in ziel: WordCard) -> WordCard {
        var ziel = ziel
        ziel.box = quelle.box
        ziel.due = quelle.due
        ziel.dueDay = quelle.dueDay
        ziel.lastSeen = quelle.lastSeen
        ziel.correct = quelle.correct
        ziel.wrong = quelle.wrong
        return ziel
    }

    // MARK: Datei

    private func load() {
        guard FileManager.default.fileExists(atPath: file.path) else {
            gelesen = true
            return
        }
        // Nicht lesbar (z. B. iPhone nach dem Neustart noch nie entsperrt): nichts überschreiben, später erneut versuchen.
        guard let data = try? Data(contentsOf: file) else { return }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        gelesen = true
        guard let stored = try? decoder.decode(Ablage.self, from: data) else {
            // Beschädigt: beiseitelegen statt überschreiben.
            let sicherung = folder.appendingPathComponent("wortfang-beschaedigt-\(Int(Date().timeIntervalSince1970)).json")
            do {
                try FileManager.default.moveItem(at: file, to: sicherung)
                beschaedigt = true
            } catch {
                // Geht das nicht, wird die Datei auch nicht überschrieben.
                gelesen = false
            }
            return
        }
        scenes = stored.scenes
        rundenTage = stored.rundenTage ?? (stored.rounds ?? []).map { Kalendertag.text($0) }
        if let sprachen = stored.rundenSprachen, sprachen.count == rundenTage.count {
            rundenSprachen = sprachen
        } else {
            rundenSprachen = rundenTage.map { Self.geuebteSprache(am: $0, scenes) }
        }
        angefangen = stored.angefangen ?? []
        geliefert = (stored.geliefert ?? [:]).mapValues { Set($0) }
        verankere()
    }

    /// Lernsprache einer Runde aus einer älteren Fassung: die einzige, in der an diesem Tag geübt wurde; sonst unbekannt.
    private static func geuebteSprache(am tag: String, _ scenes: [SceneEntry]) -> String {
        let sprachen = Set(scenes.flatMap(\.words).filter { $0.lastSeen.map { Kalendertag.text($0) } == tag }.map(\.language))
        return sprachen.count == 1 ? sprachen.first ?? "" : ""
    }

    private func save() {
        guard gelesen else {
            // Die Datei ist noch gesperrt: nicht überschreiben, aber auch nicht so tun, als wäre es gesichert.
            speicherfehler = true
            return
        }
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        do {
            let data = try encoder.encode(Ablage(scenes: scenes, rounds: nil, rundenTage: rundenTage, rundenSprachen: rundenSprachen,
                                                       angefangen: angefangen.isEmpty ? nil : angefangen,
                                                       geliefert: geliefert.isEmpty ? nil : geliefert.mapValues { $0.sorted() }))
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            try data.write(to: file, options: [.atomic, .completeFileProtectionUntilFirstUserAuthentication])
            ungesichert = false
            if speicherfehler { speicherfehler = false }
            raeumeFotos()
        } catch {
            ungesichert = true
            speicherfehler = true
        }
    }

    /// Foto verkleinert (lange Seite 1600 Pixel) als JPEG.
    static func jpeg(_ image: UIImage) -> Data? {
        let maxSide: CGFloat = 1600
        let size = image.size
        let scale = min(1, maxSide / max(size.width, size.height, 1))
        let target = CGSize(width: size.width * scale, height: size.height * scale)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let small = UIGraphicsImageRenderer(size: target, format: format).image { _ in
            image.draw(in: CGRect(origin: .zero, size: target))
        }
        return small.jpegData(compressionQuality: 0.8)
    }
}
