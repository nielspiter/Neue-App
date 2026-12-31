import SwiftUI
import PhotoCore

/// Neue Gestaltung (`LookVariant.bold`) für zwei Seiten, auf denen noch etwas fehlt: das Ergebnis ohne Bestimmung und das Aufteilen
/// ohne Personen. Beide zeigen das eigene Stück und als gestrichelten Kreis den freien Platz.

/// Texte der Seite „noch nicht bestimmt“: was fehlt, warum es noch keinen Preis gibt und welches Foto dazugehört.
struct OffenesErgebnis: Equatable {
    let titel: String
    let grund: String
    let foto: Valuation.Fotowunsch

    init(_ analysis: AntiqueAnalysis) {
        let fehlt: CheckItem? = analysis.checklist.first { $0.status == "not_visible" }
        let id: String = fehlt?.id ?? ""
        let art: String = ["maker_mark", "signature", "hallmark"].contains(id) ? id : "other"
        titel = T("open.title.\(art)")
        // Ohne Angabe zur Sicherheit ist nur bekannt, dass der Preis fehlt.
        let unsicher: Bool = analysis.identification?.confidence == Certainty.low.rawValue
        grund = unsicher ? T("open.why.unsure") : T("open.why.value")
        let wunsch: Valuation.Fotowunsch = Valuation.fotowunsch(for: analysis)
        // Ohne Ort in der Prüfliste hilft meist die Marke oder die Unterseite.
        foto = wunsch.ort.isEmpty
            ? Valuation.Fotowunsch(titel: wunsch.titel, ort: T("open.place"), ganzerOrt: T("open.place")) : wunsch
    }
}

/// Das eigene Stück auf dem Brett, daneben der freie Platz für das fehlende Foto. Darunter beide Fotos als Zeilen: Die App beginnt eine
/// neue Einschätzung ohne das alte Bild, deshalb gehört das ganze Stück noch einmal dazu.
struct OffenerKopf: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let foto: StueckFoto
    let stueck: String
    let offen: OffenesErgebnis

    /// Höhe des Stücks: Überschrift, beide Zeilen und die Knöpfe bleiben im ersten Bild.
    static func hoehe(bildschirm: CGFloat) -> CGFloat {
        bildschirm < 750 ? 130 : min(max(bildschirm - 620, 180), 300)
    }

    private var gross: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(offen.titel).font(InvFont.head(30, relativeTo: .largeTitle)).foregroundStyle(Inv.ink)
                .accessibilityAddTraits(.isHeader)
            Text(offen.grund).font(InvFont.text(17)).foregroundStyle(Inv.blue).padding(.top, 4)
            if gross {
                StueckAufBrett(foto: foto, hoehe: 180).padding(.vertical, 16)
            } else {
                buehne.padding(.top, 14).padding(.bottom, 12)
            }
            Schrittzeile(zahl: 1, titel: T("open.whole"), text: stueck, betont: true)
            Schrittzeile(zahl: 2, titel: offen.foto.titel, text: offen.foto.ort, vorgelesen: offen.foto.ganzerOrt, betont: true)
            Text(T("open.both")).font(InvFont.text(13, relativeTo: .footnote)).foregroundStyle(Inv.blue).padding(.top, 10)
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.top, 6)
    }

    private var buehne: some View {
        let hoehe: CGFloat = Self.hoehe(bildschirm: Bildschirm.hoehe)
        let kreis: CGFloat = min(max(hoehe * 0.44, 88), 128)
        return StueckAufBrett(foto: foto, stelle: 0.33, hoehe: hoehe, breite: 180, tiefe: 30, kante: 11)
            .overlay(alignment: .bottomTrailing) {
                FreierPlatz(symbol: "camera", groesse: kreis)
                    .overlay(alignment: .topLeading) { Ziffer(zahl: 2) }
                    .padding(.trailing, 24)
                    .padding(.bottom, 24)
            }
            .overlay(alignment: .bottomLeading) { Ziffer(zahl: 1).padding(.leading, 14).padding(.bottom, 44) }
    }
}

/// Gestrichelter Kreis: Hier fehlt noch etwas. Was, steht immer daneben im Text.
struct FreierPlatz: View {
    let symbol: String
    let groesse: CGFloat

    var body: some View {
        Circle()
            .strokeBorder(Inv.blue.opacity(0.8), style: StrokeStyle(lineWidth: 1.5, dash: [5, 4]))
            .frame(width: groesse, height: groesse)
            .overlay {
                Image(systemName: symbol).font(.system(size: min(groesse * 0.4, 28), weight: .regular)).foregroundStyle(Inv.stamp)
            }
            .accessibilityHidden(true)
    }
}

