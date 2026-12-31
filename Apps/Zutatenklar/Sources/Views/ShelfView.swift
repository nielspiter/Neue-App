import SwiftUI
import SwiftData
import PhotoCore

/// Auswahl im Verlauf: alles, was noch offen ist, was nicht passt, Gemerktes. Reine Rechenlogik, getestet.
enum ShelfFilter: Hashable, CaseIterable {
    case all, fits, open, conflicts, kept

    var title: String {
        switch self {
        case .all: return T("lex.filter.all")
        case .fits: return CheckStatus.fits.headline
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
        case .fits: return status == .fits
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
    @State private var kindFilter = KindFilter.all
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
        .shotScreen(checks.isEmpty ? "verlauf-leer" : "verlauf")
    }

    private var confirmsDelete: Binding<Bool> {
        Binding(get: { deleting != nil }, set: { if !$0 { deleting = nil } })
    }

    private func deleteNow() {
        guard let check = deleting else { return }
        deleting = nil
        let reminderID = check.reminderID
        context.delete(check)
        guard context.sichern() else {
            Sicherungsfehler.zeigenNichtGeloescht()
            return
        }
        AnswerReminder.cancel(reminderID: reminderID)
    }

    // MARK: Leer

    private var empty: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text(T("shelf.empty.title")).font(ZKStyle.text(20, weight: .semibold)).foregroundStyle(ZKStyle.ink)
                Text(T("shelf.empty.body")).font(ZKStyle.text(17)).foregroundStyle(ZKStyle.mute).padding(.top, 8)
                Button(action: onScan) { Label(T("home.frame.tap"), systemImage: "camera").labelStyle(.titleAndIcon) }
                    .buttonStyle(ZKBlockButtonStyle(kind: .camera))
                    .padding(.top, 24)
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(ZKStyle.margin)
        }
        .zkPageHead(T("tab.shelf"))
    }

    // MARK: Liste

    private var list: some View {
        let profile = self.profile
        let states = checks.map { (check: $0, status: Rules.status($0, profile: profile)) }
        let options = ShelfFilter.options(states.map { (status: $0.status, kept: $0.check.onShelf) })
        // Verschwindet das letzte Produkt einer Auswahl, gilt wieder „Alle“ statt einer leeren Seite.
        let active = options.contains { $0.filter == filter } ? filter : .all
        let query = Lexicon.fold(search.trimmingCharacters(in: .whitespaces))
        let kindOptions = KindFilter.options(checks.map(\.kind))
        let activeKind = kindOptions.contains(kindFilter) ? kindFilter : .all
        let items = states
            .filter { active.includes(status: $0.status, kept: $0.check.onShelf) && activeKind.includes($0.check.kind) }
            .map(\.check)
            .filter { query.isEmpty || Lexicon.fold($0.displayName).contains(query) }
        return List {
            Group {
                ZKFilterRow(options: options.map { (value: $0.filter, title: "\($0.filter.title) \($0.count)") }, selection: active) { filter = $0 }
                    .listRowInsets(EdgeInsets(top: 4, leading: 0, bottom: 0, trailing: 0))
                if !kindOptions.isEmpty {
                    ZKFilterRow(options: kindOptions.map { (value: $0, title: $0.title) }, selection: activeKind) { kindFilter = $0 }
                        .listRowInsets(EdgeInsets(top: 0, leading: 0, bottom: 0, trailing: 0))
                }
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
        // Luft über der Menüleiste: Kein Produktname stößt an ihre Kante, die Liste läuft vorher weich aus.
        .safeAreaInset(edge: .bottom, spacing: 0) {
            ZKStyle.page.frame(height: 12).fadesAbove().allowsHitTesting(false).accessibilityHidden(true)
        }
        .safeAreaInset(edge: .top, spacing: 0) {
            if searching {
                ZKSearchField(prompt: T("shelf.search"), text: $search, startsFocused: true)
                    .padding(.horizontal, ZKStyle.margin).padding(.vertical, 6).background(ZKStyle.page)
            }
        }
        .zkPageHead(T("tab.shelf")) { headButtons }
    }

    private var headButtons: some View {
        HStack(spacing: 8) {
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
                .alignmentGuide(.listRowSeparatorTrailing) { $0[.trailing] }
                .listRowInsets(EdgeInsets(top: 0, leading: 20, bottom: 0, trailing: 20))
                .swipeActions(allowsFullSwipe: false) {
                    Button { deleting = check } label: { Label(T("shelf.delete"), systemImage: "trash") }
                        .tint(ZKStyle.danger)
                    Button {
                        check.onShelf.toggle()
                        context.sichernOderMelden()
                    } label: { Label(check.onShelf ? T("shelf.unkeep") : T("shelf.keep"), systemImage: "star") }
                    .tint(ZKStyle.mute)
                }
                .swipeActions(edge: .leading) {
                    Button {
                        check.onList.toggle()
                        check.listDone = false
                        if check.onList { check.onShelf = true }
                        context.sichernOderMelden()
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
            lines.append(T("mark.pair", diet.title, product.headline))
            for note in product.notes { lines.append("   \(note)") }
        }
        lines += TraceLine.notes(reading)
        let flagged = results.filter { $0.worst != .fits }.sorted { $0.worst > $1.worst }
        if !flagged.isEmpty {
            lines.append("")
            for item in flagged { lines.append("• \(item.listLabel)") }
        }
        lines += ["", T("shelf.export.foot"), T("result.allergy")]
        return lines.joined(separator: "\n")
    }

    /// Einkaufsliste als Text: nur Name, Marke und Zustand, damit niemand im Laden eine falsche Sicherheit liest (Nr. 37).
    static func shoppingList(_ checks: [Check], profile: DietProfile) -> String {
        var lines = [T("list.export.head"), ""]
        for check in checks where check.onList {
            let status = Rules.status(check, profile: profile)
            let brand = check.brand.isEmpty ? "" : " (\(check.brand))"
            lines.append("\(check.listDone ? "☑" : "☐") \(check.displayName)\(brand) · \(status.word)")
            for note in TraceLine.notes(check.reading) { lines.append("   \(note)") }
        }
        lines += ["", T("shelf.export.foot"), T("result.allergy")]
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
            for note in TraceLine.notes(reading) { line += "\n   " + note }
            lines.append(line)
        }
        lines += ["", T("shelf.export.foot"), T("result.allergy")]
        return lines.joined(separator: "\n")
    }
}

/// Einkaufsliste aus gemerkten Produkten: abhaken im Laden, teilen mit der Familie. Unter jedem Produkt steht nur, was
/// angestrichen ist: genau diese Zutaten lohnt der Blick auf die Packung. Zustand je Produkt wie im Verlauf (Nr. 37).
struct ShoppingListView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query(filter: #Predicate<Check> { $0.onList }, sort: \Check.productName) private var items: [Check]
    @Query(filter: #Predicate<Check> { $0.onShelf && !$0.onList }, sort: \Check.productName) private var kept: [Check]

    @AppStorage(DietProfile.dietsKey) private var dietsRaw = ""
    @AppStorage(DietProfile.strictKey) private var strictRaw = ""
    private var profile: DietProfile { DietProfile.from(dietsRaw: dietsRaw, strictRaw: strictRaw) }

    var body: some View {
        let profile = self.profile
        List {
            Group {
                listed(profile)
                keptRows(profile)
            }
            .listRowInsets(EdgeInsets(top: 0, leading: 20, bottom: 0, trailing: 20))
            .listRowBackground(ZKStyle.page)
            .listRowSeparatorTint(ZKStyle.line)
            .alignmentGuide(.listRowSeparatorLeading) { $0[.leading] }
            .alignmentGuide(.listRowSeparatorTrailing) { $0[.trailing] }
        }
        .listStyle(.plain)
        .environment(\.defaultMinListRowHeight, 1)
        .scrollContentBackground(.hidden)
        .contentMargins(.bottom, 24, for: .scrollContent)
        .zkPageHead(T("list.title")) { headButtons }
        .background(ZKStyle.page.ignoresSafeArea())
        .tint(ZKStyle.ink)
        .shotScreen("einkaufsliste", layer: .sheet)
    }

    private var headButtons: some View {
        HStack(spacing: 8) {
            if !items.isEmpty {
                ShareLink(item: ShelfExport.shoppingList(items, profile: profile), subject: Text(T("list.title"))) {
                    ZKRoundLabel(symbol: "square.and.arrow.up")
                }
                .buttonStyle(.plain)
                .accessibilityLabel(T("list.share"))
            }
            Button { dismiss() } label: { ZKRoundLabel(symbol: "xmark") }
                .buttonStyle(.plain)
                .accessibilityLabel(T("common.close"))
        }
    }

    @ViewBuilder private func listed(_ profile: DietProfile) -> some View {
        if items.isEmpty {
            Text(T("list.empty")).font(ZKStyle.text(17)).foregroundStyle(ZKStyle.ink)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.vertical, 12)
                .listRowSeparator(.hidden)
        } else {
            ForEach(items.sorted { !$0.listDone && $1.listDone }) { check in
                Button {
                    check.listDone.toggle()
                    context.sichernOderMelden()
                } label: { ShoppingLine(check: check, profile: profile) }
                    .buttonStyle(.plain)
                    .swipeActions {
                        Button(role: .destructive) {
                            check.onList = false
                            check.listDone = false
                            context.sichernOderMelden()
                        } label: { Label(T("list.remove"), systemImage: "cart.badge.minus") }
                    }
            }
            if items.contains(where: \.listDone) {
                Button(T("list.clearDone")) {
                    for check in items where check.listDone { check.onList = false; check.listDone = false }
                    context.sichernOderMelden()
                }
                .buttonStyle(ZKLinkButtonStyle())
                .listRowSeparator(.hidden, edges: .bottom)
            }
            Text(T("list.footer")).font(ZKStyle.text(15)).foregroundStyle(ZKStyle.mute)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.vertical, 10)
                .listRowSeparator(.hidden, edges: .bottom)
        }
    }

    @ViewBuilder private func keptRows(_ profile: DietProfile) -> some View {
        if !kept.isEmpty {
            SectionTitle(T("list.fromShelf"))
                .padding(.top, 20).padding(.bottom, 4)
                .listRowSeparator(.hidden)
            ForEach(kept) { check in
                Button {
                    check.onList = true
                    context.sichernOderMelden()
                } label: {
                    HStack(spacing: 12) {
                        ProductThumb(data: check.photo)
                        VStack(alignment: .leading, spacing: 4) {
                            Text(check.shortName).font(ZKStyle.text(17, weight: .semibold)).foregroundStyle(ZKStyle.ink)
                                .multilineTextAlignment(.leading)
                            StatusMark(status: Rules.status(check, profile: profile))
                        }
                        Spacer(minLength: 0)
                        Image(systemName: "plus").font(.system(size: 18, weight: .semibold)).foregroundStyle(ZKStyle.ink)
                            .frame(width: 44, height: 44).accessibilityHidden(true)
                    }
                    .padding(.vertical, 10)
                    .contentShape(Rectangle())
                    .accessibilityElement(children: .combine)
                }
                .buttonStyle(.plain)
                .accessibilityHint(T("list.add"))
            }
        }
    }
}

/// Ein Produkt auf der Einkaufsliste: abhaken, eigenes Foto, Name und Zustand, darunter die angestrichenen Zutaten.
struct ShoppingLine: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let check: Check
    let profile: DietProfile

    var body: some View {
        let status = Rules.status(check, profile: profile)
        let flagged = Rules.results(for: check.reading ?? .empty, overrides: check.overrides, profile: profile).filter { $0.worst != .fits }
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: check.listDone ? "checkmark.circle.fill" : "circle")
                .font(.system(size: 26)).foregroundStyle(check.listDone ? ZKStyle.ink : ZKStyle.quiet)
                .frame(minHeight: typeSize.isAccessibilitySize ? nil : 52)
            if !typeSize.isAccessibilitySize { ProductThumb(data: check.photo).opacity(check.listDone ? 0.5 : 1) }
            VStack(alignment: .leading, spacing: 4) {
                if typeSize.isAccessibilitySize { ProductThumb(data: check.photo).opacity(check.listDone ? 0.5 : 1) }
                name.multilineTextAlignment(.leading)
                // Wie im Verlauf: der Zustand immer unter dem Namen.
                if !check.listDone { StatusMark(status: status) }
                // Die Marke in einer eigenen Zeile: nie mit Trennstrich umgebrochen.
                if !check.brand.isEmpty {
                    Text(check.brand).font(ZKStyle.text(15)).foregroundStyle(ZKStyle.mute).lineLimit(1).minimumScaleFactor(0.6)
                }
                if !check.listDone, !flagged.isEmpty {
                    MarkedText(words: MarkedWord.split(Array(flagged.prefix(3)), closing: ""), size: 15, line: 24, tint: ZKStyle.mute,
                               rest: max(0, flagged.count - 3))
                }
                if !check.listDone { TracesText(reading: check.reading) }
            }
            .padding(.top, 2)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 12)
        .contentShape(Rectangle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spoken(status, flagged))
        .accessibilityAddTraits(check.listDone ? [.isButton, .isSelected] : .isButton)
    }

    private func spoken(_ status: CheckStatus, _ flagged: [IngredientResult]) -> String {
        var parts = [check.displayName, status.word]
        parts += flagged.map(\.listLabel)
        parts += TraceLine.notes(check.reading)
        return parts.joined(separator: ", ")
    }

    private var name: some View {
        Text(check.shortName).font(ZKStyle.text(17, weight: .semibold))
            .strikethrough(check.listDone)
            .foregroundStyle(check.listDone ? ZKStyle.mute : ZKStyle.ink)
    }
}
