import SwiftUI
import PhotoCore

// „Am Tisch“ mit Besuchen (neue Gestaltung): Maße und die Zeilen der Liste „Letzte Besuche“, alle gleich gebaut.

/// Maße je Bildschirmhöhe. Auf jedem iPhone sind Kamera-Knopf und die ersten Besuche ohne Rollen zu sehen (getestet).
struct Besuchsmasse: Equatable {
    /// Der Teller jedes Besuchs.
    let teller: CGFloat
    /// Luft über und unter dem Teller.
    let rand: CGFloat
    /// Höhe des Kamera-Knopfs; er ist größer als alle anderen Knöpfe der App.
    let knopf: CGFloat
    let unterWunsch: CGFloat
    let ueberListe: CGFloat
    /// So viele Besuche sind zu sehen, alle gleich groß; die anderen zeigt „Restaurants“.
    let besuche: Int

    static func fuer(hoehe: CGFloat) -> Besuchsmasse {
        if hoehe < 750 { return Besuchsmasse(teller: 88, rand: 6, knopf: 60, unterWunsch: 10, ueberListe: 6, besuche: 2) }
        if hoehe < 840 { return Besuchsmasse(teller: 92, rand: 6, knopf: 64, unterWunsch: 14, ueberListe: 12, besuche: 2) }
        if hoehe < 880 { return Besuchsmasse(teller: 96, rand: 10, knopf: 66, unterWunsch: 14, ueberListe: 14, besuche: 2) }
        return Besuchsmasse(teller: 112, rand: 10, knopf: 66, unterWunsch: 18, ueberListe: 18, besuche: 2)
    }
}

/// Ein Besuch: sein Teller, daneben Restaurant, Tag, Gericht und Nachfrage oder Urteil.
struct Besuchsteller: View {
    let eintrag: Besuchseintrag
    let tag: String
    let masse: Besuchsmasse

    var body: some View {
        HStack(spacing: 16) {
            Speiseteller(bild: eintrag.bild, durchmesser: masse.teller, worte: [eintrag.tellerwort], schriftanteil: 0.13)
            VStack(alignment: .leading, spacing: 1) {
                Text(eintrag.ort).font(.body.weight(.semibold))
                Text(tag).font(.subheadline).foregroundStyle(Farbe.neben)
                Text(eintrag.gericht).font(.subheadline)
                // Was zu fragen ist, steht so groß da wie das Restaurant.
                Besuchshinweis(eintrag: eintrag, schrift: .body)
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            Pfeil()
        }
        .foregroundStyle(Farbe.tinte)
        // Ohne graue Fläche: Sie ließ den ersten Besuch wie ausgewählt aussehen.
        .padding(.vertical, masse.rand)
        .frame(maxWidth: .infinity)
        .contentShape(Rectangle())
    }
}

/// „Erst fragen: Nüsse“, sonst das Urteil. Das Zeichen steht im Text, damit auch eine zweite Zeile die ganze Breite hat.
struct Besuchshinweis: View {
    let eintrag: Besuchseintrag
    let schrift: Font

    var body: some View {
        if let nachfrage = eintrag.nachfrage {
            zeile(nachfrage, zeichen: "exclamationmark.triangle", gewicht: .semibold)
        } else if let urteil = eintrag.urteil {
            zeile(urteil, zeichen: eintrag.zeigtHaken ? "checkmark.circle.fill" : nil, gewicht: .regular)
        }
    }

    private func zeile(_ text: String, zeichen: String?, gewicht: Font.Weight) -> some View {
        let vorn: Text = zeichen.map { Text(Image(systemName: $0)) + Text(verbatim: " ") } ?? Text(verbatim: "")
        return (vorn + Text(text)).font(schrift.weight(gewicht))
    }
}

/// Ein Besuch in größter Schrift, nur in Worten: Restaurant, Tag, Gericht, und was zu fragen ist.
struct LetzterBesuch: View {
    let eintrag: Besuchseintrag
    let tag: String

    var body: some View {
        HStack(spacing: 14) {
            VStack(alignment: .leading, spacing: 1) {
                Text(eintrag.ort).font(.body.weight(.semibold))
                Text(tag).font(.body).foregroundStyle(Farbe.neben)
                Text(eintrag.gericht).font(.body)
                Besuchshinweis(eintrag: eintrag, schrift: .body)
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            Pfeil()
        }
        .foregroundStyle(Farbe.tinte)
        .padding(.vertical, 8)
        .contentShape(Rectangle())
    }
}
