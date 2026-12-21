import SwiftUI

/// Tagebuch (Plus) nach Abstimmung Runde 2: Astra 5-a. Titel „Tagebuch“, darunter „Nur auf diesem iPhone gespeichert.“ und der Satz,
/// dass nur aufgezeichnete Verbindungen erscheinen. Je Kalendertag eine Gruppe („Heute · 14. Dezember“), beim neuesten Tag die
/// verbundene Zeit groß und leicht („1 Std. 10 Min.“), darunter die Einträge mit Zeitspanne, Dauer, Ort (WLAN), Zuhause und
/// „Von Hand“ / „Automatisch“. Ehrlich: keine Datenmengen (iOS liefert sie für das eingebaute VPN nicht), keine Quote „x von y“.
/// Fuß: Teilen (Tabelle) und Löschen. Höchstens 500 Einträge.
struct TagebuchAnsicht: View {
    @EnvironmentObject private var daten: AppDaten
    @EnvironmentObject private var plus: PlusStore
    let zeigeBezahlseite: () -> Void
    @State private var leerenFragen = false
    @State private var alleTage = false

    /// So viele Tage zeigt das Tagebuch, bevor „Ältere Einträge ansehen“ den Rest aufklappt.
    private let ersteTage = 3

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    kopf
                        .padding(.top, HTStyle.Mass.abstand)
                    if plus.freischaltung.erlaubt(.tagebuch) {
                        inhalt
                    } else {
                        PlusHinweis(text: T("diary.plus"), oeffnen: zeigeBezahlseite)
                            .padding(.top, HTStyle.Mass.abstand)
                    }
                }
                .padding(.horizontal, HTStyle.Mass.rand + 4)
                .padding(.bottom, HTStyle.Mass.abstand * 2)
            }
            .background(HTStyle.Farbe.grund)
            .toolbar(.hidden, for: .navigationBar)
            .confirmationDialog(T("diary.clear.title"), isPresented: $leerenFragen, titleVisibility: .visible) {
                Button(T("diary.clear.confirm"), role: .destructive) { daten.tagebuchLeeren() }
                Button(T("common.cancel"), role: .cancel) {}
            }
        }
    }

    // MARK: Kopf

    private var kopf: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(T("diary.title"))
                .font(HTStyle.Schrift.ortGross)
                .foregroundStyle(HTStyle.Farbe.text)
                .accessibilityAddTraits(.isHeader)
            if plus.freischaltung.erlaubt(.tagebuch) {
                Text(T("diary.saved.dot"))
                    .font(HTStyle.Schrift.klein)
                    .foregroundStyle(HTStyle.Farbe.leise)
                    .fixedSize(horizontal: false, vertical: true)
                Text(T("diary.scope"))
                    .font(HTStyle.Schrift.klein)
                    .foregroundStyle(HTStyle.Farbe.leise)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    // MARK: Inhalt

    @ViewBuilder
    private var inhalt: some View {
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
                    tagesGruppe(gruppe, gross: nr == 0)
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

    private func tagTitel(_ tag: Date) -> String {
        let kalender = Calendar.current
        let datum = tag.formatted(.dateTime.day().month(.wide).locale(AppLanguageChoice.locale))
        if kalender.isDateInToday(tag) { return T("diary.today") + " · " + datum }
        if kalender.isDateInYesterday(tag) { return T("diary.yesterday") + " · " + datum }
        return tag.formatted(.dateTime.weekday(.wide).locale(AppLanguageChoice.locale)) + " · " + datum
    }

    /// Satz unter der großen Dauer: „Mit Wien verbunden“ (ein Zuhause), sonst „Verbunden“; ohne Tunnel „Heute ohne Tunnel“.
    private func dauerSatz(_ g: TagesGruppe) -> String {
        let namen = g.zuhauseNamen
        if namen.count == 1, let name = namen.first { return T("diary.day.with", name) }
        return T("diary.day.connected")
    }

    private func tagesGruppe(_ g: TagesGruppe, gross: Bool) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline, spacing: HTStyle.Mass.eng) {
                Text(tagTitel(g.tag))
                    .font(HTStyle.Schrift.zeilenTitel)
                    .foregroundStyle(HTStyle.Farbe.text)
                    .accessibilityAddTraits(.isHeader)
                Spacer(minLength: HTStyle.Mass.eng)
                if !gross && g.geschuetzteDauer > 0 {
                    Text(g.geschuetzteDauer.dauerText)
                        .font(HTStyle.Schrift.klein)
                        .foregroundStyle(HTStyle.Farbe.leise)
                        .lineLimit(1)
                }
            }
            if gross {
                if g.geschuetzteDauer > 0 {
                    Text(g.geschuetzteDauer.dauerText)
                        .font(HTStyle.Schrift.zaehlwerk)
                        .foregroundStyle(HTStyle.Farbe.text)
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                        .padding(.top, 10)
                    Text(dauerSatz(g))
                        .font(HTStyle.Schrift.zeile)
                        .foregroundStyle(HTStyle.Farbe.leise)
                        .fixedSize(horizontal: false, vertical: true)
                } else if g.eintraege.contains(where: \.geschuetzt) {
                    Text(dauerSatz(g) + " · " + T("diary.duration.unknown"))
                        .font(HTStyle.Schrift.zeile)
                        .foregroundStyle(HTStyle.Farbe.leise)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 6)
                } else {
                    Text(T("diary.day.none"))
                        .font(HTStyle.Schrift.zeile)
                        .foregroundStyle(HTStyle.Farbe.leise)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 6)
                }
            }
            VStack(alignment: .leading, spacing: 0) {
                ForEach(g.eintraege) { e in
                    Haarlinie()
                    eintragZeile(e)
                }
            }
            .padding(.top, gross ? 18 : 8)
        }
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

    /// „Wien · Von Hand“: Zuhause und Startart, soweit bekannt; ohne Tunnel „ohne Tunnel“.
    private func unterzeile(_ e: TagebuchEintrag) -> String {
        guard e.geschuetzt else { return T("diary.unprotected") }
        var teile: [String] = []
        if let name = e.zuhauseName { teile.append(name) }
        if let auto = e.automatisch { teile.append(auto ? T("diary.mode.auto") : T("diary.mode.manual")) }
        if e.nurHeimnetz == true { teile.append(T("diary.homeonly")) }
        if teile.isEmpty { return T("diary.legend.on") }
        return teile.joined(separator: " · ")
    }

    private func eintragZeile(_ e: TagebuchEintrag) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            HStack(alignment: .firstTextBaseline, spacing: HTStyle.Mass.eng) {
                Text(verbatim: zeitspanne(e))
                    .font(HTStyle.Schrift.uhrzeit)
                    .foregroundStyle(HTStyle.Farbe.leise)
                    .lineLimit(1)
                Spacer(minLength: HTStyle.Mass.eng)
                if e.geschuetzt {
                    Text(e.dauerUnbekannt == true ? T("diary.duration.unknown") : e.dauer.dauerText)
                        .font(HTStyle.Schrift.klein)
                        .foregroundStyle(HTStyle.Farbe.leise)
                        .lineLimit(1)
                }
            }
            Text(e.wlanName ?? T("diary.cellular"))
                .font(HTStyle.Schrift.zeilenTitel)
                .foregroundStyle(HTStyle.Farbe.text)
                .fixedSize(horizontal: false, vertical: true)
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                if !e.geschuetzt {
                    Leuchte(farbe: .rot, groesse: 6)
                }
                Text(unterzeile(e))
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

