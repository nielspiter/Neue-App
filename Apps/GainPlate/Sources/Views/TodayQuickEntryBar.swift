import SwiftUI
import PhotoCore

/// Neutrale Eintrag-Zeile (G-25, Navigationskarte Fassung 3 B1): „Suchen“ · „Strichcode“ und auf „Heute“ zusätzlich
/// „Anders eintragen“ (Beschreiben, Schnellwert, Bibliothek). Braucht keine Kamera-Erlaubnis für die Suche und kein Foto.
/// Auf „Heute“ steht sie direkt unter der Tageskarte (`inline`), im Tagebuch fest über der Menüleiste.
/// Ohne Farbe: der eine farbige Foto-Zugang ist der Mittelknopf der Menüleiste (Grundsatz 6).
struct TodayQuickEntryBar: View {
    /// Tag, für den eingetragen wird (Tagebuch, früherer Tag); `nil` = jetzt.
    var day: Date? = nil
    /// „Anders eintragen“ zeigen (auf „Heute“: ersetzt die frühere Taste „Ohne Foto“ und das „+“ je Tageszeit, D-25).
    var showsOther: Bool = false
    /// In einer Liste mit eigenem Rand (Heute) statt fest über der Menüleiste (Tagebuch).
    var inline: Bool = false
    @State private var start: QuickAddView.Start?
    /// Paket P1 Nr. 9: Stil der Leiste (`EntryBarStyle`), unter Plan › App und Daten › Eintragen.
    @AppStorage(EntryPrefs.barStyleKey) private var barStyleRaw = EntryBarStyle.full.rawValue

    var body: some View {
        Group {
        if EntryBarStyle(rawValue: barStyleRaw) == .compact {
            P1CompactEntryBar(showsOther: showsOther) { start = $0 }
        } else {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 8) {
                searchButton
                Divider().frame(height: 24)
                barcodeButton
                if showsOther {
                    Divider().frame(height: 24)
                    otherButton
                }
            }
            .padding(.trailing, 4)
            .background(Color.cardBackground, in: Capsule())
            .overlay { Capsule().strokeBorder(Color.secondary.opacity(0.2), lineWidth: 1) }

            // Große Schrift oder schmales iPhone: Suche oben, die anderen Wege darunter.
            VStack(spacing: 8) {
                searchButton
                    .background(Color.cardBackground, in: Capsule())
                    .overlay { Capsule().strokeBorder(Color.secondary.opacity(0.2), lineWidth: 1) }
                HStack(spacing: 8) {
                    barcodeButton
                        .background(Color.cardBackground, in: Capsule())
                    if showsOther {
                        otherButton
                            .background(Color.cardBackground, in: Capsule())
                    }
                    Spacer(minLength: 0)
                }
            }
        }
        }
        }
        .padding(.horizontal, inline ? 0 : GPSpace.outer)
        .padding(.vertical, inline ? 0 : 8)
        .sheet(item: $start) { start in
            QuickAddView(start: start, day: day)
        }
    }

    private var searchButton: some View {
        Button {
            start = .search
        } label: {
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass").foregroundStyle(Color.surfaceSecondary)
                    .accessibilityHidden(true)
                Text(day == nil ? T("entry.placeholder") : T("g25.search.placeholder")).foregroundStyle(Color.surfaceSecondary)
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
    }

    private var barcodeButton: some View {
        Button {
            start = .barcode
        } label: {
            // Mit Wort, nicht nur Symbol: sichtbar, wofür der Knopf da ist.
            Label(T("g25.barcode"), systemImage: "barcode.viewfinder")
                .font(GPText.section.font)
                .foregroundStyle(.primary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .padding(.horizontal, 10)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("entry.barcode"))
    }

    private var otherButton: some View {
        Button {
            start = .all
        } label: {
            Label(T("casc3.entry.other"), systemImage: "square.and.pencil")
                .font(GPText.section.font)
                .foregroundStyle(.primary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .padding(.horizontal, 10)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityHint(T("casc3.entry.other.hint"))
    }
}
