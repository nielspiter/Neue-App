import SwiftUI

/// Tagebuch (Plus): der Tag als Tunnel. Oben die Zeit des neuesten Tages groß und leicht, darunter jeder Tag als Röhre von 0 bis 24 Uhr und
/// seine Einträge. Summe, Bild, Liste und Tippen benutzen dieselben Stücke (`Tagebuch.nachTagen`). Ehrlich: keine Datenmengen (iOS liefert
/// sie für das eingebaute VPN nicht), keine Quote „x von y“. Höchstens 500 Einträge.
struct TagebuchAnsicht: View {
    @EnvironmentObject private var daten: AppDaten
    @EnvironmentObject private var plus: PlusStore
    @EnvironmentObject private var tunnel: TunnelController
    /// Welcher Tag „Heute“ heißt (wechselt um Mitternacht mit, siehe `TagWechsel`).
    let heute: Date
    let zeigeBezahlseite: () -> Void
    @Environment(\.dynamicTypeSize) private var schrift
    @Environment(\.htPlatz) private var platz
    @State private var leerenFragen = false
    @State private var zeigeLuecken = false
    @State private var alleTage = false
    /// Eintrag, dessen Stück gerade hervorgehoben ist: nach einem Tipp ins Bild oder auf die Zeile.
    @State private var markiert: UUID?
    @Environment(\.accessibilityReduceMotion) private var wenigBewegung

    /// So viele Tage zeigt das Tagebuch, bevor „Ältere Einträge ansehen“ den Rest aufklappt.
    private let ersteTage = 4
    private var gross: Bool { schrift.isAccessibilitySize }

    var body: some View {
        NavigationStack {
            ScrollViewReader { rolle in
                ScrollView {
                    seite(springen: { springen(zu: $0, rolle) })
                }
                .task {
                    // Nur für Belegbilder: das Ende der Seite.
                    guard UserDefaults.standard.bool(forKey: "demoEnde") else { return }
                    try? await Task.sleep(nanoseconds: 600_000_000)
                    rolle.scrollTo("ende", anchor: .bottom)
                }
            }
            .htStatusleiste()
            .background(HTStyle.Farbe.grund)
            .toolbar(.hidden, for: .navigationBar)
            .confirmationDialog(T("diary.clear.title"), isPresented: $leerenFragen, titleVisibility: .visible) {
                Button(T("diary.clear.confirm"), role: .destructive) { TunnelBedienung.tagebuchLeeren(daten: daten, tunnel: tunnel) }
                Button(T("common.cancel"), role: .cancel) {}
            } message: {
                Text(T("diary.clear.keeps"))
            }
            .sheet(isPresented: $zeigeLuecken) { LueckenBlatt().htBlatt() }
        }
    }

