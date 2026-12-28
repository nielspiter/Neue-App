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
                arbeit(pruefung.inArbeit)
            } else if pruefung.hatFoto {
                BefundSeite(pruefung: pruefung, onWaehlen: onWaehlen).id(pruefung.zeit)
            } else {
                StartSeite(letztes: letzte.first, rest: core.purchases.hasAccess ? nil : GratisStand.gemeinsam.uebrig,
                           pruefen: onWaehlen) { Task { await pruefung.beispielLaden() } }
            }
        }
        .toolbar(pruefung.hatFoto || pruefung.arbeitet ? .hidden : .visible, for: .tabBar)
    }

    /// Das Foto steht schon an seinem Platz, während gemessen wird. Kommt es noch aus iCloud, laufen die Streifen über den leeren Platz:
    /// Ein kleines Bild davon gibt iOS der App vorher nicht. Zurück und Abbrechen brechen ab.
    private func arbeit(_ foto: UIImage?) -> some View {
        FotoSeite(bild: foto?.size ?? CGSize(width: 3, height: 4), oberRand: foto == nil ? .hell : FotoMass.oberRand([foto]), zurueck: { pruefung.abbrechen() }) { platz in
            Group {
                if let foto { FotoGanz(bild: foto, groesse: platz.flaeche) } else { Farbe.feld }
            }
            .overlay { StreifenLauf(linienAb: platz.randlos ? 58 : 0, dunkel: foto == nil ? 0.12 : 0.45) }
            .accessibilityHidden(true)
        } inhalt: {
            Satz(T("lade.text"))
        } fuss: {
            Verweis(titel: T("allgemein.abbrechen")) { pruefung.abbrechen() }.padding(.bottom, 8)
        }
    }
}
