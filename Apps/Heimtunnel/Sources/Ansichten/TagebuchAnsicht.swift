import SwiftUI

/// Tagebuch (Plus) nach Abstimmung Runde 2: Astra 5-a. Titel „Tagebuch“, darunter „Nur auf diesem iPhone gespeichert.“ und der Satz,
/// dass nur aufgezeichnete Verbindungen erscheinen. Je Kalendertag eine Gruppe („Heute · 14. Dezember“), beim neuesten Tag die
/// Zeit im Tunnel groß und leicht („1:10 Std.“), darunter die Einträge mit Zeitspanne, Dauer, Ort (WLAN), Zuhause und
/// „Von Hand“ / „Automatisch“. Ehrlich: keine Datenmengen (iOS liefert sie für das eingebaute VPN nicht), keine Quote „x von y“.
/// Fuß: Teilen (Tabelle) und Löschen. Höchstens 500 Einträge.
struct TagebuchAnsicht: View {
    @EnvironmentObject private var daten: AppDaten
    @EnvironmentObject private var plus: PlusStore
    @EnvironmentObject private var tunnel: TunnelController
    /// Welcher Tag „Heute“ heißt (wechselt um Mitternacht mit, siehe `TagWechsel`).
    let heute: Date
    let zeigeBezahlseite: () -> Void
    @Environment(\.dynamicTypeSize) private var schrift
    @State private var leerenFragen = false
    @State private var alleTage = false
    /// Eintrag, dessen Stück im Tagestunnel angetippt wurde: Er leuchtet kurz auf.
    @State private var markiert: UUID?
    @Environment(\.accessibilityReduceMotion) private var wenigBewegung

    /// So viele Tage zeigt das Tagebuch, bevor „Ältere Einträge ansehen“ den Rest aufklappt.
    private let ersteTage = 3

    var body: some View {
        NavigationStack {
            ScrollViewReader { rolle in
                ScrollView {
                    seite(springen: { springen(zu: $0, rolle) })
                }
            }
            .background(HTStyle.Farbe.grund)
            .toolbar(.hidden, for: .navigationBar)
            .confirmationDialog(T("diary.clear.title"), isPresented: $leerenFragen, titleVisibility: .visible) {
                Button(T("diary.clear.confirm"), role: .destructive) { TunnelBedienung.tagebuchLeeren(daten: daten, tunnel: tunnel) }
                Button(T("common.cancel"), role: .cancel) {}
            } message: {
                Text(T("diary.clear.keeps"))
            }
        }
    }