    private func seite(springen: @escaping (UUID) -> Void) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HTTitel(T("diary.title"))
            if plus.freischaltung.erlaubt(.tagebuch) {
                inhalt(springen: springen)
            } else {
                PlusHinweis(text: T("diary.plus"), oeffnen: zeigeBezahlseite)
                    .padding(.top, HTStyle.Mass.abstand)
            }
        }
        .padding(.horizontal, HTStyle.Mass.rand)
        .padding(.top, platz.klein ? 6 : 9)
        .padding(.bottom, HTStyle.Mass.abstand)
    }

    /// Hebt ein Stück und seine Zeile 1,2 s hervor.
    private func hervorheben(_ id: UUID) {
        withAnimation(wenigBewegung ? nil : .easeOut(duration: 0.15)) { markiert = id }
        Task {
            try? await Task.sleep(nanoseconds: 1_200_000_000)
            if markiert == id { withAnimation(.easeOut(duration: 0.3)) { markiert = nil } }
        }
    }

    /// Tipp ins Bild: Der Eintrag kommt in die Mitte.
    private func springen(zu id: UUID, _ rolle: ScrollViewProxy) {
        withAnimation(wenigBewegung ? nil : .easeInOut(duration: 0.3)) { rolle.scrollTo(id, anchor: .center) }
        hervorheben(id)
    }

    // MARK: Inhalt

    @ViewBuilder
    private func inhalt(springen: @escaping (UUID) -> Void) -> some View {
        let tb = daten.tagebuch
        let gruppen: [TagesGruppe] = tb.nachTagen()
        if gruppen.isEmpty {
            leer
        } else {
            let sichtbar: [TagesGruppe] = alleTage ? gruppen : Array(gruppen.prefix(ersteTage))
            LazyVStack(alignment: .leading, spacing: 0) {
                ForEach(Array(sichtbar.enumerated()), id: \.offset) { nr, gruppe in
                    if nr == 0, gruppe.summe > 0 {
                        neuesterTag(gruppe, springen: springen)
                    } else {
                        fruehererTag(gruppe, neuester: gruppen[0], springen: springen)
                    }
                }
            }
            if !alleTage && gruppen.count > ersteTage {
                Button { alleTage = true } label: { HTZeile(titel: T("diary.older"), pfeil: false, hoehe: 62, rolle: .textknopf) }
                    .buttonStyle(.plain)
            }
        }
        fuss(tb)
            .id("ende")
    }

    /// Noch nichts gemessen: dieselbe Röhre, leer bis jetzt gebaut.
    private var leer: some View {
        VStack(alignment: .leading, spacing: 0) {
            heutigeRoehre(teile: [], uhrzeiten: Tagesstrahl.uhrzeiten(TagesGruppe(tag: Calendar.current.startOfDay(for: heute), eintraege: [])), tippen: { _ in })
                .padding(.top, 34)
            Text(T("diary.empty.title").fest)
                .ht(.aussage, HTStyle.Farbe.text)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 32)
                .accessibilityAddTraits(.isHeader)
            Text(T("diary.empty").fest)
                .ht(.satz, HTStyle.Farbe.leise)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 6)
                .padding(.bottom, 24)
        }
    }

    // MARK: Tagesgruppe

    enum Naehe: Equatable { case heute, gestern, frueher }

    static func naehe(_ tag: Date, heute: Date, kalender: Calendar = .current) -> Naehe {
        if kalender.isDate(tag, inSameDayAs: heute) { return .heute }
        if let gestern = kalender.date(byAdding: .day, value: -1, to: heute), kalender.isDate(tag, inSameDayAs: gestern) { return .gestern }
        return .frueher
    }

    static func tagTitel(_ tag: Date, heute: Date) -> String {
        let datum = tag.formatted(.dateTime.day().month(.wide).locale(AppLanguageChoice.locale))
        switch naehe(tag, heute: heute) {
        case .heute: return T("diary.today") + " · " + datum
        case .gestern: return T("diary.yesterday") + " · " + datum
        case .frueher: return tag.formatted(.dateTime.weekday(.wide).locale(AppLanguageChoice.locale)) + " · " + datum
        }
    }

    /// Bei sehr großer Schrift sagt schon die Zeile über der Zahl „Gestern“: Der Tag heißt dann nur „23. Dezember“.
    static func tagKurz(_ tag: Date) -> String {
        tag.formatted(.dateTime.day().month(.wide).locale(AppLanguageChoice.locale))
    }

    /// Was die roten Punkte im Balken sind: „ohne Tunnel“, bei mehreren mit Zahl davor.
    static func rotText(_ g: TagesGruppe) -> String? {
        let zahl = g.eintraege.filter { !$0.geschuetzt }.count
        guard zahl > 0 else { return nil }
        return (zahl > 1 ? "\(zahl)\u{00A0}× " : "") + T("diary.unprotected")
    }

    /// Was die große Zahl misst: „Heute im Tunnel“ (nicht „geschützt“: Ob alles hindurchlief, steht für ältere Einträge nicht fest). Lief nur
    /// das Heimnetz durch den Tunnel, steht es allgemeiner da.
    static func dauerTitel(_ g: TagesGruppe, heute: Date) -> String {
        guard g.eintraege.contains(where: { $0.geschuetzt && $0.nurHeimnetz != true }) else { return T("diary.day.connected") }
        switch naehe(g.tag, heute: heute) {
        case .heute: return T("diary.protected.today")
        case .gestern: return T("diary.protected.yesterday")
        case .frueher: return T("diary.protected")
        }
    }

    /// Den Namen des Ziels nennt ein Eintrag nur, wenn er etwas unterscheidet: mehrere Ziele an diesem Tag oder ein anderes als zuletzt.
    static func zeigtZiel(_ g: TagesGruppe, neuester: TagesGruppe) -> Bool {
        g.zuhauseNamen.count > 1 || (g.zuhauseNamen.first != nil && g.zuhauseNamen.first != neuester.zuhauseNamen.first)
    }

    /// Der neueste Tag: was gemessen ist, dann die Zahl, dann der Tag als Röhre mit Uhrzeiten.
    private func neuesterTag(_ g: TagesGruppe, springen: @escaping (UUID) -> Void) -> some View {
        let nah = Self.naehe(g.tag, heute: heute)
        // „Zuletzt im Tunnel“ allein sagt nicht, wann.
        let titel = Self.dauerTitel(g, heute: heute) + (nah == .frueher ? " · " + Self.tagKurz(g.tag) : "")
        let stuecke = teile(g), tippen: (CGPoint) -> Void = { if let id = Tagesstrahl.eintrag(bei: $0, in: g) { springen(id) } }
        return VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 0) {
                Text(titel.fest)
                    .ht(.satz, HTStyle.Farbe.leise)
                    .fixedSize(horizontal: false, vertical: true)
                Text(g.summe.dauerKurz)
                    .ht(.zahl, HTStyle.Farbe.text)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                    .accessibilityLabel(g.summe.dauerText)
            }
            .accessibilityElement(children: .combine)
            .padding(.top, 8)
            Group {
                if nah == .heute {
                    heutigeRoehre(teile: stuecke, uhrzeiten: Tagesstrahl.uhrzeiten(g), tippen: tippen)
                } else {
                    Tagesstrahl(teile: stuecke, uhrzeiten: Tagesstrahl.uhrzeiten(g), hoehe: 30, markiert: markiert, tippen: tippen)
                }
            }
            .padding(.top, 8)
            .padding(.bottom, 5)
            eintraege(g, mitZiel: Self.zeigtZiel(g, neuester: g))
        }
    }

    /// Heute ist erst bis jetzt gebaut, der Rest gepunktet; das Bild geht jede Minute weiter.
    private func heutigeRoehre(teile: [Tagesstrahl.Teil], uhrzeiten: [Tagesstrahl.Uhrzeit], tippen: @escaping (CGPoint) -> Void) -> some View {
        let demo = UserDefaults.standard.bool(forKey: "seedDemo")
        return TimelineView(.everyMinute) { zeit in
            Tagesstrahl(teile: teile, uhrzeiten: uhrzeiten, hoehe: 30, jetzt: Tagesstrahl.stelle(demo ? heute : zeit.date), markiert: markiert, tippen: tippen)
        }
    }

    private func fruehererTag(_ g: TagesGruppe, neuester: TagesGruppe, springen: @escaping (UUID) -> Void) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HTTagKopf(titel: Self.tagTitel(g.tag, heute: heute)) {
                if g.summe > 0 {
                    Text(g.summe.dauerKurz)
                        .ht(.zusatz, HTStyle.Farbe.leise)
                        .accessibilityLabel(g.summe.dauerText)
                } else if let rot = Self.rotText(g) {
                    Text(rot).ht(.zusatz, HTStyle.Farbe.schlecht)
                }
            }
            .padding(.top, platz.schmal ? 24 : 15)
            .padding(.bottom, 6)
            Tagesstrahl(teile: teile(g), hoehe: 22, markiert: markiert) { stelle in
                if let id = Tagesstrahl.eintrag(bei: stelle, in: g) { springen(id) }
            }
            .padding(.bottom, 5)
            eintraege(g, mitZiel: Self.zeigtZiel(g, neuester: neuester))
        }
    }

    private func teile(_ g: TagesGruppe) -> [Tagesstrahl.Teil] {
        g.eintraege.map { Tagesstrahl.Teil(id: $0.id, abschnitt: g.abschnitt($0)) }
    }

    private func eintraege(_ g: TagesGruppe, mitZiel: Bool) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(g.eintraege) { e in
                Haarlinie()
                Button { hervorheben(e.id) } label: { eintragZeile(e, in: g, mitZiel: mitZiel) }
                    .buttonStyle(.plain)
                    .background(HTStyle.Farbe.roehreBau.opacity(markiert == e.id ? 1 : 0).padding(.horizontal, -8))
                    .accessibilityElement(children: .combine)
                    .accessibilityRemoveTraits(.isButton)
                    .id(e.id)
            }
        }
    }

    // MARK: Eintrag

    /// „12:06 – 12:48“; mit unbekanntem Ende oder ohne Dauer (fremdes WLAN ohne Tunnel) nur die Uhrzeit. Geht es über Mitternacht weiter,
    /// endet der Tag um 24:00.
    private func zeitspanne(_ e: TagebuchEintrag, in g: TagesGruppe) -> String {
        guard e.dauer > 0 else { return e.beginn.uhrzeit }
        let ende = g.ueberMitternacht.contains(e.id) ? "24:00" : e.beginn.addingTimeInterval(e.dauer).uhrzeit
        return e.beginn.uhrzeit + "\u{00A0}–\u{00A0}" + ende
    }

    /// Was neben der Uhrzeit steht: Ziel (nur bei mehreren), „Automatisch“ oder „Von Hand“, „nur Heimnetz“, „seit gestern“, „über Mitternacht“.
    static func zusaetze(_ e: TagebuchEintrag, in g: TagesGruppe, heute: Bool, mitZiel: Bool) -> [String] {
        guard e.geschuetzt else { return [] }
        let weiter = g.ueberMitternacht.contains(e.id)
        var teile: [String] = []
        if mitZiel, let name = e.zuhauseName { teile.append(name) }
        if !weiter, let auto = e.automatisch { teile.append(T(auto ? "diary.mode.auto" : "diary.mode.manual")) }
        if e.nurHeimnetz == true { teile.append(T("diary.homeonly")) }
        if g.seitGestern.contains(e.id) { teile.append(T(heute ? "diary.since" : "diary.since.before")) }
        if weiter { teile.append(T("diary.goeson")) }
        return teile
    }

    private func eintragZeile(_ e: TagebuchEintrag, in g: TagesGruppe, mitZiel: Bool) -> some View {
        let zusaetze = Self.zusaetze(e, in: g, heute: Self.naehe(g.tag, heute: heute) == .heute, mitZiel: mitZiel)
        let dauer = e.geschuetzt ? (e.dauerUnbekannt == true ? T("diary.duration.unknown") : TimeInterval(e.minuten * 60).dauerKurz) : T("diary.unprotected")
        let laut = e.geschuetzt && e.dauerUnbekannt != true ? TimeInterval(e.minuten * 60).dauerText : dauer
        let rechts = Text(dauer).ht(.zusatz, e.geschuetzt ? HTStyle.Farbe.leise : HTStyle.Farbe.schlecht).accessibilityLabel(laut)
        return HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 1) {
                Text((e.wlanName ?? T("diary.cellular")).nurAmLeerzeichen)
                    .ht(.zeile, HTStyle.Farbe.text)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityLabel(e.wlanName ?? T("diary.cellular"))
                if gross {
                    // Die Zeit, darunter Dauer und Art.
                    Text(zeitspanne(e, in: g)).ht(.zusatz, HTStyle.Farbe.leise)
                    if zusaetze.isEmpty {
                        rechts
                    } else {
                        Text(([dauer] + zusaetze).joined(separator: " · ").fest)
                            .ht(.zusatz, HTStyle.Farbe.leise)
                            .accessibilityLabel(([laut] + zusaetze).joined(separator: ", "))
                    }
                } else {
                    Text(([zeitspanne(e, in: g)] + zusaetze).joined(separator: " · ").fest)
                        .ht(.zusatz, HTStyle.Farbe.leise)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, alignment: .leading)
            if !gross { rechts.multilineTextAlignment(.trailing).fixedSize() }
        }
        .padding(.vertical, gross ? 10 : 6)
        .frame(minHeight: 56)
        .contentShape(Rectangle())
    }

    // MARK: Fuß

    private func fuss(_ tb: Tagebuch) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Haarlinie()
            Text(T("diary.saved").fest)
                .ht(.zusatz, HTStyle.Farbe.leise)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 10)
            let reihe = gross ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0)) : AnyLayout(HStackLayout(spacing: HTStyle.Mass.eng))
            reihe {
                if !tb.eintraege.isEmpty {
                    ShareLink(item: tabelle(tb)) { WortKnopfBild(text: T("diary.share.short")) }
                        .buttonStyle(.plain)
                        .accessibilityLabel(Text(T("diary.share")))
                    if !gross { Spacer(minLength: 0) }
                }
                WortKnopf(text: T("diary.gaps")) { zeigeLuecken = true }
                if !tb.eintraege.isEmpty {
                    if !gross { Spacer(minLength: 0) }
                    WortKnopf(text: T("diary.clear.short"), farbe: HTStyle.Farbe.schlecht) { leerenFragen = true }
                        .accessibilityLabel(Text(T("diary.clear")))
                }
            }
        }
    }

    private func tabelle(_ tb: Tagebuch) -> String {
        tb.tabelle(kopf: [T("diary.csv.start"), T("diary.csv.network"), T("diary.csv.minutes"), T("diary.csv.protected")],
                   ja: T("diary.csv.yes"), nein: T("diary.csv.no"), ohneWLAN: T("diary.cellular"))
    }
}

