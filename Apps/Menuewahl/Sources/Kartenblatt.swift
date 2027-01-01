import Foundation
import PhotoCore

/// Inhalt der weißen Karte auf „Am Tisch“ (neue Gestaltung): der letzte Besuch mit dem gewählten Gericht, ohne Wahl mit dem besten Vorschlag,
/// oder vor der ersten Karte ein Beispiel. Reine Rechnung (getestet).
struct Kartenblatt {
    /// Tag des Besuchs; `nil` = Beispiel.
    let datum: Date?
    let ort: String
    let gericht: TopDish
    /// Der Gast hat dieses Gericht gewählt; sonst ist es der Vorschlag der App.
    let gewaehlt: Bool
    /// Widerspruch zu den heutigen Angaben; dann steht kein Lob da.
    let einwand: String?
    /// Angaben für dieses Gericht: Danach richtet sich die Nachfrage.
    let person: DinerProfile
    let bild: Beispielbild?

    var istBeispiel: Bool { datum == nil }

    /// Was vor dem Bestellen zu tun ist. Steht an Stelle eines Lobs und fehlt nie, solange etwas offen ist.
    var nachfrage: String? {
        if let einwand { return einwand }
        if let angebot = person.moeglich, !person.fragtAmKnopf { return T("result.card.possible", angebot.short).uppercasedFirst }
        return person.mustAsk ? T("table.ask", person.allergyText) : nil
    }

    /// Das Urteil zum Ziel. Ist etwas zu fragen, steht kein Lob daneben; ein mäßiges Urteil („Geht so“) bleibt stehen.
    var urteil: String? {
        guard einwand == nil else { return nil }
        if nachfrage != nil && gericht.fitScore >= MenuInsights.goodFit { return nil }
        return MenuInsights.fitWord(gericht.fitScore)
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

    // MARK: Woher der Inhalt kommt

    /// Der letzte Besuch mit lesbarer Karte. Gezeigt wird das gewählte Gericht; ohne Wahl der beste Vorschlag, der auch zu den
    /// heutigen Angaben passt.
    static func zuletzt(_ visit: Visit, _ analysis: MenuAnalysis, profile: DinerProfile) -> Kartenblatt? {
        let person: DinerProfile = visit.person(profile)
        guard let erstes = analysis.top.first else { return nil }
        let wahl: TopDish? = visit.chosenRank.flatMap { rang in analysis.top.first { $0.rank == rang } }
        let gericht: TopDish = wahl ?? analysis.top.first { analysis.objection(to: $0, profile: person) == nil } ?? erstes
        return Kartenblatt(datum: visit.date, ort: visit.displayName, gericht: gericht, gewaehlt: wahl != nil,
                           einwand: analysis.objection(to: gericht, profile: person),
                           person: analysis.person(person, fuer: gericht), bild: gericht.beispielbild(person))
    }

    /// Der Besuch vor dem gezeigten; `visits` beginnt mit dem neuesten.
    static func davor(_ visits: [Visit], gezeigt: Visit) -> Visit? {
        guard let stelle = visits.firstIndex(where: { $0 === gezeigt }) else { return nil }
        let naechste: Int = stelle + 1
        return naechste < visits.count ? visits[naechste] : nil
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
        return Kartenblatt(datum: nil, ort: demo.restaurant.name, gericht: gericht, gewaehlt: false, einwand: nil,
                           person: demo.person(profile, fuer: gericht), bild: beispielbild(gericht, profile))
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