    private func seite(springen: @escaping (UUID) -> Void) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            kopf
                .padding(.top, HTStyle.Mass.abstand)
            if plus.freischaltung.erlaubt(.tagebuch) {
                inhalt(springen: springen)
            } else {
                PlusHinweis(text: T("diary.plus"), oeffnen: zeigeBezahlseite)
                    .padding(.top, HTStyle.Mass.abstand)
            }
        }
        .padding(.horizontal, HTStyle.Mass.rand)
        .padding(.bottom, HTStyle.Mass.abstand * 2)
    }

    /// Tipp auf ein Stück im Tagestunnel: Sein Eintrag kommt ins Bild und ist eine Sekunde lang hinterlegt.
    private func springen(zu id: UUID, _ rolle: ScrollViewProxy) {
        withAnimation(wenigBewegung ? nil : .easeInOut(duration: 0.3)) {
            rolle.scrollTo(id, anchor: .center)
            markiert = id
        }
        Task {
            try? await Task.sleep(nanoseconds: 1_200_000_000)
            if markiert == id { withAnimation(.easeOut(duration: 0.3)) { markiert = nil } }
        }
    }

    // MARK: Kopf

    private var kopf: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(T("diary.title"))
                .font(HTStyle.Schrift.ortGross)
                .foregroundStyle(HTStyle.Farbe.text)
                .accessibilityAddTraits(.isHeader)
        }
    }

    // MARK: Inhalt

    @ViewBuilder
    private func inhalt(springen: @escaping (UUID) -> Void) -> some View {
        let tb = daten.tagebuch
        let gruppen: [TagesGruppe] = tb.nachTagen()
        if gruppen.isEmpty {
            Text(T("diary.empty"))
                .font(HTStyle.Schrift.zeile)
                .foregroundStyle(HTStyle.Farbe.leise)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 22)
        } else {
            let sichtbar: [TagesGruppe] = alleTage ? gruppen : Array(gruppen.prefix(ersteTage))
            LazyVStack(alignment: .leading, spacing: 0) {
                ForEach(Array(sichtbar.enumerated()), id: \.offset) { nr, gruppe in
                    tagesGruppe(gruppe, gross: nr == 0, mitZiel: Self.zeigtZiel(gruppe, neuester: gruppen[0]), springen: springen)
                        .padding(.top, nr == 0 ? 22 : 26)
                }
            }
            if !alleTage && gruppen.count > ersteTage {
                Button {
                    alleTage = true
                } label: {
                    Text(verbatim: T("diary.older") + " ›")
                        .font(HTStyle.Schrift.zeileMittel)
                        .foregroundStyle(HTStyle.Farbe.text)
                        .frame(minHeight: HTStyle.Mass.minZiel)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .padding(.top, 18)
            }
        }
        fuss(tb)
            .padding(.top, 26)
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

    /// Was die roten Striche im Balken sind: „ohne Tunnel“, bei mehreren mit Zahl davor.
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

    /// Satz unter der großen Dauer: „Mit Wien verbunden“ (ein Zuhause), sonst „Verbunden“; ohne Tunnel „Heute ohne Tunnel“.
    private func dauerSatz(_ g: TagesGruppe) -> String {
        let namen = g.zuhauseNamen
        if namen.count == 1, let name = namen.first { return T("diary.day.with", name) }
        return T("diary.day.connected")
    }

    private func tagesGruppe(_ g: TagesGruppe, gross: Bool, mitZiel: Bool, springen: @escaping (UUID) -> Void) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            // Beim neuesten Tag zuerst, was gemessen ist, dann die Zahl.
            if gross, g.geschuetzteDauer > 0 {
                VStack(alignment: .leading, spacing: 0) {
                    Text(Self.dauerTitel(g, heute: heute))
                        .font(HTStyle.Schrift.satz)
                        .foregroundStyle(HTStyle.Farbe.leise)
                        .fixedSize(horizontal: false, vertical: true)
                        .dynamicTypeSize(...DynamicTypeSize.accessibility3)
                    Text(g.geschuetzteDauer.dauerKurz)
                        .font(HTStyle.Schrift.zahlTag)
                        .monospacedDigit()
                        .foregroundStyle(HTStyle.Farbe.text)
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                        .accessibilityLabel(g.geschuetzteDauer.dauerText)
                }
                .accessibilityElement(children: .combine)
                .padding(.bottom, 14)
            }
            HTZeileOderStapel {
                Text(tagText(g, gross: gross))
                    .font(HTStyle.Schrift.zeilenTitel)
                    .foregroundStyle(HTStyle.Farbe.text)
                    .accessibilityAddTraits(.isHeader)
                Spacer(minLength: 0)
                VStack(alignment: schrift.isAccessibilitySize ? .leading : .trailing, spacing: 2) {
                    if !gross && g.geschuetzteDauer > 0 {
                        Text(g.geschuetzteDauer.dauerKurz)
                            .font(HTStyle.Schrift.klein)
                            .foregroundStyle(HTStyle.Farbe.leise)
                            .lineLimit(1)
                            .accessibilityLabel(g.geschuetzteDauer.dauerText)
                    }
                    if let rot = Self.rotText(g) {
                        Text(rot)
                            .font(HTStyle.Schrift.klein)
                            .foregroundStyle(HTStyle.Farbe.schlecht)
                            .lineLimit(1)
                    }
                }
            }
            if gross { tagSatz(g) }
            Tagesstrahl(teile: g.abschnitte(), uhrzeiten: gross ? Tagesstrahl.uhrzeiten(g) : []) { stelle in
                if let e = Tagesstrahl.eintrag(bei: stelle, in: g) { springen(e) }
            }
                .padding(.top, gross ? 10 : 6)
                .padding(.bottom, 10)
            VStack(alignment: .leading, spacing: 0) {
                ForEach(g.eintraege) { e in
                    Haarlinie()
                    eintragZeile(e, mitZiel: mitZiel)
                        .background(HTStyle.Farbe.roehreBau.opacity(markiert == e.id ? 1 : 0).padding(.horizontal, -8))
                        .id(e.id)
                }
            }
        }
    }

    private func tagText(_ g: TagesGruppe, gross: Bool) -> String {
        gross && schrift.isAccessibilitySize && g.geschuetzteDauer > 0 ? Self.tagKurz(g.tag) : Self.tagTitel(g.tag, heute: heute)
    }

    /// Satz unter dem neuesten Tag. Bei sehr großer Schrift entfällt „Mit … verbunden“, damit der Balken auf der ersten Seite steht.
    @ViewBuilder
    private func tagSatz(_ g: TagesGruppe) -> some View {
        if g.geschuetzteDauer > 0 {
            if !schrift.isAccessibilitySize { nebensatz(dauerSatz(g)) }
        } else if g.eintraege.contains(where: \.geschuetzt) {
            nebensatz(dauerSatz(g) + " · " + T("diary.duration.unknown")).padding(.top, 6)
        } else {
            nebensatz(T("diary.day.none")).padding(.top, 6)
        }
    }

    private func nebensatz(_ text: String) -> some View {
        Text(text)
            .font(HTStyle.Schrift.zeile)
            .foregroundStyle(HTStyle.Farbe.leise)
            .fixedSize(horizontal: false, vertical: true)
    }

    // MARK: Eintrag

    private func uhrzeit(_ d: Date) -> String {
        d.formatted(.dateTime.hour().minute().locale(AppLanguageChoice.locale))
    }

    /// „12:06 – 12:48“; mit unbekanntem Ende oder ohne Dauer (fremdes WLAN ohne Tunnel) nur die Uhrzeit.
    private func zeitspanne(_ e: TagebuchEintrag) -> String {
        guard e.dauer > 0 else { return uhrzeit(e.beginn) }
        return uhrzeit(e.beginn) + " – " + uhrzeit(e.beginn.addingTimeInterval(e.dauer))
    }

    /// „Automatisch“ oder „Von Hand“, bei mehreren Zielen mit Namen davor; ohne Tunnel „ohne Tunnel“.
    private func unterzeile(_ e: TagebuchEintrag, mitZiel: Bool) -> String {
        guard e.geschuetzt else { return T("diary.unprotected") }
        var teile: [String] = []
        if mitZiel, let name = e.zuhauseName { teile.append(name) }
        if let auto = e.automatisch { teile.append(auto ? T("diary.mode.auto") : T("diary.mode.manual")) }
        if e.nurHeimnetz == true { teile.append(T("diary.homeonly")) }
        if teile.isEmpty { return T("diary.legend.on") }
        // Bei sehr großer Schrift untereinander, sonst endet eine Zeile mit einem losen Punkt.
        return teile.joined(separator: schrift.isAccessibilitySize ? "\n" : " · ")
    }

    private func eintragZeile(_ e: TagebuchEintrag, mitZiel: Bool) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            HTZeileOderStapel {
                Text(verbatim: zeitspanne(e))
                    .font(HTStyle.Schrift.uhrzeit)
                    .foregroundStyle(HTStyle.Farbe.leise)
                    .lineLimit(1)
                Spacer(minLength: 0)
                if e.geschuetzt {
                    Text(e.dauerUnbekannt == true ? T("diary.duration.unknown") : e.dauer.dauerKurz)
                        .font(HTStyle.Schrift.klein)
                        .foregroundStyle(HTStyle.Farbe.leise)
                        .lineLimit(1)
                        .accessibilityLabel(e.dauerUnbekannt == true ? T("diary.duration.unknown") : e.dauer.dauerText)
                }
            }
            Text(e.wlanName ?? T("diary.cellular"))
                .font(HTStyle.Schrift.zeilenTitel)
                .foregroundStyle(HTStyle.Farbe.text)
                .fixedSize(horizontal: false, vertical: true)
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text(unterzeile(e, mitZiel: mitZiel))
                    .font(HTStyle.Schrift.klein)
                    .foregroundStyle(HTStyle.Farbe.leise)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    // MARK: Fuß

    private func fuss(_ tb: Tagebuch) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Haarlinie()
            HStack(alignment: .center, spacing: 14) {
                Text(T("diary.saved"))
                    .font(HTStyle.Schrift.mini)
                    .foregroundStyle(HTStyle.Farbe.leise)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: HTStyle.Mass.eng)
                if !tb.eintraege.isEmpty {
                    ShareLink(item: tabelle(tb)) {
                        Text(T("diary.share.short"))
                            .font(HTStyle.Schrift.kleinStark)
                            .foregroundStyle(HTStyle.Farbe.text)
                    }
                    .frame(minHeight: HTStyle.Mass.minZiel)
                    .accessibilityLabel(Text(T("diary.share")))
                    Button(T("diary.clear.short")) { leerenFragen = true }
                        .font(HTStyle.Schrift.kleinStark)
                        .foregroundStyle(HTStyle.Farbe.schlecht)
                        .frame(minHeight: HTStyle.Mass.minZiel)
                        .accessibilityLabel(Text(T("diary.clear")))
                }
            }
            Text(T("diary.scope"))
                .font(HTStyle.Schrift.mini)
                .foregroundStyle(HTStyle.Farbe.leise)
                .fixedSize(horizontal: false, vertical: true)
            Text(T("diary.local"))
                .font(HTStyle.Schrift.mini)
                .foregroundStyle(HTStyle.Farbe.leise)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func tabelle(_ tb: Tagebuch) -> String {
        tb.tabelle(kopf: [T("diary.csv.start"), T("diary.csv.network"), T("diary.csv.minutes"), T("diary.csv.protected")],
                   ja: T("diary.csv.yes"), nein: T("diary.csv.no"), ohneWLAN: T("diary.cellular"))
    }
}