/// Name des Tages links, Summe rechts auf derselben Grundlinie; bei größter Schrift untereinander.
private struct HTTagKopf<Rechts: View>: View {
    let titel: String
    @ViewBuilder let rechts: Rechts
    @Environment(\.dynamicTypeSize) private var schrift

    var body: some View {
        let gross = schrift.isAccessibilitySize
        let reihe = gross ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0)) : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 10))
        reihe {
            Text(titel.fest)
                .ht(.tag, HTStyle.Farbe.text)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityAddTraits(.isHeader)
            rechts.fixedSize()
        }
    }
}

/// „Was fehlt hier?“: was das Tagebuch miterlebt, was nicht, und wo es liegt.
private struct LueckenBlatt: View {
    @Environment(\.dismiss) private var schliessen

    var body: some View {
        VStack(spacing: 0) {
            BlattKopf(zurueck: nil) { Rundknopf(art: .kreuz, name: T("common.close")) { schliessen() }.padding(.trailing, -4) }
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    HTTitel(T("diary.gaps"))
                    ForEach(["diary.scope", "diary.local"], id: \.self) { key in
                        Text(T(key).fest)
                            .ht(.satz, HTStyle.Farbe.text)
                            .fixedSize(horizontal: false, vertical: true)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                .padding(.horizontal, HTStyle.Mass.rand)
                .padding(.bottom, HTStyle.Mass.abstand * 2)
            }
        }
        .presentationDetents([.medium, .large])
    }
}

