import SwiftUI
import SwiftData
import PhotoCore

/// Reiter „Prüfen“: Start, Prüfen, Befund. Sobald ein Foto da ist, füllt es die Seite, und die Menüleiste macht Platz.
struct LichtView: View {
    @Environment(CoreServices.self) private var core
    @Bindable var pruefung: Pruefung
    let onWaehlen: () -> Void
    @Query(LichtView.neuester) private var letzte: [Abzug]

    private static var neuester: FetchDescriptor<Abzug> {
        var d = FetchDescriptor<Abzug>(sortBy: [SortDescriptor(\.datum, order: .reverse)])
        d.fetchLimit = 1
        return d
    }

    var body: some View {
        Group {
            if pruefung.arbeitet {
                laedt
            } else if pruefung.hatFoto {
                BefundSeite(pruefung: pruefung, onWaehlen: onWaehlen).id(pruefung.zeit)
            } else {
                StartSeite(letztes: letzte.first, rest: core.purchases.hasAccess ? nil : WochenKontingent(defaults: .standard).uebrig(),
                           pruefen: onWaehlen) { Task { await pruefung.beispielLaden() } }
            }
        }
        .toolbar(pruefung.hatFoto || pruefung.arbeitet ? .hidden : .visible, for: .tabBar)
    }

    private var laedt: some View {
        VStack(spacing: 22) {
            BalkenLauf()
            Text(T("lade.text")).schrift(.text).foregroundStyle(Farbe.leise).multilineTextAlignment(.center)
        }
        .padding(20)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .accessibilityElement(children: .combine)
        .grund()
    }
}
