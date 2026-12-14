import SwiftUI

/// Meine Zuhause: Liste der Router, eines ist ausgewählt. Gratis 1 Zuhause, mit Plus mehrere.
struct ZuhauseAnsicht: View {
    @EnvironmentObject private var daten: AppDaten
    @EnvironmentObject private var tunnel: TunnelController
    @EnvironmentObject private var plus: PlusStore
    let zeigeEinrichten: () -> Void
    let zeigeBezahlseite: () -> Void
    @State private var zuLoeschen: HomeTunnel?

    var body: some View {
        NavigationStack {
            List {
                Section {
                    if daten.zuhause.isEmpty {
                        Text(T("homes.empty"))
                            .font(HTStyle.Schrift.zeile)
                            .foregroundStyle(HTStyle.Farbe.leise)
                    }
                    ForEach(daten.zuhause) { home in
                        zeile(home)
                    }
                } footer: {
                    Text(plus.hatPlus ? T("homes.footer.plus") : T("homes.footer.free"))
                        .font(HTStyle.Schrift.klein)
                }
                Section {
                    Button(T("homes.add"), action: hinzufuegen)
                        .font(HTStyle.Schrift.zeileStark)
                        .foregroundStyle(HTStyle.Farbe.akzent)
                        .frame(minHeight: HTStyle.Mass.minZiel)
                }
            }
            .listStyle(.plain)
            .navigationTitle(T("homes.title"))
            .confirmationDialog(T("homes.delete.title"), isPresented: Binding(get: { zuLoeschen != nil },
                                                                              set: { if !$0 { zuLoeschen = nil } }),
                                titleVisibility: .visible) {
                Button(T("homes.delete.confirm"), role: .destructive) {
                    if let home = zuLoeschen { Task { await loeschen(home) } }
                    zuLoeschen = nil
                }
                Button(T("common.cancel"), role: .cancel) { zuLoeschen = nil }
            } message: {
                Text(T("homes.delete.message"))
            }
        }
    }

    private func zeile(_ home: HomeTunnel) -> some View {
        let nutzbar = plus.freischaltung.nutzbar(daten.zuhause).contains(home)
        let aktiv = daten.aktivesZuhause?.id == home.id
        return Button {
            if nutzbar { daten.aktiveID = home.id } else { zeigeBezahlseite() }
        } label: {
            HStack(alignment: .firstTextBaseline, spacing: HTStyle.Mass.eng) {
                Rectangle()
                    .fill(aktiv ? HTStyle.Farbe.akzent : Color.clear)
                    .frame(width: HTStyle.Mass.ampelBalken, height: 32)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 2) {
                    Text(home.name)
                        .font(HTStyle.Schrift.zeileStark)
                        .foregroundStyle(nutzbar ? HTStyle.Farbe.text : HTStyle.Farbe.leise)
                    Text(verbatim: "\(T(home.art == .fritzIPSec ? "kind.fritz" : "kind.ikev2")) · \(home.serverAdresse)")
                        .font(HTStyle.Schrift.klein)
                        .foregroundStyle(HTStyle.Farbe.leise)
                        .lineLimit(1)
                    if !nutzbar {
                        Text(T("homes.locked")).font(HTStyle.Schrift.klein).foregroundStyle(HTStyle.Farbe.warnung)
                    }
                }
                Spacer()
                if aktiv {
                    Text(T("homes.active"))
                        .font(HTStyle.Schrift.klein.weight(.semibold))
                        .foregroundStyle(HTStyle.Farbe.akzent)
                }
            }
            .frame(minHeight: HTStyle.Mass.minZiel)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(aktiv ? .isSelected : [])
        .swipeActions {
            Button(T("homes.delete"), role: .destructive) { zuLoeschen = home }
        }
    }

    private func hinzufuegen() {
        if plus.freischaltung.darfZuhauseAnlegen(vorhanden: daten.zuhause.count) {
            zeigeEinrichten()
        } else {
            zeigeBezahlseite()
        }
    }

    private func loeschen(_ home: HomeTunnel) async {
        let warEingerichtet = tunnel.eingerichteteID == home.id
        daten.entfernen(home)
        if warEingerichtet { await tunnel.entfernen() }
    }
}
