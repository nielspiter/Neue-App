import SwiftUI
import SwiftData
import PhotoCore

/// „Produkte“: alles Geprüfte in vier Gruppen. Enthält liegt auf der Fläche, Spuren zwischen den Krümeln, der Rest auf Weiß.
struct ShelfView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.colorScheme) private var scheme
    @Query(sort: \Check.date, order: .reverse) private var checks: [Check]
    private let household = HouseholdState()
    let onScan: () -> Void
    let onOpen: (Check) -> Void

    /// Ab so vielen Einträgen zeigt eine Gruppe erst drei und „Alle 12 zeigen“.
    private static let foldAt = 4

    @State private var choosing = false
    @State private var isSearching = false
    @State private var search = ""
    @State private var savedOnly = false
    @State private var expanded: Set<ShelfGroup> = []
    @FocusState private var searchFocused: Bool

    var body: some View {
        let sections = ShelfSection.build(checks, profile: household.profile, personID: household.person.id,
                                          search: isSearching ? search : "", savedOnly: savedOnly)
        let contains = sections.first { $0.group == .contains }
        let others = sections.filter { $0.group != .contains }
        let onBerry = contains != nil
        NavigationStack {
            Group {
                if checks.isEmpty {
                    empty
                } else {
                    Page {
                        if let contains {
                            VStack(alignment: .leading, spacing: 0) {
                                searchField(onBerry: true)
                                Lead(contains.group.title).padding(.bottom, 4)
                                ForEach(visible(contains)) { item in row(item, onBerry: true) }
                                foldButton(contains)
                            }
                            .padding(.horizontal, sideMargin)
                            .padding(.top, 8)
                            .padding(.bottom, 16)
                            .berryPlane()
                        } else {
                            searchField(onBerry: false).padding(.horizontal, sideMargin).padding(.top, 8)
                        }
                        if sections.isEmpty {
                            Text(T("shelf.noMatch")).font(.body).foregroundStyle(Palette.soft).padding(sideMargin)
                        }
                        ForEach(Array(others.enumerated()), id: \.element.id) { index, section in
                            whiteSection(section, followsPlane: onBerry && index == 0, isFirst: index == 0)
                        }
                        if onBerry && others.isEmpty { CrumbleEdge(recipe: .short(seed: 5)) }
                    }
                }
            }
            .pageBar(onBerry: onBerry)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) { PersonMenu(household: household, onBerry: onBerry) }.withoutCapsule()
                if !checks.isEmpty {
                    ToolbarItem(placement: .topBarTrailing) { searchButton(onBerry: onBerry) }
                    ToolbarItem(placement: .topBarTrailing) { savedButton(onBerry: onBerry) }
                }
            }
        }
        .sheet(isPresented: $choosing) { PersonEditorSheet(personID: household.person.id) }
    }

    private var empty: some View {
        Page {
            VStack(alignment: .leading, spacing: 8) {
                Big(T("shelf.empty.title"), 34).accessibilityAddTraits(.isHeader)
                Text(household.profile.isEmpty ? T("shelf.empty.choose") : T("shelf.empty.body")).font(.body).foregroundStyle(Palette.soft).fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, sideMargin)
            .padding(.top, 8)
        } actions: {
            if household.profile.isEmpty {
                Button(T("home.choose")) { choosing = true }.buttonStyle(.ink)
            } else {
                Button(action: onScan) { Label(T("home.first"), systemImage: "camera") }.buttonStyle(.ink)
            }
        }
    }

    // MARK: Suche und Merkliste

    private func searchButton(onBerry: Bool) -> some View {
        Button {
            isSearching.toggle()
            if !isSearching { search = "" }
            searchFocused = isSearching
        } label: {
            Image(systemName: isSearching ? "xmark" : "magnifyingglass").foregroundStyle(onBerry ? Color.white : Palette.ink)
        }
        .accessibilityLabel(isSearching ? T("shelf.search.end") : T("shelf.search"))
    }

    private func savedButton(onBerry: Bool) -> some View {
        Button {
            Haptics.tick()
            savedOnly.toggle()
        } label: {
            Image(systemName: savedOnly ? "star.fill" : "star").foregroundStyle(onBerry ? Color.white : Palette.ink)
        }
        .accessibilityLabel(T("shelf.savedOnly"))
        .accessibilityAddTraits(savedOnly ? .isSelected : [])
    }

    @ViewBuilder
    private func searchField(onBerry: Bool) -> some View {
        if isSearching {
            TextField(T("shelf.search"), text: $search)
                .focused($searchFocused)
                .submitLabel(.search)
                .autocorrectionDisabled()
                .font(.body)
                .foregroundStyle(onBerry ? Palette.fixedInk : Palette.ink)
                .padding(.horizontal, 16)
                .frame(minHeight: 48)
                .background(onBerry ? Color.white : Palette.quiet, in: Capsule())
                .environment(\.colorScheme, onBerry ? .light : scheme)
                .padding(.bottom, 20)
        }
        if savedOnly {
            Text(T("shelf.savedOnly.on")).font(.subheadline).fixedSize(horizontal: false, vertical: true).padding(.bottom, 12)
        }
    }

    // MARK: Gruppen

    private func visible(_ section: ShelfSection) -> [ShelfItem] {
        let showsAll = section.items.count < Self.foldAt || expanded.contains(section.group) || isSearching || savedOnly
        return showsAll ? section.items : Array(section.items.prefix(Self.foldAt - 1))
    }

    @ViewBuilder
    private func foldButton(_ section: ShelfSection) -> some View {
        if visible(section).count < section.items.count {
            Button(T("shelf.showAll", section.items.count)) { expanded.insert(section.group) }.buttonStyle(.textLink)
        }
    }

    @ViewBuilder
    private func whiteSection(_ section: ShelfSection, followsPlane: Bool, isFirst: Bool) -> some View {
        let content = VStack(alignment: .leading, spacing: 0) {
            if !isFirst { HairLine().padding(.bottom, 14) }
            Lead(section.group.title).keepsCrumbsAway()
            ForEach(visible(section)) { item in row(item, onBerry: false).keepsCrumbsAway() }
            foldButton(section)
        }
        .padding(.horizontal, sideMargin)
        .padding(.bottom, 14)

        if followsPlane && section.group == .traces {
            content.padding(.top, 76).crumbsBehind(.long(130, seed: 9))
        } else if followsPlane {
            CrumbleEdge(recipe: .short(seed: 5))
            content.padding(.top, 8)
        } else {
            content.padding(.top, isFirst ? 16 : 0)
        }
    }

    // MARK: Zeile

    private func row(_ item: ShelfItem, onBerry: Bool) -> some View {
        let check = item.check
        return ViewThatFits(in: .horizontal) {
            HStack(spacing: 12) {
                openButton(item, onBerry: onBerry)
                if item.isDue { recheckPill(onBerry: onBerry) }
            }
            VStack(alignment: .leading, spacing: 6) {
                openButton(item, onBerry: onBerry)
                if item.isDue { recheckPill(onBerry: onBerry) }
            }
        }
        .padding(.vertical, 8)
        .contextMenu {
            Button(role: .destructive) { delete(check) } label: { Label(T("common.delete"), systemImage: "trash") }
        }
    }

    private func openButton(_ item: ShelfItem, onBerry: Bool) -> some View {
        Button { onOpen(item.check) } label: {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    if onBerry {
                        Big(item.check.displayName, 28)
                    } else {
                        Text(item.check.displayName).font(.title3.weight(.semibold))
                    }
                    Text(T("shelf.line", item.age(), item.summary))
                        .font(.subheadline)
                        .foregroundStyle(onBerry ? Color.white : Palette.soft)
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                if item.check.isFavorite(for: household.person.id) {
                    Image(systemName: "star.fill").font(.subheadline).accessibilityLabel(T("shelf.saved"))
                }
                if !item.isDue { Chevron() }
            }
            .foregroundStyle(onBerry ? Color.white : Palette.ink)
            .frame(minHeight: 48)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func recheckPill(onBerry: Bool) -> some View {
        Button(action: onScan) { Label(T("shelf.recheck.short"), systemImage: "camera").lineLimit(1).fixedSize() }
            .buttonStyle(PillButtonStyle(onBerry: onBerry))
    }

    private func delete(_ check: Check) {
        context.delete(check)
        try? context.save()
    }
}

