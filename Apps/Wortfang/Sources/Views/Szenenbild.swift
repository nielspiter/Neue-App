import SwiftUI
import UIKit
import PhotoCore

/// Ein Wortschild im Foto: weißes Schild am Faden, roter Punkt am Ding. Gekonnte Wörter zeigen nur noch den Punkt.
struct Schild: Identifiable, Equatable {
    let id: UUID
    let text: String
    let lage: CGPoint
    var umgeklappt = false

    /// Schilder einer Szene; Wörter ohne Ding im Bild bekommen keines.
    static func aus(_ words: [WordCard]) -> [Schild] {
        words.compactMap { word in
            word.lage.map { Schild(id: word.id, text: word.display, lage: $0, umgeklappt: word.sitzt) }
        }
    }

    static func aus(_ words: [CaughtWord]) -> [Schild] {
        words.compactMap { word in word.lage.map { Schild(id: word.id, text: word.display, lage: $0) } }
    }
}

/// Legt die Wortschilder so in den Rahmen, dass keines ein anderes Schild oder einen Punkt verdeckt.
enum Schilder {
    static let schrift = UIFont.systemFont(ofSize: 15, weight: .semibold)

    static func groesse(_ text: String) -> CGSize {
        let mass = (text as NSString).size(withAttributes: [.font: schrift])
        return CGSize(width: ceil(mass.width) + 18, height: ceil(mass.height) + 10)
    }

    /// Rechteck je Punkt oder `nil`, wenn kein freier Platz da ist (dann bleibt nur der Punkt).
    static func anordnen(punkte: [CGPoint], groessen: [CGSize], rahmen: CGSize) -> [CGRect?] {
        let feld = CGRect(origin: .zero, size: rahmen).insetBy(dx: 6, dy: 6)
        let punktFelder = punkte.map { CGRect(x: $0.x - 7, y: $0.y - 7, width: 14, height: 14) }
        var belegt: [CGRect] = []
        return zip(punkte, groessen).map { punkt, groesse -> CGRect? in
            for platz in kandidaten(punkt, groesse, feld) {
                guard feld.contains(platz) else { continue }
                if belegt.contains(where: { $0.insetBy(dx: -4, dy: -4).intersects(platz) }) { continue }
                if punktFelder.contains(where: { $0.intersects(platz) }) { continue }
                belegt.append(platz)
                return platz
            }
            return nil
        }
    }

    /// Mögliche Plätze: zuerst nah über dem Ding, dann darunter und daneben, danach weiter weg.
    private static func kandidaten(_ p: CGPoint, _ g: CGSize, _ feld: CGRect) -> [CGRect] {
        var liste: [CGRect] = []
        for abstand in [CGFloat(16), 28, 44, 64, 88] {
            let oben = p.y - abstand - g.height
            let unten = p.y + abstand
            for versatz in [CGFloat(0), -0.5, 0.5] {
                let roh = p.x - g.width / 2 + versatz * g.width
                let x = min(max(roh, feld.minX), max(feld.maxX - g.width, feld.minX))
                liste.append(CGRect(origin: CGPoint(x: x, y: oben), size: g))
                liste.append(CGRect(origin: CGPoint(x: x, y: unten), size: g))
            }
            liste.append(CGRect(origin: CGPoint(x: p.x + abstand, y: p.y - g.height / 2), size: g))
            liste.append(CGRect(origin: CGPoint(x: p.x - abstand - g.width, y: p.y - g.height / 2), size: g))
        }
        return liste
    }
}

/// Bild einer Szene (eigenes Foto oder Zeichnung des Startpakets) mit Wortschildern an den Dingen.
struct SzenenFoto: View {
    let bild: UIImage?
    let schilder: [Schild]
    var hoehe: CGFloat = 280
    /// Ganz zeigen (Szene, Ergebnis) statt füllend beschnitten (Vorschau).
    var ganz = false
    /// Schild antippen (z. B. Wort anhören); ohne Aktion sind die Schilder nur Bild.
    var onTipp: ((UUID) -> Void)?

    var body: some View {
        inhalt
            .clipped()
            .accessibilityHidden(true)
    }

