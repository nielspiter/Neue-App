import SwiftUI
import UIKit
import PhotoCore

/// Wie ein Schild im Foto aussieht.
enum SchildZustand: Equatable {
    /// Fehlt heute: rotes, leeres Schild.
    case leer
    /// Fehlt heute, trägt aber kein Schild: nur ein roter Punkt (mehr als drei Lücken in einem Foto).
    case luecke
    /// Weißes Schild mit dem Wort.
    case wort
    /// Weißes Schild mit Fragezeichen: Die KI ist nicht sicher.
    case unsicher
    /// Nach diesem unsicheren Wort fragt die Seite gerade: dunkles Schild, damit klar ist, welches Ding gemeint ist.
    case frage
    /// Daneben: das richtige Wort, weiß wie jedes andere. Rot bleibt allein der offenen Lücke.
    case falsch
    /// Weißes Schild mit grünem Haken.
    case richtig
    /// Nur ein weißer Punkt (kein Platz oder größte Schrift).
    case punkt
    /// Sitzt: Das Schild ist abgefallen, ein Ring bleibt.
    case sitzt

    /// Ding, nach dem gerade gefragt wird: Kein Schild darf es verdecken.
    var gefragt: Bool { rot || self == .falsch || self == .richtig || self == .unsicher || self == .frage }
    /// Rot heißt nur: Hier fehlt ein Wort.
    var rot: Bool { self == .leer || self == .luecke }
}

/// Ein Wort an seinem Ding im Foto.
struct Schild: Identifiable, Equatable {
    let id: UUID
    let text: String
    /// Mitte und Größe des Dings, Anteile 0…1.
    let lage: CGPoint
    let umfang: CGSize
    var zustand: SchildZustand

    /// Fläche des Dings im Foto, Anteile 0…1.
    var feld: CGRect { CGRect(x: lage.x - umfang.width / 2, y: lage.y - umfang.height / 2, width: umfang.width, height: umfang.height) }

    /// Schilder einer Szene; Wörter ohne Ding im Bild bekommen keines.
    static func aus(_ words: [WordCard], zustand: (WordCard) -> SchildZustand) -> [Schild] {
        words.compactMap { word in
            word.lage.map { Schild(id: word.id, text: word.display.gesetzt, lage: $0, umfang: word.umfang, zustand: zustand(word)) }
        }
    }

    /// Höchstens so viele rote Schilder in einem Foto; die übrigen Lücken bleiben rote Punkte an ihrem Ding.
    static let hoechstensRot = 3

    static func begrenzt(_ schilder: [Schild], rot hoechstens: Int = hoechstensRot) -> [Schild] {
        let bleiben = verteilt(schilder.filter { $0.zustand == .leer }, hoechstens)
        return schilder.map { schild in
            guard schild.zustand == .leer, !bleiben.contains(schild.id) else { return schild }
            var punkt = schild
            punkt.zustand = .luecke
            return punkt
        }
    }

    /// Große, weit auseinander liegende Dinge: erst das größte, dann immer das, was groß und weit weg von den gewählten ist. So bleibt neben
    /// jedem Schild Platz, und keine Fäden kreuzen sich.
    private static func verteilt(_ schilder: [Schild], _ zahl: Int) -> Set<UUID> {
        guard schilder.count > zahl else { return Set(schilder.map(\.id)) }
        func groesse(_ schild: Schild) -> CGFloat { (schild.umfang.width * schild.umfang.height).squareRoot() }
        func weg(_ a: Schild, _ b: Schild) -> CGFloat { hypot(a.lage.x - b.lage.x, a.lage.y - b.lage.y) }
        var gewaehlt: [Schild] = []
        while gewaehlt.count < zahl {
            let uebrig = schilder.filter { schild in !gewaehlt.contains { $0.id == schild.id } }
            func wert(_ schild: Schild) -> CGFloat { groesse(schild) * (gewaehlt.map { weg($0, schild) }.min() ?? 1) }
            guard let naechstes = uebrig.max(by: { wert($0) < wert($1) }) else { break }
            gewaehlt.append(naechstes)
        }
        return Set(gewaehlt.map(\.id))
    }
}

/// Legt die Schilder neben ihr Ding: verdeckt nie ein gefragtes Ding, das eigene nur, wenn sonst nirgends Platz ist, keine gesperrte Fläche, kein anderes Schild und keinen Punkt.
/// Solange irgendwo Platz ist, liegt ein Schild auch auf keinem anderen benannten Ding (`tabu`): Sonst hinge die Lücke des Apfels an der Milch.
/// Kein Faden läuft hinter einem fremden Schild durch, sonst gehörte es scheinbar zu zwei Dingen. Ausnahme: Ein gefragtes Wort fände sonst gar
/// keinen Platz.
/// Zuletzt werden alle Schilder gemeinsam gesetzt (`gemeinsam`): Fäden kreuzen sich möglichst nicht und sind zusammen möglichst kurz.
enum Schilder {
    struct Ding {
        /// Punkt und Größe des Dings im Rahmen.
        let punkt: CGPoint
        let groesse: CGSize
        /// Größe des Schilds; `nil` = nur ein Punkt.
        let schild: CGSize?
        let gefragt: Bool
        /// Zur Not reicht der Punkt am Ding (geübtes Wort: der Haken steht dann dort).
        var entbehrlich = false
    }

    private struct Linie { let von: CGPoint; let nach: CGPoint }

    /// Fläche des Dings samt etwas Luft; sehr große Dinge höchstens 62 % des Rahmens, sonst bliebe kein Platz.
    static func schutz(_ ding: Ding, rahmen: CGSize, hoechstens: CGFloat = 0.62) -> CGRect {
        let b = min(ding.groesse.width, rahmen.width * hoechstens), h = min(ding.groesse.height, rahmen.height * hoechstens)
        let x0 = max(0, ding.punkt.x - b / 2) - 8, y0 = max(0, ding.punkt.y - h / 2) - 8
        let x1 = min(rahmen.width, ding.punkt.x + b / 2) + 8, y1 = min(rahmen.height, ding.punkt.y + h / 2) + 8
        return CGRect(x: x0, y: y0, width: max(x1 - x0, 0), height: max(y1 - y0, 0))
    }

    /// Was von einem Ding im Rahmen zu sehen ist, ohne Luft.
    static func sichtbar(_ ding: Ding, rahmen: CGSize) -> CGRect {
        let b = ding.groesse.width / 2, h = ding.groesse.height / 2
        let x0 = max(0, ding.punkt.x - b), y0 = max(0, ding.punkt.y - h)
        let x1 = min(rahmen.width, ding.punkt.x + b), y1 = min(rahmen.height, ding.punkt.y + h)
        return CGRect(x: x0, y: y0, width: max(x1 - x0, 0), height: max(y1 - y0, 0))
    }

    /// Flächen, die das Schild von Ding `i` nicht berühren darf: jedes andere benannte Ding. Ausgenommen ist, worauf das Ding
    /// selbst sitzt (das Halsband am Hund).
    static func tabu(_ i: Int, _ dinge: [Ding], andere: [CGRect], rahmen: CGSize) -> [CGRect] {
        let punkt = dinge[i].punkt
        var felder = andere
        for j in dinge.indices where j != i { felder.append(sichtbar(dinge[j], rahmen: rahmen)) }
        return felder.filter { !$0.contains(punkt) }
    }

    /// Anteil des Schilds, der auf dieser Fläche liegt.
    static func deckt(_ platz: CGRect, _ feld: CGRect) -> CGFloat {
        let b = min(platz.maxX, feld.maxX) - max(platz.minX, feld.minX), h = min(platz.maxY, feld.maxY) - max(platz.minY, feld.minY)
        guard b > 0, h > 0, platz.width > 0, platz.height > 0 else { return 0 }
        return b * h / (platz.width * platz.height)
    }

    /// Wo der Faden am Schild ansetzt.
    static func ansatz(_ punkt: CGPoint, _ platz: CGRect) -> CGPoint {
        let quer = max(platz.minX - punkt.x, punkt.x - platz.maxX)
        let hoch = max(platz.minY - punkt.y, punkt.y - platz.maxY)
        // Seitlich vom Schild: in der Mitte der Seite. Schräg darüber oder darunter: in der Mitte der Kante. Nie an einer Ecke.
        if quer > 0 && quer >= hoch { return CGPoint(x: punkt.x < platz.minX ? platz.minX : platz.maxX, y: platz.midY) }
        if quer > 0 { return CGPoint(x: platz.midX, y: punkt.y < platz.minY ? platz.minY : platz.maxY) }
        let rand = platz.width / 4
        return CGPoint(x: min(max(punkt.x, platz.minX + rand), platz.maxX - rand), y: min(max(punkt.y, platz.minY), platz.maxY))
    }

    /// Beinahe gerade: Der Faden weicht nur wenige Grad (unter 14) von der Waagerechten oder Senkrechten ab und sieht schief aus.
    static func schief(_ von: CGPoint, _ nach: CGPoint) -> Bool {
        let quer = abs(nach.x - von.x), hoch = abs(nach.y - von.y)
        let kurz = min(quer, hoch), lang = max(quer, hoch)
        return lang > 1 && kurz > 0.01 && kurz < lang * 0.25
    }

