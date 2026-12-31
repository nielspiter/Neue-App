import SwiftUI

/// Zuhause: Titel wie auf Tagebuch und Ich, rechts ein Plus. Das gewählte Ziel groß und leicht unter dem Blick durch den Tunnel, darunter die übrigen Zuhause als
/// ruhige Zeilen; ein Tipp wählt sie als Ziel. Der Knopf liegt unten an derselben Stelle wie auf „Unterwegs“. Gratis 1 Zuhause, mit Plus mehrere.
struct ZuhauseAnsicht: View {
    @EnvironmentObject private var daten: AppDaten
    @EnvironmentObject private var tunnel: TunnelController
    @EnvironmentObject private var plus: PlusStore
    let zeigeEinrichten: () -> Void
    let zeigeBezahlseite: () -> Void
    let bearbeiten: (HomeTunnel) -> Void
    @State private var zuLoeschen: HomeTunnel?
    @Environment(\.htPlatz) private var platz
    @Environment(\.dynamicTypeSize) private var schrift
    private var gross: Bool { schrift.isAccessibilitySize }
    /// Bisherige oder neue Gestaltung (nur in Testversionen wählbar).
    @AppStorage(LookVariant.storageKey) private var gestaltung = LookVariant.classic.rawValue
    private var istNeu: Bool { LookVariant.shown(gestaltung) == .bold }
    @State private var zeigtEinzelheiten = UserDefaults.standard.bool(forKey: "demoEinzelheiten")
    @ScaledMetric(relativeTo: .body) private var faktor: CGFloat = 1

