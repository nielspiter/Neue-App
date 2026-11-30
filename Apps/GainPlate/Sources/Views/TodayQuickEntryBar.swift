import SwiftUI
import PhotoCore

/// Feste Eingabezeile über der Menüleiste, auf „Heute“ und im Tagebuch (G-25): zwei sichtbare Wege neben dem Foto in
/// der Mitte der Menüleiste. „Suchen“ öffnet das Blatt „Eintragen“ gleich bei der Suche mit Tastatur, „Strichcode“ gleich
/// bei der Kamera. Kein Umweg über das Tellerfoto. Der eine starke Foto-Einstieg bleibt der Knopf in der Menüleiste.
struct TodayQuickEntryBar: View {
    @Environment(\.theme) private var theme
    /// Tag, für den eingetragen wird (Tagebuch, früherer Tag); `nil` = jetzt.
    var day: Date? = nil
    @State private var start: QuickAddView.Start?

    var body: some View {
        HStack(spacing: 8) {
            Button {
                start = .search
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "magnifyingglass").foregroundStyle(.secondary)
                        .accessibilityHidden(true)
                    Text(day == nil ? T("entry.placeholder") : T("g25.search.placeholder")).foregroundStyle(.secondary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                    Spacer(minLength: 0)
                }
                .padding(.leading, 14)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("g25.search"))
            .accessibilityHint(T("entry.search.hint"))
            Divider().frame(height: 24)
            Button {
                start = .barcode
            } label: {
                // Mit Wort, nicht nur Symbol: sichtbar, wofür der Knopf da ist.
                Label(T("g25.barcode"), systemImage: "barcode.viewfinder")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(theme.accent)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                    .padding(.horizontal, 10)
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("entry.barcode"))
            .padding(.trailing, 4)
        }
        .background(Color(uiColor: .secondarySystemBackground), in: Capsule())
        .overlay { Capsule().strokeBorder(Color.secondary.opacity(0.2), lineWidth: 1) }
        .padding(.horizontal, 20)
        .padding(.vertical, 8)
        .sheet(item: $start) { start in
            QuickAddView(start: start, day: day)
        }
    }
}
