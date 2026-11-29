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
    @State private var showList = false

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
            .contentMargins(.bottom, 24, for: .scrollContent)
            .navigationTitle(T("tab.shelf"))
            .searchable(text: $search, prompt: T("shelf.search"))
            .sheet(isPresented: $showList) { ShoppingListView() }
            .toolbar {
                // Statt schwebendem Knopf: Kamera oben, damit nichts die Liste verdeckt.
                ToolbarItem(placement: .topBarLeading) {
                    Button(action: onScan) { Label(T("scan.button"), systemImage: "camera") }
                }
                if !checks.isEmpty {
                    ToolbarItem(placement: .primaryAction) {
                        Button { showList = true } label: {
                            Label(T("list.title"), systemImage: checks.contains(where: \.onList) ? "cart.fill" : "cart")
                        }
                    }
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
            .swipeActions(edge: .leading) {
                Button {
                    check.onList.toggle()
                    check.listDone = false
                    if check.onList { check.onShelf = true }
                    try? context.save()
                } label: { Label(check.onList ? T("list.remove") : T("list.add"), systemImage: "cart.badge.plus") }
                .tint(theme.accent)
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
                    if check.onList { Image(systemName: "cart.fill").font(.caption2).foregroundStyle(theme.accent) }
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
            for item in flagged { lines.append("• \(item.listLabel)") }
        }
        lines += ["", T("shelf.export.foot")]
        return lines.joined(separator: "\n")
    }

    /// Einkaufsliste als Text: nur Name, Marke und Zustand, damit niemand im Laden eine falsche Sicherheit liest (Nr. 37).
    static func shoppingList(_ checks: [Check], profile: DietProfile) -> String {
        var lines = [T("list.export.head"), ""]
        for check in checks where check.onList {
            let status = Rules.status(check, profile: profile)
            let brand = check.brand.isEmpty ? "" : " (\(check.brand))"
            lines.append("\(check.listDone ? "☑" : "☐") \(check.displayName)\(brand) · \(status.word)")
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
            let open = results.filter { $0.worst != .fits }.map(\.listLabel)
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

/// Einkaufsliste aus gemerkten Produkten: abhaken im Laden, teilen mit der Familie. Zustand je Produkt wie im Regal (Nr. 37).
struct ShoppingListView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query(filter: #Predicate<Check> { $0.onList }, sort: \Check.productName) private var items: [Check]
    @Query(filter: #Predicate<Check> { $0.onShelf && !$0.onList }, sort: \Check.productName) private var kept: [Check]

    @AppStorage(DietProfile.dietsKey) private var dietsRaw = ""
    @AppStorage(DietProfile.strictKey) private var strictRaw = ""
    private var profile: DietProfile { DietProfile.from(dietsRaw: dietsRaw, strictRaw: strictRaw) }

    var body: some View {
        NavigationStack {
            List {
                if items.isEmpty {
                    Text(T("list.empty")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                } else {
                    Section {
                        ForEach(items.sorted { !$0.listDone && $1.listDone }) { check in
                            Button {
                                check.listDone.toggle()
                                try? context.save()
                            } label: {
                                HStack(spacing: 12) {
                                    Image(systemName: check.listDone ? "checkmark.circle.fill" : "circle")
                                        .font(.title3).foregroundStyle(check.listDone ? Verdict.fits.color : .secondary)
                                    ProductThumb(data: check.photo, status: Rules.status(check, profile: profile), size: 40)
                                    VStack(alignment: .leading, spacing: 3) {
                                        Text(check.displayName).font(theme.font(.subheadline, weight: .semibold))
                                            .strikethrough(check.listDone).lineLimit(2)
                                        StatusMark(status: Rules.status(check, profile: profile))
                                    }
                                    Spacer(minLength: 0)
                                }
                            }
                            .buttonStyle(.plain)
                            .swipeActions {
                                Button(role: .destructive) {
                                    check.onList = false
                                    check.listDone = false
                                    try? context.save()
                                } label: { Label(T("list.remove"), systemImage: "cart.badge.minus") }
                            }
                        }
                    } footer: {
                        Text(T("list.footer"))
                    }
                    if items.contains(where: \.listDone) {
                        Button(T("list.clearDone")) {
                            for check in items where check.listDone { check.onList = false; check.listDone = false }
                            try? context.save()
                        }
                    }
                }
                if !kept.isEmpty {
                    Section(T("list.fromShelf")) {
                        ForEach(kept) { check in
                            Button {
                                check.onList = true
                                try? context.save()
                            } label: {
                                Label(check.displayName, systemImage: "plus.circle")
                            }
                        }
                    }
                }
            }
            .listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
            .screenBackground()
            .navigationTitle(T("list.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.close")) { dismiss() } }
                if !items.isEmpty {
                    ToolbarItem(placement: .primaryAction) {
                        ShareLink(item: ShelfExport.shoppingList(items, profile: profile), subject: Text(T("list.title"))) {
                            Label(T("list.share"), systemImage: "square.and.arrow.up")
                        }
                    }
                }
            }
        }
    }
}