    var body: some View {
        NavigationStack {
            HTSeite {
                VStack(alignment: .leading, spacing: 0) {
                    kopf
                    if let home = daten.aktivesZuhause {
                        Group {
                            if istNeu { neuesZiel(home) } else { standardZiel(home) }
                        }
                        .padding(.top, platz.klein ? 8 : 18)
                    } else {
                        leer
                            .padding(.top, 18)
                    }
                    if !weitere.isEmpty {
                        weitereListe
                            .padding(.top, gross ? 24 : (platz.schmal ? 12 : (platz.klein ? 24 : 32)))
                    }
                    if istNeu, !daten.zuhause.isEmpty {
                        einzelheiten
                            .padding(.top, weitere.isEmpty ? 24 : 0)
                    }
                    if !plus.hatPlus {
                        Text(T("homes.footer.free").fest)
                            .ht(.zusatz, HTStyle.Farbe.leise)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.top, weitere.isEmpty ? 28 : 14)
                    }
                }
                .padding(.horizontal, HTStyle.Mass.rand)
                .padding(.top, platz.klein ? 2 : 6)
                .padding(.bottom, HTStyle.Mass.eng)
            } fuss: {
                fuss
                    .padding(.horizontal, HTStyle.Mass.rand)
                    .padding(.top, HTStyle.Mass.eng)
                    .padding(.bottom, platz.klein ? 10 : 12)
            }
            .htStatusleiste()
            .toolbar(.hidden, for: .navigationBar)
            .confirmationDialog(T("homes.delete.title"), isPresented: Binding(get: { zuLoeschen != nil },
                                                                              set: { if !$0 { zuLoeschen = nil } }),
                                titleVisibility: .visible) {
                Button(T("homes.delete.confirm"), role: .destructive) {
                    if let home = zuLoeschen { Task { await loeschen(home) } }
                    zuLoeschen = nil
                }
                Button(T("common.cancel"), role: .cancel) { zuLoeschen = nil }
            } message: {
                Text(T("homes.delete.message"))
            }
        }
    }

    // MARK: Kopf

    private var kopf: some View {
        HStack(alignment: .center, spacing: 0) {
            HTTitel(T("tab.homes"))
            Button(action: hinzufuegenTippen) {
                Zeichen(art: .plus, groesse: 26, strich: 1.8)
                    .frame(width: HTStyle.Mass.minZiel, height: HTStyle.Mass.minZiel)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(Text(T("homes.add")))
            .padding(.trailing, -9)
        }
        .frame(minHeight: HTStyle.Mass.minZiel)
    }

    private var leer: some View {
        VStack(alignment: .leading, spacing: HTStyle.Mass.abstand) {
            if istNeu { HausBild(licht: false, groesse: 60) } else { TunnelBlick(steht: false, mitHaus: false, hoehe: blickHoehe) }
            Text(T("homes.empty").fest)
                .ht(.satz, HTStyle.Farbe.leise)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// Fest über der Menüleiste: verbinden, trennen oder das erste Zuhause einrichten.
    @ViewBuilder private var fuss: some View {
        if let home = daten.aktivesZuhause {
            grosserKnopf(home, nutzbar: istNutzbar(home))
        } else {
            Button(T("start.button.setup"), action: hinzufuegenTippen)
                .buttonStyle(HTHauptKnopf())
        }
    }

    private func istNutzbar(_ home: HomeTunnel) -> Bool { plus.freischaltung.nutzbar(daten.zuhause).contains(home) }

    /// Der Blick durch den Tunnel ist der Blickfang der Seite; bei sehr großer Schrift geht der Text vor.
    private var blickHoehe: CGFloat { Self.blickHoehe(platz, gross: gross) }

    static func blickHoehe(_ platz: HTPlatz, gross: Bool) -> CGFloat {
        if platz.klein, gross { return 72 }
        return platz.schmal ? 78 : (gross || platz.klein ? 112 : 160)
    }

    // MARK: Standard-Ziel

    /// Zu welchem Zuhause der Tunnel gerade führt (in Belegbildern zum gewählten).
    private var laufend: UUID? {
        tunnel.laufendeID ?? (UserDefaults.standard.bool(forKey: "seedDemo") ? daten.aktivesZuhause?.id : nil)
    }

    private func artText(_ home: HomeTunnel) -> String {
        T(home.art.textKey)
    }

    private func standardZiel(_ home: HomeTunnel) -> some View {
        let nutzbar = istNutzbar(home)
        let zustand = zielZustand(home, nutzbar: nutzbar, aktiv: true)
        return VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline, spacing: HTStyle.Mass.eng) {
                Text(T("start.target.yours").fest)
                    .ht(.satz, HTStyle.Farbe.leise)
                Spacer(minLength: HTStyle.Mass.eng)
                WortKnopf(text: T("homes.edit")) { bearbeiten(home) }
                    .accessibilityLabel(Text(T("homes.edit.a11y", home.name)))
            }
            VStack(alignment: .leading, spacing: platz.klein ? 6 : 10) {
                // Derselbe Tunnel wie auf „Unterwegs“, von vorn: geschlossen und mit Licht nur, solange er dorthin steht.
                TunnelBlick(steht: zustand.punkt == .gruen, hoehe: blickHoehe)
                Text(home.name.unterRoehre)
                    .ht(.ziel, nutzbar ? HTStyle.Farbe.text : HTStyle.Farbe.leise)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityLabel(Text(home.name))
                    .accessibilityAddTraits(.isHeader)
            }
            .padding(.top, platz.klein ? 6 : 14)
            .padding(.bottom, 10)
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                if let punkt = zustand.punkt { ZustandsPunkt(farbe: punkt.farbe) }
                Text(zustand.wort.fest)
                    .ht(zustand.punkt == .gruen ? .zustand : .satz, HTStyle.Farbe.text)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .accessibilityElement(children: .combine)
            Text((artText(home) + " · " + home.serverAdresse).fest)
                .ht(.zusatz, HTStyle.Farbe.leise)
                .lineLimit(2)
                .padding(.top, 2)
            if let rat = ursache(home) {
                Text(rat.fest)
                    .ht(.zusatz, HTStyle.Farbe.leise)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 4)
            }
        }
        .contextMenu {
            Button(T("homes.edit")) { bearbeiten(home) }
            Button(T("homes.delete"), role: .destructive) { zuLoeschen = home }
        }
    }

    // MARK: Neue Gestaltung (`LookVariant.bold`)

    /// Haus und Name nebeneinander, darunter in Worten, was gerade gilt. Technik steht unter „Einzelheiten“.
    private func neuesZiel(_ home: HomeTunnel) -> some View {
        let nutzbar = istNutzbar(home)
        let zustand = zielZustand(home, nutzbar: nutzbar, aktiv: true)
        let aussage = Self.aussage(nutzbar: nutzbar, hier: laufend == home.id, zustand: tunnel.zustand, befund: daten.letzterBefund?.zuhause,
                                   nurHeimnetz: home.nurHeimnetz == true)
        let wort: String = aussage.wortKey.map { T($0) } ?? zustand.wort
        let satz: String? = ursacheOffen(home, hier: laufend == home.id) ? ursache(home) : aussage.satzKey.map { T($0, home.name.unterRoehre) }
        return VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline, spacing: HTStyle.Mass.eng) {
                Text(T("start.target.yours").fest)
                    .ht(.satz, HTStyle.Farbe.leise)
                Spacer(minLength: HTStyle.Mass.eng)
                WortKnopf(text: T("homes.edit")) { bearbeiten(home) }
                    .accessibilityLabel(Text(T("homes.edit.a11y", home.name)))
            }
            zielKopf(home, licht: zustand.punkt == .gruen, nutzbar: nutzbar)
                .padding(.top, platz.klein ? 4 : 8)
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                if let punkt = zustand.punkt { ZustandsPunkt(farbe: punkt.farbe, zu: .aussage) }
                Text(wort.fest)
                    .ht(.aussage, zustand.punkt == .rot ? HTStyle.Farbe.schlecht : HTStyle.Farbe.text)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .accessibilityElement(children: .combine)
            .padding(.top, platz.klein ? 14 : 20)
            if let satz {
                Text(satz.fest)
                    .ht(.satz, HTStyle.Farbe.text)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 4)
            }
        }
        .contextMenu {
            Button(T("homes.edit")) { bearbeiten(home) }
            Button(T("homes.delete"), role: .destructive) { zuLoeschen = home }
        }
    }

    /// Der Name steht neben dem Haus, solange sein längstes Wort dort ganz hineinpasst, sonst darunter.
    private func zielKopf(_ home: HomeTunnel, licht: Bool, nutzbar: Bool) -> some View {
        let bild: CGFloat = platz.klein ? 50 : 60
        let schriftart = HTRolle.titel.schrift(platz, gross: gross, faktor: faktor)
        let wort: CGFloat = HTMessung.laengstesWort(home.name.unterRoehre, punkt: schriftart.punkt, gewicht: .light) * 1.06
        let daneben: Bool = !gross && wort <= platz.zeile - bild - 14
        let anordnung: AnyLayout = daneben ? AnyLayout(HStackLayout(alignment: .center, spacing: 14)) : AnyLayout(VStackLayout(alignment: .leading, spacing: 6))
        return anordnung {
            HausBild(licht: licht, groesse: bild)
            Text(home.name.unterRoehre)
                .ht(.titel, nutzbar ? HTStyle.Farbe.text : HTStyle.Farbe.leise)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityLabel(Text(home.name))
                .accessibilityAddTraits(.isHeader)
        }
    }

    /// Die Frage nach Router und Adresse nur, solange der Tunnel nicht gerade dorthin steht oder aufgebaut wird.
    private func ursacheOffen(_ home: HomeTunnel, hier: Bool) -> Bool {
        guard istNutzbar(home), ursache(home) != nil else { return false }
        return !hier || tunnel.zustand == .aus || tunnel.zustand == .nichtEingerichtet
    }

    /// Klare Aussage zum gewählten Zuhause. `wortKey` nil: das Wort aus `zielZustand` sagt es schon. „Nicht verbunden“ steht nur da, wenn gar kein
    /// Tunnel läuft; nichts davon sagt „geschützt“.
    static func aussage(nutzbar: Bool, hier: Bool, zustand: TunnelZustand, befund: ZuhauseBefund?, nurHeimnetz: Bool) -> (wortKey: String?, satzKey: String?) {
        guard nutzbar else { return (nil, nil) }
        let aus: Bool = zustand == .aus || zustand == .nichtEingerichtet
        if hier, !aus {
            switch zustand {
            case .verbunden: return (nil, nurHeimnetz ? "start.sentence.homeonly" : "start.sentence.tunnel")
            case .trennt: return ("start.state.disconnecting", nil)
            case .verbindet, .aus, .nichtEingerichtet: return (nil, nil)
            }
        }
        let wort: String? = aus ? "start.title.off" : nil
        switch befund {
        case .erreichbar: return (wort, "check.home.ok")
        case .adresseGefunden: return (wort, "check.home.found")
        case .nichtGefunden: return (nil, nil)
        case .nichtGeprueft, nil: return (wort, wort == nil ? nil : "homes.state.unchecked")
        }
    }

    /// „Eigener Server (IKEv2)“ ohne die Technik in Klammern; sie steht unter „Einzelheiten“.
    static func ohneTechnik(_ art: String) -> String {
        guard let klammer = art.range(of: " (") else { return art }
        return String(art[..<klammer.lowerBound])
    }

    /// Verbindungsart und Adresse aller Zuhause, ganz unten und zugeklappt.
    private var einzelheiten: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Unter der Liste steht deren Linie schon da.
            if weitere.isEmpty { Haarlinie() }
            Button { zeigtEinzelheiten.toggle() } label: {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text(T("homes.details").fest)
                        .ht(.zeile, HTStyle.Farbe.text)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Zeichen(art: .unten, groesse: 18, strich: 2, farbe: HTStyle.Farbe.leise)
                        .rotationEffect(.degrees(zeigtEinzelheiten ? 180 : 0))
                }
                .frame(minHeight: 52)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityValue(Text(T(zeigtEinzelheiten ? "common.on" : "common.off")))
            if zeigtEinzelheiten {
                VStack(alignment: .leading, spacing: 12) {
                    ForEach(daten.zuhause) { home in einzelheit(home) }
                }
                .padding(.bottom, 14)
            }
            Haarlinie()
        }
    }

    private func einzelheit(_ home: HomeTunnel) -> some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(home.name.unterRoehre)
                .ht(.plus, HTStyle.Farbe.text)
                .accessibilityLabel(Text(home.name))
            Text(artText(home).fest)
                .ht(.zusatz, HTStyle.Farbe.text)
            if !home.serverAdresse.isEmpty {
                Text(verbatim: home.serverAdresse)
                    .ht(.zusatz, HTStyle.Farbe.text)
                    .textSelection(.enabled)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .combine)
    }

    // MARK: Weitere Zuhause

    private var weitere: [HomeTunnel] {
        let aktivID = daten.aktivesZuhause?.id
        return daten.zuhause.filter { $0.id != aktivID }
    }

    private var weitereListe: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("homes.more").fest)
                .ht(.zeileStark, HTStyle.Farbe.text)
                .accessibilityAddTraits(.isHeader)
            Color.clear.frame(height: 8)
            ForEach(weitere) { home in
                Haarlinie()
                weitereZeile(home)
            }
            Haarlinie()
        }
    }

    private func weitereZeile(_ home: HomeTunnel) -> some View {
        let nutzbar = istNutzbar(home)
        let zustand = zielZustand(home, nutzbar: nutzbar, aktiv: false)
        // „Nicht geprüft“ steht nur beim gewählten Ziel: Geprüft wird immer nur dieses.
        let art = istNeu ? Self.ohneTechnik(artText(home)) : artText(home)
        let unter = zustand.wort == T("homes.state.unchecked") ? art : zustand.wort + " · " + art
        return HStack(alignment: .center, spacing: 14) {
            HausBild(licht: zustand.punkt == .gruen, groesse: 34)
            Button {
                if nutzbar {
                    Task { await TunnelBedienung.zielWaehlen(home, daten: daten, tunnel: tunnel, plus: plus) }
                } else {
                    zeigeBezahlseite()
                }
            } label: {
                zeilenText(home.name, unter: unter, punkt: zustand.punkt, nutzbar: nutzbar,
                           waehlbar: Self.zeigtWahl(nutzbar: nutzbar, trennen: aktion(home, nutzbar: nutzbar) == .trennen))
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(Text(verbatim: home.name + ", " + unter))
            .accessibilityHint(Text(T("homes.select.hint")))
            // Nur wenn der Tunnel gerade dorthin führt: Verbunden wird sonst immer mit dem gewählten Ziel oben.
            if aktion(home, nutzbar: nutzbar) == .trennen {
                WortKnopf(text: T("homes.button.disconnect")) { ausfuehren(.trennen, home) }
            }
        }
        .padding(.vertical, gross ? 10 : 8)
        .frame(minHeight: 67)
        .contextMenu {
            Button(T("homes.edit")) { bearbeiten(home) }
            Button(T("homes.delete"), role: .destructive) { zuLoeschen = home }
        }
    }

    /// „Als Ziel“ steht in der Zeile selbst, wo ein Tipp es wählt: nicht an einem gesperrten Zuhause und nicht neben „Trennen“.
    static func zeigtWahl(nutzbar: Bool, trennen: Bool) -> Bool { nutzbar && !trennen }

    /// Name und Art, rechts „Als Ziel“. 320 breit steht es in der zweiten Zeile, bei sehr großer Schrift gleich unter dem Namen: So bleibt der
    /// Name ganz.
    @ViewBuilder
    private func zeilenText(_ name: String, unter: String, punkt: LeuchtenFarbe?, nutzbar: Bool, waehlbar: Bool) -> some View {
        let titel = Text(name.unterRoehre)
            .ht(.zeile, nutzbar ? HTStyle.Farbe.text : HTStyle.Farbe.leise)
            .fixedSize(horizontal: false, vertical: true)
        let art = HStack(alignment: .firstTextBaseline, spacing: 7) {
            if let punkt { ZustandsPunkt(farbe: punkt.farbe, groesse: 8, zu: .zusatz) }
            Text(unter.fest)
                .ht(.zusatz, HTStyle.Farbe.leise)
                .fixedSize(horizontal: false, vertical: true)
        }
        let wahl = Text(T("homes.choose").fest)
            .ht(.plus, HTStyle.Farbe.text)
            .fixedSize()
        if gross {
            VStack(alignment: .leading, spacing: 1) {
                titel
                if waehlbar { wahl }
                art
            }
        } else if platz.schmal {
            VStack(alignment: .leading, spacing: 1) {
                titel
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    art
                    Spacer(minLength: 0)
                    if waehlbar { wahl }
                }
            }
        } else {
            HStack(alignment: .center, spacing: 12) {
                VStack(alignment: .leading, spacing: 1) {
                    titel
                    art
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                if waehlbar { wahl }
            }
        }
    }

    /// Ein Satz zur wahrscheinlichen Ursache, solange das Zuhause nicht erreichbar ist.
    private func ursache(_ home: HomeTunnel) -> String? {
        guard daten.aktivesZuhause?.id == home.id, daten.letzterBefund?.zuhause == .nichtGefunden else { return nil }
        return T(daten.letzterBefund?.anmeldeseite == .keinInternet ? "check.portal.offline" : "homes.cause.notfound")
    }

    /// Punkt und Wort. Grün nur, wenn der Tunnel dorthin steht; „Adresse gefunden“ ist noch kein Schutz und bleibt ohne Punkt.
    private func zielZustand(_ home: HomeTunnel, nutzbar: Bool, aktiv: Bool) -> (punkt: LeuchtenFarbe?, wort: String) {
        if !nutzbar { return (nil, T("homes.locked")) }
        if laufend == home.id {
            switch tunnel.zustand {
            case .verbunden: return (.gruen, T("homes.state.connected"))
            case .verbindet: return (nil, T(tunnel.unterbrochen ? "start.title.lost" : "start.state.connecting"))
            case .aus, .nichtEingerichtet, .trennt: break
            }
        }
        guard aktiv, let befund = daten.letzterBefund else { return (nil, T("homes.state.unchecked")) }
        switch befund.zuhause {
        case .erreichbar: return (nil, T("homes.state.ready"))
        case .adresseGefunden: return (nil, T("homes.state.found"))
        case .nichtGefunden: return (.rot, T("homes.state.notfound"))
        case .nichtGeprueft: return (nil, T("homes.state.unchecked"))
        }
    }

    // MARK: Knöpfe

    /// Was der Knopf eines Zuhauses gerade tut (gleiche Regeln für den großen Knopf und die Zeilen).
    private enum Aktion { case plus, trennen, pruefen, verbinden }

    private func aktion(_ home: HomeTunnel, nutzbar: Bool) -> Aktion {
        if !nutzbar { return .plus }
        if laufend == home.id && (tunnel.zustand == .verbunden || tunnel.zustand == .verbindet) { return .trennen }
        if daten.aktivesZuhause?.id == home.id && daten.letzterBefund?.zuhause == .nichtGefunden { return .pruefen }
        return .verbinden
    }

    private func ausfuehren(_ a: Aktion, _ home: HomeTunnel) {
        switch a {
        case .plus:
            zeigeBezahlseite()
        case .trennen:
            Task { await tunnel.trennen() }
        case .pruefen:
            Task { await TunnelBedienung.pruefen(daten: daten, tunnel: tunnel, plus: plus) }
        case .verbinden:
            daten.aktiveID = home.id
            Task { await TunnelBedienung.verbinden(home, daten: daten, tunnel: tunnel, plus: plus) }
        }
    }

    private func gesperrt(_ a: Aktion) -> Bool {
        switch a {
        case .pruefen: return daten.pruefungLaeuft
        case .verbinden: return tunnel.zustand == .trennt
        case .plus, .trennen: return false
        }
    }

    /// Großer Knopf für das Standard-Ziel. Verbinden heißt überall „Nach Hause tunneln“; wohin, steht groß darüber.
    @ViewBuilder
    private func grosserKnopf(_ home: HomeTunnel, nutzbar: Bool) -> some View {
        let a = aktion(home, nutzbar: nutzbar)
        switch a {
        case .verbinden:
            Button(T("start.button.on")) { ausfuehren(a, home) }
                .buttonStyle(HTHauptKnopf(aktiv: !gesperrt(a)))
                .disabled(gesperrt(a))
                .accessibilityHint(Text(T("start.sub.target", home.name)))
        case .trennen:
            Button(T("homes.button.disconnect")) { ausfuehren(a, home) }
                .buttonStyle(HTTrennKnopf())
        case .pruefen:
            Button(T("homes.check.connection")) { ausfuehren(a, home) }
                .buttonStyle(HTHauptKnopf(aktiv: !gesperrt(a)))
                .disabled(gesperrt(a))
        case .plus:
            Button(T("plus.show")) { ausfuehren(a, home) }
                .buttonStyle(HTHauptKnopf())
        }
    }

    private func hinzufuegenTippen() {
        if plus.freischaltung.darfZuhauseAnlegen(vorhanden: daten.zuhause.count) {
            zeigeEinrichten()
        } else {
            zeigeBezahlseite()
        }
    }

    private func loeschen(_ home: HomeTunnel) async {
        await TunnelBedienung.loeschen(home, daten: daten, tunnel: tunnel, plus: plus)
    }
}
