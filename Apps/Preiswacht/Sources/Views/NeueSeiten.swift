import SwiftUI
import PhotoCore

// Neue Gestaltung (`LookVariant.bold`): der erste Preis ohne Plus und eine Shop-Seite ohne lesbaren Preis.

/// Der erste Preis ohne Plus: Die Seite sagt groß, wann geprüft wird, und zeigt, wie es weitergeht.
enum ErsterPreis {
    /// Nur, solange alles daran stimmt: eine Wache, die die App selbst prüft, mit Preis und Wunschpreis, der noch nicht erreicht ist.
    static func gilt(_ watches: [Watch], plus: Bool) -> Bool {
        guard !plus, watches.count == 1, let w = watches.first, Pruefstand.prueftSelbst(w), w.current != nil, w.targetPrice != nil else { return false }
        if case .left = PriceRules.status(w) { return true }
        return false
    }
}

/// „Zuletzt 9:41“ und rechts „Jetzt prüfen“.
struct ErstePruefzeile: View {
    let watches: [Watch]
    let pruefe: () -> Void
    @Environment(\.jetzt) private var now

    var body: some View {
        let laeuft: Bool = Laufend.shared.laeuft(watches)
        let stand = Pruefstand.zeile(watches, plus: false, hintergrund: false, laeuft: laeuft, now: now)
        let roh: String = laeuft ? stand.wann : (stand.zuletzt ?? "")
        let text: String = roh.prefix(1).uppercased() + String(roh.dropFirst())
        FlexRow {
            if !text.isEmpty {
                Text(text).schrift(.neben).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
            FlexGap()
            if !laeuft { Handlung(title: T("detail.check"), action: pruefe).accessibilityIdentifier("checkNow") }
        }
    }
}

/// Unter dem Bild des ersten Preises: drei kurze Schritte, dann, was Plus daran ändert.
struct ErsteSchritte: View {
    let watch: Watch
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("first.next")).schrift(.text, .semibold).foregroundStyle(Palette.ink).accessibilityAddTraits(.isHeader)
                .fixedSize(horizontal: false, vertical: true)
            VStack(alignment: .leading, spacing: typeSize.isAccessibilitySize ? 14 : 12) {
                Schritt(1, T("first.step1"))
                if let ziel = watch.targetPrice { Schritt(2, T("first.step2", ziel.money(watch.currency))) }
                Schritt(3, T("first.step3"))
            }
            .padding(.top, 10).padding(.bottom, 14)
            GaugeRule()
            FlexRow {
                Text(T("first.plus")).schrift(.neben).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true)
                FlexGap()
                Handlung(title: T("ich.plus")) { Kasse.shared.offen = true }
                    .fixedSize(horizontal: !typeSize.isAccessibilitySize, vertical: true)
                    .accessibilityIdentifier("seePlus")
            }
            .padding(.vertical, 12)
        }
    }
}

/// Ein nummerierter Schritt: Ziffer im Kreis, daneben ein kurzer Satz.
struct Schritt: View {
    let nummer: Int
    let text: String
    var mass = Mass()

    init(_ nummer: Int, _ text: String) {
        self.nummer = nummer
        self.text = text
    }

    var body: some View {
        let kreis: CGFloat = max(24, mass.line(.klein) + 6)
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Text(verbatim: "\(nummer)").schrift(.klein, .semibold).foregroundStyle(Palette.accent)
                .frame(width: kreis)
                .background { Circle().strokeBorder(Palette.accent, lineWidth: 1.5).frame(width: kreis, height: kreis) }
            Text(text).schrift(.text).foregroundStyle(Palette.ink).multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(nummer). \(text)")
    }
}

/// Die Shop-Seite nennt keinen lesbaren Preis: im Shop nachsehen und hier eintragen, sonst nichts. Danach folgt das gewohnte Formular.
struct OhnePreisForm: View {
    @Binding var f: Eingabe
    @Binding var tippt: Bool
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var typeSize

    /// - Parameter fertig: Der Preis wurde hier schon bestätigt. Wer ihn danach löscht, bleibt im Formular.
    static func gilt(_ f: Eingabe, way: AddWatchView.Way, tippt: Bool, fertig: Bool) -> Bool {
        guard way == .link, !fertig, f.hasDraft, f.varianten.isEmpty, ["blocked", "noPrice"].contains(f.befund) else { return false }
        guard !f.andereSeite(), f.adresse != nil else { return false }
        return tippt || !f.hatPreis
    }

    /// Ein anderer Link beginnt von vorn; „Neues Foto“ bleibt in Reichweite.
    static func neu(nach f: Eingabe) -> Eingabe {
        var neu = Eingabe()
        neu.hadPhoto = f.hadPhoto
        return neu
    }

    private var big: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Beim Tippen gehört der Platz über der Tastatur dem Feld.
            if !tippt, !big, !Screen.isSmall {
                PriceTag(text: "?", inhalt: .preis, ecke: f.shop.isEmpty ? nil : f.shop)
                    .scaleEffect(0.9).frame(width: 270, height: 171)
                    .frame(maxWidth: .infinity)
                    .padding(.bottom, 4)
            }
            Titel(T("noPrice.title"))
            if !tippt { erklaerung }
            Schritt(2, T("noPrice.enter")).padding(.top, 16)
            PreisFeld(titel: T("add.price"), text: $f.price, currency: $f.currency, tippt: $tippt)
                .onChange(of: f.price) { _, _ in f.preisGetippt() }
        }
    }

    private var erklaerung: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("add.unchecked") + " " + T("noPrice.kept")).schrift(.neben).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 6).padding(.bottom, 14)
            GaugeRule()
            FlexRow {
                Schritt(1, T("noPrice.look"))
                FlexGap()
                if let url = PriceRules.normalizedURL(f.link) {
                    Handlung(title: T("noPrice.open")) { openURL(url) }
                        .fixedSize(horizontal: !big, vertical: true)
                        .accessibilityIdentifier("openPage")
                }
            }
            .padding(.vertical, 8)
            .frame(minHeight: 56)
            GaugeRule()
        }
    }
}
