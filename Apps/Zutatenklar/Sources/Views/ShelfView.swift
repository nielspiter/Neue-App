import SwiftUI
import SwiftData
import PhotoCore

/// Auswahl im Verlauf: alles, ein Zustand oder nur Gemerktes. Reine Rechenlogik, getestet.
enum ShelfFilter: Hashable {
    case all, kept
    case status(CheckStatus)

    var title: String {
        switch self {
        case .all: return T("lex.filter.all")
        case .kept: return T("shelf.only.short")
        case .status(let status): return status.shortWord
        }
    }

    /// Nur Auswahlen, hinter denen auch etwas steht, mit ihrer Anzahl; Dringendes zuerst.
    static func options(statuses: [CheckStatus], kept: Int) -> [(filter: ShelfFilter, count: Int)] {
        var list: [(filter: ShelfFilter, count: Int)] = [(.all, statuses.count)]
        for status in CheckStatus.allCases.reversed() {
            let count = statuses.filter { $0 == status }.count
            if count > 0 { list.append((.status(status), count)) }
        }
        if kept > 0 { list.append((.kept, kept)) }
        return list
    }

    func includes(status: CheckStatus, kept: Bool) -> Bool {
        switch self {
        case .all: return true
        case .kept: return kept
        case .status(let wanted): return status == wanted
        }
    }
}

