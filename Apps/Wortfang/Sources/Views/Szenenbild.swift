import SwiftUI
import UIKit
import PhotoCore

/// Wie ein Schild im Foto aussieht.
enum SchildZustand: Equatable {
    /// Fehlt heute: rotes, leeres Schild.
    case leer
    /// Weißes Schild mit dem Wort.
    case wort
    /// Weißes Schild mit Fragezeichen: Die KI ist nicht sicher.
    case unsicher
    /// Daneben: das richtige Wort auf Rot.
    case falsch
    /// Weißes Schild mit grünem Haken.
    case richtig
    /// Nur ein weißer Punkt (kein Platz oder größte Schrift).
    case punkt
    /// Sitzt: Das Schild ist abgefallen, ein Ring bleibt.
    case sitzt

    /// Ding, nach dem gerade gefragt wird: Kein Schild darf es verdecken.
    var gefragt: Bool { self == .leer || self == .falsch || self == .richtig || self == .unsicher }
    var rot: Bool { self == .leer || self == .falsch }
}

/// Ein Wort an seinem Ding im Foto.
struct Schild: Identifiable, Equatable {
    let id: UUID
    let text: String
    /// Mitte und Größe des Dings, Anteile 0…1.
    let lage: CGPoint
    let umfang: CGSize
    var zustand: SchildZustand

    /// Schilder einer Szene; Wörter ohne Ding im Bild bekommen keines.
    static func aus(_ words: [WordCard], zustand: (WordCard) -> SchildZustand) -> [Schild] {
        words.compactMap { word in
            word.lage.map { Schild(id: word.id, text: word.display.gesetzt, lage: $0, umfang: word.umfang, zustand: zustand(word)) }
        }
    }
}

/// Legt die Schilder: verdeckt nie ein gefragtes Ding, keine gesperrte Fläche, kein anderes Schild und keinen Punkt.
/// Gleiche Rechnung wie `platz.js` im Meisterentwurf.
enum Schilder {
    struct Ding {
        /// Punkt und Größe des Dings im Rahmen.
        let punkt: CGPoint
        let groesse: CGSize
        /// Größe des Schilds; `nil` = nur ein Punkt.
        let schild: CGSize?
        let gefragt: Bool
    }

    private struct Linie { let von: CGPoint; let nach: CGPoint }

    /// Fläche des Dings samt etwas Luft; sehr große Dinge höchstens 62 % des Rahmens, sonst bliebe kein Platz.
    static func schutz(_ ding: Ding, rahmen: CGSize, hoechstens: CGFloat = 0.62) -> CGRect {
        let b = min(ding.groesse.width, rahmen.width * hoechstens), h = min(ding.groesse.height, rahmen.height * hoechstens)
        let x0 = max(0, ding.punkt.x - b / 2) - 8, y0 = max(0, ding.punkt.y - h / 2) - 8
        let x1 = min(rahmen.width, ding.punkt.x + b / 2) + 8, y1 = min(rahmen.height, ding.punkt.y + h / 2) + 8
        return CGRect(x: x0, y: y0, width: max(x1 - x0, 0), height: max(y1 - y0, 0))
    }

    /// Wo der Faden am Schild ansetzt.
    static func ansatz(_ punkt: CGPoint, _ platz: CGRect) -> CGPoint {
        CGPoint(x: min(max(punkt.x, platz.minX + 8), platz.maxX - 8), y: min(max(punkt.y, platz.minY), platz.maxY))
    }

    /// Platz je Ding oder `nil` (nur Punkt). Mehrere Reihenfolgen werden probiert; die mit den kürzesten Fäden gewinnt.
    static func anordnen(_ dinge: [Ding], rahmen: CGSize, sperre: [CGRect] = [], notfalls: Bool = true) -> [CGRect?] {
        let mitSchild = dinge.indices.filter { dinge[$0].schild != nil }
        let reihenfolge = mitSchild.filter { dinge[$0].gefragt } + mitSchild.filter { !dinge[$0].gefragt }
        var bestes = versuch(dinge, rahmen: rahmen, sperre: sperre, notfalls: notfalls, reihenfolge: reihenfolge)
        for start in reihenfolge.indices.dropFirst() {
            let gedreht = Array(reihenfolge[start...] + reihenfolge[..<start])
            let neu = versuch(dinge, rahmen: rahmen, sperre: sperre, notfalls: notfalls, reihenfolge: gedreht)
            if neu.kosten < bestes.kosten - 0.01 { bestes = neu }
        }
        return bestes.plaetze
    }