/// Export als Text: alle Prüfungen mit Urteil für die gewählte Person, gelesene Zutaten und Spuren-Satz.
/// Frei, ohne Abo (Daten nie eingesperrt).
enum ShelfExport {
    static func text(_ checks: [Check], person: Person, now: Date = .now) -> String {
        var lines = [T("shelf.export.header", person.name, now.formatted(date: .abbreviated, time: .omitted)), ""]
        for check in checks {
            guard let item = ShelfItem(check, profile: person.profile), item.analysis.isUsable else { continue }
            let hits = item.verdict.hits.map { "\($0.title) (\($0.status.title))" }.joined(separator: ", ")
            let verdict = ShelfGroup.of(item).title
            lines.append("• \(check.displayName) (\(check.date.formatted(date: .abbreviated, time: .omitted)))")
            lines.append("  " + verdict + (hits.isEmpty ? "" : ": " + hits))
            let analysis = item.analysis
            if !analysis.ingredients.isEmpty {
                lines.append("  " + T("list.title") + ": " + analysis.ingredients.map(\.text).joined(separator: ", "))
            }
            let traces = analysis.tracesOriginal.isEmpty ? analysis.tracesStatement : analysis.tracesOriginal
            if !traces.isEmpty { lines.append("  " + traces) }
        }
        lines.append("")
        lines.append(T("shelf.export.footer"))
        return lines.joined(separator: "\n")
    }
}
