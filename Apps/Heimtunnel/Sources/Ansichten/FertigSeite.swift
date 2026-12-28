import SwiftUI

/// Abschluss des Einrichtens: wie die erste Verbindung ausgeht. Titel, Zeichnung und Knopf sagen dasselbe: Steht der Tunnel, wird er grün, und
/// im Fenster geht zum ersten Mal das Licht an. Sonst steht da, was los ist, und der Knopf führt dorthin, wo es weitergeht.
struct FertigSeite: View {
    @EnvironmentObject private var daten: AppDaten
    @EnvironmentObject private var tunnel: TunnelController
    @EnvironmentObject private var plus: PlusStore
    @StateObject private var netz = NetzWaechter()
    /// Das Zuhause, um das es geht (in Belegbildern das gewählte).
    let zuhauseID: UUID?
    let schritte: Int
    let angelegt: TunnelBedienung.Angelegt
    /// „Zugang prüfen“: zurück zu der Angabe, an der es lag (nach dem Fehler), alles bleibt ausgefüllt.
    let zugangPruefen: (String?) -> Void
    let schliessen: () -> Void
    @State private var bereit = false
    @State private var versuch = ErsterVersuch()
    /// Zählt „Nochmal versuchen“.
    @State private var runde = 0
    @Environment(\.htPlatz) private var platz
    @Environment(\.dynamicTypeSize) private var schrift
    @Environment(\.accessibilityReduceMotion) private var wenigBewegung

    private var gross: Bool { schrift.isAccessibilitySize }
    private var demo: Bool { UserDefaults.standard.bool(forKey: "seedDemo") }
    private var home: HomeTunnel? { daten.zuhause.first { $0.id == zuhauseID } ?? (demo ? daten.aktivesZuhause : nil) }

    private var licht: ErstesLicht {
        let l = versuch.licht(tunnel.zustand, runde == 0 ? angelegt : .probiert)
        // Erst ist der Aufbau zu sehen, dann geht das Licht an.
        return l == .steht && !bereit ? .versucht : l
    }

    /// Belegbilder zeigen das Netz aus den Beispieldaten.
    private var netzArt: NetzArt? { demo ? daten.letzterBefund?.netz : netz.art }

    /// Die Notbremse hält gerade das Internet an.
    private func bremseHaelt(_ l: ErstesLicht) -> Bool {
        guard l == .nichtJetzt || l == .wiederGetrennt else { return false }
        return TunnelBedienung.lage(daten: daten, tunnel: tunnel, plus: plus, netzDa: true).schutz == .angehalten
    }

    private func titelKey(_ l: ErstesLicht) -> String {
        l == .nichtJetzt ? ErsterVersuch.titelKey(versuch.grund, netz: netzArt) : l.titelKey
    }

    private func satz(_ l: ErstesLicht, haelt: Bool) -> String? {
        if l == .nichtJetzt { return ErsterVersuch.warum(versuch.grund, netz: netzArt, wireGuard: home?.art == .wireGuard, haelt: haelt) }
        return l.satzKey.map { T($0) + (haelt ? " " + T("setup.done.brake") : "") }
    }

    /// Mit Notbremse ist der Satz länger: Auf dem kleinen iPhone macht die Zeichnung Platz.
    private func groesse(haelt: Bool) -> RoehrenGroesse {
        if gross { return platz.klein ? .winzig : .kompakt }
        if platz.schmal { return haelt ? .winzig : .klein }
        if platz.klein { return haelt ? .kompakt : .mittel }
        return .halbgross
    }

