import SwiftUI
import PhotoCore

/// WW-0005 (Bauplan WW-4), nur mit `NewSurface.isOn`: Festpreis oder VB zum eigenen Preis.
/// Nichts gewählt heißt: Text wie bisher („Preis: 30 €“). Die Zeile darunter sagt ehrlich, wo die Art im Text steht.
struct PriceKindRow: View {
    @Environment(\.theme) private var theme
    /// Gewählte Preisart; `nil` = keine.
    let selection: PriceKind?
    let onSelect: (PriceKind?) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(T("price.kind.title")).font(theme.font(.footnote)).foregroundStyle(Color.quietText)
            Picker(T("price.kind.title"), selection: Binding<PriceKind?>(
                get: { selection },
                set: { onSelect($0) }
            )) {
                ForEach(PriceKind.withAmount) { kind in
                    Text(kind.label).tag(Optional(kind))
                }
            }
            .pickerStyle(.segmented)
            Text(T("price.kind.note")).font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}