/// Ein Tag von 0 bis 24 Uhr als schlanke Röhre: Jede Verbindung liegt an ihrer echten Uhrzeit und ist maßstäblich lang. Mit Tunnel ist das
/// Stück grün und geschlossen wie der Tunnel auf „Unterwegs“, ohne Tunnel ein roter Punkt in der Mitte. Nichts ragt über die Röhre hinaus.
/// Die Einträge darunter nennen beides in Worten; ein Tipp führt dorthin.
struct Tagesstrahl: View {
    struct Teil: Equatable, Identifiable {
        let id: UUID
        let abschnitt: TagesAbschnitt
    }

    let teile: [Teil]
    /// „0 … 24“ steht einmal, beim obersten Tag; die Röhren darunter haben denselben Maßstab.
    var uhrzeiten: [Uhrzeit] = []
    var hoehe: CGFloat = 22
    /// Bis hierher ist der heutige Tag schon gebaut (0…1); nil: ganzer Tag.
    var jetzt: Double?
    var markiert: UUID?
    /// Angetippte Stelle in pt (`y` = Breite der Röhre).
    var tippen: (CGPoint) -> Void = { _ in }

    /// Eine beschriftete Uhrzeit und ihre Stelle, 0…1 des Tages.
    struct Uhrzeit: Equatable {
        let stunde: Int
        let stelle: Double
    }

