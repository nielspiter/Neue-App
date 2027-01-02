import Foundation
import PhotoCore

/// Was „Am Tisch“ über einen Besuch sagt (neue Gestaltung): auf dem Schild, in größter Schrift als Zeile. Reine Rechnung (getestet).
struct Besuchseintrag: Identifiable {
    let visit: Visit
    let ort: String
    /// Das gewählte Gericht, ohne Wahl „Vorschlag der App: …“.
    let gericht: String
    /// Was auf dem Teller steht, wenn es kein passendes Bild gibt.
    let tellerwort: String
    /// „Erst fragen: Nüsse“ oder der Widerspruch zu den heutigen Angaben. Dann steht kein Lob da.
    let nachfrage: String?
    let urteil: String?
    let zeigtHaken: Bool
    let bild: Beispielbild?
    /// Gericht, das beim Öffnen vorgewählt ist.
    let rang: Int

    var id: ObjectIdentifier { ObjectIdentifier(visit) }

    init(_ visit: Visit, profile: DinerProfile) {
        self.visit = visit
        ort = visit.displayName
        let person: DinerProfile = visit.person(profile)
        var blatt: Kartenblatt?
        if let analysis = visit.analysis, analysis.isUsable { blatt = Kartenblatt.besuch(visit, analysis, profile: profile) }
        if let blatt, blatt.gewaehlt || visit.chosenRank == nil {
            gericht = blatt.gewaehlt ? blatt.name : blatt.rolle + ": " + blatt.name
            tellerwort = blatt.name
            nachfrage = blatt.nachfrage
            urteil = blatt.urteil
            zeigtHaken = blatt.zeigtHaken
            bild = blatt.bild
            rang = blatt.gericht.rank
        } else {
            // Selbst eingetragen oder die Karte ist nicht mehr lesbar: Über das Gericht weiß die App nichts, gefragt wird trotzdem.
            gericht = visit.chosenRank == nil ? T("visit.notChosen") : visit.plateName
            tellerwort = gericht
            nachfrage = person.mustAsk ? T("table.ask", person.allergyText) : nil
            urteil = nil
            zeigtHaken = false
            bild = visit.beispielbild(person)
            rang = 1
        }
    }

    func vorgelesen(tag: String) -> String {
        [ort, tag, gericht, nachfrage, urteil].compactMap { $0 }.joined(separator: ". ")
    }
}

/// „So möchtest du essen“: Allergien zuerst, dann alles Übrige und das Ziel. Nichts davon fällt weg (getestet).
struct Esswunsch: Equatable {
    /// „Ohne Nüsse, Kiwi“; ohne Allergie die Ernährung, sonst das Ziel.
    let zuerst: String
    /// Jede Angabe einzeln; getrennt wird nur zwischen ihnen.
    let danach: [String]

    init(_ profile: DinerProfile) {
        var teile: [String] = []
        if !profile.allergies.isEmpty || !profile.otherAllergies.isEmpty {
            teile.append(T("profile.without", Restriction.list(profile.allergies, and: profile.otherAllergies)))
        }
        teile += profile.restrictions.filter { !$0.isAllergy }.map { DinerProfile(goal: profile.goal, restrictions: [$0]).restrictionText }
        if !profile.dislikes.isEmpty { teile.append(T("profile.rather", profile.dislikes.joined(separator: ", "))) }
        teile.append(profile.goal.title)
        zuerst = teile[0].uppercasedFirst
        danach = teile.dropFirst().map(\.uppercasedFirst)
    }

    /// Angaben, die länger sind, dürfen auch in sich umbrechen: Sonst passten sie bei großer Schrift nicht in die Zeile.
    static let gebunden = 26

    /// Alle Angaben als ruhige Zeile mit „ · “. Umgebrochen wird nur nach einem Punkt, nie mitten in einer Angabe.
    static func zeile(_ angaben: [String]) -> String {
        angaben.map { $0.count > gebunden ? $0 : $0.replacingOccurrences(of: " ", with: "\u{00A0}") }.joined(separator: "\u{00A0}· ")
    }
}
