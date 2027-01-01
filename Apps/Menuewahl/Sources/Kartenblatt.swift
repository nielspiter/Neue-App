import Foundation
import PhotoCore

/// Inhalt der weißen Karte auf „Am Tisch“ (neue Gestaltung): die zuletzt gelesene Speisekarte mit dem Gericht, das am besten passte,
/// oder vor der ersten Karte ein Beispiel. Reine Rechnung (getestet).
struct Kartenblatt {
    /// Tag des Besuchs; `nil` = Beispiel.
    let datum: Date?
    let ort: String
    let gericht: TopDish
    /// Widerspruch zu den heutigen Angaben; dann steht weder Lob noch „passte am besten“ da.
    let einwand: String?
    /// Angaben für dieses Gericht: Danach richtet sich die Nachfrage.
    let person: DinerProfile
    let bild: Beispielbild?
    /// Alle gelesenen Gerichte in der Reihenfolge der Karte.
    let namen: [String]
    /// Platz des Gerichts in `namen`.
    let stelle: Int

    private init(datum: Date?, ort: String, gericht: TopDish, einwand: String?, person: DinerProfile, bild: Beispielbild?, gelesen: [String]) {
        self.datum = datum
        self.ort = ort
        self.gericht = gericht
        self.einwand = einwand
        self.person = person
        self.bild = bild
        let gesucht: Set<String> = [gericht.dish.lowercased(), gericht.originalName.lowercased()]
        if let index = gelesen.firstIndex(where: { gesucht.contains($0.lowercased()) }) {
            namen = gelesen
            stelle = index
        } else {
            let index: Int = min(2, gelesen.count)
            var liste = gelesen
            liste.insert(gericht.printedName, at: index)
            namen = liste
            stelle = index
        }
    }

    var istBeispiel: Bool { datum == nil }

    /// Höchstens zwei Zeilen, der Umbruch steht im Text. Mit Verlauf klar in der Vergangenheit, damit es nicht wie ein neues Ergebnis klingt.
    var titel: String {
        if istBeispiel { return T("table.example.title") }
        if namen.count == 1 { return T("table.last.one") }
        return einwand == nil ? T("table.last.best", namen.count) : T("table.last.read", namen.count)
    }

    /// Was vor dem Bestellen zu tun ist. Steht vor dem Urteil und fehlt nie, solange etwas offen ist.
    var nachfrage: String? {
        if let einwand { return einwand }
        if let angebot = person.moeglich, !person.fragtAmKnopf { return T("result.card.possible", angebot.short).uppercasedFirst }
        return person.mustAsk ? T("table.ask", person.allergyText) : nil
    }

    /// Das Urteil zum Ziel. Ist etwas zu fragen, nennt es ausdrücklich das Ziel: Es sagt nichts über die Allergie.
    var urteil: String? {
        guard einwand == nil else { return nil }
        guard nachfrage != nil, gericht.fitScore >= MenuInsights.goodFit else { return MenuInsights.fitWord(gericht.fitScore) }
        return T("table.fit.goal")
    }

    /// „Laut Karte vegan“, wenn die Karte es selbst sagt und deshalb niemand fragen muss.
    var angabe: String? {
        guard einwand == nil, !person.mustAsk, let angabe = person.lautKarte else { return nil }
        return T("result.card.says", angabe.short).uppercasedFirst
    }

    /// Ein Haken nur, wenn es gut passt und nichts zu fragen ist.
    var zeigtHaken: Bool { nachfrage == nil && gericht.fitScore >= MenuInsights.goodFit }

    var name: String { gericht.buttonName ?? gericht.dish }
    var original: String? { gericht.showsOriginal && gericht.originalName != name ? gericht.originalName : nil }

    // MARK: Nachbarn auf der Karte

    struct Nachbarn: Equatable {
        let vorher: [String]
        let nachher: [String]
        let weitere: Int
    }

    func nachbarn(_ zeilen: Int) -> Nachbarn { Self.nachbarn(namen, stelle: stelle, zeilen: zeilen) }