/// Ein Tag von 0 bis 24 Uhr als schlanke Röhre: Jede Verbindung liegt an ihrer echten Uhrzeit, gleiche Dauer ist an jedem Tag gleich lang.
/// Mit Tunnel ist das Stück grün und geschlossen wie der Tunnel auf „Unterwegs“, ohne Tunnel rot gestrichelt und oben undicht. Die Einträge
/// darunter nennen beides in Worten; ein Tipp auf ein Stück führt dorthin.
struct Tagesstrahl: View {
    let teile: [TagesAbschnitt]
    /// „0:00 … 24:00“ steht einmal, beim obersten Tag; die Röhren darunter haben denselben Maßstab.
    var uhrzeiten: [Uhrzeit] = []
    /// Angetippte Stelle, 0…1 des Tages.
    var tippen: (CGPoint) -> Void = { _ in }
    @ScaledMetric(relativeTo: .footnote) private var zeilenhoehe: CGFloat = 18

    /// Eine beschriftete Uhrzeit und ihre Stelle, 0…1 des Tages.
    struct Uhrzeit: Equatable {
        let stunde: Int
        let stelle: Double
    }

    static func uhrzeiten(_ g: TagesGruppe, kalender: Calendar = .current) -> [Uhrzeit] {
        [0, 6, 12, 18, 24].map { Uhrzeit(stunde: $0, stelle: g.stelle(stunde: $0, kalender: kalender)) }
    }

