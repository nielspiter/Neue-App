import SwiftUI
import StoreKit
import PhotoCore

/// Zeile im Bereich „Ich“, die etwas öffnet.
struct IchKnopf: View {
    let titel: String
    var farbe = Palette.ink
    var fett = false
    var pfeil = true
    let aktion: () -> Void

    init(_ titel: String, farbe: Color = Palette.ink, fett: Bool = false, pfeil: Bool = true, aktion: @escaping () -> Void) {
        self.titel = titel
        self.farbe = farbe
        self.fett = fett
        self.pfeil = pfeil
        self.aktion = aktion
    }

    var body: some View {
        Button(action: aktion) {
            Row {
                Text(titel).schrift(fett ? .t17b : .t17).foregroundStyle(farbe).multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
            } value: {
                if pfeil { Arrow() }
            }
        }
        .buttonStyle(.plain)
    }
}

/// Das Abo steht zuerst: ansehen oder „aktiv“, verwalten, wiederherstellen.
struct IchAbo: View {
    @Environment(CoreServices.self) private var core
    @State private var verwalten = false
    @State private var meldung: String?

    var body: some View {
        VStack(spacing: 0) {
            if core.purchases.hasAccess {
                Row(T("ich.plusActive")) { CheckMark(passed: true) }.accessibilityElement(children: .combine)
            } else {
                IchKnopf(T("ich.plus"), farbe: Palette.accent, fett: true) { Kasse.shared.open() }
            }
            IchKnopf(T("ich.manage")) { verwalten = true }
            IchKnopf(T("ich.restore")) {
                Task { meldung = Kasse.meldung(await core.purchases.restorePurchases()) }
            }
            Line()
        }
        .manageSubscriptionsSheet(isPresented: $verwalten)
        .alert(meldung ?? "", isPresented: Binding(get: { meldung != nil }, set: { if !$0 { meldung = nil } })) {
            Button { meldung = nil } label: { Text(verbatim: "OK") }
        }
    }
}

/// Datenblatt, Hilfe und Rechtliches: dieselben Wege wie im Kern, aber nur mit dem, was für diese App stimmt.
struct IchAllgemein<Zuerst: View>: View {
    /// `false`: Es ließ sich nicht löschen, dann beginnt die App auch nicht von vorn.
    let onAllesLoeschen: () -> Bool
    /// Zeilen der App vor den rechtlichen.
    @ViewBuilder let zuerst: () -> Zuerst

    @Environment(CoreServices.self) private var core
    @Environment(\.openURL) private var openURL
    @State private var loeschen = false
    @State private var versionTipps = 0

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionTitle(text: T("me.help"))
            zuerst()
            IchKnopf(T("ich.policy")) { openURL(core.config.legal.privacy) }
            IchKnopf(T("ich.terms")) { openURL(core.config.legal.terms) }
            if let hilfe = core.config.legal.support { IchKnopf(T("ich.support")) { openURL(hilfe) } }
            IchKnopf(T("ich.delete"), farbe: Palette.danger, fett: true, pfeil: false) { loeschen = true }
                .accessibilityIdentifier("deleteAll")
            Line()
            Note(text: T("me.datasheet.footer"))
            Note(text: T("ich.version", Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0"))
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
                if onAllesLoeschen() { core.resetOnboarding() }
            }
        } message: {
            Text(T("ich.delete.message"))
        }
    }
}
