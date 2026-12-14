import SwiftUI

/// Tagebuch (Plus): Zählwerk „geschützt/gesamt“ der fremden WLANs der letzten 7 Tage, Tagesbänder 0–24 Uhr,
/// darunter die Einträge als Zeilen (Uhrzeit · Ort · Art · Dauer). Nur auf diesem iPhone, höchstens 500 Einträge.
struct TagebuchAnsicht: View {
    @EnvironmentObject private var daten: AppDaten
    @EnvironmentObject private var plus: PlusStore
    let zeigeBezahlseite: () -> Void
    @State private var leerenFragen = false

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
                .padding(.horizontal, HTStyle.Mass.rand)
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
        let zw = tb.zaehlwerk(bis: jetzt)
        zaehlwerk(zw)
            .padding(.top, HTStyle.Mass.abstand)
        wochenbaender(tb, jetzt: jetzt)
            .padding(.top, 20)
        legende
            .padding(.top, HTStyle.Mass.eng)
        eintraege(tb)
            .padding(.top, 14)
        fuss(tb)
            .padding(.top, HTStyle.Mass.abstand)
    }

    private func zaehlwerk(_ zw: Zaehlwerk) -> some View {
        HStack(alignment: .bottom, spacing: 14) {
            HStack(alignment: .lastTextBaseline, spacing: 0) {
                Text(verbatim: "\(zw.geschuetzt)")
                    .foregroundStyle(HTStyle.Farbe.text)
                Text(verbatim: "/\(zw.gesamt)")
                    .foregroundStyle(HTStyle.Farbe.leise)
            }
            .font(HTStyle.Schrift.zaehlwerk)
            .lineLimit(1)
            .minimumScaleFactor(0.5)
            .layoutPriority(1)
            Text(T("diary.counter"))
                .font(HTStyle.Schrift.zeile)
                .foregroundStyle(HTStyle.Farbe.text)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.bottom, 4)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(T("diary.counter.a11y", String(zw.geschuetzt), String(zw.gesamt))))
    }

    // MARK: Tagesbänder

    private func wochenbaender(_ tb: Tagebuch, jetzt: Date) -> some View {
        let kalender = Calendar.current
        let heute = kalender.startOfDay(for: jetzt)
        let tage: [Date] = (0..<7).reversed().compactMap { kalender.date(byAdding: .day, value: -$0, to: heute) }
        return VStack(alignment: .leading, spacing: 0) {
            ForEach(tage, id: \.self) { tag in
                HStack(spacing: 0) {
                    Text(tag.formatted(.dateTime.weekday(.abbreviated).locale(AppLanguageChoice.locale)))
                        .font(HTStyle.Schrift.miniStark)
                        .foregroundStyle(HTStyle.Farbe.leise)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .frame(width: 30, alignment: .leading)
                    TagesBand(abschnitte: tb.abschnitte(am: tag, kalender: kalender))
                        .frame(height: 21)
                }
            }
            HStack(spacing: 0) {
                Color.clear.frame(width: 30, height: 1)
                HStack(spacing: 0) {
                    ForEach([0, 6, 12, 18, 24], id: \.self) { h in
                        Text(verbatim: "\(h)")
                            .font(HTStyle.Schrift.etikett)
                            .foregroundStyle(HTStyle.Farbe.leise)
                        if h < 24 { Spacer(minLength: 0) }
                    }
                }
            }
            .padding(.top, 2)
        }
        .padding(.horizontal, 10)
        .padding(.top, 10)
        .padding(.bottom, 6)
        .overlay(RoundedRectangle(cornerRadius: HTStyle.Mass.radius).stroke(HTStyle.Farbe.haar, lineWidth: HTStyle.Mass.linie))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(T("diary.bands.a11y")))
    }

    private var legende: some View {
        HStack(spacing: 6) {
            Rectangle().fill(HTStyle.Farbe.linie).frame(width: 16, height: 6)
            Text(T("diary.legend.on"))
            GestrichelteLinie()
                .stroke(HTStyle.Farbe.schlecht, style: StrokeStyle(lineWidth: 6, dash: [3, 3]))
                .frame(width: 16, height: 6)
                .padding(.leading, 6)
            Text(T("diary.legend.off"))
        }
        .font(HTStyle.Schrift.mini)
        .foregroundStyle(HTStyle.Farbe.leise)
        .accessibilityElement(children: .combine)
    }

    // MARK: Einträge

    @ViewBuilder
    private func eintraege(_ tb: Tagebuch) -> some View {
        Rectangle().fill(HTStyle.Farbe.linie).frame(height: HTStyle.Mass.rahmen)
        if tb.eintraege.isEmpty {
            Text(T("diary.empty"))
                .font(HTStyle.Schrift.zeile)
                .foregroundStyle(HTStyle.Farbe.leise)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.vertical, HTStyle.Mass.eng)
        }
        LazyVStack(alignment: .leading, spacing: 0) {
            ForEach(tb.eintraege) { e in
                eintragZeile(e)
                Haarlinie()
            }
        }
    }

    private func eintragZeile(_ e: TagebuchEintrag) -> some View {
        let heute = Calendar.current.isDateInToday(e.beginn)
        return HStack(alignment: .top, spacing: HTStyle.Mass.eng) {
            VStack(alignment: .leading, spacing: 1) {
                Text(e.beginn.formatted(.dateTime.hour().minute().locale(AppLanguageChoice.locale)))
                    .font(HTStyle.Schrift.uhrzeit)
                    .foregroundStyle(HTStyle.Farbe.text)
                if !heute {
                    Text(e.beginn.formatted(.dateTime.weekday(.abbreviated).day().locale(AppLanguageChoice.locale)))
                        .font(HTStyle.Schrift.etikett)
                        .foregroundStyle(HTStyle.Farbe.leise)
                }
            }
            .frame(width: 70, alignment: .leading)
            VStack(alignment: .leading, spacing: 2) {
                Text(e.wlanName ?? T("diary.cellular"))
                    .font(HTStyle.Schrift.zeileMittel)
                    .foregroundStyle(HTStyle.Farbe.text)
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Leuchte(farbe: e.geschuetzt ? .gruen : .rot, groesse: 8)
                    Text(e.geschuetzt ? T("diary.protected", e.dauer.dauerText) : T("diary.unprotected"))
                        .font(HTStyle.Schrift.mini)
                        .foregroundStyle(HTStyle.Farbe.leise)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .padding(.vertical, 9)
        .accessibilityElement(children: .combine)
    }

    // MARK: Fuß

    private func fuss(_ tb: Tagebuch) -> some View {
        VStack(alignment: .leading, spacing: HTStyle.Mass.eng) {
            HStack(alignment: .firstTextBaseline) {
                Text(T("diary.local.short"))
                    .font(HTStyle.Schrift.mini)
                    .foregroundStyle(HTStyle.Farbe.leise)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: HTStyle.Mass.eng)
                if !tb.eintraege.isEmpty {
                    ShareLink(item: tabelle(tb)) {
                        Text(T("diary.share"))
                            .font(HTStyle.Schrift.miniStark)
                            .foregroundStyle(HTStyle.Farbe.text)
                    }
                    .frame(minHeight: HTStyle.Mass.minZiel)
                }
            }
            Text(T("diary.local"))
                .font(HTStyle.Schrift.mini)
                .foregroundStyle(HTStyle.Farbe.leise)
                .fixedSize(horizontal: false, vertical: true)
            if !tb.eintraege.isEmpty {
                Button(T("diary.clear")) { leerenFragen = true }
                    .font(HTStyle.Schrift.kleinStark)
                    .foregroundStyle(HTStyle.Farbe.schlecht)
                    .frame(minHeight: HTStyle.Mass.minZiel)
            }
        }
    }

    private func tabelle(_ tb: Tagebuch) -> String {
        tb.tabelle(kopf: [T("diary.csv.start"), T("diary.csv.network"), T("diary.csv.minutes"), T("diary.csv.protected")],
                   ja: T("diary.csv.yes"), nein: T("diary.csv.no"), ohneWLAN: T("diary.cellular"))
    }
}

/// Ein Tagesband 0–24 Uhr: dünne Grundlinie, Tunnel an = schwarzer Balken, ohne Tunnel = rot gestrichelt.
struct TagesBand: View {
    let abschnitte: [TagesAbschnitt]

    var body: some View {
        ZStack {
            Rectangle().fill(HTStyle.Farbe.haar).frame(height: 2)
            BandForm(abschnitte: abschnitte.filter(\.geschuetzt))
                .fill(HTStyle.Farbe.linie)
            BandStriche(abschnitte: abschnitte.filter { !$0.geschuetzt })
                .stroke(HTStyle.Farbe.schlecht, style: StrokeStyle(lineWidth: 8, dash: [3, 3]))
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
