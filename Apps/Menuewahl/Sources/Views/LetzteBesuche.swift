import SwiftUI
import PhotoCore

// „Am Tisch“ mit Besuchen (neue Gestaltung): Maße, die einzelnen Vorlieben, der letzte Besuch auf dem Tuch und die Zeilen der Liste „Letzte Besuche“.

/// Maße je Bildschirmhöhe. Auf jedem iPhone sind Kamera-Knopf und die ersten Besuche ohne Rollen zu sehen (getestet).
struct Besuchsmasse: Equatable {
    /// Der Teller des letzten Besuchs auf dem Tuch.
    let teller: CGFloat
    /// Tuch über und unter dem Teller.
    let rand: CGFloat
    /// Höhe des Kamera-Knopfs; er ist größer als alle anderen Knöpfe der App.
    let knopf: CGFloat
    let unterWunsch: CGFloat
    let ueberListe: CGFloat
    /// So viele Besuche sind zu sehen, der erste auf dem Tuch; alle anderen zeigt „Restaurants“.
    let besuche: Int

    static func fuer(hoehe: CGFloat) -> Besuchsmasse {
        if hoehe < 750 { return Besuchsmasse(teller: 92, rand: 8, knopf: 60, unterWunsch: 10, ueberListe: 0, besuche: 2) }
        if hoehe < 840 { return Besuchsmasse(teller: 104, rand: 10, knopf: 64, unterWunsch: 14, ueberListe: 4, besuche: 2) }
        if hoehe < 880 { return Besuchsmasse(teller: 116, rand: 12, knopf: 66, unterWunsch: 14, ueberListe: 4, besuche: 2) }
        return Besuchsmasse(teller: 128, rand: 14, knopf: 66, unterWunsch: 16, ueberListe: 6, besuche: 2)
    }
}

/// Eine einzelne Angabe („Lieber ohne Pilze“). Sie bricht nur um, wenn sie allein breiter ist als die Zeile.
struct Angabe: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.subheadline)
            .foregroundStyle(Farbe.tinte)
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(Farbe.grund, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
    }
}

/// Der letzte Besuch: sein Teller auf dem Tuch, daneben Restaurant, Tag, Gericht und Nachfrage oder Urteil.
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
                Besuchshinweis(eintrag: eintrag, schrift: .subheadline)
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            // Unter der Schrift verblassen die Linien des Tuchs.
            .background { Farbe.tuch.opacity(0.92).padding(-10).blur(radius: 8) }
            .frame(maxWidth: .infinity, alignment: .leading)
            Pfeil()
        }
        .foregroundStyle(Farbe.tinte)
        .padding(.horizontal, 24)
        .padding(.vertical, masse.rand)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background { Tischtuch() }
        .clipped()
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

/// Eine Zeile „Letzte Besuche“: kleiner Teller, Restaurant und Tag, Gericht, und was zu fragen ist. Alle Zeilen sind gleich gebaut.
struct LetzterBesuch: View {
    @Environment(\.dynamicTypeSize) private var schriftgrad
    let eintrag: Besuchseintrag
    let tag: String

    static let teller: CGFloat = 54
    private var isLarge: Bool { schriftgrad.isAccessibilitySize }

    var body: some View {
        HStack(spacing: 14) {
            if !isLarge { Speiseteller(bild: eintrag.bild, durchmesser: Self.teller) }
            VStack(alignment: .leading, spacing: 1) {
                if isLarge {
                    name
                    datum
                } else {
                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        name
                        Spacer(minLength: 0)
                        datum.fixedSize()
                    }
                }
                Text(eintrag.gericht).font(zeile)
                Besuchshinweis(eintrag: eintrag, schrift: zeile)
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

    private var zeile: Font { isLarge ? .body : .subheadline }
    private var name: some View { Text(eintrag.ort).font(.body.weight(.semibold)) }
    private var datum: some View { Text(tag).font(zeile).foregroundStyle(Farbe.neben) }
}