    /// Rückt ein Schild so, dass ein beinahe gerader Faden genau gerade läuft.
    static func begradigt(_ punkt: CGPoint, _ platz: CGRect) -> CGRect {
        let ende = ansatz(punkt, platz)
        guard schief(punkt, ende) else { return platz }
        let quer = punkt.x - ende.x, hoch = punkt.y - ende.y
        return abs(quer) < abs(hoch) ? platz.offsetBy(dx: quer, dy: 0) : platz.offsetBy(dx: 0, dy: hoch)
    }

    /// Wie weit ein Faden durch eine Fläche läuft (Gesicht, Gericht), in Punkten.
    private static func weg(_ linie: Linie, durch feld: CGRect) -> CGFloat {
        let quer = linie.nach.x - linie.von.x, hoch = linie.nach.y - linie.von.y
        var innen = 0
        for schritt in 1..<20 {
            let t = CGFloat(schritt) / 20
            if feld.contains(CGPoint(x: linie.von.x + quer * t, y: linie.von.y + hoch * t)) { innen += 1 }
        }
        return CGFloat(innen) / 20 * hypot(quer, hoch)
    }

    /// Zahl der Fäden, die hinter einem fremden Schild durchlaufen.
    static func hinterFremden(_ dinge: [Ding], _ plaetze: [CGRect?]) -> Int {
        var zahl = 0
        for i in dinge.indices {
            guard let platz = plaetze[i] else { continue }
            let ende = ansatz(dinge[i].punkt, platz)
            for j in dinge.indices where j != i {
                guard let fremd = plaetze[j] else { continue }
                if laeuft(von: dinge[i].punkt, nach: ende, durch: fremd) { zahl += 1 }
            }
        }
        return zahl
    }

    /// Läuft die Strecke durch das Innere der Fläche? Genau gerechnet, auch wenn sie nur eine Ecke schneidet.
    static func laeuft(von: CGPoint, nach: CGPoint, durch feld: CGRect) -> Bool {
        var beginn: CGFloat = 0
        var ende: CGFloat = 1
        let achsen: [(start: CGFloat, weg: CGFloat, min: CGFloat, max: CGFloat)] = [
            (von.x, nach.x - von.x, feld.minX, feld.maxX),
            (von.y, nach.y - von.y, feld.minY, feld.maxY)
        ]
        for achse in achsen {
            if achse.weg == 0 {
                if achse.start <= achse.min || achse.start >= achse.max { return false }
                continue
            }
            let a: CGFloat = (achse.min - achse.start) / achse.weg
            let b: CGFloat = (achse.max - achse.start) / achse.weg
            beginn = max(beginn, min(a, b))
            ende = min(ende, max(a, b))
        }
        return beginn < ende
    }

    /// Alle Reihenfolgen weniger Schilder.
    private static func reihenfolgen(_ liste: [Int]) -> [[Int]] {
        guard liste.count > 1 else { return [liste] }
        var alle: [[Int]] = []
        for (stelle, erstes) in liste.enumerated() {
            var rest = liste
            rest.remove(at: stelle)
            for folge in reihenfolgen(rest) { alle.append([erstes] + folge) }
        }
        return alle
    }

    /// Platz je Ding oder `nil` (nur Punkt). Mehrere Reihenfolgen werden probiert; die mit den kürzesten Fäden gewinnt.
    /// `andere`: benannte Dinge im Rahmen, die gerade kein Schild tragen (Milch neben dem gefragten Apfel).
    static func anordnen(_ dinge: [Ding], rahmen: CGSize, sperre: [CGRect] = [], andere: [CGRect] = [], notfalls: Bool = true) -> [CGRect?] {
        let mitSchild = dinge.indices.filter { dinge[$0].schild != nil }
        let reihenfolge = mitSchild.filter { dinge[$0].gefragt } + mitSchild.filter { !dinge[$0].gefragt }
        var bestes = versuch(dinge, rahmen: rahmen, sperre: sperre, andere: andere, notfalls: notfalls, reihenfolge: reihenfolge)
        for start in reihenfolge.indices.dropFirst() {
            let gedreht = Array(reihenfolge[start...] + reihenfolge[..<start])
            let neu = versuch(dinge, rahmen: rahmen, sperre: sperre, andere: andere, notfalls: notfalls, reihenfolge: gedreht)
            if neu.kosten < bestes.kosten - 0.01 { bestes = neu }
        }
        // Fehlt noch ein Schild oder läuft ein Faden hinter einem fremden durch: bei wenigen Schildern jede Reihenfolge.
        let fehlt = mitSchild.contains { bestes.plaetze[$0] == nil }
        if (3...4).contains(reihenfolge.count), fehlt || hinterFremden(dinge, bestes.plaetze) > 0 {
            for folge in reihenfolgen(reihenfolge) {
                let neu = versuch(dinge, rahmen: rahmen, sperre: sperre, andere: andere, notfalls: notfalls, reihenfolge: folge)
                if neu.kosten < bestes.kosten - 0.01 { bestes = neu }
            }
        }
        return gemeinsam(dinge, rahmen: rahmen, sperre: sperre, andere: andere, ausgang: bestes.plaetze)
    }

    /// Ein möglicher Platz mit dem, was er für sich allein kostet.
    private struct Wahl {
        let kosten: CGFloat
        let platz: CGRect
        let linie: Linie
    }

    /// Zahl der Fäden, die sich kreuzen.
    static func kreuzungen(_ dinge: [Ding], _ plaetze: [CGRect?]) -> Int {
        var linien: [Linie] = []
        for i in dinge.indices {
            guard let platz = plaetze[i] else { continue }
            linien.append(Linie(von: dinge[i].punkt, nach: ansatz(dinge[i].punkt, platz)))
        }
        var zahl = 0
        for i in linien.indices {
            for j in linien.indices where j > i && kreuzt(linien[i], linien[j]) { zahl += 1 }
        }
        return zahl
    }

    /// Setzt alle Schilder auf einmal statt nacheinander: Beim Nacheinander nimmt ein Schild leicht den Platz weg, den das nächste braucht, und
    /// dessen Faden läuft dann lang und quer durchs Bild. Bleibt beim `ausgang`, wenn nichts Besseres zu finden ist.
    private static func gemeinsam(_ dinge: [Ding], rahmen: CGSize, sperre: [CGRect], andere: [CGRect], ausgang: [CGRect?]) -> [CGRect?] {
        let mitSchild = dinge.indices.filter { dinge[$0].schild != nil }
        guard mitSchild.count > 1 else { return ausgang }
        var auswahl: [[Wahl]] = []
        for i in mitSchild {
            let liste = plaetzeAmDing(i, dinge, rahmen: rahmen, sperre: sperre, andere: andere)
            if liste.isEmpty { return ausgang }
            auswahl.append(liste)
        }
        // Was die übrigen Schilder mindestens noch kosten.
        var rest: [CGFloat] = Array(repeating: 0, count: auswahl.count + 1)
        for stelle in auswahl.indices.reversed() { rest[stelle] = rest[stelle + 1] + auswahl[stelle][0].kosten }
        var bestes: [Wahl] = []
        var grenze = gesamt(dinge, ausgang, mitSchild, rahmen: rahmen, sperre: sperre, andere: andere)
        // Begrenzt, damit die Seite auch mit vielen Schildern sofort steht.
        var schritte = 0
        func suche(_ gewaehlt: [Wahl], _ bisher: CGFloat) {
            let stelle = gewaehlt.count
            if stelle == auswahl.count {
                bestes = gewaehlt
                grenze = bisher
                return
            }
            for wahl in auswahl[stelle] {
                if schritte >= 3000 { return }
                schritte += 1
                var summe: CGFloat = bisher + wahl.kosten
                // Sortiert: Alles Weitere kostet noch mehr.
                if summe + rest[stelle + 1] >= grenze - 0.01 { return }
                var passt = true
                for andereWahl in gewaehlt {
                    guard let dazu = zusammen(andereWahl, wahl) else {
                        passt = false
                        break
                    }
                    summe += dazu
                }
                if passt && summe + rest[stelle + 1] < grenze - 0.01 { suche(gewaehlt + [wahl], summe) }
            }
        }
        suche([], 0)
        guard bestes.count == mitSchild.count else { return ausgang }
        var plaetze = ausgang
        for (i, wahl) in zip(mitSchild, bestes) { plaetze[i] = wahl.platz }
        return kreuzungen(dinge, plaetze) > kreuzungen(dinge, ausgang) ? ausgang : plaetze
    }

    /// Alle erlaubten Plätze eines Schilds neben seinem Ding, der günstigste zuerst. Andere Schilder zählen hier noch nicht.
    private static func plaetzeAmDing(_ i: Int, _ dinge: [Ding], rahmen: CGSize, sperre: [CGRect], andere: [CGRect]) -> [Wahl] {
        guard let groesse = dinge[i].schild else { return [] }
        let punkt = dinge[i].punkt
        let eigenes = schutz(dinge[i], rahmen: rahmen)
        let verboten = tabu(i, dinge, andere: andere, rahmen: rahmen)
        let punktfelder = dinge.map { punktfeld($0) }
        let gefragte = dinge.indices.filter { $0 != i && dinge[$0].gefragt }.map { schutz(dinge[$0], rahmen: rahmen) }
        var moegliche = kandidaten(punkt, groesse, eigenes, rahmen)
        moegliche += raster(groesse, rahmen)
        moegliche += anKanten(punkt, groesse, [eigenes] + verboten + gefragte)
        var liste: [Wahl] = []
        for (roh, zuschlag) in moegliche {
            let platz = begradigt(punkt, roh)
            if platz.minX < 8 || platz.minY < 8 || platz.maxX > rahmen.width - 8 || platz.maxY > rahmen.height - 8 { continue }
            let luft = platz.insetBy(dx: -6, dy: -6)
            if sperre.contains(where: { stoesst($0, luft) }) || stoesst(eigenes, platz) { continue }
            if punktfelder.contains(where: { stoesst($0, platz) }) || gefragte.contains(where: { stoesst($0, platz) }) { continue }
            let strafe: CGFloat = verboten.contains(where: { stoesst($0, platz) }) ? 150 : 0
            let kosten = einzeln(i, platz, dinge, rahmen: rahmen, sperre: sperre, andere: andere) + zuschlag + strafe
            liste.append(Wahl(kosten: kosten, platz: platz, linie: Linie(von: punkt, nach: ansatz(punkt, platz))))
        }
        return liste.sorted { $0.kosten < $1.kosten }
    }