/// Verlauf: offene Herstellerfragen zuerst, darunter eine schlichte Auswahlzeile und alle geprüften Produkte.
/// Wischen: merken, löschen, auf die Einkaufsliste.
struct ShelfView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \Check.date, order: .reverse) private var checks: [Check]
    let onScan: () -> Void
    let onRest: (Check) -> Void
    @State private var search = ""
    @State private var showList = false
    @State private var filter = ShelfFilter.all
    @State private var deleting: Check?

    @AppStorage(DietProfile.dietsKey) private var dietsRaw = ""
    @AppStorage(DietProfile.strictKey) private var strictRaw = ""
    private var profile: DietProfile { DietProfile.from(dietsRaw: dietsRaw, strictRaw: strictRaw) }

    private func status(_ check: Check) -> CheckStatus { Rules.status(check, profile: profile) }

    private func visible(_ active: ShelfFilter) -> [Check] {
        let base = active == .all ? checks : checks.filter { active.includes(status: status($0), kept: $0.onShelf) }
        let query = Lexicon.fold(search.trimmingCharacters(in: .whitespaces))
        guard !query.isEmpty else { return base }
        return base.filter { Lexicon.fold($0.displayName).contains(query) }
    }

    var body: some View {
        NavigationStack {
            Group {
                if checks.isEmpty {
                    EmptyStateView(systemImage: "clock.arrow.circlepath", title: T("shelf.empty.title"),
                                   message: T("shelf.empty.body"), actionTitle: T("scan.button"), action: onScan)
                } else {
                    list
                }
            }
            .background(ZKStyle.page.ignoresSafeArea())
            .contentMargins(.bottom, 24, for: .scrollContent)
            .navigationTitle(T("tab.shelf"))
            .searchable(text: $search, prompt: T("shelf.search"))
            .sheet(isPresented: $showList) { ShoppingListView() }
            .confirmationDialog(T("shelf.delete.title", deleting?.shortName ?? ""), isPresented: confirmsDelete, titleVisibility: .visible) {
                Button(T("shelf.delete"), role: .destructive, action: deleteNow)
            } message: {
                Text(T("shelf.delete.d"))
            }
            .toolbar {
                if !checks.isEmpty {
                    ToolbarItem(placement: .primaryAction) {
                        Menu {
                            Button { showList = true } label: {
                                Label(T("list.title"), systemImage: checks.contains(where: \.onList) ? "cart.fill" : "cart")
                            }
                            // A17: Daten nie einsperren. Export als Text, auch ohne Abo.
                            ShareLink(item: ShelfExport.text(checks, profile: profile), subject: Text(T("shelf.export.subject"))) {
                                Label(T("shelf.export"), systemImage: "square.and.arrow.up")
                            }
                        } label: {
                            Label(T("shelf.more"), systemImage: "ellipsis.circle")
                        }
                        .tint(ZKStyle.ink)
                    }
                }
            }
        }
    }

    private var confirmsDelete: Binding<Bool> {
        Binding(get: { deleting != nil }, set: { if !$0 { deleting = nil } })
    }

    private func deleteNow() {
        guard let check = deleting else { return }
        deleting = nil
        AnswerReminder.cancel(for: check)
        context.delete(check)
        try? context.save()
    }

    private var list: some View {
        let open = checks.filter(\.waitsForAnswer)
        let options = ShelfFilter.options(statuses: checks.map { status($0) }, kept: checks.filter(\.onShelf).count)
        // Verschwindet das letzte Produkt einer Auswahl, gilt wieder „Alle“ statt einer leeren Seite.
        let active = options.contains { $0.filter == filter } ? filter : .all
        let items = visible(active)
        return List {
            if !open.isEmpty { waiting(open) }
            filterRow(options, active: active)
                .listRowInsets(EdgeInsets(top: 4, leading: 0, bottom: 4, trailing: 0))
                .listRowSeparator(.hidden)
                .listRowBackground(ZKStyle.page)
            if items.isEmpty {
                Text(T("shelf.nohits")).font(ZKStyle.text(15)).foregroundStyle(ZKStyle.mute)
                    .listRowSeparator(.hidden)
                    .listRowBackground(ZKStyle.page)
            }
            rows(items)
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .environment(\.defaultMinListRowHeight, 1)
    }

    /// „Warten auf Antwort“: Tippen öffnet das Produkt zum Eintragen der Antwort.
    @ViewBuilder private func waiting(_ open: [Check]) -> some View {
        SectionTitle(T("shelf.section.asked"))
            .listRowInsets(EdgeInsets(top: 8, leading: 20, bottom: 0, trailing: 20))
            .listRowSeparator(.hidden)
            .listRowBackground(ZKStyle.page)
        ForEach(open) { check in
            NavigationLink { CheckDetailView(check: check, onRest: onRest) } label: {
                VStack(alignment: .leading, spacing: 3) {
                    Text(check.displayName).font(ZKStyle.text(17, weight: .semibold)).lineLimit(2)
                    let askedAbout = openIngredients(check)
                    if !askedAbout.isEmpty {
                        Text(askedAbout).font(ZKStyle.text(14)).foregroundStyle(ZKStyle.mute).lineLimit(2)
                    }
                    if let asked = check.askedMakerAt {
                        Text(T("shelf.asked.since", asked.dayMonth) + " · " + T("shelf.waiting.enter"))
                            .font(ZKStyle.text(14)).foregroundStyle(ZKStyle.accentInk)
                    }
                }
                .foregroundStyle(ZKStyle.ink)
                .accessibilityElement(children: .combine)
            }
            .listRowInsets(EdgeInsets(top: 10, leading: 20, bottom: 10, trailing: 20))
            .listRowSeparatorTint(ZKStyle.line)
            .listRowBackground(ZKStyle.page)
        }
    }

    /// Zutaten, nach denen gefragt wurde (fraglich für das eigene Profil), als kurze Zeile.
    private func openIngredients(_ check: Check) -> String {
        guard let reading = check.reading else { return "" }
        return Rules.results(for: reading, overrides: check.overrides, profile: profile)
            .filter { $0.worst == .unclear }.map(\.displayName).joined(separator: ", ")
    }

    /// Auswahlzeile: Wort und Anzahl, die gewählte fett und unterstrichen.
    private func filterRow(_ options: [(filter: ShelfFilter, count: Int)], active: ShelfFilter) -> some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 22) {
                ForEach(options, id: \.filter) { option in
                    let on = option.filter == active
                    Button { filter = option.filter } label: {
                        Text("\(option.filter.title) \(option.count)")
                            .font(ZKStyle.text(16, weight: on ? .semibold : .regular))
                            .foregroundStyle(on ? ZKStyle.ink : ZKStyle.mute)
                            .padding(.bottom, 4)
                            .overlay(alignment: .bottom) {
                                if on { Capsule().fill(ZKStyle.accent).frame(height: 3) }
                            }
                            .frame(minHeight: 44)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(on ? .isSelected : [])
                }
            }
            .padding(.horizontal, 20)
        }
    }

    private func rows(_ items: [Check]) -> some View {
        ForEach(items) { check in
            NavigationLink { CheckDetailView(check: check, onRest: onRest) } label: {
                CheckLine(check: check, profile: profile)
            }
            .listRowBackground(ZKStyle.page)
            .listRowSeparatorTint(ZKStyle.line)
            .listRowInsets(EdgeInsets(top: 0, leading: 20, bottom: 0, trailing: 20))
            .swipeActions(allowsFullSwipe: false) {
                Button { deleting = check } label: { Label(T("shelf.delete"), systemImage: "trash") }
                    .tint(ZKStyle.conflicts)
                Button {
                    check.onShelf.toggle()
                    try? context.save()
                } label: { Label(check.onShelf ? T("shelf.unkeep") : T("shelf.keep"), systemImage: "star") }
                .tint(ZKStyle.mute)
            }
            .swipeActions(edge: .leading) {
                Button {
                    check.onList.toggle()
                    check.listDone = false
                    if check.onList { check.onShelf = true }
                    try? context.save()
                } label: { Label(check.onList ? T("list.remove") : T("list.add"), systemImage: "cart.badge.plus") }
                .tint(ZKStyle.accentInk)
            }
        }
    }
}

/// Verlauf als Liste zum Teilen (Notizen, Mail, Drucken). Reine Rechenlogik, getestet.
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
            let date = check.date.fullDay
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
                    Text(T("list.empty")).font(ZKStyle.text(15)).foregroundStyle(ZKStyle.mute)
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
                                    ProductThumb(data: check.photo, size: 40)
                                    VStack(alignment: .leading, spacing: 3) {
                                        Text(check.displayName).font(ZKStyle.text(16, weight: .semibold))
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
            .background(ZKStyle.paper.ignoresSafeArea())
            .tint(ZKStyle.accentInk)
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
