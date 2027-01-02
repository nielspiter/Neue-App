import SwiftUI
import PhotoCore

// „Am Tisch“ (neue Gestaltung): das große Tuch mit dem Gericht des letzten Besuchs, vor dem ersten Besuch mit dem leeren Teller.

/// Platz des großen Tellers auf dem Tuch. Reine Rechnung (getestet).
struct Tischplatz: Equatable {
    let mitte: CGPoint
    let durchmesser: CGFloat

    /// Das Tuch wird größer, wenn Platz ist, aber nie niedriger.
    static func mindesthoehe(bildschirm: CGFloat) -> CGFloat { bildschirm < 750 ? 200 : 240 }
    /// Breite des Schilds mit Gericht und Restaurant; die Mitte des Tellers bleibt frei.
    static func schildbreite(_ seitenbreite: CGFloat) -> CGFloat { seitenbreite * 0.54 }
    /// Platz unter dem Teller für „Symbolbild“.
    static let fuss: CGFloat = 36
    private static let oben: CGFloat = 14

    /// Rechts, leicht angeschnitten.
    static func gericht(in flaeche: CGSize, fuss: CGFloat = Tischplatz.fuss) -> Tischplatz {
        let frei: CGFloat = flaeche.height - oben - fuss
        let durchmesser: CGFloat = max(min(frei, flaeche.width * 0.8), 100)
        let x: CGFloat = flaeche.width + durchmesser * 0.13 - durchmesser / 2
        return Tischplatz(mitte: CGPoint(x: x, y: oben + frei / 2), durchmesser: durchmesser)
    }

    /// In der Mitte; links und rechts bleibt Platz für Gabel und Messer.
    static func leer(in flaeche: CGSize) -> Tischplatz {
        let durchmesser: CGFloat = max(min(flaeche.height - 36, flaeche.width * 0.68), 100)
        return Tischplatz(mitte: CGPoint(x: flaeche.width / 2, y: flaeche.height / 2), durchmesser: durchmesser)
    }
}

/// Das Tuch mit dem letzten Gericht: Schild links oben, der Teller groß rechts, unten „Alle Besuche“ und „Symbolbild“. Tippen öffnet den Besuch.
struct Besuchstisch: View {
    @ScaledMetric(relativeTo: .body) private var schriftmass: CGFloat = 1
    let eintrag: Besuchseintrag
    let tag: String
    let seitenbreite: CGFloat
    let mindesthoehe: CGFloat
    let onOpen: () -> Void
    let onShowAll: () -> Void

    private var fuss: CGFloat { Tischplatz.fuss * max(schriftmass, 1) }

    private var vorgelesen: String {
        let teile: [String] = [T("table.latest"), eintrag.vorgelesen(tag: tag)]
        let bildhinweis: [String] = eintrag.bild == nil ? [] : [T("bild.symbol")]
        return (teile + bildhinweis).joined(separator: ". ")
    }

    var body: some View {
        Button(action: onOpen) { szene }
            .buttonStyle(.plain)
            .accessibilityLabel(vorgelesen)
            .accessibilityIdentifier("table.visit")
            .overlay(alignment: .bottom) { fusszeile }
    }

    private var szene: some View {
        Besuchsschild(eintrag: eintrag, tag: tag, breite: Tischplatz.schildbreite(seitenbreite))
            .frame(maxWidth: Tischplatz.schildbreite(seitenbreite), alignment: .leading)
            .padding(.leading, 24)
            .padding(.top, 14)
            .padding(.bottom, fuss + 20)
            .frame(maxWidth: .infinity, minHeight: mindesthoehe, maxHeight: .infinity, alignment: .topLeading)
            .background { teller }
            .background { Tischtuch(zart: true) }
            .clipped()
            .contentShape(Rectangle())
    }

    private var teller: some View {
        GeometryReader { geo in
            let platz = Tischplatz.gericht(in: geo.size, fuss: fuss)
            Speiseteller(bild: eintrag.bild, durchmesser: platz.durchmesser, worte: [])
                .position(platz.mitte)
        }
    }