    static func uhrzeiten(_ g: TagesGruppe, kalender: Calendar = .current) -> [Uhrzeit] {
        [0, 6, 12, 18, 24].map { Uhrzeit(stunde: $0, stelle: g.stelle(stunde: $0, kalender: kalender)) }
    }

    /// Wo ein Zeitpunkt in seinem Tag liegt, 0…1.
    static func stelle(_ d: Date, kalender: Calendar = .current) -> Double {
        let (beginn, ende) = TagesGruppe.grenzen(d, kalender)
        return min(1, max(0, d.timeIntervalSince(beginn) / max(1, ende.timeIntervalSince(beginn))))
    }

    /// Luft über und unter der Röhre, für den kräftigeren Rand beim Hervorheben.
    static let ueberstand: CGFloat = 4
    /// Halbe Breite der Öffnungen.
    static let ellipse: CGFloat = 5
    /// So weit neben einem Stück trifft ein Tipp noch.
    static let treffer: CGFloat = 22

    /// Durchmesser des roten Punkts und kleinste Länge mit Tunnel.
    static let punkt: CGFloat = 8
    static let kuerzeste: CGFloat = 6
    /// Außenrand der Röhre links und rechts.
    static let rand: CGFloat = 1

    /// Lage und Länge in pt, maßstäblich über die ganze Röhre und immer innerhalb ihres Umrisses. Ohne Tunnel hat ein Eintrag keine Dauer:
    /// Dort ist es ein Punkt mit der Mitte auf der Uhrzeit.
    static func lage(_ t: TagesAbschnitt, breite: CGFloat) -> (x: CGFloat, laenge: CGFloat) {
        let innen = breite - 2 * rand, laenge = t.geschuetzt ? min(innen, max(CGFloat(t.bis - t.von) * breite, kuerzeste)) : punkt
        let x = CGFloat(t.von) * breite - (t.geschuetzt ? 0 : punkt / 2)
        return (max(rand, min(x, breite - rand - laenge)), laenge)
    }

