import SwiftUI
import PhotoCore

// „Am Tisch“ (neue Gestaltung): das gedeckte Tuch mit dem Gericht des letzten Besuchs und an seiner Unterkante ein fester Block mit den Worten dazu.
// Vor dem ersten Besuch dasselbe mit leerem Teller und einem Satz.

/// Platz des Tellers auf dem Tuch: in der Mitte, ganz im Bild, links und rechts Platz für Gabel und Messer. Reine Rechnung (getestet).
struct Tischplatz: Equatable {
    let mitte: CGPoint
    let durchmesser: CGFloat

    /// So viel Tuch ist über dem Block mindestens zu sehen. Es wird größer, wenn Platz ist, aber nie niedriger.
    static func mindesthoehe(bildschirm: CGFloat) -> CGFloat { bildschirm < 750 ? 140 : 170 }
    /// Platz unter dem Teller für „Symbolbild“.
    static let fuss: CGFloat = 30
    /// Ohne Bild steht unter dem Teller nichts.
    static let fussOhneHinweis: CGFloat = 14
    /// So weit liegt der Block mit seinen runden Ecken über dem Tuch.
    static let ueberlappung: CGFloat = 18
    private static let oben: CGFloat = 10

    /// `flaeche`: das Tuch ohne den Teil unter dem Block.
    static func gericht(in flaeche: CGSize, fuss: CGFloat = Tischplatz.fuss) -> Tischplatz {
        let frei: CGFloat = flaeche.height - oben - fuss
        let durchmesser: CGFloat = max(min(frei, flaeche.width * 0.68), 90)
        return Tischplatz(mitte: CGPoint(x: flaeche.width / 2, y: oben + frei / 2), durchmesser: durchmesser)
    }
}

/// Tuch, Besteck und ein Teller, darunter klein „Symbolbild“. Das Tuch reicht bis unter die runden Ecken des Blocks.
private struct Gedeck: View {
    @ScaledMetric(relativeTo: .footnote) private var schriftmass: CGFloat = 1
    let bild: Beispielbild?
    let mindesthoehe: CGFloat

    private var fuss: CGFloat {
        bild == nil ? Tischplatz.fussOhneHinweis : Tischplatz.fuss * max(schriftmass, 1)
    }

    private var hoehe: CGFloat {
        let mehr: CGFloat = max(fuss - Tischplatz.fuss, 0)
        return mindesthoehe + mehr + Tischplatz.ueberlappung
    }

    var body: some View {
        GeometryReader { geo in
            let sichtbar = CGSize(width: geo.size.width, height: max(geo.size.height - Tischplatz.ueberlappung, 1))
            let platz = Tischplatz.gericht(in: sichtbar, fuss: fuss)
            ZStack {
                Tischtuch(zart: true)
                Besteck(durchmesser: platz.durchmesser).position(platz.mitte)
                Speiseteller(bild: bild, durchmesser: platz.durchmesser).position(platz.mitte)
                if bild != nil {
                    bildhinweis.position(x: sichtbar.width / 2, y: sichtbar.height - fuss / 2 + 1)
                }
            }
        }
        .frame(maxWidth: .infinity, minHeight: hoehe, maxHeight: .infinity)
        .clipped()
        .contentShape(Rectangle())
        .accessibilityHidden(true)
    }

    /// Unter dem Teller, nie auf dem Essen. Das Schild ist auch im Dunkeln weiß, die Schrift darauf also immer dunkel.
    private var bildhinweis: some View {
        Text(T("bild.symbol"))
            .font(.footnote.weight(.medium))
            .foregroundStyle(Farbe.schwarz)
            .lineLimit(1)
            .padding(.horizontal, 8)
            .padding(.vertical, 1)
            .background(.white.opacity(0.92), in: Capsule())
    }
}

private extension View {
    /// Fläche im Seitengrund mit runden oberen Ecken über die ganze Breite; sie liegt ein Stück über dem Tuch und endet mit einer feinen Linie.
    func tischblock() -> some View {
        let form = UnevenRoundedRectangle(topLeadingRadius: Tischplatz.ueberlappung, topTrailingRadius: Tischplatz.ueberlappung, style: .continuous)
        return frame(maxWidth: .infinity, alignment: .leading)
            .background {
                ZStack {
                    form.fill(Farbe.linie).offset(y: -1)
                    form.fill(Farbe.grund)
                }
            }
            .overlay(alignment: .bottom) { Haarlinie().padding(.horizontal, 24) }
            .padding(.top, -Tischplatz.ueberlappung)
    }
}

