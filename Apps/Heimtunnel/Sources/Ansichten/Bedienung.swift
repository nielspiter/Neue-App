import SwiftUI

/// Gemeinsame Handgriffe mehrerer Bildschirme (Verbinden, WLAN prüfen). Die Logik selbst liegt in Dienste/Modell.
@MainActor
enum TunnelBedienung {
    /// Die laufende Verbindung wurde in der App von Hand gestartet (für „Von Hand“ / „Automatisch“ im Tagebuch).
    static var vonHandGestartet = false

    static func verbinden(_ home: HomeTunnel, daten: AppDaten, tunnel: TunnelController, plus: PlusStore) async {
        vonHandGestartet = true
        let auto = plus.hatPlus ? daten.autoSchutz : nil
        if tunnel.eingerichteteID != home.id {
            guard await tunnel.uebernehmen(home, autoSchutz: auto) else {
                vonHandGestartet = false
                return
            }
        }
        await tunnel.verbinden(autoSchutz: auto)
        if tunnel.fehlerKey != nil { vonHandGestartet = false }
    }

    static func loeschen(_ home: HomeTunnel, daten: AppDaten, tunnel: TunnelController) async {
        let warEingerichtet = tunnel.eingerichteteID == home.id
        daten.entfernen(home)
        if warEingerichtet {
            await tunnel.entfernen()
        } else if home.art == .wireGuard {
            await tunnel.wireGuardAufraeumen(home.id)
        }
    }

    /// Neues Ziel gewählt: Auch der Auto-Schutz soll dorthin führen. Eine laufende Verbindung wird dafür nicht gekappt.
    static func zielWaehlen(_ home: HomeTunnel, daten: AppDaten, tunnel: TunnelController, plus: PlusStore) async {
        daten.aktiveID = home.id
        guard autoSchutzZeigtAufAnderes(ziel: home.id, eingerichtet: tunnel.eingerichteteID, autoAn: plus.hatPlus && daten.autoSchutz.aktiv),
              tunnel.zustand == .aus, !tunnel.autoPausiert else { return }
        await tunnel.uebernehmen(home, autoSchutz: daten.autoSchutz)
    }

    /// iOS verbindet von selbst noch zu einem anderen Zuhause als dem gewählten.
    static func autoSchutzZeigtAufAnderes(ziel: UUID?, eingerichtet: UUID?, autoAn: Bool) -> Bool {
        guard autoAn, let ziel, let eingerichtet else { return false }
        return ziel != eingerichtet
    }

    static func pruefen(daten: AppDaten, tunnel: TunnelController, plus: PlusStore) async {
        await daten.wlanPruefen(tunnelAn: tunnel.zustand == .verbunden, tagebuchAn: plus.freischaltung.erlaubt(.tagebuch))
    }
}

/// Wippschalter 72 pt: links die „aus“/„an“-Seite (74 pt), rechts Titel + Ziel. Ein Tipp schaltet um.
struct Wippschalter: View {
    let an: Bool
    let seitenText: String
    let seitenLeuchte: LeuchtenFarbe?
    let titel: String
    let unter: String
    var aktiv = true
    let aktion: () -> Void

    var body: some View {
        if HTStyle.aktiv.leicht {
            leicht
        } else {
            schwer
        }
    }

