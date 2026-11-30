import SwiftUI
import PhotoCore

/// Feste Eingabezeile unten auf „Heute“, über der Menüleiste (Vorlage BULKR): sieht aus wie ein Suchfeld.
/// Ein Tipp öffnet die Lebensmittel-Suche mit Tastatur, der Knopf rechts gleich die Strichcode-Kamera.
/// Der eine starke Foto-Einstieg bleibt der Knopf in der Menüleiste.
struct TodayQuickEntryBar: View {
    @Environment(\.theme) private var theme
    @State private var start: QuickAddView.Start?

    var body: some View {
        HStack(spacing: 8) {
            Button {
                start = .search
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "magnifyingglass").foregroundStyle(.secondary)
                        .accessibilityHidden(true)
                    Text(T("entry.placeholder")).foregroundStyle(.secondary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                    Spacer(minLength: 0)
                }
                .padding(.horizontal, 14)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("entry.placeholder"))
            .accessibilityHint(T("entry.search.hint"))
            Divider().frame(height: 24)
            Button {
                start = .barcode
            } label: {
                Image(systemName: "barcode.viewfinder")
                    .font(.title3)
                    .foregroundStyle(theme.accent)
                    .frame(width: 44, height: 44)
            }
            .accessibilityLabel(T("entry.barcode"))
            .padding(.trailing, 4)
        }
        .background(Color(uiColor: .secondarySystemBackground), in: Capsule())
        .overlay { Capsule().strokeBorder(Color.secondary.opacity(0.2), lineWidth: 1) }
        .padding(.horizontal, 20)
        .padding(.vertical, 8)
        .sheet(item: $start) { start in
            QuickAddView(start: start)
        }
    }
}