    /// Plätze, die genau an die Kanten der Flächen passen, die frei bleiben: So findet ein breites Schild auch eine schmale Lücke.
    private static func anKanten(_ p: CGPoint, _ g: CGSize, _ felder: [CGRect]) -> [(CGRect, CGFloat)] {
        var spalten: [CGFloat] = [p.x - g.width / 2]
        var zeilen: [CGFloat] = [p.y - g.height / 2]
        for feld in felder {
            spalten.append(feld.minX - g.width - 1)
            spalten.append(feld.maxX + 1)
            zeilen.append(feld.minY - g.height - 1)
            zeilen.append(feld.maxY + 1)
        }
        var liste: [(CGRect, CGFloat)] = []
        for x in spalten {
            for y in zeilen { liste.append((CGRect(origin: CGPoint(x: x, y: y), size: g), 6)) }
        }
        return liste
    }

    /// Was ein Platz ohne Blick auf die anderen Schilder kostet: die Maße aus `versuch`, dazu zählt ein langer Faden ab 60 Punkten doppelt und
    /// der Weg über andere benannte Dinge halb.
    private static func einzeln(_ i: Int, _ platz: CGRect, _ dinge: [Ding], rahmen: CGSize, sperre: [CGRect], andere: [CGRect]) -> CGFloat {
        let punkt = dinge[i].punkt
        let linie = Linie(von: punkt, nach: ansatz(punkt, platz))
        let quer = abs(linie.nach.x - punkt.x), hoch = abs(linie.nach.y - punkt.y)
        let laenge = hypot(quer, hoch)
        var kosten: CGFloat = laenge + max(laenge - 60, 0)
        for j in dinge.indices where j != i {
            kosten += 90 * deckt(platz, schutz(dinge[j], rahmen: rahmen))
        }
        for feld in andere { kosten += 90 * deckt(platz, feld) }
        let uebrige = dinge.indices.filter { $0 != i }
        // Liegt es näher an einem anderen Ding, liest man es leicht dort mit.
        if uebrige.contains(where: { abstand(dinge[$0].punkt, platz) < laenge - 1 }) { kosten += 25 }
        if schleift(linie, platz) { kosten += 70 }
        if schief(linie.von, linie.nach) { kosten += 60 }
        if min(quer, hoch) > 0.5 { kosten += 30 }
        for feld in sperre { kosten += weg(linie, durch: feld) }
        for feld in tabu(i, dinge, andere: andere, rahmen: rahmen) { kosten += 0.5 * weg(linie, durch: feld) }
        if uebrige.contains(where: { kreuzt(linie, punktfeld(dinge[$0])) }) { kosten += 60 }
        return kosten
    }

    /// Was zwei Schilder miteinander kosten; `nil`, wenn sie sich berühren oder ein Faden hinter dem anderen Schild läuft.
    private static func zusammen(_ a: Wahl, _ b: Wahl) -> CGFloat? {
        if stoesst(a.platz, b.platz.insetBy(dx: -6, dy: -6)) { return nil }
        if laeuft(von: a.linie.von, nach: a.linie.nach, durch: b.platz.insetBy(dx: -2, dy: -2)) { return nil }
        if laeuft(von: b.linie.von, nach: b.linie.nach, durch: a.platz.insetBy(dx: -2, dy: -2)) { return nil }
        return kreuzt(a.linie, b.linie) ? 400 : 0
    }

    /// Kosten einer fertigen Anordnung mit denselben Maßen; fehlt ein Schild, ist jede vollständige besser.
    private static func gesamt(_ dinge: [Ding], _ plaetze: [CGRect?], _ mitSchild: [Int], rahmen: CGSize, sperre: [CGRect],
                               andere: [CGRect]) -> CGFloat {
        var summe: CGFloat = 0
        var gesetzt: [Wahl] = []
        for i in mitSchild {
            guard let platz = plaetze[i] else { return .greatestFiniteMagnitude }
            var felder = tabu(i, dinge, andere: andere, rahmen: rahmen)
            felder.append(schutz(dinge[i], rahmen: rahmen))
            let strafe: CGFloat = felder.contains(where: { stoesst($0, platz) }) ? 150 : 0
            let kosten = einzeln(i, platz, dinge, rahmen: rahmen, sperre: sperre, andere: andere) + strafe
            let wahl = Wahl(kosten: kosten, platz: platz, linie: Linie(von: dinge[i].punkt, nach: ansatz(dinge[i].punkt, platz)))
            summe += kosten
            for andereWahl in gesetzt { summe += zusammen(andereWahl, wahl) ?? 1000 }
            gesetzt.append(wahl)
        }
        return summe
    }

    /// Der Punkt am Ding mit etwas Luft.
    private static func punktfeld(_ ding: Ding) -> CGRect {
        CGRect(x: ding.punkt.x - 9, y: ding.punkt.y - 9, width: 18, height: 18)
    }

    /// Wie weit ein Punkt von einer Fläche entfernt ist; 0, wenn er darin liegt.
    private static func abstand(_ punkt: CGPoint, _ feld: CGRect) -> CGFloat {
        let quer = max(feld.minX - punkt.x, 0, punkt.x - feld.maxX)
        let hoch = max(feld.minY - punkt.y, 0, punkt.y - feld.maxY)
        return hypot(quer, hoch)
    }

    private static func versuch(_ dinge: [Ding], rahmen: CGSize, sperre: [CGRect], andere: [CGRect], notfalls: Bool,
                                reihenfolge: [Int]) -> (plaetze: [CGRect?], kosten: CGFloat) {
        let schutzfelder = dinge.map { schutz($0, rahmen: rahmen) }
        let punktfelder = dinge.map { punktfeld($0) }
        var plaetze: [CGRect?] = Array(repeating: nil, count: dinge.count)
        var belegt: [CGRect] = []
        var linien: [Linie] = []
        var summe: CGFloat = 0
        for i in reihenfolge {
            guard let groesse = dinge[i].schild else { continue }
            let punkt = dinge[i].punkt
            var bester: (kosten: CGFloat, platz: CGRect, linie: Linie)?
            let verboten = tabu(i, dinge, andere: andere, rahmen: rahmen)
            // -2: nah am Ding und auf keinem anderen benannten Ding. -1: dasselbe irgendwo im Bild.
            // 0: ganz neben dem Ding. 1: ein gefragtes Schild darf zur Not auf ein anderes gefragtes Ding.
            // 2: Füllt das Ding einen flachen Rahmen, bleibt wenigstens seine Mitte frei. 3: nur der Punkt bleibt frei (nie bei gefragten).
            var stufen: [Int] = [-2, -1, 0]
            if dinge[i].gefragt {
                stufen.append(1)
                if notfalls { stufen.append(2) }
            } else {
                stufen += [2, 3]
            }
            // Erst alle Stufen ohne Faden hinter einem fremden Schild. Nur ein gefragtes Wort, das sein Schild braucht, darf danach auch so stehen.
            var durchgaenge: [(stufe: Int, frei: Bool)] = stufen.map { (stufe: $0, frei: true) }
            if dinge[i].gefragt && !dinge[i].entbehrlich { durchgaenge += stufen.map { (stufe: $0, frei: false) } }
            for (stufe, frei) in durchgaenge {
                if bester != nil { break }
                let eigenes: CGRect
                switch stufe {
                case 2: eigenes = schutz(dinge[i], rahmen: rahmen, hoechstens: 0.34)
                case 3: eigenes = CGRect(x: punkt.x - 14, y: punkt.y - 14, width: 28, height: 28)
                default: eigenes = schutzfelder[i]
                }
                let streng = stufe <= 0 || !dinge[i].gefragt
                var strafe: CGFloat = stufe >= 0 ? 150 : 0
                if stufe == 2 { strafe += 60 }
                if stufe == 3 { strafe += 120 }
                if !frei { strafe += 600 }
                let moegliche = stufe == -1 ? raster(groesse, rahmen) : kandidaten(punkt, groesse, eigenes, rahmen)
                for (roh, zuschlag) in moegliche {
                    let platz = begradigt(punkt, roh)
                    if platz.minX < 8 || platz.minY < 8 || platz.maxX > rahmen.width - 8 || platz.maxY > rahmen.height - 8 { continue }
                    let luft = platz.insetBy(dx: -6, dy: -6)
                    if belegt.contains(where: { stoesst($0, luft) }) || sperre.contains(where: { stoesst($0, luft) }) { continue }
                    if punktfelder.contains(where: { stoesst($0, platz) }) || stoesst(eigenes, platz) { continue }
                    if stufe < 0 && verboten.contains(where: { stoesst($0, platz) }) { continue }
                    let uebrige = dinge.indices.filter { $0 != i }
                    if streng && uebrige.contains(where: { dinge[$0].gefragt && stoesst(schutzfelder[$0], platz) }) { continue }
                    let linie = Linie(von: punkt, nach: ansatz(punkt, platz))
                    // Zwei Punkte Luft: Der Faden ist selbst so breit.
                    let mitRand = platz.insetBy(dx: -2, dy: -2)
                    let verdeckterFaden: Bool = belegt.contains { laeuft(von: linie.von, nach: linie.nach, durch: $0.insetBy(dx: -2, dy: -2)) }
                        || linien.contains { laeuft(von: $0.von, nach: $0.nach, durch: mitRand) }
                    if frei && verdeckterFaden { continue }
                    // Lieber ein längerer Faden als ein Schild auf einem anderen Ding.
                    var verdeckt: CGFloat = 0
                    for j in uebrige { verdeckt += deckt(platz, schutzfelder[j]) }
                    for feld in andere { verdeckt += deckt(platz, feld) }
                    var kosten = hypot(linie.nach.x - punkt.x, linie.nach.y - punkt.y) + zuschlag + strafe + 90 * verdeckt
                    if schleift(linie, platz) { kosten += 70 }
                    // Lieber leicht schief als ein langer Faden quer über Teller und Besteck.
                    if schief(linie.von, linie.nach) { kosten += 60 }
                    // Und lieber genau gerade als schräg, wenn beides Platz hat.
                    if min(abs(linie.nach.x - punkt.x), abs(linie.nach.y - punkt.y)) > 0.5 { kosten += 30 }
                    // Möglichst kurz über ein Gesicht und nicht durch den Punkt eines anderen Dings.
                    for feld in sperre { kosten += weg(linie, durch: feld) }
                    if uebrige.contains(where: { kreuzt(linie, punktfelder[$0]) }) { kosten += 60 }
                    if verdeckterFaden { kosten += 200 }
                    if linien.contains(where: { kreuzt($0, linie) }) { kosten += 200 }
                    if bester == nil || kosten < (bester?.kosten ?? 0) - 0.01 { bester = (kosten, platz, linie) }
                }
            }
            if let bester {
                plaetze[i] = bester.platz
                belegt.append(bester.platz)
                linien.append(bester.linie)
                summe += bester.kosten
            } else {
                summe += 1000
            }
        }
        return (plaetze, summe)
    }

