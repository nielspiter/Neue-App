import SwiftUI
import SwiftData
import PhotoCore

/// Verlauf: Was sich verändert hat, steht groß mit allen Fotos als Ausschnitten im selben Maßstab. Unveränderte und erledigte Stellen
/// sind darunter eine Zeile mit einem Ausschnitt; mehrere gleiche Bilder nebeneinander sagten nichts. Antippen öffnet die Stelle.
struct SpotsView: View {
    @Environment(\.modelContext) private var context
    @Environment(ReminderCenter.self) private var reminders
    @Query(sort: \Spot.createdAt, order: .reverse) private var spots: [Spot]
    @Binding var openSpot: Spot?
    /// Stelle, deren Mängelanzeige sich gleich öffnen soll.
    @Binding var letterFor: UUID?
    let onScan: () -> Void
    let onRecheck: (Spot) -> Void
    let onRate: (Spot, SpotCheck) -> Void
    @State private var toDelete: Spot?

    /// Offene Stellen: was wächst zuerst, dann nach dem jüngsten Foto.
    private var open: [Spot] {
        spots.filter { !$0.isResolved }.sorted { a, b in
            let first = a.trend == .growing, second = b.trend == .growing
            if first != second { return first }
            return (a.latest?.date ?? .distantPast) > (b.latest?.date ?? .distantPast)
        }
    }
    private var resolved: [Spot] { spots.filter(\.isResolved) }
    /// Mit Fotoreihe: veränderte Stellen. Gibt es nur eine offene Stelle, steht auch sie groß.
    private var changed: [Spot] { open.filter { open.count == 1 || Self.showsChange($0.trend) } }
    /// Ohne Fotoreihe: unveränderte, dann erledigte Stellen.
    private var quiet: [Spot] { open.filter { open.count > 1 && !Self.showsChange($0.trend) } + resolved }

    static func showsChange(_ trend: Growth.Trend) -> Bool { trend == .growing || trend == .shrinking || trend == .gone || trend == .returned }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    PageTitle(text: T("tab.spots")).padding(.top, 14)
                    if spots.isEmpty {
                        empty
                    } else {
                        ForEach(changed) { spot in section(spot).padding(.top, 24) }
                        if !quiet.isEmpty {
                            VStack(spacing: 0) {
                                ForEach(quiet) { spot in
                                    Button { openSpot = spot } label: { SpotRow(spot: spot, last: spot.id == quiet.last?.id) }
                                        .buttonStyle(.plain)
                                        .contextMenu { deleteButton(spot) }
                                }
                            }
                            .padding(.top, 24)
                        }
                    }
                }
                .padding(.horizontal, Style.gutter)
                .padding(.bottom, 24)
            }
            .softBottomEdge()
            .statusBarShield()
            .wandBackground()
            .toolbar(.hidden, for: .navigationBar)
            .confirmationDialog(T("spots.delete.title"), isPresented: Binding(get: { toDelete != nil }, set: { if !$0 { toDelete = nil } }),
                                titleVisibility: .visible, presenting: toDelete) { spot in
                Button(T("spots.delete"), role: .destructive) { delete(spot) }
            } message: { _ in Text(T("spots.delete.message")) }
            .navigationDestination(item: $openSpot) { spot in
                SpotDetailView(spot: spot, letterFor: $letterFor, onRecheck: { onRecheck(spot) }, onRate: { onRate(spot, $0) })
            }
        }
    }

    private func section(_ spot: Spot) -> some View {
        let growing = spot.trend == .growing
        return VStack(alignment: .leading, spacing: 12) {
            Button { openSpot = spot } label: {
                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(spot.title).font(Style.heading(17)).foregroundStyle(Style.ink)
                            .fixedSize(horizontal: false, vertical: true)
                        Text(spot.trendLine).font(Style.text(15, relativeTo: .subheadline, bold: growing))
                            .foregroundStyle(growing ? Style.warn : Style.mute)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .multilineTextAlignment(.leading)
                    Spacer(minLength: 0)
                    Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(Style.mute).accessibilityHidden(true)
                }
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .contextMenu { deleteButton(spot) }
            if !spot.checks.isEmpty {
                KringelStrip(checks: spot.timeline, maxHeight: 150) { _ in openSpot = spot }
                    // Für VoiceOver sagt die Zeile darüber schon alles; die einzelnen Fotos stehen auf der Seite der Stelle.
                    .accessibilityHidden(true)
            }
        }
    }

    private func deleteButton(_ spot: Spot) -> some View {
        Button(T("spots.delete"), role: .destructive) { toDelete = spot }
    }

    /// Noch keine Stelle: ein Beispiel zeigt, was hier entsteht.
    private var empty: some View {
        VStack(alignment: .leading, spacing: 0) {
            ExampleStrip().padding(.top, 24)
            Text(T("spots.empty.title")).font(Style.heading(22, relativeTo: .title2)).foregroundStyle(Style.ink)
                .fixedSize(horizontal: false, vertical: true).padding(.top, 26)
            Text(T("spots.empty.body")).font(Style.text(17)).foregroundStyle(Style.mute)
                .fixedSize(horizontal: false, vertical: true).padding(.top, 4)
            Button(T("scan.button"), action: onScan).buttonStyle(.chalkPrimary).padding(.top, 22)
        }
    }

    private func delete(_ spot: Spot) {
        reminders.cancel(spot: spot.id)
        if openSpot?.id == spot.id { openSpot = nil }
        context.delete(spot)
        try? context.save()
    }
}

/// Leerer Verlauf: derselbe Fleck dreimal, deutlich als Beispiel beschriftet.
struct ExampleStrip: View {
    var body: some View {
        let scale = KringelCutout.scale(for: DemoOutline.corner, maxWidth: 150, maxHeight: 128)
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .bottom, spacing: 16) {
                ForEach(Array(DemoOutline.corner.enumerated()), id: \.offset) { index, outline in
                    KringelCutout(image: DemoPhoto.image("murento-ecke-\(index + 1)"), outline: outline, scale: scale)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .overlay(alignment: .bottom) { Hairline() }
            Text(T("example.label")).font(Style.text(15, relativeTo: .subheadline)).foregroundStyle(Style.mute)
        }
        .accessibilityElement(children: .combine)
    }
}

/// Bitte um den fehlenden Umriss, solange auf einem der Fotos keiner ist: Erst mit zwei Umrissen lassen sich Flächen vergleichen.
struct OutlineRequest: View {
    let checks: [SpotCheck]
    let onDraw: (SpotCheck) -> Void

    private var missing: SpotCheck? { checks.first { $0.outline == nil && $0.photo != nil } }

    var body: some View {
        if let missing {
            Button { onDraw(missing) } label: { TextLink(text: T("outline.missing", missing.date.dayAndMonth)) }
                .buttonStyle(.plain)
        }
    }
}

/// Umriss auf einem gespeicherten Foto ziehen oder ändern.
struct DrawOnCheck: View {
    @Environment(\.modelContext) private var context
    let check: SpotCheck

    var body: some View {
        if let image = check.photo.flatMap(UIImage.init(data:)) {
            OutlineSheet(image: image, current: check.outline) { outline in
                check.outline = outline
                try? context.save()
            }
        }
    }
}
