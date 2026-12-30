import SwiftUI
import StoreKit
import PhotoCore

/// Abschnitt im Bereich „Ich“: Überschrift und Zeilen mit Haarlinien, alles auf einer Kante.
struct IchTeil<Inhalt: View>: View {
    let titel: String?
    let inhalt: Inhalt

    init(_ titel: String? = nil, @ViewBuilder inhalt: () -> Inhalt) {
        self.titel = titel
        self.inhalt = inhalt()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if let titel {
                Text(titel).schrift(.text, .semibold).foregroundStyle(Palette.ink).padding(.bottom, 8).accessibilityAddTraits(.isHeader)
            }
            inhalt
            GaugeRule()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Zeile, die etwas öffnet: Text links, Pfeil rechts. Handlungen der App selbst sind türkis, Löschen steht in Warnfarbe ohne Pfeil.
struct IchPfeilZeile: View {
    enum Art { case normal, betont, warnt }
    let titel: String
    var zusatz: String? = nil
    var art: Art = .normal
    @Environment(\.dynamicTypeSize) private var schriftgroesse

    var body: some View {
        Zeile(titel: titel, zusatz: zusatz, farbe: art == .betont ? Palette.accent : art == .warnt ? Palette.up : Palette.ink, weight: art == .normal ? .regular : .medium,
              daneben: true) {
            if art != .warnt { Zeichen(art: .weiter, size: schriftgroesse.isAccessibilitySize ? 22 : 15, dick: 2.4).foregroundStyle(Palette.ghost) }
        }
    }
}

struct IchKnopf: View {
    let titel: String
    let zusatz: String?
    var art: IchPfeilZeile.Art = .normal
    let aktion: () -> Void

    init(_ titel: String, zusatz: String? = nil, art: IchPfeilZeile.Art = .normal, aktion: @escaping () -> Void) {
        self.titel = titel
        self.zusatz = zusatz
        self.art = art
        self.aktion = aktion
    }

    var body: some View { Button(action: aktion) { IchPfeilZeile(titel: titel, zusatz: zusatz, art: art) }.buttonStyle(.plain) }
}

/// Zeile mit Auswahl (Sprache, Aussehen): der Wert steht ganz da, bei sehr großer Schrift unter dem Namen.
struct IchAuswahl<Wert: Hashable>: View {
    let titel: String
    @Binding var wahl: Wert
    let werte: [Wert]
    let name: (Wert) -> String

    init(_ titel: String, wahl: Binding<Wert>, werte: [Wert], name: @escaping (Wert) -> String) {
        self.titel = titel
        _wahl = wahl
        self.werte = werte
        self.name = name
    }

    var body: some View {
        Zeile(titel: titel) {
            Menu {
                Picker(titel, selection: $wahl) {
                    ForEach(werte, id: \.self) { Text(name($0)).tag($0) }
                }
            } label: {
                HStack(spacing: 4) {
                    Text(name(wahl)).schrift(.text).multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
                    Doppelpfeil()
                }
                .foregroundStyle(Palette.accent).treffbar(11, 0)
            }
            .accessibilityLabel(titel)
            .accessibilityValue(name(wahl))
        }
    }
}

/// Das Abo steht zuerst: ansehen oder „aktiv“, verwalten, wiederherstellen.
struct IchAbo: View {
    @Environment(CoreServices.self) private var core
    @State private var verwalten = false
    @State private var meldung: String?

    var body: some View {
        IchTeil {
            if core.purchases.hasAccess {
                Zeile(titel: T("ich.plusActive"), daneben: true) { Zeichen(art: .haken, size: 20, dick: 2.4).foregroundStyle(Palette.accent) }
            } else {
                IchKnopf(T("ich.plus"), art: .betont) { Kasse.shared.offen = true }
            }
            IchKnopf(T("ich.manage")) { verwalten = true }
            IchKnopf(T("ich.restore")) {
                Task {
                    switch await core.purchases.restorePurchases() {
                    case .restored: meldung = T("ich.plusActive")
                    case .notFound: meldung = T("pay.restore.none.title")
                    case .unreachable: meldung = T("pay.restore.offline")
                    case .cancelled: break
                    }
                }
            }
        }
        .manageSubscriptionsSheet(isPresented: $verwalten)
        .alert(meldung ?? "", isPresented: Binding(get: { meldung != nil }, set: { if !$0 { meldung = nil } })) {
            Button { meldung = nil } label: { Text(verbatim: "OK") }
        }
    }
}

/// Datenschutz, Hilfe und Rechtliches: dieselben Wege wie im Kern, aber nur mit dem, was für diese App stimmt.
struct IchAllgemein: View {
    /// Kleiner Hinweis unter den Zeilen.
    let fuss: String
    /// Die App schickt Fotos an einen KI-Dienst: Zustimmung zeigen und zurücknehmen lassen.
    var mitFotoDienst = false
    /// Öffnet das Datenblatt der App: was auf dem iPhone bleibt und was es verlässt.
    let onDatenblatt: () -> Void
    /// `false`: Es ließ sich nicht löschen, dann bleibt alles, wie es ist.
    let onAllesLoeschen: () -> Bool

    @Environment(CoreServices.self) private var core
    @Environment(\.openURL) private var openURL
    @State private var loeschen = false
    @State private var versionTipps = 0

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            IchTeil(T("ich.help")) {
                // Eine Zeile statt eines Absatzes: Alles Weitere steht einen Tipp tiefer.
                IchKnopf(T("me.data"), zusatz: T("sheet.never.title") + ": " + T("me.sheet.never"), aktion: onDatenblatt).accessibilityIdentifier("dataSheet")
                if mitFotoDienst {
                    if core.hasAIConsent {
                        IchKnopf(T("ich.consent.withdraw", core.config.aiService.name)) { core.withdrawAIConsent() }
                    }
                    IchKnopf(T("ich.consent.privacy", core.config.aiService.name)) { openURL(core.config.aiService.privacy) }
                }
                IchKnopf(T("ich.policy")) { openURL(core.config.legal.privacy) }
                IchKnopf(T("ich.terms")) { openURL(core.config.legal.terms) }
                if let hilfe = core.config.legal.support { IchKnopf(T("ich.support")) { openURL(hilfe) } }
                IchKnopf(T("ich.delete"), art: .warnt) { loeschen = true }
            }
            Text(fuss).schrift(.klein).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true).padding(.top, 16)
            Text(T("ich.version", Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0"))
                .schrift(.klein)
                .foregroundStyle(Palette.muted)
                .frame(maxWidth: .infinity, minHeight: 44)
                .contentShape(Rectangle())
                .padding(.top, 12)
                .onTapGesture {
                    // Testzugang nur in TestFlight und Entwicklung (der Kern sperrt ihn sonst).
                    versionTipps += 1
                    guard versionTipps >= 7, core.purchases.canUseDeveloperUnlock else { return }
                    versionTipps = 0
                    core.purchases.setDeveloperUnlock(!core.purchases.developerUnlock)
                }
        }
        .confirmationDialog(T("ich.delete.title"), isPresented: $loeschen, titleVisibility: .visible) {
            Button(T("ich.delete.confirm"), role: .destructive) {
                if onAllesLoeschen() { core.resetOnboarding() }
            }
        } message: {
            Text(T("ich.delete.message"))
        }
    }
}