    var body: some View {
        let l = licht, haelt = bremseHaelt(l), titel = titelKey(l)
        HTSeite(fuellt: true) {
            VStack(alignment: .leading, spacing: 0) {
                HTTitel(T(titel))
                    .padding(.top, platz.klein ? 36 : 64)
                if let zeile = satz(l, haelt: haelt) {
                    Text(zeile.fest)
                        .ht(.satz, l == .steht ? HTStyle.Farbe.leise : HTStyle.Farbe.text)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 8)
                }
                Spacer(minLength: 16)
                zeichnung(l, haelt: haelt)
                Spacer(minLength: 16)
            }
            .padding(.horizontal, HTStyle.Mass.rand)
        } fuss: {
            knoepfe(l)
                .padding(.horizontal, HTStyle.Mass.rand)
                .padding(.bottom, platz.klein ? 14 : 8)
        }
        .sensoryFeedback(trigger: l == .steht) { _, neu in neu ? .impact(weight: .light) : nil }
        .onChange(of: titel) { _, neu in AccessibilityNotification.Announcement(T(neu)).post() }
        .onChange(of: tunnel.zustand, initial: true) { alt, neu in versuch.zustand(alt, neu) }
        .onChange(of: tunnel.fehlerKey, initial: true) { _, neu in versuch.fehler(neu) }
        .onAppear(perform: belegbild)
        .task(id: runde) {
            if !wenigBewegung { try? await Task.sleep(nanoseconds: 650_000_000) }
            bereit = true
            // Beginnt gar kein Versuch, wartet auch niemand darauf.
            try? await Task.sleep(nanoseconds: 20_000_000_000)
            if !Task.isCancelled, tunnel.zustand != .verbindet { versuch.niemandWartet() }
        }
    }

    @ViewBuilder
    private func zeichnung(_ l: ErstesLicht, haelt: Bool) -> some View {
        if let art = l.bild(haelt: haelt) {
            StreckeAnsicht(art: art, groesse: groesse(haelt: haelt), befund: daten.letzterBefund, zuhauseName: home?.name ?? T("route.home"),
                           nurHeimnetz: home?.nurHeimnetz == true)
        } else {
            VStack(alignment: .trailing, spacing: 10) {
                BauRoehre(stand: CGFloat(max(1, schritte - 1)), schritte: schritte, groesse: groesse(haelt: haelt))
                if let home {
                    Text(home.name.unterRoehre)
                        .ht(.name, HTStyle.Farbe.text)
                        .multilineTextAlignment(.trailing)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .frame(maxWidth: .infinity, alignment: .trailing)
        }
    }

    @ViewBuilder
    private func knoepfe(_ l: ErstesLicht) -> some View {
        let k = l.knoepfe(liegtAmZugang: ErsterVersuch.liegtAmZugang(versuch.grund, netz: netzArt))
        VStack(spacing: 0) {
            if let haupt = k.haupt {
                Button(T(haupt)) { tippen(haupt) }.buttonStyle(HTHauptKnopf())
            }
            if let neben = k.neben {
                Button(T(neben), action: schliessen).buttonStyle(HTTextKnopf())
            }
        }
    }

    private func tippen(_ key: String) {
        switch key {
        case "start.fail.access": zugangPruefen(versuch.grund)
        case "start.button.retry", "start.button.on": nochmal()
        default: schliessen()
        }
    }

    /// Ein neuer Versuch von Hand: Was der vorige ergab, gilt nicht mehr. Er läuft weiter, wenn die Seite schließt.
    private func nochmal() {
        guard let home else { return }
        versuch = ErsterVersuch()
        runde += 1
        Task {
            await TunnelBedienung.verbinden(home, daten: daten, tunnel: tunnel, plus: plus)
            // Lehnt iOS gleich ab, war dazwischen vielleicht keine Änderung zu sehen.
            versuch.fehler(tunnel.fehlerKey)
        }
    }

    /// `-demoSchritt getrennt`: Der Tunnel stand schon und ist wieder aus.
    private func belegbild() {
        guard demo, UserDefaults.standard.string(forKey: "demoSchritt") == "getrennt" else { return }
        versuch.zustand(.verbindet, .verbunden)
        versuch.zustand(.verbunden, .aus)
    }
}

/// Textknopf unter „Was steht bei dir zu Hause?“: Wer gerade nicht zu Hause ist, bekommt abends eine Mitteilung. Danach steht hier, wann sie
/// kommt, und sie lässt sich wieder löschen.
struct HeimErinnerungKnopf: View {
    @State private var wann: Date?
    @State private var hinweisKey: String?

    var body: some View {
        VStack(spacing: 0) {
            if let wann {
                hinweis(T("setup.remind.on", wann.tagUndZeit))
            } else if let hinweisKey {
                hinweis(T(hinweisKey))
            }
            Button {
                if wann != nil {
                    HeimErinnerung.loeschen()
                    wann = nil
                } else {
                    Task {
                        let ergebnis = await HeimErinnerung.planen()
                        hinweisKey = ergebnis.hinweisKey
                        if case .geplant(let zeit) = ergebnis { wann = zeit }
                    }
                }
            } label: {
                Text(T(wann == nil ? "setup.remind" : "setup.remind.off").fest)
                    .ht(.zeileStark, HTStyle.Farbe.text)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, minHeight: HTStyle.Mass.minZiel)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
        .task { wann = await HeimErinnerung.geplant() }
    }

    private func hinweis(_ text: String) -> some View {
        Text(text.fest)
            .ht(.zusatz, HTStyle.Farbe.leise)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity)
    }
}
