import SwiftUI
import SwiftData
import PhotoCore

/// Monatsansicht der getragenen Tage, als Stiche in einem Stoffraster.
struct WearMonthCard: View {
    @Environment(\.theme) private var theme
    let events: [WearEvent]
    let garments: [Garment]
    @State private var month = Date.now
    /// Angetippter Tag: darunter steht, was an dem Tag getragen wurde, als Bild.
    @State private var selectedDay: Int?

    private var dates: [Date] { events.map(\.date) }

    private func pieces(on day: Int) -> [Garment] {
        var seen = Set<UUID>()
        return events
            .filter { Calendar.current.isDate($0.date, equalTo: month, toGranularity: .month)
                && Calendar.current.component(.day, from: $0.date) == day }
            .flatMap(\.garmentIDs)
            .filter { seen.insert($0).inserted }
            .compactMap { id in garments.first { $0.uid == id } }
    }

    private var marks: [Int: Int] { WearCalendar.days(dates, in: month) }

    var body: some View {
        let layout = WearCalendar.layout(for: month)
        let symbols = Calendar.current.veryShortStandaloneWeekdaySymbols
        let first = Calendar.current.firstWeekday - 1
        let ordered = Array(symbols[first...] + symbols[..<first])
        Card(padding: 16) {
            VStack(spacing: 10) {
                HStack {
                    Button { shift(-1) } label: { Image(systemName: "chevron.left") }
                        .accessibilityLabel(T("month.prev"))
                    Spacer()
                    Text(month.formatted(.dateTime.month(.wide).year())).font(theme.font(.headline, weight: .semibold))
                    Spacer()
                    Button { shift(1) } label: { Image(systemName: "chevron.right") }
                        .disabled(Calendar.current.isDate(month, equalTo: .now, toGranularity: .month))
                        .accessibilityLabel(T("month.next"))
                }
                .foregroundStyle(theme.accent)
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 4), count: 7), spacing: 6) {
                    ForEach(Array(ordered.enumerated()), id: \.offset) { _, symbol in
                        Text(symbol).font(.caption2.weight(.semibold)).foregroundStyle(.secondary)
                    }
                    ForEach(0..<layout.leading, id: \.self) { _ in Color.clear.frame(height: 30) }
                    ForEach(1...layout.count, id: \.self) { day in dayCell(day) }
                }
                if let selectedDay {
                    let worn = pieces(on: selectedDay)
                    VStack(alignment: .leading, spacing: 6) {
                        if worn.isEmpty {
                            Text(T("month.day.none")).font(theme.font(.footnote)).foregroundStyle(.secondary)
                        } else {
                            OutfitPhotoStrip(pieces: worn, height: 90, corner: 10)
                            Text(worn.map(\.name).joined(separator: " · ")).font(theme.font(.caption)).foregroundStyle(.secondary)
                        }
                    }
                    .transition(.opacity)
                }
                Text(T(selectedDay == nil ? "month.summary.tap" : "month.summary", marks.count)).font(theme.font(.footnote)).foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .stitched()
    }

    private func dayCell(_ day: Int) -> some View {
        let worn = marks[day] ?? 0
        return Button {
            Haptics.tick()
            withAnimation(.snappy) { selectedDay = selectedDay == day ? nil : day }
        } label: {
            ZStack {
                Circle().fill(worn > 0 ? AnyShapeStyle(theme.accent) : AnyShapeStyle(Color.secondary.opacity(0.08)))
                if worn == 0 {
                    Circle().strokeBorder(Color.secondary.opacity(0.25), style: StrokeStyle(lineWidth: 1, dash: [2, 2]))
                }
                Text("\(day)").font(.caption2.weight(worn > 0 ? .bold : .regular))
                    .foregroundStyle(worn > 0 ? theme.onAccent : Color.secondary)
                if selectedDay == day {
                    Circle().strokeBorder(theme.accentSecondary, lineWidth: 2).padding(-3)
                }
            }
            .frame(height: 30)
        }
        .buttonStyle(.plain)
        .disabled(worn == 0)
        .accessibilityLabel(worn > 0 ? T("month.day.worn", day) : "\(day)")
    }

    private func shift(_ months: Int) {
        if let next = Calendar.current.date(byAdding: .month, value: months, to: month) {
            withAnimation(.snappy) { month = next; selectedDay = nil }
        }
    }
}

/// Start-Auswahl „Das trage ich oft“: Grundteile antippen, mit einem Tipp in den Schrank.
struct StarterPicker: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    let onPhoto: () -> Void
    @State private var chosen: Set<StarterPiece> = []

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(T("starter.title")).font(theme.heading(.title2))
                    Text(T("starter.body")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                }
                FlowLayout(spacing: 8) {
                    ForEach(StarterPiece.all) { piece in
                        let on = chosen.contains(piece)
                        Button {
                            Haptics.tick()
                            if on { chosen.remove(piece) } else { chosen.insert(piece) }
                        } label: {
                            HStack(spacing: 8) {
                                Swatch(hex: piece.hex, category: piece.category, size: 26)
                                Text(T(piece.key)).font(theme.font(.subheadline, weight: .semibold))
                            }
                            .padding(.leading, 6).padding(.trailing, 12).padding(.vertical, 6)
                            .foregroundStyle(on ? theme.onAccent : Color.primary)
                            .background(on ? AnyShapeStyle(theme.accent) : AnyShapeStyle(theme.accent.opacity(0.08)), in: Capsule())
                            .overlay(Capsule().strokeBorder(theme.accent.opacity(on ? 0 : 0.35), style: StrokeStyle(lineWidth: 1, dash: [4, 3])))
                        }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(on ? .isSelected : [])
                    }
                }
                Button(action: add) { Label(T("starter.add", chosen.count), systemImage: "plus") }
                    .buttonStyle(.primary)
                    .disabled(chosen.isEmpty)
                Button(T("starter.photo"), action: onPhoto).buttonStyle(.secondary)
                Text(T("starter.free")).font(theme.font(.footnote)).foregroundStyle(.secondary)
            }
            .padding(20)
        }
    }

    private func add() {
        for piece in StarterPiece.all where chosen.contains(piece) {
            context.insert(Garment(name: T(piece.key), category: piece.category, colorName: T(piece.colorKey), colorHex: piece.hex,
                                   formality: piece.formality, warmth: piece.warmth, occasions: piece.occasions))
        }
        try? context.save()
        Wardrobe.evaluate(context: context, badges: badges)
        Haptics.success()
        chosen = []
    }
}
