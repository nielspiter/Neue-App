import SwiftUI

/// Tagebuch (Plus), Fassung 2 „Stillgrau“ (Abstimmung Runde 1: Variante 2, Gleichstand mit 4 → „Nach Orten“ als zweite Ansicht):
/// oben groß und leicht „11 von 12“ fremden WLANs geschützt mit dem Ausreißer in Worten, darunter je Tag eine feine 24-Std.-Linie
/// und die Einträge (Heute / Früher) – oder das Tagebuch nach Orten mit feiner Linie für die geschützte Zeit.
/// Fuß in einer Zeile: „Nur auf diesem iPhone gespeichert · Teilen · Löschen“. Höchstens 500 Einträge.
struct TagebuchAnsicht: View {
    @EnvironmentObject private var daten: AppDaten
    @EnvironmentObject private var plus: PlusStore
    let zeigeBezahlseite: () -> Void
    @State private var leerenFragen = false
    @State private var nachOrten = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if plus.freischaltung.erlaubt(.tagebuch) {
                        inhalt
                    } else {
                        Text(T("diary.title"))
                            .font(HTStyle.Schrift.titel)
                            .foregroundStyle(HTStyle.Farbe.text)
                            .accessibilityAddTraits(.isHeader)
                            .padding(.top, HTStyle.Mass.abstand)
                            .padding(.bottom, HTStyle.Mass.eng)
                        PlusHinweis(text: T("diary.plus"), oeffnen: zeigeBezahlseite)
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

    // MARK: Inhalt

    @ViewBuilder
    private var inhalt: some View {
        let tb = daten.tagebuch
        let jetzt = Date()
        kopf(tb, jetzt: jetzt)
            .padding(.top, HTStyle.Mass.abstand)
        umschalter
            .padding(.top, 22)
        if nachOrten {
            orte(tb)
                .padding(.top, 14)
        } else {
            wochenlinien(tb, jetzt: jetzt)
                .padding(.top, 18)
            legende
                .padding(.top, HTStyle.Mass.eng)
            eintraege(tb)
                .padding(.top, 20)
        }
        fuss(tb)
            .padding(.top, 22)
    }

    // MARK: Kopf

    private func kopf(_ tb: Tagebuch, jetzt: Date) -> some View {
        let zw = tb.zaehlwerk(bis: jetzt)
        let aus = tb.ausreisser(bis: jetzt)
        return VStack(alignment: .leading, spacing: 4) {
            Text(T("diary.kicker"))
                .font(HTStyle.Schrift.abschnitt)
                .foregroundStyle(HTStyle.Farbe.leise)
                .accessibilityAddTraits(.isHeader)
            HStack(alignment: .lastTextBaseline, spacing: 8) {
                Text(verbatim: "\(zw.geschuetzt)")
                    .font(HTStyle.Schrift.zaehlwerk)
                    .foregroundStyle(HTStyle.Farbe.text)
                Text(T("diary.big.of", String(zw.gesamt)))
                    .font(HTStyle.Schrift.urteil)
                    .foregroundStyle(HTStyle.Farbe.leise)
            }
            .lineLimit(1)
            .minimumScaleFactor(0.5)
            .padding(.top, 6)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(Text(T("diary.counter.a11y", String(zw.geschuetzt), String(zw.gesamt))))
            Text(T("diary.big.sentence"))
                .font(HTStyle.Schrift.satz)
                .foregroundStyle(HTStyle.Farbe.text)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityHidden(true)
            if zw.gesamt > 0 {
                Text(ausreisserSatz(aus))
                    .font(HTStyle.Schrift.zeile)
                    .foregroundStyle(HTStyle.Farbe.leise)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 4)
            }
        }
    }

    private func ausreisserSatz(_ aus: [TagebuchEintrag]) -> String {
        guard let letzter = aus.first else { return T("diary.outlier.none") }
        let name = letzter.wlanName ?? T("diary.cellular")
        let wann = letzter.beginn.formatted(.dateTime.weekday(.abbreviated).hour().minute().locale(AppLanguageChoice.locale))
        return aus.count == 1
            ? T("diary.outlier.one", name, wann)
            : T("diary.outlier.many", String(aus.count), name, wann)
    }