    /// Höhe der Röhre und die Luft darüber, durch die es ohne Tunnel entweicht.
    static let hoehe: CGFloat = 20
    static let luft: CGFloat = 7
    /// Halbe Breite der Öffnungen.
    static let ellipse: CGFloat = 4

    /// Lage und Länge in pt; ganz kurze Verbindungen bleiben sichtbar und rutschen nicht über Mitternacht hinaus. Ein undichtes Stück
    /// braucht 40 pt, sonst sind Öffnung und Riss nicht zu erkennen.
    static func lage(_ t: TagesAbschnitt, breite: CGFloat) -> (x: CGFloat, laenge: CGFloat) {
        let laenge = max(CGFloat(t.bis - t.von) * breite, t.geschuetzt ? 14 : 40)
        return (min(CGFloat(t.von) * breite, breite - laenge), laenge)
    }

    /// Der Eintrag, dessen Stück am nächsten an der Stelle liegt (`x` in pt, `y` = Breite der Röhre). Mehr als 16 pt daneben: keiner.
    static func eintrag(bei stelle: CGPoint, in gruppe: TagesGruppe, kalender: Calendar = .current) -> UUID? {
        let breite = stelle.y
        func abstand(_ e: TagebuchEintrag) -> CGFloat {
            let (x, laenge) = lage(gruppe.abschnitt(e, kalender: kalender), breite: breite)
            return max(x - stelle.x, stelle.x - x - laenge, 0)
        }
        guard breite > 0, let nah = gruppe.eintraege.min(by: { abstand($0) < abstand($1) }), abstand(nah) <= 16 else { return nil }
        return nah.id
    }

