import SwiftUI
import UIKit

/// Lage der Seite und des Markers in einem kleinen Fenster (Punkte, Ursprung oben links). Rein, damit sie sich prüfen lässt.
struct Ausschnittlage: Equatable {
    var seite: CGRect
    var marker: CGRect?

    /// `text`: der Bereich der gelesenen Zeilen, `zeile`: die gewählte Zeile, beides in Pixeln der Seite. Die Seite füllt immer die Breite;
    /// die gewählte Zeile liegt in der Mitte, soweit der Rand der Seite das zulässt.
    static func rechne(seite groesse: CGSize, text: CGRect, zeile: CGRect?, fenster: CGSize) -> Ausschnittlage {
        guard groesse.width > 0, groesse.height > 0 else { return Ausschnittlage(seite: .zero, marker: nil) }
        let ganz = fenster.width / groesse.width
        var faktor = max(ganz, fenster.width / max(text.width * 1.08, groesse.width * 0.4))
        // Eine sehr kurze Zeile darf nicht riesig werden.
        if let zeile, zeile.height > 0 { faktor = max(ganz, min(faktor, 24 / zeile.height)) }
        let breite = groesse.width * faktor, hoehe = groesse.height * faktor
        let x = min(0, max(fenster.width - breite, fenster.width / 2 - text.midX * faktor))
        let mitte = (zeile ?? text).midY * faktor
        let y = hoehe <= fenster.height ? (fenster.height - hoehe) / 2 : min(0, max(fenster.height - hoehe, fenster.height / 2 - mitte))
        let marker = zeile.map { z in
            CGRect(x: x + z.minX * faktor, y: y + z.minY * faktor, width: z.width * faktor, height: z.height * faktor)
                .insetBy(dx: -Markerlage.zeile.width, dy: -Markerlage.zeile.height)
                .intersection(CGRect(x: 2, y: 0, width: fenster.width - 4, height: fenster.height))
        }
        return Ausschnittlage(seite: CGRect(x: x, y: y, width: breite, height: hoehe), marker: marker.flatMap { $0.isNull ? nil : $0 })
    }
}

/// Der eigene Beleg über der Prüfung: ein Ausschnitt der Seite, der Marker auf der Zeile, die unten gerade gewählt ist.
/// Datenschutz: Gezeigt wird das Bild, das beim Prüfen ohnehin im Speicher liegt. Es wird nicht gespeichert und nicht übertragen.
struct BelegAusschnitt: View {
    let entwurf: Entwurf
    let feld: PruefFeld
    var hoehe: CGFloat = 140
    @Environment(\.accessibilityReduceMotion) private var ruhig

    var body: some View {
        let stelle = entwurf.belegStelle(feld)
        let nummer = stelle?.seite ?? entwurf.zeilen.first?.seite ?? 0
        if entwurf.seiten.indices.contains(nummer) {
            fenster(entwurf.seiten[nummer], text: entwurf.belegBereich(seite: nummer), zeile: stelle)
        }
    }

    private func fenster(_ bild: UIImage, text: CGRect, zeile: DokumentLeser.GeleseneZeile?) -> some View {
        GeometryReader { geo in
            let lage = Ausschnittlage.rechne(seite: bild.size, text: DokumentLeser.pixelRahmen(text, bildgroesse: bild.size),
                                             zeile: zeile.map { DokumentLeser.pixelRahmen($0.rahmen, bildgroesse: bild.size) }, fenster: geo.size)
            ZStack(alignment: .topLeading) {
                Color.white
                Image(uiImage: bild).resizable().interpolation(.high)
                    .frame(width: lage.seite.width, height: lage.seite.height)
                    .offset(x: lage.seite.minX, y: lage.seite.minY)
                if let m = lage.marker {
                    // Wie ein echter Textmarker: Die Schrift auf dem Foto bleibt schwarz.
                    Markerstrich().fill(Color(red: 0xCF / 255, green: 0xE8 / 255, blue: 0xF1 / 255))
                        .frame(width: m.width, height: m.height)
                        .offset(x: m.minX, y: m.minY)
                        .blendMode(.multiply)
                }
            }
            .frame(width: geo.size.width, height: geo.size.height, alignment: .topLeading)
            .compositingGroup()
            // Oben und unten läuft das Papier aus: Es ist ein Ausschnitt, keine halbe Zeile bleibt stehen.
            .overlay(alignment: .top) { auslauf(nach: .bottom).opacity(lage.seite.minY < -1 ? 1 : 0) }
            .overlay(alignment: .bottom) { auslauf(nach: .top).opacity(lage.seite.maxY > geo.size.height + 1 ? 1 : 0) }
            .clipped()
            .animation(ruhig ? nil : .easeInOut(duration: 0.25), value: lage)
        }
        .frame(height: hoehe)
        .clipShape(RoundedRectangle(cornerRadius: stil.radiusPapier, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: stil.radiusPapier, style: .continuous).strokeBorder(stil.papierRand, lineWidth: 1))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel([T("confirm.original"), zeile?.text].compactMap { $0 }.joined(separator: " "))
        .accessibilityAddTraits(.isImage)
    }

    private func auslauf(nach ende: UnitPoint) -> some View {
        LinearGradient(stops: [.init(color: .white, location: 0), .init(color: .white, location: 0.35), .init(color: .white.opacity(0), location: 1)],
                       startPoint: ende == .bottom ? .top : .bottom, endPoint: ende)
            .frame(height: 26)
    }
}