    private var umschalter: some View {
        HStack(spacing: 18) {
            reiter(T("diary.mode.days"), an: !nachOrten) { nachOrten = false }
            reiter(T("diary.mode.places"), an: nachOrten) { nachOrten = true }
            Spacer(minLength: 0)
        }
    }

    private func reiter(_ titel: String, an: Bool, aktion: @escaping () -> Void) -> some View {
        Button(action: aktion) {
            Text(titel)
                .font(an ? HTStyle.Schrift.zeileMittel : HTStyle.Schrift.zeile)
                .foregroundStyle(an ? HTStyle.Farbe.text : HTStyle.Farbe.leise)
                .padding(.bottom, 4)
                .overlay(alignment: .bottom) {
                    Rectangle().fill(an ? HTStyle.Farbe.text : Color.clear).frame(height: 1)
                }
                .frame(minHeight: HTStyle.Mass.minZiel)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(an ? [.isSelected] : [])
    }

    // MARK: Wochenlinien

    private func wochenlinien(_ tb: Tagebuch, jetzt: Date) -> some View {
        let kalender = Calendar.current
        let heute = kalender.startOfDay(for: jetzt)
        let tage: [Date] = (0..<7).reversed().compactMap { kalender.date(byAdding: .day, value: -$0, to: heute) }
        return VStack(alignment: .leading, spacing: 0) {
            ForEach(tage, id: \.self) { tag in
                let istHeute = tag == heute
                HStack(spacing: 0) {
                    Text(tag.formatted(.dateTime.weekday(.abbreviated).locale(AppLanguageChoice.locale)))
                        .font(istHeute ? HTStyle.Schrift.miniStark : HTStyle.Schrift.mini)
                        .foregroundStyle(istHeute ? HTStyle.Farbe.text : HTStyle.Farbe.leise)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .frame(width: 36, alignment: .leading)
                    TagesBand(abschnitte: tb.abschnitte(am: tag, kalender: kalender))
                        .frame(height: 24)
                }
            }
            HStack(spacing: 0) {
                Color.clear.frame(width: 36, height: 1)
                HStack(spacing: 0) {
                    ForEach([0, 6, 12, 18, 24], id: \.self) { h in
                        Text(verbatim: "\(h)")
                            .font(HTStyle.Schrift.etikett)
                            .foregroundStyle(HTStyle.Farbe.leise)
                        if h < 24 { Spacer(minLength: 0) }
                    }
                }
            }
            .padding(.top, 4)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(T("diary.bands.a11y")))
    }

    private var legende: some View {
        HStack(spacing: 6) {
            Leuchte(farbe: .gruen, groesse: 6)
            Text(T("diary.legend.on"))
            Leuchte(farbe: .rot, groesse: 6)
                .padding(.leading, 10)
            Text(T("diary.legend.off"))
        }
        .font(HTStyle.Schrift.mini)
        .foregroundStyle(HTStyle.Farbe.leise)
        .accessibilityElement(children: .combine)
    }

    // MARK: Einträge (Heute / Früher)

    @ViewBuilder
    private func eintraege(_ tb: Tagebuch) -> some View {
        if tb.eintraege.isEmpty {
            Text(T("diary.empty"))
                .font(HTStyle.Schrift.zeile)
                .foregroundStyle(HTStyle.Farbe.leise)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.vertical, HTStyle.Mass.eng)
        } else {
            let heute = tb.eintraege.filter { Calendar.current.isDateInToday($0.beginn) }
            let frueher = tb.eintraege.filter { !Calendar.current.isDateInToday($0.beginn) }
            if !heute.isEmpty { gruppe(T("diary.today"), heute) }
            if !frueher.isEmpty {
                gruppe(T("diary.earlier"), frueher)
                    .padding(.top, heute.isEmpty ? 0 : 18)
            }
        }
    }