    @ViewBuilder
    private var inhalt: some View {
        if let bild {
            if ganz {
                // Schilder auf das Bild selbst legen, nicht auf den breiteren Rahmen: sonst stehen sie neben den Dingen.
                Image(uiImage: bild)
                    .resizable()
                    .scaledToFit()
                    .overlay { ebene(fuellend: nil) }
                    .frame(maxWidth: .infinity, maxHeight: hoehe)
            } else {
                Color.clear
                    .frame(maxWidth: .infinity)
                    .frame(height: hoehe)
                    .background { Image(uiImage: bild).resizable().scaledToFill() }
                    .clipped()
                    .overlay { ebene(fuellend: bild.size) }
            }
        } else {
            Stil.fotoGrund.frame(maxWidth: .infinity).frame(height: hoehe)
        }
    }

    private struct Gelegt: Identifiable {
        let id: UUID
        let text: String
        let punkt: CGPoint
        let platz: CGRect?
    }

    /// Schilder im sichtbaren Ausschnitt; was außerhalb liegt, entfällt.
    private func gelegt(_ rahmen: CGSize, bild: CGSize?) -> [Gelegt] {
        let sichtbar = CGRect(origin: .zero, size: rahmen).insetBy(dx: 8, dy: 8)
        let paare = schilder.map { ($0, Self.punkt($0.lage, rahmen: rahmen, bild: bild)) }.filter { sichtbar.contains($0.1) }
        let mitText = paare.filter { !$0.0.umgeklappt }
        let nurPunkt = paare.filter { $0.0.umgeklappt }
        let alle = mitText + nurPunkt
        let plaetze = Schilder.anordnen(punkte: alle.map { $0.1 },
                                        groessen: alle.map { $0.0.umgeklappt ? .zero : Schilder.groesse($0.0.text) },
                                        rahmen: rahmen)
        return zip(alle, plaetze).map { paar, platz in
            Gelegt(id: paar.0.id, text: paar.0.text, punkt: paar.1, platz: paar.0.umgeklappt ? nil : platz)
        }
    }

    /// `fuellend`: Größe des Bildes, das den Rahmen füllend beschnitten zeigt; die Lage wird auf den Ausschnitt umgerechnet.
    private func ebene(fuellend bildGroesse: CGSize?) -> some View {
        GeometryReader { geo in
            let teile = gelegt(geo.size, bild: bildGroesse)
            ZStack(alignment: .topLeading) {
                ForEach(teile) { teil in
                    if let platz = teil.platz { faden(von: teil.punkt, zu: platz) }
                }
                ForEach(teile) { teil in
                    Circle()
                        .fill(Stil.schildPunkt)
                        .frame(width: 9, height: 9)
                        .padding(2)
                        .background(Circle().fill(Color.white))
                        .position(teil.punkt)
                        .allowsHitTesting(false)
                }
                ForEach(teile) { teil in
                    if let platz = teil.platz { schild(teil.text, id: teil.id).position(x: platz.midX, y: platz.midY) }
                }
            }
        }
    }

    private func faden(von punkt: CGPoint, zu platz: CGRect) -> some View {
        let ziel = CGPoint(x: min(max(punkt.x, platz.minX + 8), platz.maxX - 8), y: min(max(punkt.y, platz.minY), platz.maxY))
        let linie = Path { pfad in
            pfad.move(to: punkt)
            pfad.addLine(to: ziel)
        }
        return ZStack {
            linie.stroke(Color.white.opacity(0.85), lineWidth: 3.5)
            linie.stroke(Stil.schildSchrift, lineWidth: 1.5)
        }
        .allowsHitTesting(false)
    }

    @ViewBuilder
    private func schild(_ text: String, id: UUID) -> some View {
        let form = RoundedRectangle(cornerRadius: 7, style: .continuous)
        let etikett = Text(text)
            .font(.system(size: 15, weight: .semibold))
            .foregroundStyle(Stil.schildSchrift)
            .fixedSize()
            .padding(.horizontal, 9)
            .padding(.vertical, 5)
            .background(form.fill(Color.white).shadow(color: .black.opacity(0.18), radius: 3, y: 1))
        if let onTipp {
            Button { onTipp(id) } label: { etikett.contentShape(Rectangle()) }.buttonStyle(.plain)
        } else {
            etikett.allowsHitTesting(false)
        }
    }

