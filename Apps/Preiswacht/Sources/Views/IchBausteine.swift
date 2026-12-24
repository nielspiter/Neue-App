import SwiftUI
import StoreKit
import PhotoCore

/// Abschnitt im Bereich „Ich“: Überschrift, Zeilen mit Haarlinien, kleiner Zusatz. Keine Karten, alles auf einer Kante.
struct IchTeil<Inhalt: View>: View {
    var titel: String?
    var fuss: String?
    var obenLinie = true
    let inhalt: Inhalt
    private let s = KassenStil.app

    init(_ titel: String? = nil, fuss: String? = nil, obenLinie: Bool = true, @ViewBuilder inhalt: () -> Inhalt) {
        self.titel = titel
        self.fuss = fuss
        self.obenLinie = obenLinie
        self.inhalt = inhalt()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if let titel {
                Text(titel).font(Typo.text(17, .semibold)).foregroundStyle(s.tinte).padding(.bottom, 8).accessibilityAddTraits(.isHeader)
            }
            if obenLinie { GaugeRule() }
            inhalt
            if let fuss {
                Text(fuss).font(s.klein).foregroundStyle(s.leise).fixedSize(horizontal: false, vertical: true).padding(.top, 16)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Zeile: Beschriftung links, Wert oder Schalter rechts. Nur lange Werte (`umbricht`) stehen bei sehr großer Schrift darunter.
struct IchZeile<Wert: View>: View {
    let titel: String
    let umbricht: Bool
    let wert: Wert
    @Environment(\.dynamicTypeSize) private var schriftgroesse
    private let s = KassenStil.app

    init(_ titel: String, umbricht: Bool = false, @ViewBuilder wert: () -> Wert) {
        self.titel = titel
        self.umbricht = umbricht
        self.wert = wert()
    }

    var body: some View {
        let anordnung = umbricht && schriftgroesse.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4))
                                                           : AnyLayout(HStackLayout(spacing: 12))
        VStack(spacing: 0) {
            anordnung {
                Text(titel).font(s.text).foregroundStyle(s.tinte).multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                wert.font(s.text)
            }
            .padding(.vertical, schriftgroesse.isAccessibilitySize ? 12 : 6)
            .frame(minHeight: 52)
            Rectangle().fill(s.linie).frame(height: 1)
        }
        .contentShape(Rectangle())
    }
}

/// Zeile, die etwas öffnet.
struct IchKnopf: View {
    let titel: String
    var warnt = false
    let aktion: () -> Void

    init(_ titel: String, warnt: Bool = false, aktion: @escaping () -> Void) {
        self.titel = titel
        self.warnt = warnt
        self.aktion = aktion
    }

    var body: some View {
        Button(action: aktion) { IchPfeilZeile(titel: titel, warnt: warnt) }.buttonStyle(.plain)
    }
}

struct IchPfeilZeile: View {
    let titel: String
    var warnt = false
    private let s = KassenStil.app

    var body: some View {
        // Der Pfeil bleibt in jeder Schriftgröße rechts neben dem Text.
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                Text(titel).font(s.text).foregroundStyle(s.tinte).multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: "chevron.right").font(.system(size: 13, weight: .semibold)).foregroundStyle(warnt ? s.tinte : s.leise)
            }
            .padding(.vertical, 6)
            .frame(minHeight: 52)
            Rectangle().fill(s.linie).frame(height: 1)
        }
        .contentShape(Rectangle())
    }
}

/// Zeile mit Auswahl (Sprache, Aussehen): der Wert steht ganz da, auch bei sehr großer Schrift, und beginnt an derselben Kante.
struct IchAuswahl<Wert: Hashable>: View {
    let titel: String
    @Binding var wahl: Wert
    let werte: [Wert]
    let name: (Wert) -> String
    @Environment(\.dynamicTypeSize) private var schriftgroesse
    private let s = KassenStil.app

    init(_ titel: String, wahl: Binding<Wert>, werte: [Wert], name: @escaping (Wert) -> String) {
        self.titel = titel
        _wahl = wahl
        self.werte = werte
        self.name = name
    }

    var body: some View {
        let gross = schriftgroesse.isAccessibilitySize
        IchZeile(titel, umbricht: true) {
            Menu {
                Picker(titel, selection: $wahl) {
                    ForEach(werte, id: \.self) { Text(name($0)).tag($0) }
                }
            } label: {
                HStack(spacing: gross ? 12 : 6) {
                    Text(name(wahl)).font(s.text).multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                    Image(systemName: "chevron.up.chevron.down").font(.system(size: gross ? 20 : 12, weight: .semibold))
                }
                .foregroundStyle(s.akzent)
                .frame(minHeight: gross ? 0 : 40)
                .contentShape(Rectangle())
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
                IchZeile(T("ich.plusActive")) {
                    Image(systemName: "checkmark").font(Typo.text(17, .medium)).foregroundStyle(Palette.accent).accessibilityHidden(true)
                }
            } else {
                IchKnopf(T("ich.plus")) { Kasse.shared.offen = true }
            }
            IchKnopf(T("ich.manage")) { verwalten = true }
            IchKnopf(T("ich.restore")) {
                Task { meldung = await core.purchases.restore() ? T("ich.plusActive") : T("pay.restore.none.title") }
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
    let onAllesLoeschen: () -> Void

    @Environment(CoreServices.self) private var core
    @Environment(\.openURL) private var openURL
    @State private var loeschen = false
    @State private var versionTipps = 0
    private let s = KassenStil.app

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            IchTeil(T("ich.help"), fuss: fuss) {
                if mitFotoDienst {
                    if core.hasAIConsent {
                        IchKnopf(T("ich.consent.withdraw", core.config.aiService.name)) { core.withdrawAIConsent() }
                    }
                    IchKnopf(T("ich.consent.privacy", core.config.aiService.name)) { openURL(core.config.aiService.privacy) }
                }
                IchKnopf(T("ich.policy")) { openURL(core.config.legal.privacy) }
                IchKnopf(T("ich.terms")) { openURL(core.config.legal.terms) }
                if let hilfe = core.config.legal.support { IchKnopf(T("ich.support")) { openURL(hilfe) } }
                IchKnopf(T("ich.delete"), warnt: true) { loeschen = true }
            }
            Text(T("ich.version", Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0"))
                .font(s.klein)
                .foregroundStyle(s.leise)
                .frame(maxWidth: .infinity, minHeight: 44)
                .contentShape(Rectangle())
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
                onAllesLoeschen()
                core.resetOnboarding()
            }
        } message: {
            Text(T("ich.delete.message"))
        }
    }
}