    private var fusszeile: some View {
        HStack(alignment: .bottom, spacing: 8) {
            Button(action: onShowAll) { alleBesuche }
                .buttonStyle(.plain)
                .accessibilityIdentifier("table.visits.all")
            Spacer(minLength: 0)
            if eintrag.bild != nil { bildhinweis }
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 8)
        // Alles auf dem Tuch ist auch im Dunkeln weiß, die Schrift darauf also immer dunkel.
        .environment(\.colorScheme, .light)
    }

    private var alleBesuche: some View {
        HStack(spacing: 6) {
            Text(T("table.visits.all")).font(.subheadline.weight(.semibold)).foregroundStyle(Farbe.schwarz)
            Pfeil()
        }
        .padding(.horizontal, 13)
        .padding(.vertical, 8)
        .background {
            Capsule().fill(.white).shadow(color: Farbe.schatten.opacity(0.14), radius: 5, y: 2)
        }
        .frame(minHeight: 44, alignment: .bottom)
        .contentShape(Rectangle())
    }

    /// Unter dem Teller, nie auf dem Essen.
    private var bildhinweis: some View {
        Text(T("bild.symbol"))
            .font(.footnote.weight(.medium))
            .foregroundStyle(Farbe.schwarz)
            .padding(.horizontal, 8)
            .padding(.vertical, 2)
            .background(.white.opacity(0.92), in: Capsule())
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}

/// Weißes Schild auf dem Tuch: „Zuletzt · Heute“, Gericht, Restaurant und was zu fragen ist. Nichts wird gekürzt, das Tuch wächst mit.
private struct Besuchsschild: View {
    @ScaledMetric(relativeTo: .body) private var schriftmass: CGFloat = 1
    let eintrag: Besuchseintrag
    let tag: String
    /// So breit darf das ganze Schild werden.
    let breite: CGFloat

    /// So groß, dass kein Wort bricht.
    private var namensgroesse: CGFloat {
        let platz: CGFloat = (breite - 2 * 13 - 16) * 0.94
        return Tellertext.passend(eintrag.gericht, groesse: 19 * min(schriftmass, 1.3), breite: platz)
    }

    var body: some View {
        HStack(alignment: .center, spacing: 8) {
            VStack(alignment: .leading, spacing: 2) {
                Text(T("table.latest") + " · " + tag).font(.footnote).foregroundStyle(Farbe.kartengrau)
                Text(eintrag.gericht).font(.system(size: namensgroesse, weight: .semibold))
                Text(eintrag.ort).font(.subheadline)
                Besuchshinweis(eintrag: eintrag, schrift: .subheadline)
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            Pfeil()
        }
        .foregroundStyle(Farbe.schwarz)
        .padding(.horizontal, 13)
        .padding(.vertical, 10)
        .background {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(.white)
                .shadow(color: Farbe.schatten.opacity(0.14), radius: 7, y: 3)
        }
        .environment(\.colorScheme, .light)
    }
}

/// Vor dem ersten Besuch: groß der leere, gedeckte Teller mit einem kurzen Satz darauf.
struct LeererTisch: View {
    @ScaledMetric(relativeTo: .body) private var schriftmass: CGFloat = 1
    let satz: String
    let mindesthoehe: CGFloat

    /// Schriftgröße auf dem Teller, auch in großer Schrift innerhalb des Rands.
    static func schrift(_ durchmesser: CGFloat, mass: CGFloat) -> CGFloat {
        min(max(durchmesser * 0.075, 17) * mass, durchmesser * 0.1)
    }

    var body: some View {
        GeometryReader { geo in
            let platz = Tischplatz.leer(in: geo.size)
            let d: CGFloat = platz.durchmesser
            ZStack {
                Tischtuch(zart: true)
                Besteck(durchmesser: d).position(platz.mitte)
                Teller(durchmesser: d) {
                    Tellertext(text: satz, groesse: Self.schrift(d, mass: schriftmass), breite: d * 0.6, zeilen: 4)
                        .frame(width: d * 0.72)
                }
                .position(platz.mitte)
            }
        }
        .frame(maxWidth: .infinity, minHeight: mindesthoehe, maxHeight: .infinity)
        .clipped()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(satz)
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
