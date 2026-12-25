import SwiftUI
import SwiftData
import UIKit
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
                if let foto = pruefung.inArbeit { prueft(foto) } else { laedt }
            } else if pruefung.hatFoto {
                BefundSeite(pruefung: pruefung, onWaehlen: onWaehlen).id(pruefung.zeit)
            } else {
                StartSeite(letztes: letzte.first, rest: core.purchases.hasAccess ? nil : WochenKontingent(defaults: .standard).uebrig(),
                           pruefen: onWaehlen) { Task { await pruefung.beispielLaden() } }
            }
        }
        .toolbar(pruefung.hatFoto || pruefung.arbeitet ? .hidden : .visible, for: .tabBar)
    }

    /// Das Foto steht schon an seinem Platz, während gemessen wird. Zurück bricht ab.
    private func prueft(_ foto: UIImage) -> some View {
        FotoSeite(bild: foto.size, oberRand: FotoMass.oberRand([foto]), zurueck: { pruefung.schliessen() }) { platz in
            FotoGanz(bild: foto, groesse: platz.flaeche)
                .overlay { StreifenLauf(linienAb: platz.randlos ? 58 : 0) }
                .accessibilityHidden(true)
        } inhalt: {
            Satz(T("lade.text"))
        } fuss: {
            Color.clear.frame(height: 54)
        }
    }

    /// Bis das Foto da ist (zum Beispiel aus iCloud).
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
