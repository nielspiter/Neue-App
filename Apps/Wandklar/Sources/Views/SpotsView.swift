import SwiftUI
import SwiftData
import PhotoCore

/// Verlauf, Grundstil Kreidekreis, Entwurf „Früher und heute + Stellenwahl (Runde 2)“: oben die Stelle wählen, darunter
/// das vorige und das neueste Foto nebeneinander, das Urteil in Worten („wirkt größer“) statt Zentimeter, dann die
/// anderen Stellen kurz. Kontrollfoto und PDF für den Vermieter direkt darunter; Einzelheiten in der Stelle.
struct SpotsView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \Spot.createdAt, order: .reverse) private var spots: [Spot]
    @Binding var openSpot: Spot?
    let onScan: () -> Void
    let onRecheck: (Spot) -> Void
    @State private var start: String?
    @State private var selectedID: UUID?

    private var open: [Spot] { spots.filter { !$0.isResolved } }
    private var resolved: [Spot] { spots.filter(\.isResolved) }

    /// Ohne Wahl: die offene (sonst irgendeine) Stelle mit dem jüngsten Foto, bevorzugt mit mindestens zwei Fotos.
    private var defaultSpot: Spot? {
        let pool = open.isEmpty ? spots : open
        let compared = pool.filter { $0.checks.count >= 2 }
        return (compared.isEmpty ? pool : compared).max { ($0.latest?.date ?? .distantPast) < ($1.latest?.date ?? .distantPast) }
    }

    private var selected: Spot? {
        spots.first { $0.id == selectedID } ?? defaultSpot
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    MonoLabel(text: T("tab.spots"))
                    if spots.isEmpty {
                        EmptyStateView(systemImage: "square.grid.2x2", title: T("spots.empty.title"), message: T("spots.empty.body"),
                                       actionTitle: T("scan.button"), action: onScan)
                            .padding(.top, 40)
                    } else if let spot = selected {
                        picker(spot)
                        comparison(spot)
                        actions(spot)
                        others(except: spot)
                    }
                }
                .padding(.horizontal, Style.gutter)
                .padding(.top, 6)
                .padding(.bottom, 24)
            }
            .wandBackground()
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(item: $openSpot) { spot in
                SpotDetailView(spot: spot, onRecheck: { onRecheck(spot) }, start: start)
            }
            .onChange(of: openSpot) { _, spot in
                if let spot { selectedID = spot.id } else { start = nil }
            }
        }
    }

    // MARK: Stellenwahl

    private func picker(_ spot: Spot) -> some View {
        Menu {
            ForEach(spots) { item in
                Button { selectedID = item.id } label: {
                    if item.id == spot.id {
                        Label(item.title, systemImage: "checkmark")
                    } else {
                        Text(item.isResolved ? T("spots.pick.resolved", item.title) : item.title)
                    }
                }
            }
        } label: {
            HStack(spacing: 10) {
                Text(spot.title)
                    .font(Style.heading(17)).foregroundStyle(Style.ink)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                Image(systemName: "chevron.down").font(.system(size: 13, weight: .bold)).foregroundStyle(Style.ink)
                    .accessibilityHidden(true)
            }
            .padding(12)
            .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
            .overlay(RoundedRectangle(cornerRadius: Style.corner).strokeBorder(Style.ink, lineWidth: Style.stroke))
            .contentShape(Rectangle())
        }
        .accessibilityLabel(T("spots.pick.a11y", spot.title))
    }

    // MARK: Früher und heute

    @ViewBuilder private func comparison(_ spot: Spot) -> some View {
        let timeline = spot.timeline
        if let after = timeline.last {
            let before = timeline.count >= 2 ? timeline[timeline.count - 2] : nil
            Button { start = before == nil ? nil : "compare"; openSpot = spot } label: {
                HStack(alignment: .top, spacing: 12) {
                    if let before { tile(before) }
                    tile(after)
                }
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("spots.compare"))
            verdict(spot: spot, before: before, after: after)
        }
    }

    private func tile(_ check: SpotCheck) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Rectangle()
                .fill(Style.line.opacity(0.6))
                .frame(maxWidth: .infinity)
                .frame(height: 230)
                .overlay {
                    if let data = check.photo, let image = UIImage(data: data) {
                        Image(uiImage: image).resizable().scaledToFill()
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: Style.corner))
                .accessibilityHidden(true)
            Text(caption(check.date))
                .font(Style.text(14, relativeTo: .footnote, bold: true)).foregroundStyle(Style.ink)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func caption(_ date: Date) -> String {
        Calendar.current.isDateInToday(date) ? T("spots.today") : longDate(date)
    }

    private func longDate(_ date: Date) -> String {
        date.formatted(.dateTime.day().month(.wide).locale(AppLanguage.locale))
    }

    /// Urteil in Worten: Zwei Schätzungen aus Fotos zählen nur, wenn sich die Größenklasse ändert (`Growth.trend`).
    @ViewBuilder private func verdict(spot: Spot, before: SpotCheck?, after: SpotCheck) -> some View {
        let trend = spot.trend
        let level = spot.latestAnalysis.map { Rules.urgency($0, sensitive: AppRecipe.isSensitive) }
        VStack(alignment: .leading, spacing: 4) {
            Text(verdictText(trend: trend, before: before))
                .font(Style.heading(20, relativeTo: .title3))
                .foregroundStyle(verdictTint(trend: trend, level: level))
                .fixedSize(horizontal: false, vertical: true)
            Text(noteText(trend: trend, before: before, after: after))
                .font(Style.text(14, relativeTo: .footnote)).foregroundStyle(Style.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.top, 4)
        .accessibilityElement(children: .combine)
    }

    private func verdictText(trend: Growth.Trend, before: SpotCheck?) -> String {
        guard let before else { return T("spots.trend.single") }
        let date = longDate(before.date)
        switch trend {
        case .growing: return T("spots.trend.growing", date)
        case .shrinking: return T("spots.trend.shrinking", date)
        case .stable: return T("spots.trend.stable", date)
        case .gone: return T("spots.trend.gone", date)
        case .notComparable, .unknown: return trend.title
        }
    }

    private func verdictTint(trend: Growth.Trend, level: Urgency?) -> Color {
        switch trend {
        case .growing: return level?.tint ?? Style.warn
        case .shrinking, .gone: return Style.ok
        default: return Style.ink
        }
    }

    private func noteText(trend: Growth.Trend, before: SpotCheck?, after: SpotCheck) -> String {
        guard let before else { return T("spots.single.note") }
        if trend == .notComparable { return T("result.compare.mixed") }
        if before.isMeasured && after.isMeasured {
            return T("spots.measured", before.areaText, after.areaText)
        }
        return T("spots.noScale")
    }

    // MARK: Knöpfe

    @ViewBuilder private func actions(_ spot: Spot) -> some View {
        HStack(spacing: 10) {
            Button(T("spots.recheck")) { onRecheck(spot) }
                .buttonStyle(.chalkOutline)
            Button(T("spots.pdf.short")) { start = "pdf"; openSpot = spot }
                .buttonStyle(.chalkOutline)
        }
        .padding(.top, 4)
        Button { start = nil; openSpot = spot } label: {
            HStack {
                Text(T("spots.details")).font(Style.text(15, relativeTo: .subheadline)).underline()
                Image(systemName: "chevron.right").font(.caption.weight(.bold)).accessibilityHidden(true)
            }
            .foregroundStyle(Style.ink)
            .frame(minHeight: 44, alignment: .leading)
        }
        .buttonStyle(.plain)
    }

    // MARK: Andere Stellen

    @ViewBuilder private func others(except spot: Spot) -> some View {
        let otherOpen = open.filter { $0.id != spot.id }
        let otherResolved = resolved.filter { $0.id != spot.id }
        if !otherOpen.isEmpty {
            MonoLabel(text: T("spots.others")).padding(.top, 8)
            VStack(spacing: 0) { ForEach(otherOpen) { shortRow($0) } }
        }
        if !otherResolved.isEmpty {
            MonoLabel(text: T("spots.resolved")).padding(.top, 8)
            VStack(spacing: 0) { ForEach(otherResolved) { shortRow($0) } }
        }
    }

    /// Kurze Zeile: Raum fett · Stelle, rechts die Entwicklung in Worten. Antippen wählt die Stelle oben.
    private func shortRow(_ spot: Spot) -> some View {
        let level = spot.latestAnalysis.map { Rules.urgency($0, sensitive: AppRecipe.isSensitive) }
        let place = spot.label.isEmpty ? Text(spot.room.title).bold() : Text(spot.room.title).bold() + Text(" · " + spot.label)
        return Button { selectedID = spot.id } label: {
            HStack(alignment: .firstTextBaseline, spacing: 10) {
                place
                    .font(Style.text(16)).foregroundStyle(Style.ink)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 8)
                Text(spot.isResolved ? T("spot.resolved") : spot.trend.word)
                    .font(Style.text(15, relativeTo: .subheadline, bold: true))
                    .foregroundStyle(spot.isResolved ? Style.ok : (spot.trend == .growing ? (level?.tint ?? Style.warn) : Style.mute))
                    .multilineTextAlignment(.trailing)
            }
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .overlay(alignment: .bottom) { Hairline() }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .contextMenu {
            Button(T("spots.delete"), role: .destructive) { delete(spot) }
        }
    }

    private func delete(_ spot: Spot) {
        Reminders.cancel(["wandklar.recheck.\(spot.id.uuidString)"])
        if selectedID == spot.id { selectedID = nil }
        context.delete(spot)
        try? context.save()
    }
}
