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
                Text(T(key))
                    .font(HTStyle.Schrift.zeile)
                    .foregroundStyle(HTStyle.Farbe.text)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

/// Ganze Seite: drei fette Aussagen in fünf Sekunden lesbar, der volle Text hinter „Alles lesen“, darunter „Weiter“.
struct VPNDatenHinweisSeite: View {
    let weiter: () -> Void
    @State private var allesLesen = false

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: HTStyle.Mass.abstand) {
                    Text(T("vpninfo.title"))
                        .font(HTStyle.Schrift.ortGross)
                        .foregroundStyle(HTStyle.Farbe.text)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)
                    VStack(alignment: .leading, spacing: 28) {
                        ForEach(["vpninfo.short.1", "vpninfo.short.2", "vpninfo.short.3"], id: \.self) { key in
                            VStack(alignment: .leading, spacing: 6) {
                                Text(T(key))
                                    .font(HTStyle.Schrift.grosseAussage)
                                    .foregroundStyle(HTStyle.Farbe.text)
                                Text(T(key + ".why"))
                                    .font(HTStyle.Schrift.zeile)
                                    .foregroundStyle(HTStyle.Farbe.leise)
                            }
                            .fixedSize(horizontal: false, vertical: true)
                            .accessibilityElement(children: .combine)
                        }
                    }
                    .padding(.top, 28)
                    Button(T(allesLesen ? "vpninfo.less" : "vpninfo.more")) { allesLesen.toggle() }
                        .font(HTStyle.Schrift.zeileMittel)
                        .foregroundStyle(HTStyle.Farbe.text)
                        .underline()
                        .frame(minHeight: HTStyle.Mass.minZiel)
                    if allesLesen { VPNDatenHinweisText() }
                }
                .padding(.horizontal, HTStyle.Mass.rand)
                .padding(.top, HTStyle.Mass.abstand)
                .padding(.bottom, HTStyle.Mass.abstand * 2)
            }
            Button(T("common.next"), action: weiter)
                .buttonStyle(HTHauptKnopf())
                .padding(.horizontal, HTStyle.Mass.randFeld)
                .padding(.vertical, HTStyle.Mass.eng)
        }
        .background(HTStyle.Farbe.grund)
    }
}