/// Das Tuch mit dem letzten Gericht, darunter der Block „Zuletzt · Heute“ mit Gericht, Restaurant und was zu fragen ist. Tippen öffnet den
/// Besuch, rechts oben im Block geht es zu „Alle Besuche“.
struct Besuchstisch: View {
    @ScaledMetric(relativeTo: .body) private var schriftmass: CGFloat = 1
    let eintrag: Besuchseintrag
    let tag: String
    let seitenbreite: CGFloat
    let mindesthoehe: CGFloat
    /// Kleines iPhone: etwas enger.
    let klein: Bool
    let onOpen: () -> Void
    let onShowAll: () -> Void

    private var oben: CGFloat { klein ? 10 : 14 }
    private var unten: CGFloat { klein ? 9 : 13 }

    private var vorgelesen: String {
        let teile: [String] = [T("table.latest"), eintrag.vorgelesen(tag: tag)]
        let bildhinweis: [String] = eintrag.bild == nil ? [] : [T("bild.symbol")]
        return (teile + bildhinweis).joined(separator: ". ")
    }

    /// So groß, dass kein Wort bricht. Platz: Seitenränder, Pfeil und Abstand.
    private var namensgroesse: CGFloat {
        let platz: CGFloat = max(seitenbreite - 48 - 24, 1) * 0.94
        let wunsch: CGFloat = (klein ? 20 : 22) * min(schriftmass, 1.3)
        return Tellertext.passend(eintrag.gericht, groesse: wunsch, breite: platz)
    }

    var body: some View {
        VStack(spacing: 0) {
            // Auch ein Tipp auf den Teller öffnet den Besuch; vorgelesen wird nur der Block.
            Gedeck(bild: eintrag.bild, mindesthoehe: mindesthoehe)
                .onTapGesture(perform: onOpen)
            Button(action: onOpen) { angaben }
                .buttonStyle(.plain)
                .accessibilityLabel(vorgelesen)
                .accessibilityIdentifier("table.visit")
                .overlay(alignment: .topTrailing) { alleKnopf }
                .tischblock()
        }
    }

    private var angaben: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(T("table.latest") + " · " + tag).font(.subheadline).foregroundStyle(Farbe.angabe)
                Spacer(minLength: 0)
                // Hält den Platz frei; der Knopf selbst liegt darüber.
                alleBesuche.hidden()
            }
            HStack(alignment: .center, spacing: 12) {
                gerichtUndOrt
                Spacer(minLength: 0)
                Pfeil()
            }
        }
        .multilineTextAlignment(.leading)
        .foregroundStyle(Farbe.tinte)
        .fixedSize(horizontal: false, vertical: true)
        .padding(.horizontal, 24)
        .padding(.top, oben)
        .padding(.bottom, unten)
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
    }

    private var gerichtUndOrt: some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(eintrag.gericht).font(.system(size: namensgroesse, weight: .semibold))
            Text(eintrag.ort).font(.subheadline)
            Besuchshinweis(eintrag: eintrag, schrift: .subheadline)
        }
    }

    private var alleKnopf: some View {
        Button(action: onShowAll) {
            alleBesuche
                .padding(.top, oben)
                .padding(.leading, 12)
                .padding(.trailing, 24)
                .frame(minHeight: 44, alignment: .top)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("table.visits.all"))
        .accessibilityIdentifier("table.visits.all")
    }

    private var alleBesuche: some View {
        HStack(alignment: .firstTextBaseline, spacing: 6) {
            Text(T("table.visits.all")).font(.subheadline.weight(.semibold)).foregroundStyle(Farbe.tinte)
            Pfeil()
        }
        .lineLimit(1)
        .fixedSize()
    }
}

/// Vor dem ersten Besuch: dieselbe Ordnung mit leerem, gedecktem Teller und einem kurzen Satz im Block.
struct LeererTisch: View {
    let satz: String
    let mindesthoehe: CGFloat
    let klein: Bool

    var body: some View {
        VStack(spacing: 0) {
            Gedeck(bild: nil, mindesthoehe: mindesthoehe)
            Text(satz)
                .font(.title3.weight(.semibold))
                .foregroundStyle(Farbe.tinte)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 24)
                .padding(.vertical, klein ? 12 : 16)
                .tischblock()
        }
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