    /// Mitte einer Uhrzeit unter der Röhre; nur 0 steht links- und 24 rechtsbündig.
    static func mitte(_ u: Uhrzeit, breite: CGFloat) -> CGFloat { breite * CGFloat(u.stelle) }

    /// Der Eintrag, dessen Stück am nächsten an der Stelle liegt (`x` in pt, `y` = Breite der Röhre). Weiter als 22 pt daneben: keiner.
    static func eintrag(bei stelle: CGPoint, in gruppe: TagesGruppe, kalender: Calendar = .current) -> UUID? {
        let breite = stelle.y
        func abstand(_ e: TagebuchEintrag) -> CGFloat {
            let (x, laenge) = lage(gruppe.abschnitt(e, kalender: kalender), breite: breite)
            return max(x - stelle.x, stelle.x - x - laenge, 0)
        }
        guard breite > 0, let nah = gruppe.eintraege.min(by: { abstand($0) < abstand($1) }), abstand(nah) <= treffer else { return nil }
        return nah.id
    }

    var body: some View {
        VStack(spacing: 3) {
            GeometryReader { platz in
                Canvas { ctx, groesse in
                    leereRoehre(ctx, breite: groesse.width)
                    let innen = umriss(breite: groesse.width)
                    // Zuerst mit Tunnel, dann die roten Punkte: Rot darf nie verdeckt sein.
                    for t in teile.sorted(by: { $0.abschnitt.geschuetzt && !$1.abschnitt.geschuetzt }) {
                        let (x, laenge) = Self.lage(t.abschnitt, breite: groesse.width)
                        if t.abschnitt.geschuetzt {
                            var feld = ctx
                            feld.clip(to: innen)
                            gruen(feld, x: x, laenge: laenge, stark: markiert == t.id)
                        } else {
                            rot(ctx, mitte: x + laenge / 2, stark: markiert == t.id)
                        }
                    }
                }
                // Tippfläche mindestens 44 pt hoch, ohne die Seite zu strecken.
                .contentShape(Rectangle().inset(by: -7))
                .onTapGesture { tippen(CGPoint(x: $0.x, y: platz.size.width)) }
            }
            .frame(height: hoehe + 2 * Self.ueberstand)
            if !uhrzeiten.isEmpty { Stunden(uhrzeiten: uhrzeiten) }
        }
        .accessibilityHidden(true)
    }

