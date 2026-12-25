import SwiftUI
import SwiftData
import PhotoCore

/// Auswahl im Verlauf: alles, was noch offen ist, was nicht passt, Gemerktes. Reine Rechenlogik, getestet.
enum ShelfFilter: Hashable, CaseIterable {
    case all, open, conflicts, kept

    var title: String {
        switch self {
        case .all: return T("lex.filter.all")
        case .open: return T("shelf.open")
        case .conflicts: return CheckStatus.conflicts.headline
        case .kept: return T("shelf.only.short")
        }
    }

    /// Nur Auswahlen, hinter denen auch etwas steht, mit ihrer Anzahl.
    static func options(_ checks: [(status: CheckStatus, kept: Bool)]) -> [(filter: ShelfFilter, count: Int)] {
        allCases.compactMap { filter in
            let count = checks.filter { filter.includes(status: $0.status, kept: $0.kept) }.count
            return filter == .all || count > 0 ? (filter: filter, count: count) : nil
        }
    }

    func includes(status: CheckStatus, kept: Bool) -> Bool {
        switch self {
        case .all: return true
        case .open: return status == .unclear || status == .incomplete
        case .conflicts: return status == .conflicts
        case .kept: return kept
        }
    }
}

/// Verlauf: alle geprüften Produkte mit ihrer Liste, Auffälliges zuerst. Wischen: merken, löschen, auf die Einkaufsliste.
struct ShelfView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \Check.date, order: .reverse) private var checks: [Check]
    let onScan: () -> Void
    let onRest: (Check) -> Void
    @State private var search = ""
    @State private var searching = false
    @State private var showList = false
    @State private var filter = ShelfFilter.all
    @State private var deleting: Check?
    @State private var opened: Check?

    @AppStorage(DietProfile.dietsKey) private var dietsRaw = ""
    @AppStorage(DietProfile.strictKey) private var strictRaw = ""
    private var profile: DietProfile { DietProfile.from(dietsRaw: dietsRaw, strictRaw: strictRaw) }

    var body: some View {
        NavigationStack {
            Group {
                if checks.isEmpty {
                    empty
                } else {
                    list
                }
            }
            .clearsShell()
            .background(ZKStyle.page.ignoresSafeArea())
            .toolbar(.hidden, for: .navigationBar)
            .navigationTitle(T("tab.shelf"))
            .navigationDestination(item: $opened) { check in
                CheckDetailView(check: check, onScan: onScan, onRest: onRest).clearsShell()
            }
            .sheet(isPresented: $showList) { ShoppingListView() }
            .confirmationDialog(T("shelf.delete.title", deleting?.shortName ?? ""), isPresented: confirmsDelete, titleVisibility: .visible) {
                Button(T("shelf.delete"), role: .destructive, action: deleteNow)
            } message: {
                Text(T("shelf.delete.d"))
            }
        }
        .measuresShell()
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

    // MARK: Leer

    private var empty: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                title.frame(minHeight: 44)
                Text(T("shelf.empty.title")).font(ZKStyle.text(20, weight: .semibold)).foregroundStyle(ZKStyle.ink).padding(.top, 28)
                Text(T("shelf.empty.body")).font(ZKStyle.text(17)).foregroundStyle(ZKStyle.mute).padding(.top, 8)
                Button(action: onScan) { Label(T("home.frame.tap"), systemImage: "camera").labelStyle(.titleAndIcon) }
                    .buttonStyle(ZKBlockButtonStyle(kind: .camera))
                    .padding(.top, 24)
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(ZKStyle.margin)
        }
    }

    // MARK: Liste

    private var title: some View {
        Text(T("tab.shelf")).font(ZKStyle.head(34)).foregroundStyle(ZKStyle.ink).accessibilityAddTraits(.isHeader)
    }

    private var list: some View {
        let profile = self.profile
        let states = checks.map { (check: $0, status: Rules.status($0, profile: profile)) }
        let options = ShelfFilter.options(states.map { (status: $0.status, kept: $0.check.onShelf) })
        // Verschwindet das letzte Produkt einer Auswahl, gilt wieder „Alle“ statt einer leeren Seite.
        let active = options.contains { $0.filter == filter } ? filter : .all
        let query = Lexicon.fold(search.trimmingCharacters(in: .whitespaces))
        let items = states
            .filter { active.includes(status: $0.status, kept: $0.check.onShelf) }
            .map(\.check)
            .filter { query.isEmpty || Lexicon.fold($0.displayName).contains(query) }
        return List {
            Group {
                header.listRowInsets(EdgeInsets(top: 8, leading: 20, bottom: 0, trailing: 20))
                if searching {
                    ZKSearchField(prompt: T("shelf.search"), text: $search, startsFocused: true)
                        .listRowInsets(EdgeInsets(top: 10, leading: 20, bottom: 0, trailing: 20))
                }
                ZKFilterRow(options: options.map { (value: $0.filter, title: "\($0.filter.title) \($0.count)") }, selection: active) { filter = $0 }
                    .listRowInsets(EdgeInsets(top: 4, leading: 0, bottom: 0, trailing: 0))
                if items.isEmpty {
                    Text(T("shelf.nohits")).font(ZKStyle.text(15)).foregroundStyle(ZKStyle.mute)
                        .listRowInsets(EdgeInsets(top: 12, leading: 20, bottom: 12, trailing: 20))
                }
            }
            .listRowSeparator(.hidden)
            .listRowBackground(ZKStyle.page)
            rows(items, profile: profile)
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .environment(\.defaultMinListRowHeight, 1)
        .contentMargins(.bottom, 24, for: .scrollContent)
    }

    private var header: some View {
        HStack(spacing: 8) {
            title.minimumScaleFactor(0.6).lineLimit(1)
            Spacer(minLength: 0)
            Button {
                searching.toggle()
                if !searching { search = "" }
            } label: { ZKRoundLabel(symbol: searching ? "xmark" : "magnifyingglass") }
                .buttonStyle(.plain)
                .accessibilityLabel(searching ? T("common.close") : T("shelf.search"))
            Menu {
                Button { showList = true } label: {
                    Label(T("list.title"), systemImage: checks.contains(where: \.onList) ? "cart.fill" : "cart")
                }
                // A17: Daten nie einsperren. Export als Text, auch ohne Abo.
                ShareLink(item: ShelfExport.text(checks, profile: profile), subject: Text(T("shelf.export.subject"))) {
                    Label(T("shelf.export"), systemImage: "square.and.arrow.up")
                }
            } label: { ZKRoundLabel(symbol: "ellipsis") }
                .buttonStyle(.plain)
                .accessibilityLabel(T("shelf.more"))
        }
    }

    private func rows(_ items: [Check], profile: DietProfile) -> some View {
        ForEach(items) { check in
            Button { opened = check } label: { CheckLine(check: check, profile: profile) }
                .buttonStyle(.plain)
                .listRowBackground(ZKStyle.page)
                .listRowSeparatorTint(ZKStyle.line)
                .alignmentGuide(.listRowSeparatorLeading) { $0[.leading] }
                .listRowInsets(EdgeInsets(top: 0, leading: 20, bottom: 0, trailing: 20))
                .swipeActions(allowsFullSwipe: false) {
                    Button { deleting = check } label: { Label(T("shelf.delete"), systemImage: "trash") }
                        .tint(ZKStyle.danger)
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
                    .tint(ZKStyle.mute)
                }
        }
    }
}

