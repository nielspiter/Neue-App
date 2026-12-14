import SwiftUI

/// WLAN-Prüfung im Detail: Name, Ampel in Worten, drei Aussagen mit Erklärung, nächster Schritt.
struct WLANAnsicht: View {
    @EnvironmentObject private var daten: AppDaten
    @EnvironmentObject private var tunnel: TunnelController
    @EnvironmentObject private var plus: PlusStore
    let zeigeBezahlseite: () -> Void

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: HTStyle.Mass.abstand) {
                    Text(T("check.title"))
                        .font(HTStyle.Schrift.titel)
                        .foregroundStyle(HTStyle.Farbe.text)
                        .padding(.top, HTStyle.Mass.abstand)
                    Text(T("check.intro"))
                        .font(HTStyle.Schrift.zeile)
                        .foregroundStyle(HTStyle.Farbe.leise)
                        .fixedSize(horizontal: false, vertical: true)

                    if daten.pruefungLaeuft {
                        HStack(spacing: HTStyle.Mass.eng) {
                            ProgressView()
                            Text(T("check.running")).font(HTStyle.Schrift.zeile)
                        }
                        .frame(minHeight: HTStyle.Mass.minZiel)
                    } else if let befund = daten.letzterBefund {
                        Abschnitt(titel: T("check.result")) {
                            ZeugnisAnsicht(befund: befund)
                        }
                        vertrauenZeile(befund)
                    }

                    Button(daten.letzterBefund == nil ? T("check.start") : T("check.again")) {
                        Task { await pruefen() }
                    }
                    .buttonStyle(HTHauptKnopf(aktiv: !daten.pruefungLaeuft))
                    .disabled(daten.pruefungLaeuft)

                    Abschnitt(titel: T("check.how")) {
                        erklaerung("check.how.enc")
                        erklaerung("check.how.portal")
                        erklaerung("check.how.home")
                        erklaerung("check.how.name")
                    }
                }
                .padding(.horizontal, HTStyle.Mass.rand)
                .padding(.bottom, HTStyle.Mass.abstand * 2)
            }
            .background(HTStyle.Farbe.grund)
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    @ViewBuilder
    private func vertrauenZeile(_ befund: WLANBefund) -> some View {
        if let name = befund.name {
            if befund.vertraut {
                Text(T("check.trusted.is", name))
                    .font(HTStyle.Schrift.klein)
                    .foregroundStyle(HTStyle.Farbe.leise)
            } else if plus.freischaltung.erlaubt(.autoSchutz) {
                Button(T("check.trusted.add", name)) {
                    daten.vertrautHinzufuegen(name)
                    daten.letzterBefund?.vertraut = true
                }
                .buttonStyle(HTNebenKnopf())
            } else {
                Button(T("check.trusted.plus"), action: zeigeBezahlseite)
                    .font(HTStyle.Schrift.klein)
                    .foregroundStyle(HTStyle.Farbe.akzent)
                    .frame(minHeight: HTStyle.Mass.minZiel, alignment: .leading)
            }
        }
    }

    private func erklaerung(_ key: String) -> some View {
        Text(T(key))
            .font(HTStyle.Schrift.klein)
            .foregroundStyle(HTStyle.Farbe.text)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.vertical, 2)
    }

    private func pruefen() async {
        await daten.wlanPruefen(tunnelAn: tunnel.zustand == .verbunden, tagebuchAn: plus.freischaltung.erlaubt(.tagebuch))
    }
}
