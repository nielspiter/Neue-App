import SwiftUI
import SwiftData
import PhotoCore

/// Regal: alle geprüften Produkte, oben die offenen Fragen an Hersteller, dann nach Stufe sortiert.
struct ShelfView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Query(sort: \Check.date, order: .reverse) private var checks: [Check]
    let onScan: () -> Void
    @State private var onlyShelf = false
    @State private var search = ""

    @AppStorage(DietProfile.dietsKey) private var dietsRaw = ""
    @AppStorage(DietProfile.strictKey) private var strictRaw = ""
    private var profile: DietProfile { DietProfile.from(dietsRaw: dietsRaw, strictRaw: strictRaw) }

    private var visible: [Check] {
        let base = onlyShelf ? checks.filter(\.onShelf) : checks
        let query = Lexicon.fold(search.trimmingCharacters(in: .whitespaces))
        guard !query.isEmpty else { return base }
        return base.filter { Lexicon.fold($0.displayName + " " + $0.brand).contains(query) }
    }

    private func status(_ check: Check) -> CheckStatus { Rules.status(check, profile: profile) }

    var body: some View {
        NavigationStack {
            Group {
                if checks.isEmpty {
                    EmptyStateView(systemImage: "square.grid.3x2", title: T("shelf.empty.title"),
                                   message: T("shelf.empty.body"), actionTitle: T("scan.button"), action: onScan)
                } else {
                    list
                }
            }
            .screenBackground()
            .contentMargins(.bottom, 96, for: .scrollContent)
            .navigationTitle(T("tab.shelf"))
            .searchable(text: $search, prompt: T("shelf.search"))
            .toolbar {
                if !checks.isEmpty {
                    ToolbarItem(placement: .primaryAction) {
                        // A17: Daten nie einsperren. Export als Text, auch ohne Abo.
                        ShareLink(item: ShelfExport.text(checks, profile: profile), subject: Text(T("shelf.export.subject"))) {
                            Label(T("shelf.export"), systemImage: "square.and.arrow.up")
                        }
                    }
                }
            }
        }
    }

    private var list: some View {
        let open = visible.filter { $0.askedMakerAt != nil && !$0.makerAnswered }
        let rest = visible.filter { !($0.askedMakerAt != nil && !$0.makerAnswered) }
        let grouped = Dictionary(grouping: rest, by: { status($0) })
        return List {
            Section {
                Toggle(T("shelf.only"), isOn: $onlyShelf)
                HStack(spacing: 12) {
                    StatTile(value: "\(checks.count)", label: T("shelf.stat.checked"))
                    StatTile(value: "\(checks.filter(\.onShelf).count)", label: T("shelf.stat.kept"))
                    StatTile(value: "\(checks.filter(\.makerAnswered).count)", label: T("shelf.stat.answers"))
                }
                .listRowBackground(Color.clear)
                .listRowInsets(EdgeInsets(top: 4, leading: 0, bottom: 4, trailing: 0))
            }
            if !open.isEmpty {
                Section(T("shelf.section.asked")) { rows(open) }
            }
            ForEach(CheckStatus.allCases, id: \.self) { s in
                if let items = grouped[s], !items.isEmpty {
                    Section(T("shelf.section.\(s.key)")) { rows(items) }
                }
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
    }

    @ViewBuilder private func rows(_ items: [Check]) -> some View {
        ForEach(items) { check in
            NavigationLink { CheckDetailView(check: check) } label: {
                ShelfRow(check: check, status: status(check))
            }
            .swipeActions {
                Button(role: .destructive) {
                    context.delete(check)
                    try? context.save()
                } label: { Label(T("shelf.delete"), systemImage: "trash") }
                Button {
                    check.onShelf.toggle()
                    try? context.save()
                } label: { Label(check.onShelf ? T("shelf.unkeep") : T("shelf.keep"), systemImage: "bookmark") }
                .tint(theme.accentSecondary)
            }
        }
    }
}

struct ShelfRow: View {
    @Environment(\.theme) private var theme
    let check: Check
    let status: CheckStatus

    var body: some View {
        HStack(spacing: 12) {
            ProductThumb(data: check.photo, status: status, size: 56)
            VStack(alignment: .leading, spacing: 3) {
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text(check.displayName).font(theme.font(.subheadline, weight: .semibold))
                        .lineLimit(2).fixedSize(horizontal: false, vertical: true)
                    if check.onShelf { Image(systemName: "bookmark.fill").font(.caption2).foregroundStyle(theme.accentSecondary) }
                }
                Text(subtitle).font(theme.font(.caption)).foregroundStyle(.secondary).lineLimit(1)
                StatusMark(status: status)
            }
            Spacer(minLength: 0)
        }
        .accessibilityElement(children: .combine)
    }

    private var subtitle: String {
        let date = check.date.formatted(.dateTime.day().month().year())
        if check.makerAnswered { return "\(date) · \(T("shelf.answered"))" }
        if let asked = check.askedMakerAt {
            return "\(date) · \(T("shelf.asked.since", asked.formatted(.dateTime.day().month())))"
        }
        return date
    }
}

/// Regal als Liste zum Teilen (Notizen, Mail, Drucken). Reine Rechenlogik, getestet.
enum ShelfExport {
    /// Ein einzelnes Ergebnis als Text (für Familie, Hersteller-Hotline, Einkaufszettel).
    static func single(_ check: Check, profile: DietProfile) -> String {
        guard let reading = check.reading else { return check.displayName }
        let results = Rules.results(for: reading, overrides: check.overrides, profile: profile)
        var lines = [check.displayName, ""]
        for diet in profile.diets {
            let product = Rules.product(diet, results: results, reading: reading)
            lines.append("\(diet.title): \(product.headline)")
            for note in product.notes { lines.append("   \(note)") }
        }
        let flagged = results.filter { $0.worst != .fits }.sorted { $0.worst > $1.worst }
        if !flagged.isEmpty {
            lines.append("")
            for item in flagged { lines.append("• \(item.displayName) (\(item.worst.word))") }
        }
        lines += ["", T("shelf.export.foot")]
        return lines.joined(separator: "\n")
    }

    static func text(_ checks: [Check], profile: DietProfile) -> String {
        var lines = [T("shelf.export.head", profile.summary), ""]
        for check in checks {
            guard let reading = check.reading else { continue }
            let status = Rules.status(reading, overrides: check.overrides, profile: profile)
            let date = check.date.formatted(.dateTime.day().month().year())
            var line = "\(check.onShelf ? "★ " : "")\(check.displayName) · \(status.word) · \(date)"
            let results = Rules.results(for: reading, overrides: check.overrides, profile: profile)
            let open = results.filter { $0.worst != .fits }.map(\.displayName)
            if !open.isEmpty { line += "\n   " + open.joined(separator: ", ") }
            // Nr. 37: Gründe auf Produktebene (Liste unvollständig, Tabelle abgelaufen) gehen nicht verloren.
            var notes: [String] = []
            for diet in profile.diets {
                for note in Rules.product(diet, results: results, reading: reading).notes where !notes.contains(note) {
                    notes.append(note)
                }
            }
            if !notes.isEmpty { line += "\n   " + notes.joined(separator: " ") }
            lines.append(line)
        }
        lines += ["", T("shelf.export.foot")]
        return lines.joined(separator: "\n")
    }
}