/// Suchfeld als graue Pille (Verlauf, Lexikon).
struct ZKSearchField: View {
    let prompt: String
    @Binding var text: String
    /// Gerade geöffnet: Tastatur gleich zeigen.
    var startsFocused = false
    @FocusState private var focused: Bool

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass").font(ZKStyle.text(16, weight: .medium)).foregroundStyle(ZKStyle.mute).accessibilityHidden(true)
            TextField("", text: $text, prompt: Text(prompt).foregroundStyle(ZKStyle.mute))
                .font(ZKStyle.text(17)).foregroundStyle(ZKStyle.ink)
                .autocorrectionDisabled()
                .focused($focused)
                .submitLabel(.search)
                .accessibilityLabel(prompt)
            if !text.isEmpty {
                Button { text = "" } label: {
                    Image(systemName: "xmark.circle.fill").foregroundStyle(ZKStyle.mute).frame(width: 44, height: 44).contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(T("common.cancel"))
                .padding(.trailing, -14)
            }
        }
        .padding(.horizontal, 16)
        .frame(minHeight: 46)
        .background(ZKStyle.soft, in: RoundedRectangle(cornerRadius: 23, style: .continuous))
        .onAppear { if startsFocused { focused = true } }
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
                                        .font(.title3).foregroundStyle(check.listDone ? ZKStyle.ink : ZKStyle.quiet)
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
            .tint(ZKStyle.ink)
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