    private func gruppe(_ titel: String, _ liste: [TagebuchEintrag]) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(titel)
                .font(HTStyle.Schrift.abschnitt)
                .foregroundStyle(HTStyle.Farbe.leise)
                .accessibilityAddTraits(.isHeader)
                .padding(.bottom, 4)
            LazyVStack(alignment: .leading, spacing: 0) {
                ForEach(liste) { e in
                    Haarlinie()
                    eintragZeile(e)
                }
            }
        }
    }

    private func eintragZeile(_ e: TagebuchEintrag) -> some View {
        let heute = Calendar.current.isDateInToday(e.beginn)
        let zeit = heute
            ? e.beginn.formatted(.dateTime.hour().minute().locale(AppLanguageChoice.locale))
            : e.beginn.formatted(.dateTime.weekday(.abbreviated).day().hour().minute().locale(AppLanguageChoice.locale))
        return HStack(alignment: .firstTextBaseline, spacing: 12) {
            VStack(alignment: .leading, spacing: 3) {
                Text(e.wlanName ?? T("diary.cellular"))
                    .font(HTStyle.Schrift.zeilenTitel)
                    .foregroundStyle(HTStyle.Farbe.text)
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Leuchte(farbe: e.geschuetzt ? .gruen : .rot, groesse: 6)
                    Text(e.geschuetzt ? T("diary.protected", e.dauer.dauerText) : T("diary.unprotected"))
                        .font(HTStyle.Schrift.klein)
                        .foregroundStyle(HTStyle.Farbe.leise)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
            Text(zeit)
                .font(HTStyle.Schrift.uhrzeit)
                .foregroundStyle(HTStyle.Farbe.leise)
                .lineLimit(1)
        }
        .padding(.vertical, 11)
        .accessibilityElement(children: .combine)
    }

    // MARK: Nach Orten

    @ViewBuilder
    private func orte(_ tb: Tagebuch) -> some View {
        let liste = tb.nachOrten()
        if liste.isEmpty {
            Text(T("diary.empty"))
                .font(HTStyle.Schrift.zeile)
                .foregroundStyle(HTStyle.Farbe.leise)
                .fixedSize(horizontal: false, vertical: true)
        } else {
            let laengste = max(liste.map(\.dauer).max() ?? 0, 1)
            VStack(alignment: .leading, spacing: 0) {
                ForEach(liste) { o in
                    Haarlinie()
                    ortZeile(o, anteil: o.dauer / laengste)
                }
            }
        }
    }

    private func ortZeile(_ o: OrtZusammenfassung, anteil: Double) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            HStack(alignment: .firstTextBaseline, spacing: HTStyle.Mass.eng) {
                Text(o.name)
                    .font(HTStyle.Schrift.zeilenTitel)
                    .foregroundStyle(HTStyle.Farbe.text)
                Spacer(minLength: HTStyle.Mass.eng)
                Text(T("diary.place.time", o.dauer.dauerText))
                    .font(HTStyle.Schrift.klein)
                    .foregroundStyle(HTStyle.Farbe.leise)
                    .lineLimit(1)
            }
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Leuchte(farbe: o.immerGeschuetzt ? .gruen : .rot, groesse: 6)
                Text(o.immerGeschuetzt
                     ? T("diary.place.always", String(o.besuche))
                     : T("diary.place.some", String(o.besuche), String(o.geschuetzt)))
                    .font(HTStyle.Schrift.klein)
                    .foregroundStyle(HTStyle.Farbe.leise)
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(HTStyle.Farbe.haar)
                    Capsule().fill(HTStyle.Farbe.akzent)
                        .frame(width: max(geo.size.width * CGFloat(anteil), 3))
                }
            }
            .frame(height: 2)
            .padding(.top, 6)
            .accessibilityHidden(true)
        }
        .padding(.vertical, 12)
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