    var body: some View {
        VStack(spacing: 4) {
            GeometryReader { platz in
                Canvas { ctx, groesse in
                    Self.leereRoehre(ctx, breite: groesse.width)
                    // Zuerst ohne Tunnel, dann mit: Wo sich beide berühren, zählt der Schutz.
                    for t in teile.sorted(by: { !$0.geschuetzt && $1.geschuetzt }) {
                        let (x, laenge) = Self.lage(t, breite: groesse.width)
                        if t.geschuetzt { Self.dicht(ctx, x: x, laenge: laenge) } else { Self.undicht(ctx, x: x, laenge: laenge) }
                    }
                }
                // Tippfläche 44 pt hoch, ohne die Seite zu strecken.
                .contentShape(Rectangle().inset(by: -9))
                .onTapGesture { tippen(CGPoint(x: $0.x, y: platz.size.width)) }
            }
            .frame(height: Self.hoehe + Self.luft)
            if !uhrzeiten.isEmpty {
                // Jede Uhrzeit steht genau unter ihrer Stelle im Balken.
                Canvas { ctx, groesse in
                    for zeit in uhrzeiten {
                        let wort = Text(verbatim: "\(zeit.stunde):00").font(HTStyle.Schrift.mini).foregroundStyle(HTStyle.Farbe.leise)
                        let anker: UnitPoint = zeit.stunde == 0 ? .topLeading : (zeit.stunde == 24 ? .topTrailing : .top)
                        ctx.draw(wort, at: CGPoint(x: groesse.width * CGFloat(zeit.stelle), y: 0), anchor: anker)
                    }
                }
                .frame(height: min(zeilenhoehe, 24))
                // Fünf Uhrzeiten nebeneinander; die Zeiten stehen in jedem Eintrag noch einmal in voller Größe.
                .dynamicTypeSize(...DynamicTypeSize.xxLarge)
            }
        }
        .accessibilityHidden(true)
    }

    // MARK: Zeichnung