    /// Läuft die Linie flach an der Ober- oder Unterkante des Schilds seitlich hinaus? Das sieht aus wie ein Strich unter dem Wort.
    private static func schleift(_ linie: Linie, _ platz: CGRect) -> Bool {
        // An der Mitte einer Seite angesetzt, läuft sie nie an der Kante entlang.
        if linie.nach.x == platz.minX || linie.nach.x == platz.maxX { return false }
        let quer = abs(linie.nach.x - linie.von.x), hoch = abs(linie.nach.y - linie.von.y)
        guard quer > 24, quer > hoch * 2.5 else { return false }
        return linie.von.y >= platz.maxY - 3 || linie.von.y <= platz.minY + 3
    }

    /// Überlappen sich zwei Flächen? Berühren zählt nicht.
    static func stoesst(_ a: CGRect, _ b: CGRect) -> Bool {
        a.minX < b.maxX && b.minX < a.maxX && a.minY < b.maxY && b.minY < a.maxY
    }

    /// Mögliche Plätze über, unter und neben dem Ding, von nah nach fern, mit kleinem Zuschlag für weniger schöne Seiten.
    private static func kandidaten(_ p: CGPoint, _ g: CGSize, _ feld: CGRect, _ rahmen: CGSize) -> [(CGRect, CGFloat)] {
        func klemme(_ wert: CGFloat, _ hoechstens: CGFloat) -> CGFloat { min(max(wert, 8), max(8, hoechstens)) }
        var liste: [(CGRect, CGFloat)] = []
        for abstand in [CGFloat(0), 14, 32, 56, 88, 124] {
            for versatz in [CGFloat(0), -0.45, 0.45] {
                let x = klemme(p.x - g.width / 2 + versatz * g.width, rahmen.width - 8 - g.width)
                liste.append((CGRect(origin: CGPoint(x: x, y: feld.minY - abstand - g.height), size: g), 0))
                liste.append((CGRect(origin: CGPoint(x: x, y: feld.maxY + abstand), size: g), 4))
            }
            for versatz in [CGFloat(0), -1.4, 1.4] {
                let y = klemme(p.y - g.height / 2 + versatz * g.height, rahmen.height - 8 - g.height)
                liste.append((CGRect(origin: CGPoint(x: feld.minX - abstand - g.width, y: y), size: g), 2))
                liste.append((CGRect(origin: CGPoint(x: feld.maxX + abstand, y: y), size: g), 2))
            }
        }
        return liste
    }

    /// Plätze im ganzen Bild, alle 14 Punkte: wenn nah am Ding nur andere Dinge liegen.
    private static func raster(_ g: CGSize, _ rahmen: CGSize) -> [(CGRect, CGFloat)] {
        var liste: [(CGRect, CGFloat)] = []
        for y in stride(from: CGFloat(8), through: rahmen.height - 8 - g.height, by: 14) {
            for x in stride(from: CGFloat(8), through: rahmen.width - 8 - g.width, by: 14) {
                liste.append((CGRect(origin: CGPoint(x: x, y: y), size: g), 6))
            }
        }
        return liste
    }

    /// Nahaufnahme eines Dings, in der sein Schild kein anderes benanntes Ding verdeckt.
    struct Nahsicht {
        let feld: CGRect
        let schrift: CGFloat
        /// `false`: In diesem Rahmen ist dafür kein Platz.
        let frei: Bool
    }

    /// Erst ganz nah, dann mit etwas mehr Umgebung, dann mit kleinerer Schrift. `masse` nennt jede Größe, die das Schild im Lauf der Aufgabe
    /// annimmt (leer, mit Haken), damit das Foto beim Antworten nicht springt. `gesperrt`: Flächen des Fotos (Gesicht), die frei bleiben, wenn es geht.
    static func nahsicht(bild: CGSize, rahmen: CGSize, lage: CGPoint, umfang: CGSize, nachbarn: [CGRect], schriften: [CGFloat],
                         hoechstens: CGFloat = 2.1, gesperrt: [CGRect] = [], masse: (CGFloat) -> [CGSize]) -> Nahsicht {
        let nah = Bildfeld.feld(bild: bild, rahmen: rahmen, auf: lage, umfang: umfang, hoechstens: hoechstens)
        let standard = Nahsicht(feld: nah, schrift: schriften.first ?? 16, frei: nachbarn.isEmpty)
        guard !nachbarn.isEmpty || !gesperrt.isEmpty else { return standard }
        let versuche: [[CGRect]] = gesperrt.isEmpty ? [[]] : [gesperrt, []]
        for stellen in versuche {
            for schrift in schriften {
                let groessen = masse(schrift)
                for zoom in [CGFloat(2.1), 1.6, 1.25, 1] {
                    let feld = Bildfeld.feld(bild: bild, rahmen: rahmen, auf: lage, umfang: umfang, hoechstens: min(zoom, hoechstens))
                    let andere = Bildfeld.sichtbare(nachbarn, in: feld, rahmen: rahmen)
                    let sperre = stellen.map { Bildfeld.flaeche($0, in: feld) }
                    let passt = groessen.allSatisfy {
                        frei($0, lage: lage, umfang: umfang, feld: feld, andere: andere, sperre: sperre, rahmen: rahmen)
                    }
                    if passt { return Nahsicht(feld: feld, schrift: schrift, frei: true) }
                }
            }
        }
        return standard
    }

    private static func frei(_ schild: CGSize, lage: CGPoint, umfang: CGSize, feld: CGRect, andere: [CGRect], sperre: [CGRect],
                             rahmen: CGSize) -> Bool {
        guard let teil = Bildfeld.sicht(lage, umfang, in: feld, rahmen: rahmen) else { return false }
        let ding = Ding(punkt: teil.punkt, groesse: teil.groesse, schild: schild, gefragt: true)
        guard let platz = anordnen([ding], rahmen: rahmen, sperre: sperre, andere: andere)[0] else { return false }
        return !tabu(0, [ding], andere: andere, rahmen: rahmen).contains { stoesst($0, platz) }
    }

    /// Läuft der Faden durch den Punkt eines anderen Dings?
    private static func kreuzt(_ linie: Linie, _ platz: CGRect) -> Bool {
        for schritt in 1..<20 {
            let t = CGFloat(schritt) / 20
            let x = linie.von.x + (linie.nach.x - linie.von.x) * t, y = linie.von.y + (linie.nach.y - linie.von.y) * t
            if x > platz.minX && x < platz.maxX && y > platz.minY && y < platz.maxY { return true }
        }
        return false
    }

    /// Schneiden sich zwei Fäden?
    private static func kreuzt(_ a: Linie, _ b: Linie) -> Bool {
        func seite(_ p: CGPoint, _ q: CGPoint, _ r: CGPoint) -> CGFloat { (q.x - p.x) * (r.y - p.y) - (q.y - p.y) * (r.x - p.x) }
        return seite(a.von, a.nach, b.von) * seite(a.von, a.nach, b.nach) < 0
            && seite(b.von, b.nach, a.von) * seite(b.von, b.nach, a.nach) < 0
    }
}

