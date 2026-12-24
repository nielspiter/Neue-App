import SwiftUI
import SwiftData
import PhotoCore

/// Verlauf: Stelle wählen, darunter ein großes Foto mit zwei Umrissen (damals gestrichelt, heute durchgezogen), das Urteil in
/// Worten mit seiner Grundlage, Kontrollfoto und PDF. Danach die anderen Stellen kurz.
struct SpotsView: View {
    @Environment(\.modelContext) private var context
    @Environment(ReminderCenter.self) private var reminders
    @Query(sort: \Spot.createdAt, order: .reverse) private var spots: [Spot]
    @Binding var openSpot: Spot?
    let onScan: () -> Void
    let onRecheck: (Spot) -> Void
    @State private var start: String?
    @State private var selectedID: UUID?
    @State private var toDelete: Spot?
    @State private var drawOn: SpotCheck?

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
                    PageTitle(text: T("tab.spots")).padding(.top, 8)
                    if spots.isEmpty {
                        empty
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
            .statusBarShield()
            .wandBackground()
            .toolbar(.hidden, for: .navigationBar)
            .confirmationDialog(T("spots.delete.title"), isPresented: Binding(get: { toDelete != nil }, set: { if !$0 { toDelete = nil } }),
                                titleVisibility: .visible, presenting: toDelete) { spot in
                Button(T("spots.delete"), role: .destructive) { delete(spot) }
            } message: { _ in Text(T("spots.delete.message")) }
            .fullScreenCover(item: $drawOn) { check in DrawOnCheck(check: check) }
            .navigationDestination(item: $openSpot) { spot in
                SpotDetailView(spot: spot, onRecheck: { onRecheck(spot) }, start: start)
            }
            .onChange(of: openSpot) { _, spot in
                if let spot { selectedID = spot.id } else { start = nil }
            }
        }
    }

    /// Noch keine Stelle: ein Beispielfoto zeigt, was hier entsteht.
    private var empty: some View {
        VStack(alignment: .leading, spacing: 14) {
            if let image = DemoPhoto.data(["welcome-kringel"]).flatMap(UIImage.init(data:)) {
                Color.clear.frame(height: 260)
                    .overlay { Image(uiImage: image).resizable().scaledToFill() }
                    .clipShape(RoundedRectangle(cornerRadius: Style.corner, style: .continuous))
                    .accessibilityHidden(true)
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(T("spots.empty.title")).font(Style.heading(20, relativeTo: .title3)).foregroundStyle(Style.ink)
                Text(T("spots.empty.body")).font(Style.text(17)).foregroundStyle(Style.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Button(T("scan.button"), action: onScan).buttonStyle(.chalkPrimary)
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
                Image(systemName: "chevron.down").font(.system(size: 13, weight: .semibold)).foregroundStyle(Style.mute)
                    .accessibilityHidden(true)
            }
            .frame(minHeight: 24)
            .softCard(padding: 14)
            .contentShape(Rectangle())
        }
        .accessibilityLabel(T("spots.pick.a11y", spot.title))
    }

    // MARK: Früher und heute

    @ViewBuilder private func comparison(_ spot: Spot) -> some View {
        let timeline = spot.timeline
        if let after = timeline.last {
            if timeline.count >= 2 {
                let before = timeline[timeline.count - 2]
                CompareCard(before: ComparePhoto(check: before), after: ComparePhoto(check: after)).id(after.id)
                OutlineRequest(checks: [before, after]) { drawOn = $0 }
            } else {
                KringelPhoto(image: after.photo.flatMap(UIImage.init(data:)), outline: after.outline, kind: spot.kind)
                    .frame(height: 340)
                    .clipShape(RoundedRectangle(cornerRadius: Style.corner, style: .continuous))
                VStack(alignment: .leading, spacing: 4) {
                    Text(T("spots.trend.single")).font(Style.heading(20, relativeTo: .title3)).foregroundStyle(Style.ink)
                    Text(T("spots.single.note")).font(Style.text(14, relativeTo: .footnote)).foregroundStyle(Style.mute)
                        .fixedSize(horizontal: false, vertical: true)
                }
                OutlineRequest(checks: [after]) { drawOn = $0 }
            }
        }
    }

    // MARK: Knöpfe

    @ViewBuilder private func actions(_ spot: Spot) -> some View {
        Button(T("spots.recheck")) { onRecheck(spot) }
            .buttonStyle(.chalkPrimary)
            .padding(.top, 4)
        VStack(spacing: 0) {
            Button { start = nil; openSpot = spot } label: { LinkRow(title: T("spots.details")) }
            Button { start = "pdf"; openSpot = spot } label: { LinkRow(title: T("spots.pdf.short"), last: true) }
        }
        .buttonStyle(.plain)
        .padding(.horizontal, 16)
        .softCard(padding: 0)
    }

    // MARK: Andere Stellen

    @ViewBuilder private func others(except spot: Spot) -> some View {
        let otherOpen = open.filter { $0.id != spot.id }
        let otherResolved = resolved.filter { $0.id != spot.id }
        if !otherOpen.isEmpty {
            SmallHeading(text: T("spots.others")).padding(.top, 8)
            VStack(spacing: 0) { ForEach(otherOpen) { shortRow($0) } }.padding(.horizontal, 16).softCard(padding: 0)
        }
        if !otherResolved.isEmpty {
            SmallHeading(text: T("spots.resolved")).padding(.top, 8)
            VStack(spacing: 0) { ForEach(otherResolved) { shortRow($0) } }.padding(.horizontal, 16).softCard(padding: 0)
        }
    }

    /// Antippen wählt die Stelle oben.
    private func shortRow(_ spot: Spot) -> some View {
        Button { selectedID = spot.id } label: { SpotRow(spot: spot) }
            .buttonStyle(.plain)
            .contextMenu { Button(T("spots.delete"), role: .destructive) { toDelete = spot } }
    }

    private func delete(_ spot: Spot) {
        reminders.cancel(spot: spot.id)
        if selectedID == spot.id { selectedID = nil }
        context.delete(spot)
        try? context.save()
    }
}

/// Bitte um den fehlenden Umriss, solange auf einem der Fotos keiner ist: Erst mit zwei Umrissen lassen sich Flächen vergleichen.
struct OutlineRequest: View {
    let checks: [SpotCheck]
    let onDraw: (SpotCheck) -> Void

    private var missing: SpotCheck? { checks.first { $0.outline == nil && $0.photo != nil } }

    var body: some View {
        if let missing {
            Button { onDraw(missing) } label: {
                Text(T("outline.missing", missing.date.dayAndMonth))
                    .multilineTextAlignment(.leading)
                    .font(Style.text(15, relativeTo: .subheadline, bold: true)).foregroundStyle(Style.accentText)
                    .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            }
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