    private static func versuch(_ dinge: [Ding], rahmen: CGSize, sperre: [CGRect], notfalls: Bool, reihenfolge: [Int]) -> (plaetze: [CGRect?], kosten: CGFloat) {
        let schutzfelder = dinge.map { $0.gefragt ? schutz($0, rahmen: rahmen) : nil }
        let punktfelder = dinge.map { CGRect(x: $0.punkt.x - 9, y: $0.punkt.y - 9, width: 18, height: 18) }
        var plaetze: [CGRect?] = Array(repeating: nil, count: dinge.count)
        var belegt: [CGRect] = []
        var linien: [Linie] = []
        var summe: CGFloat = 0
        for i in reihenfolge {
            guard let groesse = dinge[i].schild else { continue }
            let punkt = dinge[i].punkt
            let feld = schutzfelder[i] ?? CGRect(x: punkt.x - 14, y: punkt.y - 14, width: 28, height: 28)
            var bester: (kosten: CGFloat, platz: CGRect, linie: Linie)?
            // Erst streng; ein gefragtes Schild darf zur Not auf ein anderes gefragtes Ding, nie auf das eigene.
            // Füllt das Ding einen sehr flachen Rahmen, bleibt wenigstens seine Mitte frei: Ein Schild muss es geben.
            for stufe in 0..<(notfalls ? 3 : 2) {
                if bester != nil || (stufe > 0 && !dinge[i].gefragt) { break }
                let streng = stufe == 0
                let eigenes = stufe == 2 ? schutz(dinge[i], rahmen: rahmen, hoechstens: 0.34) : feld
                for (platz, zuschlag) in kandidaten(punkt, groesse, eigenes, rahmen) {
                    if platz.minX < 8 || platz.minY < 8 || platz.maxX > rahmen.width - 8 || platz.maxY > rahmen.height - 8 { continue }
                    let luft = platz.insetBy(dx: -6, dy: -6)
                    if belegt.contains(where: { stoesst($0, luft) }) || sperre.contains(where: { stoesst($0, luft) }) { continue }
                    if punktfelder.contains(where: { stoesst($0, platz) }) { continue }
                    let imWeg = stufe == 2 ? stoesst(eigenes, platz) : verdeckt(platz, schutzfelder, eigenes: i, streng: streng)
                    if imWeg { continue }
                    let linie = Linie(von: punkt, nach: ansatz(punkt, platz))
                    var kosten = hypot(linie.nach.x - punkt.x, linie.nach.y - punkt.y) + zuschlag
                    if belegt.contains(where: { kreuzt(linie, $0) }) || linien.contains(where: { kreuzt($0, platz) }) { kosten += 200 }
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

    /// Überlappen sich zwei Flächen? Berühren zählt nicht.
    static func stoesst(_ a: CGRect, _ b: CGRect) -> Bool {
        a.minX < b.maxX && b.minX < a.maxX && a.minY < b.maxY && b.minY < a.maxY
    }

    private static func verdeckt(_ platz: CGRect, _ schutzfelder: [CGRect?], eigenes: Int, streng: Bool) -> Bool {
        for (j, feld) in schutzfelder.enumerated() {
            guard let feld, streng || j == eigenes else { continue }
            if stoesst(feld, platz) { return true }
        }
        return false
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

    /// Läuft der Faden durch ein Schild?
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
    /// `mitte`: welcher Punkt des Fotos in die Mitte soll. `zoom`: 1 = gerade füllend.
    static func feld(bild: CGSize, rahmen: CGSize, mitte: CGPoint = CGPoint(x: 0.5, y: 0.5), zoom: CGFloat = 1) -> CGRect {
        guard bild.width > 0, bild.height > 0 else { return CGRect(origin: .zero, size: rahmen) }
        let s = max(rahmen.width / bild.width, rahmen.height / bild.height) * max(zoom, 1)
        let b = bild.width * s, h = bild.height * s
        let x = min(max(rahmen.width / 2 - mitte.x * b, rahmen.width - b), 0)
        let y = min(max(rahmen.height / 2 - mitte.y * h, rahmen.height - h), 0)
        return CGRect(x: x, y: y, width: b, height: h)
    }

    /// Nah an ein Ding heran: Es füllt höchstens 62 % des Rahmens, damit die Umgebung erkennbar bleibt.
    static func feld(bild: CGSize, rahmen: CGSize, auf lage: CGPoint, umfang: CGSize) -> CGRect {
        guard bild.width > 0, bild.height > 0, umfang.width > 0, umfang.height > 0 else { return feld(bild: bild, rahmen: rahmen, mitte: lage) }
        let fuellend = max(rahmen.width / bild.width, rahmen.height / bild.height)
        let nah = min(0.62 * rahmen.width / (umfang.width * bild.width), 0.62 * rahmen.height / (umfang.height * bild.height))
        guard fuellend > 0 else { return feld(bild: bild, rahmen: rahmen, mitte: lage) }
        return feld(bild: bild, rahmen: rahmen, mitte: lage, zoom: min(max(nah / fuellend, 1), 2.1))
    }

    static func punkt(_ lage: CGPoint, in feld: CGRect) -> CGPoint {
        CGPoint(x: feld.minX + lage.x * feld.width, y: feld.minY + lage.y * feld.height)
    }
}

/// Welchen Teil des Fotos ein Rahmen zeigt.
enum Ausschnitt: Equatable {
    /// Füllend um diesen Punkt.
    case mitte(CGPoint, zoom: CGFloat)
    /// Nah am Ding (Runde, aufgeklapptes Wort).
    case ding(CGPoint, CGSize)
    /// Mittig und nur so weit nach oben oder unten geschoben, dass dieser Punkt im Bild bleibt.
    case mitSicht(CGPoint)

    static let ganz = Ausschnitt.mitte(CGPoint(x: 0.5, y: 0.5), zoom: 1)

    func feld(bild: CGSize, rahmen: CGSize) -> CGRect {
        switch self {
        case .mitte(let punkt, let zoom): return Bildfeld.feld(bild: bild, rahmen: rahmen, mitte: punkt, zoom: zoom)
        case .mitSicht(let punkt):
            var feld = Bildfeld.feld(bild: bild, rahmen: rahmen, mitte: CGPoint(x: 0.5, y: 0.5), zoom: 1)
            let hoehe = feld.minY + punkt.y * feld.height
            let rand: CGFloat = 12
            if hoehe > rahmen.height - rand { feld.origin.y -= hoehe - (rahmen.height - rand) }
            if hoehe < rand { feld.origin.y += rand - hoehe }
            feld.origin.y = min(max(feld.origin.y, rahmen.height - feld.height), 0)
            return feld
        case .ding(let lage, let umfang): return Bildfeld.feld(bild: bild, rahmen: rahmen, auf: lage, umfang: umfang)
        }
    }
}

/// Foto mit Schildern an den Dingen. Füllt den Platz, den es bekommt.
struct SzenenFoto: View {
    let bild: UIImage?
    var schilder: [Schild] = []
    var ausschnitt: Ausschnitt = .ganz
    /// Schriftgröße der Schilder; ab 21 sind sie höher.
    var schrift: CGFloat = 16
    var punkt: CGFloat = 9
    /// Kleine Fotos: nur Punkte, keine Schilder.
    var nurPunkte = false
    /// Flächen im Rahmen, die frei bleiben (z. B. Schließen-Knopf).
    var sperre: [CGRect] = []
    /// Was VoiceOver zum Foto sagt; leer = das Foto ist nur Schmuck neben gleichem Text.
    var ansage = ""
    /// Schild oder Punkt antippen.
    var onTipp: ((UUID) -> Void)?

    var body: some View {
        GeometryReader { geo in
            let feld = ausschnitt.feld(bild: bild?.size ?? .zero, rahmen: geo.size)
            ZStack(alignment: .topLeading) {
                if let bild {
                    Image(uiImage: bild)
                        .resizable()
                        .frame(width: max(feld.width, 1), height: max(feld.height, 1))
                        .offset(x: feld.minX, y: feld.minY)
                } else {
                    Stil.fotoGrund
                }
                ebene(gelegt(feld, rahmen: geo.size))
            }
            .frame(width: geo.size.width, height: geo.size.height, alignment: .topLeading)
            .clipped()
            .contentShape(Rectangle())
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(ansage)
        .accessibilityAddTraits(.isImage)
        .accessibilityHidden(ansage.isEmpty)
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
        case .punkt, .sitzt: return nil
        case .unsicher: extra = 26
        case .richtig: extra = 24
        case .leer, .wort, .falsch: extra = 0
        }
        let font = UIFont.systemFont(ofSize: schrift, weight: .semibold)
        let breite = (schild.text as NSString).size(withAttributes: [.font: font]).width
        return CGSize(width: ceil(breite) + 24 + extra, height: schrift > 20 ? 44 : schrift * 2)
    }

    /// Schilder im sichtbaren Ausschnitt; was außerhalb liegt, entfällt.
    private func gelegt(_ feld: CGRect, rahmen: CGSize) -> [Gelegt] {
        let sichtbar = CGRect(origin: .zero, size: rahmen).insetBy(dx: 6, dy: 6)
        let paare = schilder
            .map { (schild: $0, punkt: Bildfeld.punkt($0.lage, in: feld)) }
            .filter { sichtbar.contains($0.punkt) }
        func versuch(_ schrift: CGFloat) -> [Gelegt] {
            let dinge = paare.map { paar -> Schilder.Ding in
                let ding = CGSize(width: paar.schild.umfang.width * feld.width, height: paar.schild.umfang.height * feld.height)
                return Schilder.Ding(punkt: paar.punkt, groesse: ding, schild: groesse(paar.schild, schrift: schrift),
                                     gefragt: paar.schild.zustand.gefragt)
            }
            let plaetze = Schilder.anordnen(dinge, rahmen: rahmen, sperre: sperre, notfalls: schrift <= 17)
            return zip(paare, plaetze).map { Gelegt(schild: $0.schild, punkt: $0.punkt, platz: $1, schrift: schrift) }
        }
        let normal = versuch(schrift)
        // Passt ein großes gefragtes Schild nirgends hin, werden alle kleiner, statt dass es fehlt.
        guard schrift > 17, normal.contains(where: { $0.platz == nil && $0.schild.zustand.gefragt }) else { return normal }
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
        return ZStack {
            linie.stroke(Color.black.opacity(0.28), lineWidth: 4)
            linie.stroke(teil.schild.zustand.rot ? Stil.fehlt : Color.white, lineWidth: 2.2)
        }
        .allowsHitTesting(false)
    }

    @ViewBuilder
    private func punktBild(_ teil: Gelegt) -> some View {
        let rot = teil.schild.zustand.rot
        let kreis = ZStack {
            if teil.schild.zustand == .sitzt {
                Circle().fill(Color.black.opacity(0.35)).frame(width: punkt + 5, height: punkt + 5)
                Circle().stroke(Color.white, lineWidth: 2).frame(width: punkt + 1, height: punkt + 1)
            } else {
                Circle().fill(Color.black.opacity(0.45)).frame(width: punkt + (rot ? 4.6 : 1), height: punkt + (rot ? 4.6 : 1))
                Circle().fill(Color.white).frame(width: punkt + (rot ? 3.6 : 0), height: punkt + (rot ? 3.6 : 0))
                if rot { Circle().fill(Stil.fehlt).frame(width: punkt, height: punkt) }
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
        let form = RoundedRectangle(cornerRadius: 7, style: .continuous)
        let rot = schild.zustand.rot
        return HStack(spacing: 6) {
            if schild.zustand != .leer {
                Text(schild.text)
                    .font(.system(size: schrift, weight: .semibold))
                    .foregroundStyle(rot ? Color.white : Stil.schildSchrift)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            if schild.zustand == .unsicher {
                Text(verbatim: "?")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: 20, height: 20)
                    .background(Circle().fill(Stil.schildSchrift))
            }
            if schild.zustand == .richtig {
                Image(systemName: "checkmark").font(.system(size: 15, weight: .bold)).foregroundStyle(Stil.schildHaken)
            }
        }
        .padding(.horizontal, 8)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(form.fill(rot ? Stil.fehlt : Color.white).shadow(color: .black.opacity(0.22), radius: 3, y: 1))
        .overlay(alignment: .bottom) {
            if schild.zustand == .leer {
                Capsule().fill(Color.white).frame(height: 2).padding(.horizontal, 11).padding(.bottom, 9)
            }
        }
    }
}

/// Quadratischer Ausschnitt um ein Ding, für Listen, Stapel und Rückmeldungen.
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

    static func feld(bild: CGSize, lage: CGPoint, umfang: CGSize, seite: CGFloat) -> CGRect {
        guard bild.width > 0, bild.height > 0 else { return CGRect(x: 0, y: 0, width: seite, height: seite) }
        let kleinere = min(umfang.width, umfang.height * bild.height / bild.width)
        let anteil = min(1, max(0.24, kleinere * 1.25))
        // Nie kleiner als füllend (sehr breite Bilder).
        let zoom = max(seite / anteil / bild.width, seite / min(bild.width, bild.height))
        let fuellend = seite / min(bild.width, bild.height)
        return Bildfeld.feld(bild: bild, rahmen: CGSize(width: seite, height: seite), mitte: lage, zoom: zoom / fuellend)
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
                   sperre: sperre, ansage: ansage(teile))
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
