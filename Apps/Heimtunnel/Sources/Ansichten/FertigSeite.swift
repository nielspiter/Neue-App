import SwiftUI

/// Abschluss des Einrichtens: Die Röhre erreicht das Haus. Steht der Tunnel danach wirklich, wird sie grün, und im Fenster geht zum ersten Mal
/// das Licht an. Sonst bleibt sie schwarz und das Fenster leer. Ein Satz, ein Knopf.
struct FertigSeite: View {
    @EnvironmentObject private var tunnel: TunnelController
    let name: String
    let schritte: Int
    let liefSchon: Bool
    let schliessen: () -> Void
    @State private var stand: CGFloat = 0
    @State private var gebaut = false
    @State private var vorbei = false
    @Environment(\.htPlatz) private var platz
    @Environment(\.dynamicTypeSize) private var schrift
    @Environment(\.accessibilityReduceMotion) private var wenigBewegung

    private var gross: Bool { schrift.isAccessibilitySize }

    private var licht: ErstesLicht {
        let l = ErstesLicht.von(tunnel.zustand, fehler: tunnel.fehlerKey != nil, liefSchon: liefSchon, vorbei: vorbei)
        // Erst ist die Röhre am Haus, dann geht das Licht an.
        return l == .steht && !gebaut ? .versucht : l
    }

    private var groesse: RoehrenGroesse {
        if gross { return platz.klein ? .winzig : .kompakt }
        return platz.schmal ? .klein : .mittel
    }

    var body: some View {
        let l = licht
        HTSeite(fuellt: true) {
            VStack(alignment: .leading, spacing: 0) {
                HTTitel(T(l.titelKey))
                    .padding(.top, platz.klein ? 36 : 64)
                Text(name.nurAmLeerzeichen)
                    .ht(.satz, HTStyle.Farbe.leise)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 6)
                Spacer(minLength: 16)
                BauRoehre(stand: stand, schritte: schritte, groesse: groesse, angekommen: l == .steht ? 2 : 0)
                    .animation(wenigBewegung ? nil : .easeInOut(duration: 0.8), value: l == .steht)
                Spacer(minLength: 16)
                // Der Platz bleibt frei, damit die Röhre beim Ankommen nicht springt.
                ZStack(alignment: .topLeading) {
                    if !gross { Text(verbatim: "\n\n").ht(.zusatz).accessibilityHidden(true) }
                    if let key = l.satzKey {
                        Text(T(key).fest)
                            .ht(.zusatz, HTStyle.Farbe.leise)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .padding(.bottom, 20)
            }
            .padding(.horizontal, HTStyle.Mass.rand)
        } fuss: {
            Button(T("common.done"), action: schliessen)
                .buttonStyle(HTHauptKnopf())
                .padding(.horizontal, HTStyle.Mass.rand)
                .padding(.bottom, platz.klein ? 14 : 8)
        }
        .sensoryFeedback(trigger: l == .steht) { _, neu in neu ? .impact(weight: .light) : nil }
        .onChange(of: l == .steht) { _, neu in
            if neu { AccessibilityNotification.Announcement(T(ErstesLicht.steht.titelKey)).post() }
        }
        .onChange(of: tunnel.zustand) { alt, neu in
            if alt == .verbindet || alt == .verbunden, neu != .verbunden, neu != .verbindet { vorbei = true }
        }
        .task {
            withAnimation(wenigBewegung ? nil : .easeInOut(duration: 0.6)) { stand = CGFloat(schritte) }
            if !wenigBewegung { try? await Task.sleep(nanoseconds: 650_000_000) }
            gebaut = true
            // Beginnt gar kein Versuch, wartet auch niemand darauf.
            try? await Task.sleep(nanoseconds: 20_000_000_000)
            if !Task.isCancelled, tunnel.zustand != .verbindet { vorbei = true }
        }
    }
}

/// Textknopf unter „Was steht bei dir zu Hause?“: Wer gerade nicht zu Hause ist, bekommt abends eine Mitteilung. Danach steht hier, wann sie
/// kommt, und sie lässt sich wieder löschen.
struct HeimErinnerungKnopf: View {
    @State private var wann: Date?
    @State private var gesperrt = false

    var body: some View {
        VStack(spacing: 0) {
            if let wann {
                hinweis(T("setup.remind.on", wann.tagUndZeit))
            } else if gesperrt {
                hinweis(T("lost.blocked"))
            }
            Button {
                if wann != nil {
                    HeimErinnerung.loeschen()
                    wann = nil
                } else {
                    Task {
                        wann = await HeimErinnerung.planen()
                        gesperrt = wann == nil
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
