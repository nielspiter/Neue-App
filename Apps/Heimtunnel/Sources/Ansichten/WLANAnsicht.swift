import SwiftUI

/// WLAN-Prüfung, Entwurf „Zeugnis mit Herkunft je Aussage“ (Fassung 2): das Urteil groß und leicht,
/// darunter WLAN-Name und Prüfzeit, dann je Prüfpunkt Zeichen und Befund; die Quelle steht erst beim Aufklappen. Unten der Knopf. Bei vermuteter Anmeldeseite (Zweitprüfer: Entwurf 4) drei Schritte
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
                    // Sehr große Schrift: Die Ergebnisse stehen direkt unter dem Titel, Ort und nächster Schritt danach.
                    if !gross {
                        urteil(befund)
                            .padding(.horizontal, HTStyle.Mass.rand)
                            .padding(.top, 14)
                    }
                    if befund.anmeldeseite == .vermutet {
                        anmeldeSchritte
                            .padding(.horizontal, HTStyle.Mass.rand)
                            .padding(.top, 26)
                    }
                    protokoll(befund)
                        .padding(.horizontal, HTStyle.Mass.rand)
                        .padding(.top, gross ? 10 : 20)
                    if gross {
                        VStack(alignment: .leading, spacing: 14) {
                            urteil(befund)
                            ort
                        }
                        .padding(.horizontal, HTStyle.Mass.rand)
                        .padding(.top, 20)
                    }
                    if !vertrauenImDetail(befund) {
                        vertrauenZeile(befund)
                            .padding(.horizontal, HTStyle.Mass.rand)
                            .padding(.top, HTStyle.Mass.eng)
                    }
                } else {
                    Text(T("check.intro"))
                        .font(HTStyle.Schrift.satz)
                        .foregroundStyle(HTStyle.Farbe.leise)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal, HTStyle.Mass.rand)
                        .padding(.top, HTStyle.Mass.abstand)
                }

                if daten.letzterBefund == nil {
                    Button(T("check.start"), action: neuPruefen)
                        .buttonStyle(HTNebenKnopf())
                        .disabled(daten.pruefungLaeuft)
                        .padding(.horizontal, HTStyle.Mass.rand)
                        .padding(.top, HTStyle.Mass.abstand)
                }

                DisclosureGroup(isExpanded: $wieOffen) {
                    VStack(alignment: .leading, spacing: 4) {
                        erklaerung("check.how.enc")
                        erklaerung("check.how.portal")
                        erklaerung("check.how.home")
                        erklaerung("check.how.name")
                        if let befund = daten.letzterBefund, vertrauenImDetail(befund) {
                            vertrauenZeile(befund).padding(.top, HTStyle.Mass.eng)
                        }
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
                .htKnopfBereich()
        }
        .toolbar(.visible, for: .navigationBar)
        .toolbarBackground(HTStyle.Farbe.grund, for: .navigationBar)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                if daten.letzterBefund != nil {
                    Button(action: neuPruefen) {
                        Image(systemName: "arrow.clockwise")
                            .font(.system(size: 22, weight: .regular))
                            .foregroundStyle(HTStyle.Farbe.text)
                            .frame(width: HTStyle.Mass.minZiel, height: HTStyle.Mass.minZiel)
                            .contentShape(Rectangle())
                    }
                    .disabled(daten.pruefungLaeuft)
                    .accessibilityLabel(Text(T("check.again")))
                }
            }
        }
    }

    // MARK: Unten: Hauptknopf oder „Zuerst anmelden“ (Astra 2-a)

    /// Anmeldeseite erkannt und kein Tunnel: Der Hauptknopf öffnet sie. Beim Zurückkommen prüft die App von selbst neu, oben rechts geht es auch.
    private var zuerstAnmelden: Bool {
        guard let b = daten.letzterBefund, !daten.pruefungLaeuft else { return false }
        return StartAnsicht.anmeldenZuerst(tunnel.zustand, befund: b)
    }

    /// Ruht oder wartet dafür der Auto-Schutz, steht es vor dem Tipp da.
    private var anmeldeText: String {
        let weg = tunnel.anmeldeWeg(daten.letzterBefund)
        return weg == .frei || daten.aktivesZuhause == nil ? "check.portal.first.text" : weg.satzKey
    }

    @ViewBuilder
    private var unten: some View {
        if zuerstAnmelden {
            VStack(alignment: .leading, spacing: 4) {
                Text(T("check.portal.first"))
                    .font(HTStyle.Schrift.zeilenTitel)
                    .foregroundStyle(HTStyle.Farbe.text)
                    .accessibilityAddTraits(.isHeader)
                Text(T(anmeldeText))
                    .font(HTStyle.Schrift.klein)
                    .foregroundStyle(HTStyle.Farbe.leise)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.bottom, 6)
                AnmeldeKnopf()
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

    @Environment(\.dynamicTypeSize) private var schrift
    private var gross: Bool { schrift.isAccessibilitySize }

    private func neuPruefen() {
        Task { await TunnelBedienung.pruefen(daten: daten, tunnel: tunnel, plus: plus) }
    }

    /// „Café Hawelka · geprüft um 9:41“; bei sehr großer Schrift untereinander.
    private var ortZeile: String {
        let befund = daten.letzterBefund
        let name = befund?.name ?? T(befund?.netzKey ?? "check.unknownNetwork")
        guard let zeit = daten.letztePruefung else { return name }
        return name + (schrift.isAccessibilitySize ? "\n" : " · ") + T("check.time", zeit.formatted(.dateTime.hour().minute().locale(AppLanguageChoice.locale)))
    }

    /// Das Urteil ist die Überschrift, darunter klein, für welches WLAN und wann.
    private var kopf: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(daten.pruefungLaeuft ? T("check.title") : daten.letzterBefund.map { T(WLANBewertung.zeugnis($0).ampel.textKey) } ?? T("check.title"))
                .font(HTStyle.Schrift.ortGross)
                .foregroundStyle(HTStyle.Farbe.text)
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            if !gross || daten.letzterBefund == nil || daten.pruefungLaeuft { ort }
        }
    }

    private var ort: some View {
        Text(ortZeile)
            .font(HTStyle.Schrift.zeilenTitel)
            .foregroundStyle(HTStyle.Farbe.leise)
            .fixedSize(horizontal: false, vertical: true)
    }

    // MARK: Urteil

    /// Der eine nächste Schritt.
    private func urteil(_ befund: WLANBefund) -> some View {
        Text(T(WLANBewertung.zeugnis(befund).empfehlungKey))
            .font(HTStyle.Schrift.satz)
            .foregroundStyle(HTStyle.Farbe.text)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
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
            ForEach(Array(z.zeilen.enumerated()), id: \.offset) { _, zeile in
                Haarlinie()
                protokollZeile(zeichen: Befundzeichen(zeile, befund: befund), titel: T(WLANBewertung.titelKey(zeile.thema)),
                               kurz: T(WLANBewertung.kurzKey(zeile)), text: T(zeile.textKey),
                               herkunft: WLANBewertung.herkunft(zeile, befund: befund))
            }
            Haarlinie()
            protokollZeile(zeichen: .strich, titel: T("check.row.reading"), kurz: T("check.row.reading.short"),
                           text: T("check.row.reading.text"), herkunft: .nichtPruefbar)
            Haarlinie()
        }
    }

    /// Zeichen und Befund in einer Zeile; Antippen klappt Erklärung und Quelle auf.
    private func protokollZeile(zeichen: Befundzeichen, titel: String, kurz: String, text: String, herkunft: Herkunft) -> some View {
        let auf = offen.contains(titel)
        return Button {
            withAnimation(.easeOut(duration: 0.2)) {
                if auf { offen.remove(titel) } else { offen.insert(titel) }
            }
        } label: {
            HStack(alignment: .center, spacing: 14) {
                Image(systemName: zeichen.symbol)
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(zeichen.farbe)
                    .frame(width: 26)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 4) {
                    Text(kurz)
                        .font(HTStyle.Schrift.satz)
                        .foregroundStyle(HTStyle.Farbe.text)
                    if auf {
                        Text(text)
                            .font(HTStyle.Schrift.zeile)
                            .foregroundStyle(HTStyle.Farbe.leise)
                        Text(verbatim: T("check.table.origin") + ": " + T(herkunft.textKey))
                            .font(HTStyle.Schrift.klein)
                            .foregroundStyle(HTStyle.Farbe.leise)
                    }
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: auf ? "chevron.up" : "chevron.down")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(HTStyle.Farbe.leise)
                    .accessibilityHidden(true)
            }
            .dynamicTypeSize(...DynamicTypeSize.accessibility3)
            .padding(.vertical, 8)
            .frame(minHeight: 52)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(Text(verbatim: titel + ": " + kurz + (auf ? ". " + text : "")))
    }

    // MARK: Vertrautes WLAN

    /// Ein offenes WLAN merkt sich kaum jemand als vertraut: Der Knopf steht dann erst unter „So prüft Homevia“.
    private func vertrauenImDetail(_ befund: WLANBefund) -> Bool {
        !befund.vertraut && (befund.sicherheit == .offen || befund.sicherheit == .wep)
    }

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
                    Button {
                        daten.vertrautHinzufuegen(name)
                        daten.letzterBefund?.vertraut = true
                    } label: {
                        Label(T("check.trusted.add", name), systemImage: "plus")
                            .font(HTStyle.Schrift.kleinStark)
                            .foregroundStyle(HTStyle.Farbe.text)
                            .multilineTextAlignment(.leading)
                            .frame(minHeight: HTStyle.Mass.minZiel, alignment: .leading)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    Text(T("check.trusted.own"))
                        .font(HTStyle.Schrift.mini)
                        .foregroundStyle(HTStyle.Farbe.leise)
                        .fixedSize(horizontal: false, vertical: true)
                }
            } else {
                Button(T("check.trusted.plus") + " ›", action: zeigeBezahlseite)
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

/// Ergebnis eines Prüfpunkts als Zeichen: auch ohne Farbe lesbar.
enum Befundzeichen: Equatable {
    case kreuz, haken, achtung, strich

    init(_ zeile: ZeugnisZeile, befund: WLANBefund) {
        if WLANBewertung.herkunft(zeile, befund: befund) == .nichtPruefbar {
            self = .strich
            return
        }
        switch zeile.ampel {
        case .rot: self = .kreuz
        case .gruen: self = .haken
        case .gelb: self = .achtung
        }
    }

    var symbol: String {
        switch self {
        case .kreuz: return "xmark"
        case .haken: return "checkmark"
        case .achtung: return "exclamationmark"
        case .strich: return "minus"
        }
    }

    var farbe: Color {
        switch self {
        case .kreuz: return HTStyle.Farbe.schlecht
        case .haken: return HTStyle.Farbe.gut
        case .achtung: return HTStyle.Farbe.warnung
        case .strich: return HTStyle.Farbe.leise
        }
    }
}