/// Wo das ganze Foto liegt, wenn ein Rahmen nur einen Teil davon zeigt: füllend, ohne leeren Rand.
enum Bildfeld {
    /// Höhe des Fotos über einer Aufgabe. `seite`: freie Höhe ohne Tastatur und festen Knopf, `bedienhilfe`: eine der größten Schriften.
    static func aufgabe(seite: CGFloat, wahl: Bool, bedienhilfe: Bool, schreibt: Bool) -> CGFloat {
        if wahl && !bedienhilfe { return max(seite - 338, 220) }
        // Größte Schrift mit vier Antworten: Das Foto gibt nach, damit alle samt „Weiß ich nicht“ Platz haben.
        if wahl { return min(max(seite * 0.25, 150), 170) }
        // Größte Schrift: Frage, Feld und Kacheln brauchen den Platz, mit Tastatur erst recht.
        if bedienhilfe { return seite < 480 ? 120 : 160 }
        // Mit Tastatur bleibt wenig Höhe: Das Foto gibt nach, damit „Prüfen“ ganz zu sehen ist.
        if seite < 480 { return schreibt ? 168 : 112 }
        return min(max(seite * 0.34, 190), 240)
    }

    /// Größte Höhe, bei der ein Querformat noch ganz zu sehen ist; Hochformate füllen den Platz, den sie bekommen.
    static func hoechsteHoehe(_ bild: UIImage?, breite: CGFloat) -> CGFloat {
        guard let bild, bild.size.height > 0, bild.size.width > bild.size.height else { return .infinity }
        return max(breite * bild.size.height / bild.size.width, 220)
    }

    /// `mitte`: welcher Punkt des Fotos in die Mitte soll. `zoom`: 1 = gerade füllend.
    static func feld(bild: CGSize, rahmen: CGSize, mitte: CGPoint = CGPoint(x: 0.5, y: 0.5), zoom: CGFloat = 1) -> CGRect {
        guard bild.width > 0, bild.height > 0 else { return CGRect(origin: .zero, size: rahmen) }
        let s = max(rahmen.width / bild.width, rahmen.height / bild.height) * max(zoom, 1)
        let b = bild.width * s, h = bild.height * s
        let x = min(max(rahmen.width / 2 - mitte.x * b, rahmen.width - b), 0)
        let y = min(max(rahmen.height / 2 - mitte.y * h, rahmen.height - h), 0)
        return CGRect(x: x, y: y, width: b, height: h)
    }

    /// Größter Zoom, bei dem das Foto auf dem iPhone (drei Bildpunkte je Punkt) noch scharf aussieht.
    static func scharf(bild: CGSize, rahmen: CGSize) -> CGFloat {
        guard bild.width > 0, bild.height > 0, rahmen.width > 0, rahmen.height > 0 else { return 1 }
        let fuellend = max(rahmen.width / bild.width, rahmen.height / bild.height)
        return max(1.25 / 3 / fuellend, 1)
    }

    /// Sichtbare Teile von Flächen des Fotos (Anteile 0…1) im Rahmen; schmale Reste unter 4 Punkten zählen nicht.
    static func sichtbare(_ stellen: [CGRect], in feld: CGRect, rahmen: CGSize) -> [CGRect] {
        let grenze = CGRect(origin: .zero, size: rahmen)
        return stellen.compactMap { stelle -> CGRect? in
            let ecke = punkt(stelle.origin, in: feld)
            let ganz = CGRect(x: ecke.x, y: ecke.y, width: stelle.width * feld.width, height: stelle.height * feld.height)
            let teil = ganz.intersection(grenze)
            guard !teil.isNull, teil.width >= 4, teil.height >= 4 else { return nil }
            return teil
        }
    }

    /// Nah an ein Ding heran: Es füllt höchstens 62 % des Rahmens, damit die Umgebung erkennbar bleibt.
    static func feld(bild: CGSize, rahmen: CGSize, auf lage: CGPoint, umfang: CGSize, hoechstens: CGFloat = 2.1) -> CGRect {
        guard bild.width > 0, bild.height > 0, umfang.width > 0, umfang.height > 0 else { return feld(bild: bild, rahmen: rahmen, mitte: lage) }
        let fuellend = max(rahmen.width / bild.width, rahmen.height / bild.height)
        let nah = min(0.62 * rahmen.width / (umfang.width * bild.width), 0.62 * rahmen.height / (umfang.height * bild.height))
        guard fuellend > 0 else { return feld(bild: bild, rahmen: rahmen, mitte: lage) }
        return feld(bild: bild, rahmen: rahmen, mitte: lage, zoom: min(max(nah / fuellend, 1), hoechstens))
    }

    static func punkt(_ lage: CGPoint, in feld: CGRect) -> CGPoint {
        CGPoint(x: feld.minX + lage.x * feld.width, y: feld.minY + lage.y * feld.height)
    }

    /// Eine Fläche des Fotos (Anteile 0…1) im Rahmen.
    static func flaeche(_ stelle: CGRect, in feld: CGRect) -> CGRect {
        let ecke = punkt(stelle.origin, in: feld)
        return CGRect(x: ecke.x, y: ecke.y, width: stelle.width * feld.width, height: stelle.height * feld.height)
    }

    /// Was von einem Ding im Rahmen zu sehen ist.
    struct Sicht {
        let punkt: CGPoint
        let groesse: CGSize
        /// Sichtbarer Anteil, 0…1.
        let anteil: CGFloat
    }

    /// Punkt und Größe eines Dings im Rahmen. Liegt seine Mitte draußen, zählt der sichtbare Rest ab 30 %; sonst `nil` = außerhalb.
    static func sicht(_ lage: CGPoint, _ umfang: CGSize, in feld: CGRect, rahmen: CGSize) -> Sicht? {
        let p = punkt(lage, in: feld)
        let g = CGSize(width: umfang.width * feld.width, height: umfang.height * feld.height)
        if p.x >= 12, p.y >= 12, p.x <= rahmen.width - 12, p.y <= rahmen.height - 12 { return Sicht(punkt: p, groesse: g, anteil: 1) }
        let x0 = max(p.x - g.width / 2, 0), y0 = max(p.y - g.height / 2, 0)
        let x1 = min(p.x + g.width / 2, rahmen.width), y1 = min(p.y + g.height / 2, rahmen.height)
        guard x1 - x0 >= 16, y1 - y0 >= 16 else { return nil }
        let anteil = (x1 - x0) * (y1 - y0) / (g.width * g.height)
        guard anteil >= 0.3 else { return nil }
        return Sicht(punkt: CGPoint(x: (x0 + x1) / 2, y: (y0 + y1) / 2), groesse: CGSize(width: x1 - x0, height: y1 - y0), anteil: anteil)
    }

    /// Schiebt ein füllendes Foto so, dass möglichst viele Dinge zu sehen sind, gefragte zuerst; bei Gleichstand nah an der Wunschlage.
    static func passend(_ feld: CGRect, rahmen: CGSize, schilder: [Schild]) -> CGRect {
        let wegX = rahmen.width - feld.width, wegY = rahmen.height - feld.height
        func wert(_ versuch: CGRect) -> CGFloat {
            let weg: CGFloat = abs(versuch.minX - feld.minX) + abs(versuch.minY - feld.minY)
            var summe: CGFloat = -weg * 0.004
            for schild in schilder {
                guard let teil = sicht(schild.lage, schild.umfang, in: versuch, rahmen: rahmen) else { continue }
                let gewicht: CGFloat = schild.zustand.gefragt ? 10 : 1
                summe += gewicht * (0.5 + 0.5 * teil.anteil)
            }
            return summe
        }
        var bestes = feld
        var hoechster = wert(feld)
        for schritt in 0...24 {
            let t = CGFloat(schritt) / 24
            let versuch = CGRect(x: wegX * t, y: wegY * t, width: feld.width, height: feld.height)
            let neu = wert(versuch)
            if neu > hoechster + 0.000001 { (bestes, hoechster) = (versuch, neu) }
        }
        return bestes
    }
}

/// Welchen Teil des Fotos ein Rahmen zeigt.
enum Ausschnitt: Equatable {
    /// Füllend um diesen Punkt.
    case mitte(CGPoint, zoom: CGFloat)
    /// Nah am Ding (Runde, aufgeklapptes Wort).
    case ding(CGPoint, CGSize)
    /// Füllend und so geschoben, dass möglichst viele Schilder im Bild sind, gefragte zuerst.
    case alle

    static let ganz = Ausschnitt.mitte(CGPoint(x: 0.5, y: 0.5), zoom: 1)

    func feld(bild: CGSize, rahmen: CGSize, schilder: [Schild] = []) -> CGRect {
        switch self {
        case .mitte(let punkt, let zoom): return Bildfeld.feld(bild: bild, rahmen: rahmen, mitte: punkt, zoom: zoom)
        case .alle:
            let mittig = Bildfeld.feld(bild: bild, rahmen: rahmen, mitte: CGPoint(x: 0.5, y: 0.52), zoom: 1)
            return Bildfeld.passend(mittig, rahmen: rahmen, schilder: schilder)
        case .ding(let lage, let umfang): return Bildfeld.feld(bild: bild, rahmen: rahmen, auf: lage, umfang: umfang)
        }
    }
}

/// Welche Wörter das Foto ergänzt, wenn sie nicht darin zu sehen sind: „+1 außerhalb“.
enum Aussenzahl { case keine, fehlende, alle }

