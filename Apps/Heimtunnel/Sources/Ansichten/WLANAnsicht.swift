import SwiftUI

/// WLAN-Prüfung, Entwurf „Zeugnis mit Herkunft je Aussage“ (Fassung 2): Prüfzeit klein, WLAN-Name groß und leicht,
/// Urteil als ein Satz mit Statuspunkt, darunter Befunde an Haarlinien mit „Woher wir das wissen“ rechts (Grotesk statt Mono),
/// Besuche als Satz, unten der Knopf mit festem Ziel. Bei vermuteter Anmeldeseite (Zweitprüfer: Entwurf 4) drei Schritte
/// an einer feinen Linie. Wird von „Unterwegs“ aus geöffnet.
struct WLANAnsicht: View {
    @EnvironmentObject private var daten: AppDaten
    @EnvironmentObject private var tunnel: TunnelController
    @EnvironmentObject private var plus: PlusStore
    let zeigeEinrichten: () -> Void
    let zeigeBezahlseite: () -> Void
    /// Aufgeklappte Prüfpunkte (Titel).
    @State private var offen: Set<String> = []
    @State private var wieOffen = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                kopf
                    .padding(.horizontal, HTStyle.Mass.rand)
                    .padding(.top, 6)
                if daten.pruefungLaeuft {
                    HStack(spacing: HTStyle.Mass.eng) {
                        ProgressView()
                        Text(T("check.running")).font(HTStyle.Schrift.zeile).foregroundStyle(HTStyle.Farbe.text)
                    }
                    .frame(minHeight: HTStyle.Mass.minZiel)
                    .padding(.horizontal, HTStyle.Mass.rand)
                    .padding(.top, HTStyle.Mass.abstand)
                } else if let befund = daten.letzterBefund {
                    urteil(befund)
                        .padding(.horizontal, HTStyle.Mass.rand)
                        .padding(.top, 14)
                    if befund.anmeldeseite == .vermutet {
                        anmeldeSchritte
                            .padding(.horizontal, HTStyle.Mass.rand)
                            .padding(.top, 26)
                    }
                    protokoll(befund)
                        .padding(.horizontal, HTStyle.Mass.rand)
                        .padding(.top, 26)
                    vertrauenZeile(befund)
                        .padding(.horizontal, HTStyle.Mass.rand)
                        .padding(.top, HTStyle.Mass.eng)
                } else {
                    Text(T("check.intro"))
                        .font(HTStyle.Schrift.satz)
                        .foregroundStyle(HTStyle.Farbe.leise)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal, HTStyle.Mass.rand)
                        .padding(.top, HTStyle.Mass.abstand)
                }

                pruefKnopf
                    .padding(.horizontal, HTStyle.Mass.rand)
                    .padding(.top, HTStyle.Mass.eng)

                DisclosureGroup(isExpanded: $wieOffen) {
                    VStack(alignment: .leading, spacing: 4) {
                        erklaerung("check.how.enc")
                        erklaerung("check.how.portal")
                        erklaerung("check.how.home")
                        erklaerung("check.how.name")
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                } label: {
                    Text(T("check.how"))
                        .font(HTStyle.Schrift.zeileMittel)
                        .foregroundStyle(HTStyle.Farbe.text)
                        .frame(minHeight: HTStyle.Mass.minZiel)
                }
                .tint(HTStyle.Farbe.leise)
                .padding(.horizontal, HTStyle.Mass.rand)
            }
            .padding(.bottom, HTStyle.Mass.abstand)
        }
        .background(HTStyle.Farbe.grund)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            unten
                .padding(.horizontal, HTStyle.Mass.randFeld)
                .padding(.top, 6)
                .padding(.bottom, 12)
                .background(HTStyle.Farbe.grund)
        }
        .toolbar(.visible, for: .navigationBar)
        .toolbarBackground(HTStyle.Farbe.grund, for: .navigationBar)
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: Unten: Hauptknopf oder „Zuerst anmelden“ (Astra 2-a)

    /// Anmeldeseite erkannt und kein Tunnel: erst anmelden, dann „Erneut prüfen“ als Hauptknopf.
    private var zuerstAnmelden: Bool {
        guard let b = daten.letzterBefund, !daten.pruefungLaeuft else { return false }
        return b.anmeldeseite == .vermutet && tunnel.zustand != .verbunden && tunnel.zustand != .verbindet
    }

    @ViewBuilder
    private var unten: some View {
        if zuerstAnmelden {
            VStack(alignment: .leading, spacing: 4) {
                Text(T("check.portal.first"))
                    .font(HTStyle.Schrift.zeilenTitel)
                    .foregroundStyle(HTStyle.Farbe.text)
                    .accessibilityAddTraits(.isHeader)
                Text(T("check.portal.first.text"))
                    .font(HTStyle.Schrift.klein)
                    .foregroundStyle(HTStyle.Farbe.leise)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.bottom, 6)
                Button(T("check.again")) {
                    Task { await TunnelBedienung.pruefen(daten: daten, tunnel: tunnel, plus: plus) }
                }
                .buttonStyle(HTHauptKnopf())
                if let home = daten.aktivesZuhause {
                    Button(T("check.portal.anyway")) {
                        Task { await TunnelBedienung.verbinden(home, daten: daten, tunnel: tunnel, plus: plus) }
                    }
                    .font(HTStyle.Schrift.zeileMittel)
                    .foregroundStyle(HTStyle.Farbe.leise)
                    .frame(maxWidth: .infinity, minHeight: HTStyle.Mass.minZiel)
                }
            }
            .padding(.horizontal, HTStyle.Mass.rand - HTStyle.Mass.randFeld)
        } else {
            TunnelWippe(zeigeEinrichten: zeigeEinrichten)
        }
    }

    // MARK: Kopf

    private var kopfzeile: String {
        guard let zeit = daten.letztePruefung else { return T("check.title") }
        return T("check.title") + " · " + T("check.time", zeit.formatted(.dateTime.hour().minute().locale(AppLanguageChoice.locale)))
    }

    private var kopf: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(kopfzeile)
                .font(HTStyle.Schrift.abschnitt)
                .foregroundStyle(HTStyle.Farbe.leise)
            Text(daten.letzterBefund?.name ?? T("check.unknownNetwork"))
                .font(HTStyle.Schrift.ortGross)
                .foregroundStyle(HTStyle.Farbe.text)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
        }
    }

    // MARK: Urteil

    /// Urteil in einem Satz mit Statuspunkt, darunter der eine nächste Schritt.
    private func urteil(_ befund: WLANBefund) -> some View {
        let z = WLANBewertung.zeugnis(befund)
        return VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .firstTextBaseline, spacing: 10) {
                Leuchte(farbe: LeuchtenFarbe(z.ampel), groesse: 10)
                    .alignmentGuide(.firstTextBaseline) { d in d[.bottom] - 2 }
                Text(T("check.verdict", T(z.ampel.textKey)))
                    .font(HTStyle.Schrift.urteil)
                    .foregroundStyle(HTStyle.Farbe.text)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Text(T(z.empfehlungKey))
                .font(HTStyle.Schrift.zeile)
                .foregroundStyle(HTStyle.Farbe.leise)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    // MARK: Anmeldeseite: drei Schritte

    private var anmeldeSchritte: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("check.portal.yes.short"))
                .font(HTStyle.Schrift.abschnitt)
                .foregroundStyle(HTStyle.Farbe.leise)
                .padding(.bottom, 12)
                .accessibilityAddTraits(.isHeader)
            SchrittHalt(stand: .jetzt, nummer: 1) {
                schrittText(T("check.portal.step1"), T("check.portal.step1.text"))
            }
            SchrittHalt(stand: .offen, nummer: 2) {
                schrittText(T("check.portal.step2"), T("check.portal.step2.text"))
            }
            SchrittHalt(stand: .offen, nummer: 3, letzter: true) {
                schrittText(T("check.portal.step3"), T("check.portal.step3.text"))
            }
        }
    }

    private func schrittText(_ titel: String, _ text: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(titel)
                .font(HTStyle.Schrift.zeilenTitel)
                .foregroundStyle(HTStyle.Farbe.text)
            Text(text)
                .font(HTStyle.Schrift.klein)
                .foregroundStyle(HTStyle.Farbe.leise)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.top, 2)
        .accessibilityElement(children: .combine)
    }

    // MARK: Befunde

    private func protokoll(_ befund: WLANBefund) -> some View {
        let z = WLANBewertung.zeugnis(befund)
        return VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text(T("check.table.point"))
                Spacer(minLength: HTStyle.Mass.eng)
                Text(T("check.table.origin"))
            }
            .font(HTStyle.Schrift.abschnitt)
            .foregroundStyle(HTStyle.Farbe.leise)
            .padding(.bottom, 8)
            .accessibilityHidden(true)
            ForEach(Array(z.zeilen.enumerated()), id: \.offset) { _, zeile in
                Haarlinie()
                protokollZeile(leuchte: LeuchtenFarbe(zeile.ampel),
                               titel: T(WLANBewertung.titelKey(zeile.thema)),
                               kurz: T(WLANBewertung.kurzKey(zeile)),
                               text: T(zeile.textKey),
                               herkunft: WLANBewertung.herkunft(zeile, befund: befund))
            }
            Haarlinie()
            protokollZeile(leuchte: .aus, titel: T("check.row.reading"), kurz: nil, text: T("check.row.reading.text"),
                           herkunft: .nichtPruefbar)
            Haarlinie()
            besucheZeile(befund)
                .padding(.top, 12)
        }
    }

    /// Besuche als Satz unter den Befunden (Herkunft: Tagebuch).
    @ViewBuilder
    private func besucheZeile(_ befund: WLANBefund) -> some View {
        if !plus.freischaltung.erlaubt(.tagebuch) {
            besuchSatz(T("check.row.visits"), T("check.row.visits.plus"))
        } else if let name = befund.name {
            let b = daten.tagebuch.besuche(wlan: name)
            if b.gesamt == 0 {
                besuchSatz(T("check.row.visits.first"), T("check.row.visits.none"))
            } else {
                besuchSatz(T("check.row.visits.count", String(b.gesamt)), T("check.row.visits.protected", String(b.geschuetzt)))
            }
        } else {
            besuchSatz(T("check.row.visits"), T("check.row.visits.noname"))
        }
    }

    private func besuchSatz(_ titel: String, _ text: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(titel)
                .font(HTStyle.Schrift.zeileMittel)
                .foregroundStyle(HTStyle.Farbe.text)
            Text(text)
                .font(HTStyle.Schrift.zeile)
                .foregroundStyle(HTStyle.Farbe.leise)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    /// Prüfpunkt mit kurzem Befund in einer Zeile; Antippen klappt die Erklärung auf.
    private func protokollZeile(leuchte: LeuchtenFarbe, titel: String, kurz: String?, text: String, herkunft: Herkunft) -> some View {
        let auf = offen.contains(titel)
        return Button {
            withAnimation(.easeOut(duration: 0.2)) {
                if auf { offen.remove(titel) } else { offen.insert(titel) }
            }
        } label: {
            HStack(alignment: .firstTextBaseline, spacing: 10) {
                Leuchte(farbe: leuchte)
                    .alignmentGuide(.firstTextBaseline) { d in d[.bottom] - 1 }
                VStack(alignment: .leading, spacing: 2) {
                    Text(titel)
                        .font(HTStyle.Schrift.zeilenTitel)
                        .foregroundStyle(HTStyle.Farbe.text)
                    if auf {
                        Text(text)
                            .font(HTStyle.Schrift.klein)
                            .foregroundStyle(HTStyle.Farbe.leise)
                    } else if let kurz {
                        Text(kurz)
                            .font(HTStyle.Schrift.klein)
                            .foregroundStyle(HTStyle.Farbe.leise)
                    }
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                HerkunftsMarke(herkunft: herkunft)
                    .frame(maxWidth: 110, alignment: .trailing)
                Image(systemName: auf ? "chevron.up" : "chevron.down")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(HTStyle.Farbe.leise)
                    .accessibilityHidden(true)
            }
            .padding(.vertical, 13)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
    }

    // MARK: Erneut prüfen

    private var pruefKnopf: some View {
        Button(daten.letzterBefund == nil ? T("check.start") : T("check.again")) {
            Task { await TunnelBedienung.pruefen(daten: daten, tunnel: tunnel, plus: plus) }
        }
        .font(HTStyle.Schrift.zeileMittel)
        .foregroundStyle(HTStyle.Farbe.akzent)
        .frame(minHeight: HTStyle.Mass.minZiel, alignment: .leading)
        .disabled(daten.pruefungLaeuft)
    }

    // MARK: Vertrautes WLAN

    @ViewBuilder
    private func vertrauenZeile(_ befund: WLANBefund) -> some View {
        if let name = befund.name {
            if befund.vertraut {
                Text(T("check.trusted.is", name))
                    .font(HTStyle.Schrift.klein)
                    .foregroundStyle(HTStyle.Farbe.leise)
                    .fixedSize(horizontal: false, vertical: true)
            } else if plus.freischaltung.erlaubt(.autoSchutz) {
                VStack(alignment: .leading, spacing: 2) {
                    Button(T("check.trusted.add", name)) {
                        daten.vertrautHinzufuegen(name)
                        daten.letzterBefund?.vertraut = true
                    }
                    .font(HTStyle.Schrift.kleinStark)
                    .foregroundStyle(HTStyle.Farbe.text)
                    .frame(minHeight: HTStyle.Mass.minZiel, alignment: .leading)
                    Text(T("check.trusted.own"))
                        .font(HTStyle.Schrift.mini)
                        .foregroundStyle(HTStyle.Farbe.leise)
                        .fixedSize(horizontal: false, vertical: true)
                }
            } else {
                Button(T("check.trusted.plus"), action: zeigeBezahlseite)
                    .font(HTStyle.Schrift.klein)
                    .foregroundStyle(HTStyle.Farbe.text)
                    .multilineTextAlignment(.leading)
                    .frame(minHeight: HTStyle.Mass.minZiel, alignment: .leading)
            }
        }
    }

    private func erklaerung(_ key: String) -> some View {
        Text(T(key))
            .font(HTStyle.Schrift.klein)
            .foregroundStyle(HTStyle.Farbe.text)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.vertical, 2)
    }
}
