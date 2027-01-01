import SwiftUI
import PhotoCore

// „Am Tisch“ mit Besuchen (neue Gestaltung): Maße, der Kamera-Block auf dem Tuch und die Zeilen der Liste „Letzte Besuche“.

/// Maße je Bildschirmhöhe. Auf jedem iPhone sind Kamera-Knopf und die ersten Besuche ohne Rollen zu sehen (getestet).
struct Besuchsmasse: Equatable {
    /// Der leere Teller auf dem Tuch.
    let teller: CGFloat
    /// Tuch über dem Teller und unter dem Knopf.
    let rand: CGFloat
    /// Zwischen Teller und Knopf.
    let abstand: CGFloat
    let unterWunsch: CGFloat
    let ueberListe: CGFloat
    /// So viele Besuche stehen in der Liste; alle anderen zeigt „Restaurants“.
    let besuche: Int

    static func fuer(hoehe: CGFloat) -> Besuchsmasse {
        if hoehe < 750 { return Besuchsmasse(teller: 76, rand: 10, abstand: 10, unterWunsch: 10, ueberListe: 2, besuche: 2) }
        if hoehe < 840 { return Besuchsmasse(teller: 88, rand: 14, abstand: 12, unterWunsch: 14, ueberListe: 6, besuche: 2) }
        if hoehe < 880 { return Besuchsmasse(teller: 100, rand: 16, abstand: 12, unterWunsch: 14, ueberListe: 8, besuche: 2) }
        return Besuchsmasse(teller: 124, rand: 20, abstand: 14, unterWunsch: 16, ueberListe: 10, besuche: 2)
    }

    /// Breite von Teller, Gabel und Messer zusammen (`Besteck`).
    var gedeck: CGFloat { teller * 1.24 + 2 * max(teller * 0.045, 9) }
}

/// Der gedeckte Platz für heute: Auf dem Tuch stehen der leere Teller, daneben auf einer weißen Karte der Allergiesatz, darunter der Kamera-Knopf.
struct Kamerablock<Knopf: View>: View {
    @ScaledMetric(relativeTo: .callout) private var schriftgroesse: CGFloat = 16
    let masse: Besuchsmasse
    let seitenbreite: CGFloat
    @ViewBuilder var knopf: Knopf

    /// Platz für den Satz: Seite ohne Ränder, Gedeck, Abstand und die Ränder der Karte.
    private var textbreite: CGFloat { seitenbreite - 48 - masse.gedeck - 14 - 28 }

    var body: some View {
        VStack(spacing: masse.abstand) {
            HStack(spacing: 14) {
                ZStack {
                    Besteck(durchmesser: masse.teller)
                    Teller(durchmesser: masse.teller) { EmptyView() }
                }
                .frame(width: masse.gedeck)
                .accessibilityHidden(true)
                satz
            }
            knopf
        }
        .padding(.horizontal, 24)
        .padding(.vertical, masse.rand)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background { Tischtuch() }
        .clipped()
    }

    /// Nie gekürzt, und so groß, dass kein Wort bricht. Die Karte ist auch im Dunkeln weiß, ihre Schrift also immer dunkel.
    private var satz: some View {
        let text: String = T("profile.ask")
        let groesse: CGFloat = Tellertext.passend(text, groesse: schriftgroesse, breite: textbreite * 0.94)
        return (Text(Image(systemName: "exclamationmark.triangle")) + Text(verbatim: " " + text))
            .font(.system(size: groesse, weight: .semibold))
            .foregroundStyle(Farbe.schwarz)
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .tischkarte()
            .environment(\.colorScheme, .light)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(text)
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
                if let nachfrage = eintrag.nachfrage {
                    hinweis(nachfrage, zeichen: "exclamationmark.triangle", gewicht: .semibold)
                } else if let urteil = eintrag.urteil {
                    hinweis(urteil, zeichen: eintrag.zeigtHaken ? "checkmark.circle.fill" : nil, gewicht: .regular)
                }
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

    /// Das Zeichen steht im Text, damit auch eine zweite Zeile die ganze Breite hat.
    private func hinweis(_ text: String, zeichen: String?, gewicht: Font.Weight) -> some View {
        let vorn: Text = zeichen.map { Text(Image(systemName: $0)) + Text(verbatim: " ") } ?? Text(verbatim: "")
        return (vorn + Text(text)).font(zeile.weight(gewicht))
    }
}