/// Foto mit Schildern an den Dingen. Füllt den Platz, den es bekommt.
struct SzenenFoto: View {
    let bild: UIImage?
    var schilder: [Schild] = []
    var ausschnitt: Ausschnitt = .ganz
    /// Steht das Foto schon dahinter (`HeuteFoto`): seine Lage im Rahmen. Dann liegen hier nur die Schilder.
    var liegtUnten: CGRect?
    /// Schriftgröße der Schilder; ab 21 sind sie höher.
    var schrift: CGFloat = 16
    var punkt: CGFloat = 9
    /// Kleine Fotos: nur Punkte, keine Schilder.
    var nurPunkte = false
    /// Flächen im Rahmen, die frei bleiben (z. B. Schließen-Knopf).
    var sperre: [CGRect] = []
    /// Stellen im Foto (Anteile 0…1), die möglichst frei bleiben, z. B. ein Gesicht; die wichtigste zuerst. Ohne Angabe sucht das iPhone
    /// selbst nach Gesichtern (`Gesichter`).
    var frei: [CGRect] = []
    /// Andere benannte Dinge im Foto (Anteile 0…1), die hier kein Schild tragen: Kein Schild verdeckt sie, solange Platz ist.
    var nachbarn: [CGRect] = []
    /// Nahaufnahme nur so groß, wie das Foto scharf bleibt.
    var scharf = false
    /// Zählt Wörter, die nicht im Bild sind, damit Foto und genannte Zahl zusammenpassen.
    var aussen: Aussenzahl = .keine
    /// Mindestbreite des leeren Schilds, wenn darin geschrieben wird.
    var schreibBreite: CGFloat = 0
    /// Mitzuzählende Wörter, die gar kein Ding im Foto haben.
    var ohneDing = 0
    /// Was VoiceOver zum Foto sagt; leer = das Foto ist nur Schmuck neben gleichem Text.
    var ansage = ""
    /// Schild oder Punkt antippen.
    var onTipp: ((UUID) -> Void)?
    /// Auf dem iPhone gefundene Gesichter; werden nicht gespeichert.
    @State private var gesichter: [CGRect] = []