    // MARK: Zeichnung

    private var oben: CGFloat { Self.ueberstand + 1.5 }
    private var unten: CGFloat { Self.ueberstand + hoehe - 1.5 }

    private func strich(_ x1: CGFloat, _ x2: CGFloat, _ y: CGFloat) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: x1, y: y))
        p.addLine(to: CGPoint(x: x2, y: y))
        return p
    }

    private func oeffnung(_ x: CGFloat) -> Path {
        Path(ellipseIn: CGRect(x: x - Self.ellipse, y: oben, width: 2 * Self.ellipse, height: unten - oben))
    }

    /// Alles, was zur Röhre gehört, samt ihrem Strich. Ein Stück kurz vor Mitternacht endet so an der rechten Öffnung.
    private func umriss(breite: CGFloat) -> Path {
        let e = Self.ellipse + Self.rand, hoch = CGRect(x: 0, y: oben - 1, width: 2 * e, height: unten - oben + 2)
        var p = Path(ellipseIn: hoch)
        p.addEllipse(in: hoch.offsetBy(dx: breite - 2 * e, dy: 0))
        p.addRect(CGRect(x: e, y: oben - 1, width: max(0, breite - 2 * e), height: unten - oben + 2))
        return p
    }

    private func leereRoehre(_ ctx: GraphicsContext, breite: CGFloat) {
        let farbe = GraphicsContext.Shading.color(HTStyle.Farbe.tagRand), e = Self.ellipse, rechts = breite - e - 1
        let bis = jetzt.map { min(rechts, max(e + 1, CGFloat($0) * breite)) } ?? rechts
        let fest = StrokeStyle(lineWidth: 1.2, lineCap: .round), punkte = StrokeStyle(lineWidth: 1.2, lineCap: .round, dash: [2, 5])
        for y in [oben, unten] {
            ctx.stroke(strich(e + 1, bis, y), with: farbe, style: fest)
            if jetzt != nil, bis + 4 < rechts { ctx.stroke(strich(bis + 4, rechts, y), with: farbe, style: punkte) }
        }
        ctx.stroke(oeffnung(rechts), with: farbe, style: jetzt == nil ? fest : StrokeStyle(lineWidth: 1.2, lineCap: .round, dash: [2, 4]))
        ctx.stroke(oeffnung(e + 1), with: farbe, style: fest)
    }

    /// Mit Tunnel: ab 16 breit eine kleine Röhre mit Öffnung, darunter ein Umriss.
    private func gruen(_ ctx: GraphicsContext, x: CGFloat, laenge: CGFloat, stark: Bool) {
        let farbe = GraphicsContext.Shading.color(HTStyle.Farbe.gut), innen = GraphicsContext.Shading.color(HTStyle.Farbe.roehreInnen)
        let e = Self.ellipse, linie: CGFloat = stark ? 3.5 : 2
        if laenge < 16 {
            let form = Path(roundedRect: CGRect(x: x + 1, y: oben, width: laenge - 2, height: unten - oben), cornerRadius: min(4, laenge / 2 - 1))
            ctx.fill(form, with: innen)
            ctx.stroke(form, with: farbe, lineWidth: linie)
            return
        }
        let links = x + e, rechts = x + laenge - e, mitte = (oben + unten) / 2, halb = (unten - oben) / 2
        var form = Path()
        form.move(to: CGPoint(x: links, y: oben))
        form.addLine(to: CGPoint(x: rechts, y: oben))
        // Halbe Ellipse nach rechts, wie die Öffnung links.
        let k: CGFloat = 0.5523
        form.addCurve(to: CGPoint(x: rechts + e, y: mitte), control1: CGPoint(x: rechts + e * k, y: oben), control2: CGPoint(x: rechts + e, y: mitte - halb * k))
        form.addCurve(to: CGPoint(x: rechts, y: unten), control1: CGPoint(x: rechts + e, y: mitte + halb * k), control2: CGPoint(x: rechts + e * k, y: unten))
        form.addLine(to: CGPoint(x: links, y: unten))
        form.closeSubpath()
        ctx.fill(form, with: innen)
        ctx.stroke(form, with: farbe, style: StrokeStyle(lineWidth: linie, lineJoin: .round))
        ctx.fill(oeffnung(links), with: .color(HTStyle.Farbe.grund))
        ctx.stroke(oeffnung(links), with: farbe, lineWidth: linie)
    }

    /// Ohne Tunnel: ein Punkt wie die, die auf „Unterwegs“ entweichen. Rund statt Röhre, so unterscheidet er sich auch ohne Farbe; ein Hof in
    /// der Farbe des Grunds hebt ihn von einem Stück Tunnel darunter ab.
    private func rot(_ ctx: GraphicsContext, mitte x: CGFloat, stark: Bool) {
        let r = Self.punkt / 2 + (stark ? 2 : 0), y = (oben + unten) / 2
        func kreis(_ r: CGFloat) -> Path { Path(ellipseIn: CGRect(x: x - r, y: y - r, width: 2 * r, height: 2 * r)) }
        ctx.fill(kreis(r + 1.5), with: .color(HTStyle.Farbe.grund))
        ctx.fill(kreis(r), with: .color(HTStyle.Farbe.schlecht))
    }
}

