import SwiftUI

/// Aufklärung vor der ersten VPN-Einrichtung (Apple 5.4, Astra frage-store-vpn-1 Abschnitt 3.4): was Homevia mit Daten tut.
/// Erscheint einmal vor dem ersten Einrichten und steht dauerhaft im Profil unter Datenschutz. Kein Plus-Angebot auf dieser Seite.
enum VPNDatenHinweisSpeicher {
    static let schluessel = "vpnDatenHinweisGesehen"
}

/// Die vier Absätze (auch im Profil wiederverwendet).
struct VPNDatenHinweisText: View {
    var body: some View {
        VStack(alignment: .leading, spacing: HTStyle.Mass.abstand) {
            ForEach(["vpninfo.p1", "vpninfo.p2", "vpninfo.p3", "vpninfo.p4"], id: \.self) { key in
                Text(T(key).fest)
                    .ht(.satz, HTStyle.Farbe.text)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

/// Ganze Seite: drei fette Aussagen in fünf Sekunden lesbar, der volle Text hinter „Alles lesen“, darunter „Weiter“.
struct VPNDatenHinweisSeite: View {
    let weiter: () -> Void
    @State private var allesLesen = false
    @Environment(\.htPlatz) private var platz

    var body: some View {
        HTSeite {
            VStack(alignment: .leading, spacing: 0) {
                HTTitel(T("vpninfo.title"))
                ForEach(["vpninfo.short.1", "vpninfo.short.2", "vpninfo.short.3"], id: \.self) { key in
                    VStack(alignment: .leading, spacing: platz.schmal ? 2 : 4) {
                        Text(T(key).fest).ht(.aussage, HTStyle.Farbe.text)
                        Text(T(key + ".why").fest).ht(platz.schmal ? .zusatz : .satz, HTStyle.Farbe.leise)
                    }
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, platz.schmal ? 14 : (platz.klein ? 18 : 26))
                    .accessibilityElement(children: .combine)
                }
                WortKnopf(text: T(allesLesen ? "vpninfo.less" : "vpninfo.more"), pfeil: true) { allesLesen.toggle() }
                    .padding(.top, platz.klein ? 14 : 22)
                if allesLesen { VPNDatenHinweisText() }
            }
            .padding(.horizontal, HTStyle.Mass.rand)
            .padding(.bottom, HTStyle.Mass.eng)
        } fuss: {
            Button(T("common.next"), action: weiter)
                .buttonStyle(HTHauptKnopf())
                .padding(.horizontal, HTStyle.Mass.rand)
                .padding(.bottom, platz.klein ? 14 : 8)
        }
    }
}