    /// Leichter Grundstil: aus = breiter Akzentknopf mit Ziel darunter; an = helle Fläche mit Statuspunkt und Wort, Tipp trennt.
    private var leicht: some View {
        Button(action: aktion) {
            HStack(spacing: 12) {
                if an {
                    Circle()
                        .fill(seitenLeuchte?.farbe ?? HTStyle.Farbe.gut)
                        .frame(width: HTStyle.Mass.leuchte, height: HTStyle.Mass.leuchte)
                }
                VStack(alignment: an ? .leading : .center, spacing: 2) {
                    Text(titel)
                        .font(HTStyle.Schrift.wippe)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(unter)
                        .font(HTStyle.Schrift.wippeUnter)
                        .opacity(0.8)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .multilineTextAlignment(an ? .leading : .center)
                .frame(maxWidth: .infinity, alignment: an ? .leading : .center)
                if an {
                    Text(seitenText)
                        .font(HTStyle.Schrift.kleinStark)
                        .foregroundStyle(HTStyle.Farbe.leise)
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity, minHeight: HTStyle.Mass.wippeHoehe)
            .foregroundStyle(an ? HTStyle.Farbe.text : (aktiv ? HTStyle.Farbe.aufAkzent : HTStyle.Farbe.leise))
            .background(an || !aktiv ? HTStyle.Farbe.flaeche : HTStyle.Farbe.akzent)
            .clipShape(RoundedRectangle(cornerRadius: HTStyle.Mass.radius, style: .continuous))
            .shadow(color: Color.black.opacity(an || !aktiv ? 0 : 0.08), radius: 12, x: 0, y: 6)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(!aktiv)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(titel))
        .accessibilityHint(Text(unter))
        .accessibilityValue(Text(seitenText))
        .accessibilityAddTraits(.isButton)
    }

    private var schwer: some View {
        Button(action: aktion) {
            HStack(spacing: 0) {
                VStack(spacing: 4) {
                    if let l = seitenLeuchte { Leuchte(farbe: l) }
                    Text(seitenText)
                        .font(HTStyle.Schrift.kleinStark)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.horizontal, 4)
                .frame(width: HTStyle.Mass.wippeAus)
                .frame(maxHeight: .infinity)
                .foregroundStyle(an ? HTStyle.Farbe.aufAkzent : HTStyle.Farbe.leise)
                .background(an ? HTStyle.Farbe.akzent : HTStyle.Farbe.flaeche)
                Rectangle().fill(HTStyle.Farbe.linie).frame(width: HTStyle.Mass.rahmen)
                VStack(alignment: .leading, spacing: 2) {
                    Text(titel)
                        .font(HTStyle.Schrift.wippe)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(unter)
                        .font(HTStyle.Schrift.wippeUnter)
                        .opacity(0.85)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .multilineTextAlignment(.leading)
                .padding(.horizontal, 18)
                .padding(.vertical, 10)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
                .foregroundStyle(an ? HTStyle.Farbe.text : HTStyle.Farbe.aufAkzent)
                .background(an ? HTStyle.Farbe.flaeche : (aktiv ? HTStyle.Farbe.akzent : HTStyle.Farbe.leise))
            }
            .frame(minHeight: HTStyle.Mass.wippeHoehe)
            .fixedSize(horizontal: false, vertical: true)
            .clipShape(RoundedRectangle(cornerRadius: HTStyle.Mass.radius))
            .overlay(RoundedRectangle(cornerRadius: HTStyle.Mass.radius).stroke(HTStyle.Farbe.linie, lineWidth: HTStyle.Mass.rahmen))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(!aktiv)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(titel))
        .accessibilityHint(Text(unter))
        .accessibilityValue(Text(seitenText))
        .accessibilityAddTraits(.isButton)
    }
}

/// Der Wippschalter „Nach Hause tunneln“ mit Zustand des Tunnels (Unterwegs und WLAN-Prüfung).
struct TunnelWippe: View {
    @EnvironmentObject private var daten: AppDaten
    @EnvironmentObject private var tunnel: TunnelController
    @EnvironmentObject private var plus: PlusStore
    let zeigeEinrichten: () -> Void

    var body: some View {
        if let home = daten.aktivesZuhause {
            switch tunnel.zustand {
            case .verbunden:
                Wippschalter(an: true, seitenText: T("common.on"), seitenLeuchte: .gruen,
                             titel: T("start.button.off"), unter: unterzeileVerbunden(home)) {
                    Task { await tunnel.trennen() }
                }
            case .verbindet:
                Wippschalter(an: true, seitenText: T("common.on"), seitenLeuchte: .bernstein,
                             titel: T("start.button.off"), unter: T("start.state.connecting")) {
                    Task { await tunnel.trennen() }
                }
            case .trennt:
                Wippschalter(an: false, seitenText: T("common.off"), seitenLeuchte: nil,
                             titel: T("start.state.disconnecting"), unter: T("start.sub.target", home.name), aktiv: false) {}
            case .aus, .nichtEingerichtet:
                Wippschalter(an: false, seitenText: T("common.off"), seitenLeuchte: nil,
                             titel: T("start.button.on"), unter: T("start.sub.target", home.name)) {
                    Task { await TunnelBedienung.verbinden(home, daten: daten, tunnel: tunnel, plus: plus) }
                }
            }
        } else {
            Button(T("start.button.setup"), action: zeigeEinrichten)
                .buttonStyle(HTHauptKnopf())
        }
    }

    private func unterzeileVerbunden(_ home: HomeTunnel) -> String {
        if let seit = tunnel.verbundenSeit {
            return T("start.sub.since", home.name, Date().timeIntervalSince(seit).dauerText)
        }
        return T("start.sub.target", home.name)
    }
}

// MARK: - Menüleiste

/// Eigene Linien-Symbole der Menüleiste (Ansichtsfeld 24 × 24, 2-pt-Strich, runde Enden).
struct MenueSymbol: Shape {
    enum Art { case weg, haus, heft, person }
    let art: Art

    func path(in rect: CGRect) -> Path {
        let s = min(rect.width, rect.height) / 24
        let ox = rect.minX + (rect.width - 24 * s) / 2
        let oy = rect.minY + (rect.height - 24 * s) / 2
        func pt(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: ox + x * s, y: oy + y * s) }
        func kreis(_ x: CGFloat, _ y: CGFloat, _ r: CGFloat) -> CGRect {
            CGRect(x: ox + (x - r) * s, y: oy + (y - r) * s, width: 2 * r * s, height: 2 * r * s)
        }
        var p = Path()
        switch art {
        case .weg:
            p.addEllipse(in: kreis(4, 18, 2))
            p.addEllipse(in: kreis(20, 6, 2))
            p.move(to: pt(6, 18))
            p.addLine(to: pt(11, 18))
            p.addQuadCurve(to: pt(14, 15), control: pt(14, 18))
            p.addLine(to: pt(14, 9))
            p.addQuadCurve(to: pt(17, 6), control: pt(14, 6))
            p.addLine(to: pt(18, 6))
        case .haus:
            p.move(to: pt(3, 11))
            p.addLine(to: pt(12, 4))
            p.addLine(to: pt(21, 11))
            p.move(to: pt(6, 9))
            p.addLine(to: pt(6, 20))
            p.addLine(to: pt(18, 20))
            p.addLine(to: pt(18, 9))
            p.move(to: pt(12, 14))
            p.addLine(to: pt(12, 17))
        case .heft:
            p.addRoundedRect(in: CGRect(x: ox + 5 * s, y: oy + 3 * s, width: 14 * s, height: 18 * s),
                             cornerSize: CGSize(width: s, height: s))
            p.move(to: pt(9, 8)); p.addLine(to: pt(15, 8))
            p.move(to: pt(9, 12)); p.addLine(to: pt(15, 12))
            p.move(to: pt(9, 16)); p.addLine(to: pt(12, 16))
        case .person:
            p.addEllipse(in: kreis(12, 8, 3.5))
            p.move(to: pt(5, 20))
            p.addCurve(to: pt(12, 14), control1: pt(6, 16), control2: pt(9, 14))
            p.addCurve(to: pt(19, 20), control1: pt(15, 14), control2: pt(18, 16))
        }
        return p
    }
}

/// Ein Reiter der Menüleiste.
struct MenueEintrag: Identifiable {
    let id: String
    let titelKey: String
    let symbol: MenueSymbol.Art
}

/// Menüleiste Unterwegs · Zuhause · Tagebuch · Ich. Aktiver Reiter: fett + grüne Leuchte darüber.
struct MenueLeiste: View {
    @Binding var auswahl: String
    let eintraege: [MenueEintrag]

    var body: some View {
        VStack(spacing: 0) {
            Haarlinie()
            HStack(spacing: 0) {
                ForEach(eintraege) { e in
                    reiter(e)
                }
            }
            .padding(.horizontal, 6)
            .padding(.top, 4)
        }
        .background(HTStyle.Farbe.grund.ignoresSafeArea(edges: .bottom))
    }

    private func reiter(_ e: MenueEintrag) -> some View {
        let aktiv = auswahl == e.id
        return Button {
            auswahl = e.id
        } label: {
            VStack(spacing: 2) {
                Circle()
                    .fill(aktiv ? HTStyle.Farbe.gut : Color.clear)
                    .frame(width: HTStyle.Mass.leuchteReiter, height: HTStyle.Mass.leuchteReiter)
                MenueSymbol(art: e.symbol)
                    .stroke(style: StrokeStyle(lineWidth: HTStyle.Mass.symbolStrich, lineCap: .round, lineJoin: .round))
                    .frame(width: HTStyle.Mass.symbol, height: HTStyle.Mass.symbol)
                Text(T(e.titelKey))
                    .font(aktiv ? HTStyle.Schrift.reiterAktiv : HTStyle.Schrift.reiter)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .foregroundStyle(aktiv ? HTStyle.Farbe.text : HTStyle.Farbe.leise)
            .frame(maxWidth: .infinity, minHeight: HTStyle.Mass.reiterHoehe)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(T(e.titelKey)))
        .accessibilityAddTraits(aktiv ? [.isButton, .isSelected] : [.isButton])
    }
}