    var body: some View {
        GeometryReader { geo in
            let sicht = nahsicht(geo.size)
            let feld = liegtUnten ?? sicht?.feld ?? ausschnitt.feld(bild: bild?.size ?? .zero, rahmen: geo.size, schilder: schilder)
            let schriftmass = sicht?.schrift ?? schrift
            let rest = restText(feld, rahmen: geo.size)
            let ecke = rest.map { restEcke($0, feld, rahmen: geo.size) }
            ZStack(alignment: .topLeading) {
                if liegtUnten != nil {
                    Color.clear
                } else if let bild {
                    Image(uiImage: bild)
                        .resizable()
                        .frame(width: max(feld.width, 1), height: max(feld.height, 1))
                        .offset(x: feld.minX, y: feld.minY)
                } else {
                    Stil.fotoGrund
                }
                ebene(gelegt(feld, rahmen: geo.size, sperre: sperre + (ecke.map { [$0] } ?? []), schrift: schriftmass))
                if let rest, let ecke {
                    Text(rest)
                        .font(.system(size: restSchrift, weight: .semibold))
                        .foregroundStyle(.white)
                        .lineLimit(1)
                        .frame(width: ecke.width, height: ecke.height)
                        .background(Capsule().fill(Color.black.opacity(0.62)))
                        .position(x: ecke.midX, y: ecke.midY)
                        .allowsHitTesting(false)
                }
            }
            .frame(width: geo.size.width, height: geo.size.height, alignment: .topLeading)
            .clipped()
            .contentShape(Rectangle())
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(ansage)
        .accessibilityAddTraits(.isImage)
        .accessibilityHidden(ansage.isEmpty)
        .task(id: gesichtsfrage) {
            guard gesichtsfrage != nil, let bild else {
                gesichter = []
                return
            }
            gesichter = await Gesichter.finde(bild)
        }
    }

    /// Welches Foto nach Gesichtern abgesucht wird; `nil`, wenn nichts darauf liegt oder die freien Stellen schon feststehen.
    private var gesichtsfrage: ObjectIdentifier? {
        guard !nurPunkte, !schilder.isEmpty, frei.isEmpty, let bild else { return nil }
        return ObjectIdentifier(bild)
    }

    /// Nahaufnahme eines einzelnen Worts: so nah wie möglich, ohne dass sein Schild ein anderes benanntes Ding verdeckt.
    private func nahsicht(_ rahmen: CGSize) -> Schilder.Nahsicht? {
        guard case .ding(let lage, let umfang) = ausschnitt, let bild, let schild = schilder.first, rahmen.width > 0, rahmen.height > 0 else { return nil }
        let grenze: CGFloat = scharf ? Bildfeld.scharf(bild: bild.size, rahmen: rahmen) : 2.1
        let schriften: [CGFloat] = schrift > 17 ? [schrift, 17] : [schrift]
        return Schilder.nahsicht(bild: bild.size, rahmen: rahmen, lage: lage, umfang: umfang, nachbarn: nachbarn, schriften: schriften,
                                 hoechstens: min(grenze, 2.1), gesperrt: frei) { schrift in
            var masse = [Self.mass(schild.text, extra: 0, schrift: schrift), Self.mass(schild.text, extra: 24, schrift: schrift)]
            if schreibBreite > 0 { masse.append(CGSize(width: max(masse[0].width, schreibBreite), height: masse[0].height)) }
            return masse
        }
    }

    // MARK: Außerhalb

    /// Wächst mit den Schildern: 13, bei größter Schrift 21.
    private var restSchrift: CGFloat { schrift > 20 ? 21 : 13 }

    private func restText(_ feld: CGRect, rahmen: CGSize) -> String? {
        guard aussen != .keine, rahmen.width > 0, rahmen.height > 0 else { return nil }
        let gezaehlt = schilder.filter { aussen == .alle || $0.zustand.rot }
        let zahl = ohneDing + gezaehlt.filter { Bildfeld.sicht($0.lage, $0.umfang, in: feld, rahmen: rahmen) == nil }.count
        return zahl > 0 ? T("photo.outside", zahl) : nil
    }

    /// Die Ecke, in der die Zahl am wenigsten verdeckt; unten rechts zuerst.
    private func restEcke(_ text: String, _ feld: CGRect, rahmen: CGSize) -> CGRect {
        let font = UIFont.systemFont(ofSize: restSchrift, weight: .semibold)
        let g = CGSize(width: ceil((text as NSString).size(withAttributes: [.font: font]).width) + 20, height: schrift > 20 ? 38 : 28)
        let rechts = rahmen.width - 8 - g.width, unten = rahmen.height - 8 - g.height
        let ecken = [CGPoint(x: rechts, y: unten), CGPoint(x: 8, y: unten), CGPoint(x: rechts, y: 8), CGPoint(x: 8, y: 8)]
            .map { CGRect(origin: $0, size: g) }
        let dinge = schilder.compactMap { Bildfeld.sicht($0.lage, $0.umfang, in: feld, rahmen: rahmen) }
            .map { CGRect(x: $0.punkt.x - $0.groesse.width / 2, y: $0.punkt.y - $0.groesse.height / 2, width: $0.groesse.width, height: $0.groesse.height) }
        func kosten(_ ecke: CGRect) -> CGFloat {
            let gesperrt: CGFloat = sperre.contains { Schilder.stoesst($0, ecke) } ? 10 : 0
            return dinge.reduce(gesperrt) { $0 + Schilder.deckt(ecke, $1) }
        }
        var beste = ecken[0]
        for ecke in ecken.dropFirst() where kosten(ecke) < kosten(beste) - 0.01 { beste = ecke }
        return beste
    }

    private struct Gelegt: Identifiable {
        let schild: Schild
        let punkt: CGPoint
        let platz: CGRect?
        let schrift: CGFloat
        var id: UUID { schild.id }
    }

    /// Breite nach dem fehlenden Wort: So lang wie das Wort ist auch die Lücke.
    private func groesse(_ schild: Schild, schrift: CGFloat) -> CGSize? {
        guard !nurPunkte else { return nil }
        let extra: CGFloat
        switch schild.zustand {
        case .punkt, .sitzt, .luecke: return nil
        case .unsicher, .frage: extra = 26
        case .richtig: extra = 24
        case .leer, .wort, .falsch: extra = 0
        }
        var mass = Self.mass(schild.text, extra: extra, schrift: schrift)
        if schild.zustand == .leer { mass.width = max(mass.width, schreibBreite) }
        return mass
    }

    nonisolated static func mass(_ text: String, extra: CGFloat, schrift: CGFloat) -> CGSize {
        let font = UIFont.systemFont(ofSize: schrift, weight: .semibold)
        let breite = (text as NSString).size(withAttributes: [.font: font]).width
        return CGSize(width: ceil(breite) + 24 + extra, height: schrift > 20 ? 44 : schrift * 2)
    }

    /// Schilder im sichtbaren Ausschnitt; was außerhalb liegt, entfällt.
    private func gelegt(_ feld: CGRect, rahmen: CGSize, sperre: [CGRect], schrift: CGFloat) -> [Gelegt] {
        let quelle = frei.isEmpty ? gesichter : frei
        let stellen = quelle.map { Bildfeld.flaeche($0, in: feld) }
        var bestes: Gesetzt?
        // Erst bleiben alle Stellen frei, dann nur die wichtigsten.
        for anzahl in stride(from: stellen.count, to: 0, by: -1) {
            let versuch = gesetzt(feld, rahmen: rahmen, sperre: sperre + Array(stellen.prefix(anzahl)), schrift: schrift)
            if versuch.offen == 0 { return versuch.teile }
            if versuch.fehlt { continue }
            if versuch.offen < (bestes?.offen ?? Int.max) { bestes = versuch }
        }
        // Lieber ein Schild auf der freien Stelle als eine Lücke ohne Schild; ein bekanntes Wort behält sonst nur seinen Punkt.
        if let bestes { return bestes.teile }
        return gesetzt(feld, rahmen: rahmen, sperre: sperre, schrift: schrift).teile
    }

    private struct Gesetzt {
        let teile: [Gelegt]
        /// Ein gefragtes Schild fand keinen Platz.
        let fehlt: Bool
        /// Schilder ohne Platz, gefragt oder nicht.
        let offen: Int
    }

    private func gesetzt(_ feld: CGRect, rahmen: CGSize, sperre: [CGRect], schrift: CGFloat) -> Gesetzt {
        let paare = schilder.compactMap { schild in
            Bildfeld.sicht(schild.lage, schild.umfang, in: feld, rahmen: rahmen).map { (schild: schild, sicht: $0) }
        }
        // Dinge ohne Schild: Nachbarn und Wörter, deren Ding nur am Rand hereinragt.
        let draussen = schilder.filter { schild in !paare.contains { $0.schild.id == schild.id } }.map(\.feld)
        let andere = nurPunkte ? [] : Bildfeld.sichtbare(nachbarn + draussen, in: feld, rahmen: rahmen)
        func versuch(_ schrift: CGFloat) -> Gesetzt {
            let dinge = paare.map { paar -> Schilder.Ding in
                Schilder.Ding(punkt: paar.sicht.punkt, groesse: paar.sicht.groesse, schild: groesse(paar.schild, schrift: schrift),
                              gefragt: paar.schild.zustand.gefragt, entbehrlich: paar.schild.zustand == .richtig)
            }
            let plaetze = Schilder.anordnen(dinge, rahmen: rahmen, sperre: sperre, andere: andere, notfalls: schrift <= 17)
            let teile = zip(paare, plaetze).map { Gelegt(schild: $0.schild, punkt: $0.sicht.punkt, platz: $1, schrift: schrift) }
            let ohne = dinge.indices.filter { dinge[$0].schild != nil && plaetze[$0] == nil }
            return Gesetzt(teile: teile, fehlt: ohne.contains { dinge[$0].gefragt }, offen: ohne.count)
        }
        let normal = versuch(schrift)
        // Passt ein großes gefragtes Schild nirgends hin, werden alle kleiner, statt dass es fehlt.
        guard schrift > 17, normal.fehlt else { return normal }
        return versuch(17)
    }

    private func ebene(_ teile: [Gelegt]) -> some View {
        ZStack(alignment: .topLeading) {
            Color.clear
            ForEach(teile) { teil in
                if let platz = teil.platz { faden(teil, platz) }
            }
            ForEach(teile) { teil in punktBild(teil) }
            ForEach(teile) { teil in
                if let platz = teil.platz {
                    schildBild(teil.schild, platz, schrift: teil.schrift)
                }
            }
        }
    }

    private func faden(_ teil: Gelegt, _ platz: CGRect) -> some View {
        let linie = Path { pfad in
            pfad.move(to: teil.punkt)
            pfad.addLine(to: Schilder.ansatz(teil.punkt, platz))
        }
        let rot = teil.schild.zustand.rot
        // Rot auf Rot (Halsband, Apfel) wäre nicht zu sehen: Die rote Linie hat eine weiße Kontur.
        return ZStack {
            linie.stroke(Color.black.opacity(rot ? 0.18 : 0.28), lineWidth: rot ? 6.4 : 4)
            if rot { linie.stroke(Color.white, lineWidth: 5) }
            linie.stroke(rot ? Stil.fehlt : Color.white, lineWidth: 2.2)
        }
        .allowsHitTesting(false)
    }

    @ViewBuilder
    private func punktBild(_ teil: Gelegt) -> some View {
        let rot = teil.schild.zustand.rot
        // Kein Platz für das Schild: Der Haken steht am Punkt selbst.
        let haken = teil.schild.zustand == .richtig && teil.platz == nil
        let kreis = ZStack {
            if teil.schild.zustand == .sitzt {
                Circle().fill(Color.black.opacity(0.35)).frame(width: punkt + 5, height: punkt + 5)
                Circle().stroke(Color.white, lineWidth: 2).frame(width: punkt + 1, height: punkt + 1)
            } else {
                Circle().fill(Color.black.opacity(0.45)).frame(width: punkt + (rot ? 4.6 : 1), height: punkt + (rot ? 4.6 : 1))
                Circle().fill(Color.white).frame(width: punkt + (rot ? 3.6 : 0), height: punkt + (rot ? 3.6 : 0))
                if rot { Circle().fill(Stil.fehlt).frame(width: punkt, height: punkt) }
                if haken {
                    Circle().fill(Color.white).frame(width: punkt + 13, height: punkt + 13)
                    Image(systemName: "checkmark").font(.system(size: punkt + 2, weight: .bold)).foregroundStyle(Stil.schildHaken)
                }
            }
        }
        if let onTipp, teil.platz == nil {
            Button { onTipp(teil.id) } label: { kreis.frame(width: 44, height: 44).contentShape(Circle()) }
                .buttonStyle(.plain)
                .position(teil.punkt)
        } else {
            kreis.position(teil.punkt).allowsHitTesting(false)
        }
    }

    @ViewBuilder
    private func schildBild(_ schild: Schild, _ platz: CGRect, schrift: CGFloat) -> some View {
        let bildchen = etikett(schild, schrift: schrift).frame(width: platz.width, height: platz.height)
            .anchorPreference(key: SchildAnker.self, value: .bounds) { schild.zustand == .leer ? [SchildAnker.luecke: $0] : [:] }
        if let onTipp {
            Button { onTipp(schild.id) } label: {
                bildchen.frame(minHeight: 44).contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .position(x: platz.midX, y: platz.midY)
        } else {
            bildchen.position(x: platz.midX, y: platz.midY).allowsHitTesting(false)
        }
    }

    private func etikett(_ schild: Schild, schrift: CGFloat) -> some View {
        let rot = schild.zustand.rot
        let dunkel = schild.zustand == .frage
        return HStack(spacing: 6) {
            if schild.zustand != .leer {
                Text(schild.text)
                    .font(.system(size: schrift, weight: .semibold))
                    .foregroundStyle(rot || dunkel ? Color.white : Stil.schildSchrift)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            if schild.zustand == .unsicher || dunkel {
                Text(verbatim: "?")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(dunkel ? Stil.schildSchrift : .white)
                    .frame(width: 20, height: 20)
                    .background(Circle().fill(dunkel ? Color.white : Stil.schildSchrift))
            }
            if schild.zustand == .richtig {
                Image(systemName: "checkmark").font(.system(size: 15, weight: .bold)).foregroundStyle(Stil.schildHaken)
            }
        }
        .padding(.horizontal, 8)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(SchildGrund(farbe: rot ? Stil.fehlt : (dunkel ? Stil.schildSchrift : Color.white)))
        .overlay(alignment: .bottom) {
            if schild.zustand == .leer {
                Capsule().fill(Color.white).frame(height: 2).padding(.horizontal, 11).padding(.bottom, 9)
            }
        }
    }
}

/// Wo Schilder auf der Seite liegen: die rote Lücke im Foto und die Antworten der Runde (nach Kennung des Worts).
/// Nur gelesen, um etwas darüberzulegen; nichts davon wirkt auf die Anordnung zurück.
struct SchildAnker: PreferenceKey {
    static let luecke = "luecke"
    static var defaultValue: [String: Anchor<CGRect>] { [:] }

    static func reduce(value: inout [String: Anchor<CGRect>], nextValue: () -> [String: Anchor<CGRect>]) {
        value.merge(nextValue()) { _, neu in neu }
    }
}

/// Weißer Grund eines Schilds, im Foto wie unter der Frage.
struct SchildGrund: View {
    var farbe: Color = .white

    var body: some View {
        RoundedRectangle(cornerRadius: 7, style: .continuous).fill(farbe).shadow(color: .black.opacity(0.22), radius: 3, y: 1)
    }
}

/// Quadratischer Ausschnitt, der das ganze Ding mit etwas Umgebung zeigt, für Listen, Stapel und Rückmeldungen.
struct DingBild: View {
    let bild: UIImage
    let lage: CGPoint
    let umfang: CGSize
    let seite: CGFloat
    var radius: CGFloat = 10

    var body: some View {
        let feld = Self.feld(bild: bild.size, lage: lage, umfang: umfang, seite: seite)
        Image(uiImage: bild)
            .resizable()
            .frame(width: feld.width, height: feld.height)
            .offset(x: feld.minX, y: feld.minY)
            .frame(width: seite, height: seite, alignment: .topLeading)
            .clipShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
            .accessibilityHidden(true)
    }

    /// Fläche samt Gesicht: Vom Hund ist nicht nur der Rumpf zu sehen. Nur für große Dinge, über denen ihr Gesicht gleich anschließt.
    nonisolated static func mitGesicht(_ ding: CGRect, frei: [CGRect], bild: CGSize) -> CGRect {
        guard let kopf = frei.first, bild.width > 0, bild.height > 0 else { return ding }
        let groesse = kopf.width * kopf.height, abstand = ding.minY - kopf.maxY
        guard ding.width * ding.height > groesse * 2.5, abstand > -kopf.height, abstand < 0.12 else { return ding }
        guard kopf.midX > ding.minX, kopf.midX < ding.maxX, kopf.minY < ding.minY else { return ding }
        var ganz = ding.union(kopf)
        // Mehr als ein Quadrat passt nicht hinein: Dann zählt oben, wo der Kopf ist.
        let hoechstens = min(1, bild.width / bild.height)
        if ganz.height > hoechstens { ganz.size.height = hoechstens }
        return ganz
    }

    nonisolated static func feld(bild: CGSize, lage: CGPoint, umfang: CGSize, seite: CGFloat) -> CGRect {
        guard bild.width > 0, bild.height > 0 else { return CGRect(x: 0, y: 0, width: seite, height: seite) }
        // Die größere Seite zählt: Vom Mülleimer ist nicht nur die Mitte der Klappe zu sehen, sondern der ganze Eimer.
        let groessere = max(umfang.width, umfang.height * bild.height / bild.width)
        let anteil = min(1, max(0.24, groessere * 1.2))
        // Nie kleiner als füllend (sehr breite Bilder).
        let zoom = max(seite / anteil / bild.width, seite / min(bild.width, bild.height))
        let fuellend = seite / min(bild.width, bild.height)
        return Bildfeld.feld(bild: bild, rahmen: CGSize(width: seite, height: seite), mitte: lage, zoom: zoom / fuellend)
    }
}

/// Ob ein Ding im kleinen Bild etwas zeigt: Unterschied von Hell und Dunkel in seiner Mitte. Himmel oder eine weiße Wand ergeben nur eine
/// leere Fläche, die wie ein Ladefehler aussieht.
enum Bildkontrast {
    static let mindestens: Double = 6
    private static let gemerkt = NSCache<NSString, NSNumber>()

    /// Streuung der Helligkeit (0…128) in der Mitte des Dings, gemessen auf 16 mal 16 Feldern.
    static func wert(_ bild: UIImage, lage: CGPoint, umfang: CGSize) -> Double {
        let seite = 16
        let b = umfang.width * 0.6, h = umfang.height * 0.6
        let ganz = CGRect(x: 0, y: 0, width: 1, height: 1)
        let mitte = CGRect(x: lage.x - b / 2, y: lage.y - h / 2, width: b, height: h).intersection(ganz)
        guard !mitte.isNull, mitte.width > 0, mitte.height > 0 else { return 0 }
        var werte = [UInt8](repeating: 0, count: seite * seite)
        let fertig = werte.withUnsafeMutableBytes { speicher -> Bool in
            guard let kontext = CGContext(data: speicher.baseAddress, width: seite, height: seite, bitsPerComponent: 8, bytesPerRow: seite,
                                          space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGImageAlphaInfo.none.rawValue) else { return false }
            kontext.interpolationQuality = .medium
            // `UIImage.draw` beachtet die Drehung des Fotos; dafür zeigt die y-Achse nach unten.
            kontext.translateBy(x: 0, y: CGFloat(seite))
            kontext.scaleBy(x: 1, y: -1)
            let breite = CGFloat(seite) / mitte.width, hoehe = CGFloat(seite) / mitte.height
            UIGraphicsPushContext(kontext)
            bild.draw(in: CGRect(x: -mitte.minX * breite, y: -mitte.minY * hoehe, width: breite, height: hoehe))
            UIGraphicsPopContext()
            return true
        }
        guard fertig else { return 0 }
        let zahlen = werte.map { Double($0) }
        let mittel = zahlen.reduce(0, +) / Double(zahlen.count)
        var summe: Double = 0
        for zahl in zahlen { summe += (zahl - mittel) * (zahl - mittel) }
        return (summe / Double(zahlen.count)).squareRoot()
    }

    /// Je Stapel ein Wort, möglichst jedes aus einem anderen Foto: Der Stapel mit der kleinsten Auswahl an Fotos sucht zuerst aus.
    static func vorne(_ stapel: [[WordCard]], ort: (WordCard) -> UUID?, bild: (WordCard) -> UIImage?) -> [WordCard?] {
        let zeigbar = stapel.map { woerter in woerter.filter { $0.lage != nil && ort($0) != nil } }
        let auswahl = zeigbar.map { woerter in Set(woerter.compactMap(ort)).count }
        let reihenfolge = stapel.indices.sorted { (auswahl[$0], $0) < (auswahl[$1], $1) }
        var belegt: Set<UUID> = []
        var ergebnis: [WordCard?] = Array(repeating: nil, count: stapel.count)
        for stelle in reihenfolge {
            let neue = zeigbar[stelle].filter { wort in ort(wort).map { !belegt.contains($0) } ?? false }
            let wort = vorn(neue.isEmpty ? stapel[stelle] : neue, bild: bild)
            ergebnis[stelle] = wort
            if let foto = wort.flatMap(ort) { belegt.insert(foto) }
        }
        return ergebnis
    }

    /// Kontrast, einmal gemessen und gemerkt.
    private static func gemessen(_ word: WordCard, _ foto: UIImage) -> Double {
        guard let lage = word.lage else { return 0 }
        let schluessel = "\(word.id) \(lage.x) \(lage.y)" as NSString
        if let alt = gemerkt.object(forKey: schluessel) { return alt.doubleValue }
        let zahl = wert(foto, lage: lage, umfang: word.umfang)
        gemerkt.setObject(NSNumber(value: zahl), forKey: schluessel)
        return zahl
    }

    /// Steht das Ding im kleinen Bild mittig, ganz und scharf? Am Rand angeschnittene Dinge erkennt niemand.
    static func mittig(_ word: WordCard, in bild: CGSize, seite: CGFloat = 62) -> Bool {
        guard let lage = word.lage, bild.width > 0, bild.height > 0 else { return false }
        let umfang = word.umfang
        let links = lage.x - umfang.width / 2, oben = lage.y - umfang.height / 2
        let ganz = links > 0.01 && oben > 0.01 && links + umfang.width < 0.99 && oben + umfang.height < 0.99
        let feld = DingBild.feld(bild: bild, lage: lage, umfang: umfang, seite: seite)
        let punkt = Bildfeld.punkt(lage, in: feld)
        let daneben = max(abs(punkt.x - seite / 2), abs(punkt.y - seite / 2))
        // Drei Bildpunkte je Punkt.
        let scharf = bild.width / feld.width >= 2.9
        return ganz && scharf && daneben <= seite * 0.15
    }

    /// Wort für das Bild eines Stapels: das erste, das etwas zeigt und mittig steht; sonst das erste, das etwas zeigt; sonst das deutlichste.
    /// Geprüft werden höchstens zwölf.
    static func vorn(_ words: [WordCard], bild: (WordCard) -> UIImage?) -> WordCard? {
        var bestes: (word: WordCard, wert: Double)?
        var erstes: WordCard?
        for word in words.filter({ $0.lage != nil }).prefix(12) {
            guard let foto = bild(word) else { continue }
            let zahl = gemessen(word, foto)
            if zahl >= mindestens {
                if mittig(word, in: foto.size) { return word }
                if erstes == nil { erstes = word }
            }
            if zahl > (bestes?.wert ?? -1) { bestes = (word, zahl) }
        }
        return erstes ?? bestes?.word
    }
}

/// Kleines Bild einer Szene: das ganze Foto, quadratisch gefüllt, etwas über der Mitte.
struct SzenenMiniatur: View {
    let bild: UIImage?
    let seite: CGFloat
    var radius: CGFloat = 9

    var body: some View {
        SzenenFoto(bild: bild, ausschnitt: .mitte(CGPoint(x: 0.5, y: 0.42), zoom: 1))
            .frame(width: seite, height: seite)
            .clipShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
    }
}

/// Mitgeliefertes Beispielfoto mit Wörtern in der Lernsprache (Einstieg, Plan, Bezahlseite).
struct BeispielFoto: View {
    let szene: String
    /// Welche Wörter ein Schild tragen und wie es aussieht.
    let zustand: [String: SchildZustand]
    var sprache: String?
    var ausschnitt: Ausschnitt = .ganz
    var schrift: CGFloat = 16
    var sperre: [CGRect] = []

    var body: some View {
        let quelle = BeispielSzenen.szene(szene)
        let teile = Self.schilder(quelle, zustand: zustand, sprache: BeispielSzenen.sprache(sprache))
        SzenenFoto(bild: quelle.flatMap { BeispielSzenen.foto($0) }, schilder: teile, ausschnitt: ausschnitt, schrift: schrift,
                   sperre: sperre, frei: quelle?.freieStellen ?? [], ansage: ansage(teile))
    }

    private func ansage(_ teile: [Schild]) -> String {
        let woerter = teile.filter { $0.zustand == .wort }.map(\.text).joined(separator: ", ")
        return T("example.a11y", woerter)
    }

    static func schilder(_ szene: BeispielSzenen.Szene?, zustand: [String: SchildZustand], sprache: String) -> [Schild] {
        guard let szene else { return [] }
        return szene.woerter.compactMap { wort -> Schild? in
            guard let art = zustand[wort.id], let karte = wort.karte(lernsprache: sprache, muttersprache: "en", now: CoreClock.now) else { return nil }
            return Schild(id: karte.id, text: karte.display.gesetzt, lage: CGPoint(x: wort.x, y: wort.y),
                          umfang: CGSize(width: wort.w, height: wort.h), zustand: art)
        }
    }
}