/// Zeile mit schwarzer Ziffer, darunter eine feine Linie.
struct Schrittzeile: View {
    let zahl: Int
    let titel: String
    var text = ""
    /// Ganze Angabe für VoiceOver, wenn `text` gekürzt ist.
    var vorgelesen = ""
    var betont = false
    var luft: CGFloat = 12

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Ziffer(zahl: zahl)
            VStack(alignment: .leading, spacing: 0) {
                Text(titel).font(InvFont.text(17, weight: betont ? .semibold : .regular)).foregroundStyle(Inv.ink)
                if !text.isEmpty {
                    Text(text).font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.blue)
                        .accessibilityLabel(vorgelesen.isEmpty ? text : vorgelesen)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, 2)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.vertical, luft)
        .overlay(alignment: .bottom) { Rectangle().fill(Inv.line).frame(height: 1) }
        .accessibilityElement(children: .combine)
    }
}

/// „Nachlass aufteilen“ ohne Personen: die eigenen Stücke auf dem Brett, darunter zwei leere Plätze für die Namen und die drei Schritte.
struct TeilungAnfang: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let stuecke: [Schaustueck]
    /// Alle Stücke, die sich aufteilen lassen.
    let anzahl: Int
    let onName: () -> Void

    /// Höhe des größten Stücks und Größe der freien Plätze, damit die Schritte im ersten Bild bleiben.
    static func masse(bildschirm: CGFloat) -> (stueck: CGFloat, platz: CGFloat) {
        if bildschirm < 750 { return (72, 46) }
        if bildschirm < 880 { return (108, 64) }
        return (160, 84)
    }

    /// Höchstens drei Stücke mit Foto.
    static func auswahl(_ stuecke: [Schaustueck]) -> [Schaustueck] { Array(stuecke.lazy.filter { !$0.foto.fehlt }.prefix(3)) }

    /// „6 Stücke sind noch offen.“ oder dass es noch nichts gibt, dazu immer, wo die Namen bleiben.
    static func satz(anzahl: Int) -> String {
        let erst: String = anzahl == 0 ? T("split.empty") : TZ("split.open.count", anzahl, anzahl)
        return erst + " " + T("split.names.private")
    }

    private var gross: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        let masse = Self.masse(bildschirm: Bildschirm.hoehe)
        let gezeigt = Self.auswahl(stuecke)
        let klein: Bool = Bildschirm.hoehe < 750
        VStack(alignment: .leading, spacing: 0) {
            Text(T("split.intro.title")).font(InvFont.head(30, relativeTo: .largeTitle)).foregroundStyle(Inv.ink)
                .accessibilityAddTraits(.isHeader)
            Text(Self.satz(anzahl: anzahl)).font(InvFont.text(17)).foregroundStyle(Inv.blue).padding(.top, 4)
            if !gezeigt.isEmpty {
                brett(gezeigt, hoehe: masse.stueck).padding(.top, klein ? 8 : 14)
            }
            if !gross {
                HStack(spacing: 20) {
                    namensplatz(masse.platz)
                    // Führt zum selben Eintrag; vorgelesen genügt einer.
                    namensplatz(masse.platz).accessibilityHidden(true)
                }
                .padding(.top, klein ? 8 : 18)
            }
            VStack(spacing: 0) {
                Schrittzeile(zahl: 1, titel: T("split.step.1"), luft: klein ? 7 : 12)
                Schrittzeile(zahl: 2, titel: T("split.step.2"), luft: klein ? 7 : 12)
                Schrittzeile(zahl: 3, titel: T("split.step.3"), luft: klein ? 7 : 12)
            }
            .padding(.top, gross ? 16 : 4)
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private func brett(_ gezeigt: [Schaustueck], hoehe: CGFloat) -> some View {
        ZStack(alignment: .bottom) {
            Preisbrett(tiefe: 24, kante: 9)
            HStack(alignment: .bottom, spacing: 8) {
                ForEach(gezeigt) { stueck in
                    StueckAufBrett(foto: stueck.foto, brett: false, hoehe: hoehe, breite: 104, mass: stueck.mass)
                }
            }
            .padding(.horizontal, 10)
            .padding(.bottom, 18)
        }
        .accessibilityHidden(true)
    }

    private func namensplatz(_ groesse: CGFloat) -> some View {
        Button(action: onName) {
            VStack(spacing: 6) {
                ZStack(alignment: .bottom) {
                    Preisbrett(tiefe: 20, kante: 8)
                    FreierPlatz(symbol: "person", groesse: groesse).padding(.bottom, 17)
                }
                Text(T("split.name.enter")).font(InvFont.text(15, relativeTo: .subheadline, weight: .semibold)).foregroundStyle(Inv.stamp)
                    .multilineTextAlignment(.center)
                    .padding(.vertical, 4)
            }
            .frame(maxWidth: .infinity, minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