/// Die Uhrzeiten unter der Tagesröhre: jede mit ihrer Mitte genau unter ihrer Stelle.
private struct Stunden: View {
    let uhrzeiten: [Tagesstrahl.Uhrzeit]

    var body: some View {
        StundenReihe(uhrzeiten: uhrzeiten) {
            ForEach(uhrzeiten, id: \.stunde) { u in
                Text(verbatim: "\(u.stunde)")
                    .ht(.stunde, HTStyle.Farbe.leise)
                    .monospacedDigit()
                    .fixedSize()
            }
        }
    }
}

struct StundenReihe: Layout {
    let uhrzeiten: [Tagesstrahl.Uhrzeit]

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        CGSize(width: proposal.width ?? 335, height: subviews.map { $0.sizeThatFits(.unspecified).height }.max() ?? 0)
    }

    func placeSubviews(in rahmen: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        for (u, zahl) in zip(uhrzeiten, subviews) {
            let anker: UnitPoint = u.stunde == 0 ? .topLeading : (u.stunde == 24 ? .topTrailing : .top)
            zahl.place(at: CGPoint(x: rahmen.minX + Tagesstrahl.mitte(u, breite: rahmen.width), y: rahmen.minY), anchor: anker, proposal: .unspecified)
        }
    }
}