    private static func strich(_ x1: CGFloat, _ x2: CGFloat, _ y: CGFloat) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: x1, y: y))
        p.addLine(to: CGPoint(x: x2, y: y))
        return p
    }

    private static func oeffnung(_ x: CGFloat) -> Path {
        Path(ellipseIn: CGRect(x: x - ellipse, y: luft + 1, width: 2 * ellipse, height: hoehe - 2))
    }

    /// Umriss eines Stücks ab `x`: gerade Wände, beide Enden nach außen gewölbt.
    private static func umriss(_ x: CGFloat, _ laenge: CGFloat) -> Path {
        let oben = luft + 1, unten = luft + hoehe - 1, links = x + ellipse, rechts = x + laenge - ellipse
        var p = Path()
        p.move(to: CGPoint(x: links, y: oben))
        p.addCurve(to: CGPoint(x: links, y: unten), control1: CGPoint(x: x - 1.4, y: oben), control2: CGPoint(x: x - 1.4, y: unten))
        p.addLine(to: CGPoint(x: rechts, y: unten))
        p.addCurve(to: CGPoint(x: rechts, y: oben), control1: CGPoint(x: x + laenge + 1.4, y: unten), control2: CGPoint(x: x + laenge + 1.4, y: oben))
        p.closeSubpath()
        return p
    }

    private static func leereRoehre(_ ctx: GraphicsContext, breite: CGFloat) {
        let farbe = HTStyle.Farbe.tagRand, links = ellipse + 0.5, rechts = breite - ellipse - 0.5
        for y in [luft + 1, luft + hoehe - 1] { ctx.stroke(strich(links, rechts, y), with: .color(farbe), lineWidth: 1) }
        for x in [links, rechts] { ctx.stroke(oeffnung(x), with: .color(farbe), lineWidth: 1) }
    }

    /// Mit Tunnel: grüne Wand, gefüllt, links die Öffnung.
    private static func dicht(_ ctx: GraphicsContext, x: CGFloat, laenge: CGFloat) {
        let stil = StrokeStyle(lineWidth: 2, lineJoin: .round), form = umriss(x, laenge)
        ctx.fill(form, with: .color(HTStyle.Farbe.roehreInnen))
        ctx.stroke(form, with: .color(HTStyle.Farbe.gut), style: stil)
        ctx.fill(oeffnung(x + ellipse), with: .color(HTStyle.Farbe.grund))
        ctx.stroke(oeffnung(x + ellipse), with: .color(HTStyle.Farbe.gut), style: stil)
    }

    /// Ohne Tunnel: wie die undichte Röhre auf „Unterwegs“. Links die Öffnung, die Wand gestrichelt, das Dach gerissen, drei Punkte entweichen.
    private static func undicht(_ ctx: GraphicsContext, x: CGFloat, laenge: CGFloat) {
        let rot = HTStyle.Farbe.schlecht, oben = luft + 1, unten = luft + hoehe - 1, mitte = x + laenge / 2 + ellipse, riss: CGFloat = 6.5
        ctx.fill(Path(CGRect(x: x - 1, y: luft, width: laenge + 2, height: hoehe)), with: .color(HTStyle.Farbe.grund))
        let rechts = x + laenge - ellipse
        var wand = Path()
        wand.move(to: CGPoint(x: x + ellipse, y: unten))
        wand.addLine(to: CGPoint(x: rechts, y: unten))
        wand.addCurve(to: CGPoint(x: rechts, y: oben), control1: CGPoint(x: x + laenge + 1.4, y: unten), control2: CGPoint(x: x + laenge + 1.4, y: oben))
        wand.addLine(to: CGPoint(x: mitte + riss, y: oben))
        wand.move(to: CGPoint(x: mitte - riss, y: oben))
        wand.addLine(to: CGPoint(x: x + ellipse, y: oben))
        ctx.stroke(wand, with: .color(rot), style: StrokeStyle(lineWidth: 2, dash: [4, 2.6]))
        ctx.stroke(oeffnung(x + ellipse), with: .color(rot), lineWidth: 2)
        for seite in [CGFloat(-1), 1] {
            var kante = Path()
            kante.move(to: CGPoint(x: mitte + seite * riss, y: oben))
            kante.addLine(to: CGPoint(x: mitte + seite * (riss - 2.4), y: oben - 4))
            ctx.stroke(kante, with: .color(rot), style: StrokeStyle(lineWidth: 2, lineCap: .round))
        }
        let punkte: [(x: CGFloat, y: CGFloat, stark: Double)] = [(mitte - 9, luft + hoehe / 2, 1), (mitte, luft + 6, 0.8), (mitte, luft - 3.5, 0.5)]
        for p in punkte {
            ctx.fill(Path(ellipseIn: CGRect(x: p.x - 1.9, y: p.y - 1.9, width: 3.8, height: 3.8)), with: .color(rot.opacity(p.stark)))
        }
    }
}