    /// Die Gerichte um die gewählte Stelle. „und 1 weitere“ gibt es nicht: Dann steht das eine Gericht selbst da.
    static func nachbarn(_ namen: [String], stelle: Int, zeilen: Int) -> Nachbarn {
        guard namen.indices.contains(stelle) else { return Nachbarn(vorher: [], nachher: [], weitere: 0) }
        let dahinter: Int = namen.count - 1 - stelle
        var davor: Int = min((zeilen + 1) / 2, stelle)
        let danach: Int = min(zeilen - davor, dahinter)
        davor = min(stelle, zeilen - danach)
        let weitere: Int = namen.count - 1 - davor - danach
        if weitere == 1 { return nachbarn(namen, stelle: stelle, zeilen: zeilen + 1) }
        let vorher: [String] = Array(namen[(stelle - davor)..<stelle])
        let nachher: [String] = Array(namen[(stelle + 1)..<(stelle + 1 + danach)])
        return Nachbarn(vorher: vorher, nachher: nachher, weitere: weitere)
    }

    // MARK: Woher der Inhalt kommt

    /// Der letzte Besuch mit lesbarer Karte. Gezeigt wird der beste Vorschlag, der auch zu den heutigen Angaben passt.
    static func zuletzt(_ visit: Visit, _ analysis: MenuAnalysis, profile: DinerProfile) -> Kartenblatt? {
        let person: DinerProfile = visit.person(profile)
        guard let erstes = analysis.top.first else { return nil }
        let gericht: TopDish = analysis.top.first { analysis.objection(to: $0, profile: person) == nil } ?? erstes
        return Kartenblatt(datum: visit.date, ort: visit.displayName, gericht: gericht,
                           einwand: analysis.objection(to: gericht, profile: person),
                           person: analysis.person(person, fuer: gericht), bild: gericht.beispielbild(person),
                           gelesen: analysis.cleaned.dishesRead)
    }

    /// Beispiel vor der ersten Karte. Das Gericht passt zu den eigenen Angaben: kein Ei bei „vegan“, nichts aus „Mag ich nicht“.
    static func beispiel(_ profile: DinerProfile) -> Kartenblatt? {
        guard let data = DemoMenu.data, let demo = try? JSONDecoder().decode(MenuAnalysis.self, from: data).cleaned else { return nil }
        var gerichte: [TopDish] = demo.top
        // Wer mehr Eiweiß will, sieht zuerst das Gericht mit viel Eiweiß.
        if profile.goal == .muscle { gerichte = gerichte.filter { $0.protein == "high" } + gerichte.filter { $0.protein != "high" } }
        gerichte += [pflanzlich(4, T("example.chickpeas"), "Ceci al pomodoro"), pflanzlich(5, T("example.vegetables"), "Verdure grigliate")]
        let passend: [TopDish] = gerichte.filter { demo.objection(to: $0, profile: profile) == nil }
        guard let gericht = passend.first(where: { beispielbild($0, profile) != nil }) ?? passend.first ?? gerichte.last else { return nil }
        return Kartenblatt(datum: nil, ort: demo.restaurant.name, gericht: gericht, einwand: nil,
                           person: demo.person(profile, fuer: gericht), bild: beispielbild(gericht, profile), gelesen: demo.dishesRead)
    }

    private static func pflanzlich(_ rang: Int, _ name: String, _ original: String) -> TopDish {
        TopDish(rank: rang, dish: name, originalName: original, price: 0, fitScore: 84, why: "", tags: [], kcalLow: 0, kcalHigh: 0,
                protein: "medium", orderTips: [], orderPhrase: "", orderPhraseTranslation: "", watchOut: [])
    }

    /// Die Kichererbsen mit Tomaten und Reis sind auf dem Bild „curry“ zu sehen; im Namen steht das Wort nicht.
    private static func beispielbild(_ gericht: TopDish, _ profile: DinerProfile) -> Beispielbild? {
        if let bild = gericht.beispielbild(profile) { return bild }
        guard gericht.originalName == "Ceci al pomodoro" else { return nil }
        return Dislikes.found(profile.dislikes, in: [Beispielbild.curry.zutaten]).isEmpty ? .curry : nil
    }
}
