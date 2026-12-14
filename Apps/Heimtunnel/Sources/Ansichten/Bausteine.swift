import SwiftUI

/// Abschnitts-Überschrift in Versalien mit Linie darunter.
struct Abschnitt<Inhalt: View>: View {
    let titel: String
    @ViewBuilder var inhalt: Inhalt

    var body: some View {
        VStack(alignment: .leading, spacing: HTStyle.Mass.eng) {
            Text(titel.uppercased(with: AppLanguageChoice.locale))
                .font(HTStyle.Schrift.abschnitt)
                .foregroundStyle(HTStyle.Farbe.leise)
                .accessibilityAddTraits(.isHeader)
            Rectangle().fill(HTStyle.Farbe.linie).frame(height: HTStyle.Mass.linie)
            inhalt
        }
        .padding(.top, HTStyle.Mass.abstand)
    }
}

/// Eine Zeugnis-Zeile: farbiger Balken links (Ampel) und ein ganzer Satz.
struct ZeugnisZeilenAnsicht: View {
    let zeile: ZeugnisZeile

    var body: some View {
        HStack(alignment: .top, spacing: HTStyle.Mass.eng + 4) {
            Rectangle()
                .fill(HTStyle.Farbe.ampel(zeile.ampel))
                .frame(width: HTStyle.Mass.ampelBalken)
                .accessibilityHidden(true)
            Text(T(zeile.textKey))
                .font(HTStyle.Schrift.zeile)
                .foregroundStyle(HTStyle.Farbe.text)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(Text(verbatim: "\(T(zeile.ampel.textKey)): \(T(zeile.textKey))"))
    }
}

/// Das WLAN-Zeugnis (Markenzeichen 2): drei Zeilen in Worten.
struct ZeugnisAnsicht: View {
    let befund: WLANBefund

    var body: some View {
        let z = WLANBewertung.zeugnis(befund)
        VStack(alignment: .leading, spacing: HTStyle.Mass.eng) {
            HStack(alignment: .firstTextBaseline) {
                Text(befund.name ?? T("check.unknownNetwork"))
                    .font(HTStyle.Schrift.zeileStark)
                    .foregroundStyle(HTStyle.Farbe.text)
                Spacer()
                Text(T(z.ampel.textKey))
                    .font(HTStyle.Schrift.klein.weight(.semibold))
                    .foregroundStyle(HTStyle.Farbe.ampel(z.ampel))
            }
            ForEach(Array(z.zeilen.enumerated()), id: \.offset) { _, zeile in
                ZeugnisZeilenAnsicht(zeile: zeile)
            }
            Text(T(z.empfehlungKey))
                .font(HTStyle.Schrift.klein)
                .foregroundStyle(HTStyle.Farbe.leise)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 2)
        }
    }
}

/// Hinweis „gehört zu Plus“ mit Knopf zur Bezahlseite.
struct PlusHinweis: View {
    let text: String
    let oeffnen: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: HTStyle.Mass.eng) {
            Text(text)
                .font(HTStyle.Schrift.zeile)
                .foregroundStyle(HTStyle.Farbe.text)
                .fixedSize(horizontal: false, vertical: true)
            Button(T("plus.show"), action: oeffnen)
                .buttonStyle(HTNebenKnopf())
        }
    }
}