    /// Lage (0…1 im Foto) → Punkt im Rahmen. Ohne Bildgröße deckt das Bild den Rahmen genau ab.
    static func punkt(_ lage: CGPoint, rahmen: CGSize, bild: CGSize?) -> CGPoint {
        guard let bild, bild.width > 0, bild.height > 0 else {
            return CGPoint(x: rahmen.width * lage.x, y: rahmen.height * lage.y)
        }
        let massstab = max(rahmen.width / bild.width, rahmen.height / bild.height)
        let breite = bild.width * massstab, hoehe = bild.height * massstab
        return CGPoint(x: (rahmen.width - breite) / 2 + lage.x * breite, y: (rahmen.height - hoehe) / 2 + lage.y * hoehe)
    }
}

/// Ausschnitt um das gesuchte Ding (Tagesrunde), mit demselben roten Punkt wie auf den Schildern.
struct BildAusschnitt: View {
    let bild: UIImage
    let lage: CGPoint
    var hoehe: CGFloat = 170
    /// Anteil des Bildes, der mindestens zu sehen ist.
    static let anteil: CGFloat = 0.6

    var body: some View {
        GeometryReader { geo in
            let feld = Self.feld(lage: lage, rahmen: geo.size, bild: bild.size)
            ZStack(alignment: .topLeading) {
                Image(uiImage: bild)
                    .resizable()
                    .frame(width: feld.width, height: feld.height)
                    .offset(x: feld.minX, y: feld.minY)
                Circle()
                    .fill(Stil.schildPunkt)
                    .frame(width: 13, height: 13)
                    .padding(3)
                    .background(Circle().fill(Color.white).shadow(color: .black.opacity(0.25), radius: 3))
                    .position(x: feld.minX + lage.x * feld.width, y: feld.minY + lage.y * feld.height)
            }
            .frame(width: geo.size.width, height: geo.size.height, alignment: .topLeading)
            .clipped()
        }
        .frame(height: hoehe)
        .clipShape(RoundedRectangle(cornerRadius: Stil.radius, style: .continuous))
        .accessibilityHidden(true)
    }

    /// Wo das vergrößerte Bild liegt: das Ding möglichst in der Mitte, ohne leeren Rand.
    static func feld(lage: CGPoint, rahmen: CGSize, bild: CGSize) -> CGRect {
        guard bild.width > 0, bild.height > 0 else { return CGRect(origin: .zero, size: rahmen) }
        let massstab = max(rahmen.width / (bild.width * anteil), rahmen.height / (bild.height * anteil))
        let breite = bild.width * massstab, hoehe = bild.height * massstab
        let x = min(max(rahmen.width / 2 - lage.x * breite, rahmen.width - breite), 0)
        let y = min(max(rahmen.height / 2 - lage.y * hoehe, rahmen.height - hoehe), 0)
        return CGRect(x: x, y: y, width: breite, height: hoehe)
    }
}

/// Bild mit Wortschildern in der Lernsprache für Begrüßung, Plan und Bezahlseite.
struct WillkommensBild: View {
    var szene = "kueche"
    var hoehe: CGFloat = 220
    /// Höchstens so viele Schilder.
    var schilder = 5
    /// Lernsprache; ohne Angabe die eingestellte.
    var sprache: String?
    @State private var teile: [Schild] = []

    var body: some View {
        SzenenFoto(bild: StartBild.bild(szene), schilder: teile, hoehe: hoehe)
            .clipShape(RoundedRectangle(cornerRadius: Stil.radius, style: .continuous))
            .onAppear { if teile.isEmpty { teile = laden() } }
    }

    private func laden() -> [Schild] {
        var lern = sprache ?? Lernsprache.code
        // Vor der Wahl der Lernsprache nicht ausgerechnet die eigene Sprache zeigen.
        if sprache == nil && lern == AppSprache.code { lern = lern == "it" ? "es" : "it" }
        let szenen = Startpaket.laden()?.szenen(lernsprache: lern, muttersprache: "en", now: CoreClock.now) ?? []
        guard let passend = szenen.first(where: { $0.starterID == szene }) else { return [] }
        return Array(Schild.aus(passend.words).prefix(schilder))
    }
}