/// Ein Tagesband 0–24 Uhr. Leicht: Haarlinie = ganzer Tag, 4-pt-Strecken mit runden Enden (grün mit Tunnel, rot ohne).
/// Schwer (Fassung 1): Tunnel an = schwarzer Balken, ohne Tunnel = rot gestrichelt.
struct TagesBand: View {
    let abschnitte: [TagesAbschnitt]

    var body: some View {
        if HTStyle.aktiv.leicht {
            ZStack {
                Rectangle().fill(HTStyle.Farbe.haar).frame(height: 1)
                BandStriche(abschnitte: abschnitte.filter(\.geschuetzt))
                    .stroke(HTStyle.Farbe.gut, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                BandStriche(abschnitte: abschnitte.filter { !$0.geschuetzt })
                    .stroke(HTStyle.Farbe.schlecht, style: StrokeStyle(lineWidth: 4, lineCap: .round))
            }
        } else {
            ZStack {
                Rectangle().fill(HTStyle.Farbe.haar).frame(height: 2)
                BandForm(abschnitte: abschnitte.filter(\.geschuetzt))
                    .fill(HTStyle.Farbe.linie)
                BandStriche(abschnitte: abschnitte.filter { !$0.geschuetzt })
                    .stroke(HTStyle.Farbe.schlecht, style: StrokeStyle(lineWidth: 8, dash: [3, 3]))
            }
        }
    }
}

/// Balken (8 pt hoch, Mitte) für die geschützten Abschnitte.
struct BandForm: Shape {
    let abschnitte: [TagesAbschnitt]

    func path(in rect: CGRect) -> Path {
        var p = Path()
        for a in abschnitte {
            let x = rect.minX + rect.width * CGFloat(a.von)
            let w = max(rect.width * CGFloat(a.bis - a.von), 4)
            p.addRoundedRect(in: CGRect(x: x, y: rect.midY - 4, width: w, height: 8), cornerSize: CGSize(width: 2, height: 2))
        }
        return p
    }
}

/// Mittellinien der ungeschützten Abschnitte (werden gestrichelt gezeichnet).
struct BandStriche: Shape {
    let abschnitte: [TagesAbschnitt]

    func path(in rect: CGRect) -> Path {
        var p = Path()
        for a in abschnitte {
            let x = rect.minX + rect.width * CGFloat(a.von)
            let w = max(rect.width * CGFloat(a.bis - a.von), 6)
            p.move(to: CGPoint(x: x, y: rect.midY))
            p.addLine(to: CGPoint(x: x + w, y: rect.midY))
        }
        return p
    }
}
