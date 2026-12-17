import SwiftUI
import SwiftData
import PhotoCore

/// Verlauf (Platz 1 der Entwürfe Fassung 2: „Antworten zuerst mit Zählleiste“, Stil „Zutatenverzeichnis“):
/// oben der Kasten „Warten auf Antwort“, darunter eine Zählleiste je Urteil (zugleich Filter), dann die Tabelle
/// mit Datumsspalte, Name und Urteilswort. Wischen: behalten, löschen, auf die Einkaufsliste.
struct ShelfView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Query(sort: \Check.date, order: .reverse) private var checks: [Check]
    let onScan: () -> Void
    @State private var onlyShelf = false
    @State private var search = ""
    @State private var showList = false
    @State private var filter: CheckStatus?

    @AppStorage(DietProfile.dietsKey) private var dietsRaw = ""
    @AppStorage(DietProfile.strictKey) private var strictRaw = ""
    private var profile: DietProfile { DietProfile.from(dietsRaw: dietsRaw, strictRaw: strictRaw) }

    private var visible: [Check] {
        var base = onlyShelf ? checks.filter(\.onShelf) : checks
        if let filter { base = base.filter { status($0) == filter } }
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
            .background(ZKStyle.paper.ignoresSafeArea())
            .contentMargins(.bottom, 24, for: .scrollContent)
            .navigationTitle(T("tab.shelf"))
            .searchable(text: $search, prompt: T("shelf.search"))
            .sheet(isPresented: $showList) { ShoppingListView() }
            .toolbar {
                // Blindtest v2 Nr. 8: keine Kamera oben (der Mittelknopf reicht); Einkaufsliste und Teilen beschriftet im Menü „…“.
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

    private var list: some View {
        let open = checks.filter { $0.askedMakerAt != nil && !$0.makerAnswered }
        let counts = Dictionary(grouping: checks, by: { status($0) }).mapValues(\.count)
        return List {
            if !open.isEmpty {
                waitingBox(open)
                    .listRowInsets(EdgeInsets(top: 8, leading: 20, bottom: 8, trailing: 20))
                    .listRowSeparator(.hidden)
                    .listRowBackground(ZKStyle.paper)
            }
            tally(counts)
                .listRowInsets(EdgeInsets(top: 8, leading: 20, bottom: 4, trailing: 20))
                .listRowSeparator(.hidden)
                .listRowBackground(ZKStyle.paper)
            // Blindtest v2 Nr. 8: „Nur gemerkte“ als Filter-Pille statt freistehendem Schalter.
            HStack {
                Button { onlyShelf.toggle() } label: {
                    Label(T("shelf.only.short"), systemImage: onlyShelf ? "star.fill" : "star")
                        .font(ZKStyle.text(15, weight: .semibold))
                        .foregroundStyle(onlyShelf ? ZKStyle.onInk : ZKStyle.ink)
                        .padding(.horizontal, 14).padding(.vertical, 8)
                        .background(onlyShelf ? AnyShapeStyle(ZKStyle.ink) : AnyShapeStyle(ZKStyle.card), in: Capsule())
                        .overlay(Capsule().strokeBorder(ZKStyle.line, lineWidth: onlyShelf ? 0 : 1))
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(T("shelf.only"))
                .accessibilityAddTraits(onlyShelf ? .isSelected : [])
                Spacer()
            }
            .listRowInsets(EdgeInsets(top: 0, leading: 20, bottom: 4, trailing: 20))
            .listRowSeparator(.hidden)
            .listRowBackground(ZKStyle.paper)
            rows(visible)
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .environment(\.defaultMinListRowHeight, 1)
    }

    /// Kasten „Warten auf Antwort“: offene Herstellerfragen zuerst; Tippen öffnet das Produkt zum Eintragen der Antwort.
    private func waitingBox(_ open: [Check]) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(T("shelf.waiting", open.count)).font(ZKStyle.text(16, weight: .semibold))
            ForEach(open.prefix(3)) { check in
                NavigationLink { CheckDetailView(check: check) } label: {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(check.displayName).font(ZKStyle.text(16, weight: .semibold)).lineLimit(1)
                        let askedAbout = openIngredients(check)
                        if !askedAbout.isEmpty {
                            Text(askedAbout).font(ZKStyle.text(14)).foregroundStyle(ZKStyle.mute).lineLimit(2)
                        }
                        if let asked = check.askedMakerAt {
                            Text(T("shelf.asked.since", asked.formatted(.dateTime.day().month())) + " · " + T("shelf.waiting.enter"))
                                .font(ZKStyle.text(13, weight: .semibold))
                        }
                    }
                    .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                }
                .buttonStyle(.plain)
            }
        }
        .foregroundStyle(ZKStyle.ink)
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .zkCard()
    }

    /// Zutaten, nach denen gefragt wurde (fraglich für das eigene Profil), als kurze Zeile.
    private func openIngredients(_ check: Check) -> String {
        guard let reading = check.reading else { return "" }
        return Rules.results(for: reading, overrides: check.overrides, profile: profile)
            .filter { $0.worst == .unclear }.map(\.displayName).joined(separator: ", ")
    }

    /// Zählleiste in einer weißen Karte: je Urteil Zahl, farbiger Punkt und kurzes Wort (eine Zeile, notfalls verkleinert, nie mitten im Wort umbrochen);
    /// Tippen filtert die Liste (noch einmal tippen: alle). Blindtest v2 Nr. 1.
    private func tally(_ counts: [CheckStatus: Int]) -> some View {
        let shown = CheckStatus.allCases.reversed().filter { (counts[$0] ?? 0) > 0 }
        return HStack(alignment: .top, spacing: 0) {
            ForEach(Array(shown.enumerated()), id: \.element) { index, s in
                let n = counts[s] ?? 0
                Button { filter = filter == s ? nil : s } label: {
                    VStack(alignment: .leading, spacing: 4) {
                        HStack(alignment: .center, spacing: 6) {
                            Text("\(n)").font(ZKStyle.number(28))
                            Circle().fill(s.color).frame(width: 8, height: 8)
                        }
                        // Nie mitten im Wort umbrechen („unvollstä-ndig“, Bildschirmfoto 15.12.): erst eine Zeile in voller Größe,
                        // sonst eine Zeile etwas kleiner. Das Wort hat die ganze Spaltenbreite (Punkt steht neben der Zahl).
                        ViewThatFits(in: .horizontal) {
                            Text(s.shortWord).fixedSize()
                            Text(s.shortWord).lineLimit(1).minimumScaleFactor(0.6)
                        }
                        .font(ZKStyle.text(13, weight: .semibold)).foregroundStyle(ZKStyle.ink)
                    }
                    .foregroundStyle(ZKStyle.ink)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 8)
                    .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                    .background(filter == s ? ZKStyle.marker : Color.clear, in: RoundedRectangle(cornerRadius: ZKStyle.smallCorner, style: .continuous))
                    .overlay(alignment: .leading) {
                        if index > 0 && filter != s { Rectangle().fill(ZKStyle.line).frame(width: 1).padding(.vertical, 8) }
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("\(n) \(s.word)")
                .accessibilityAddTraits(filter == s ? .isSelected : [])
            }
        }
        .padding(6)
        .zkCard()
    }

    @ViewBuilder private func rows(_ items: [Check]) -> some View {
        ForEach(items) { check in
            NavigationLink { CheckDetailView(check: check) } label: {
                ShelfRow(check: check, status: status(check))
            }
            .listRowBackground(ZKStyle.paper)
            .listRowSeparatorTint(ZKStyle.line)
            .listRowInsets(EdgeInsets(top: 6, leading: 20, bottom: 6, trailing: 20))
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
    let check: Check
    let status: CheckStatus

    var body: some View {
        // Blindtest v2 Nr. 1: Name zweizeilig, gemerkt = ein Mandarinen-Stern; Urteil als Pille in Zeile 2, Datum ohne Jahr.
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(check.displayName)
                    .font(ZKStyle.text(17, weight: .semibold))
                    .lineLimit(2).fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 6)
                if check.onList {
                    Image(systemName: "cart").font(.system(size: 13, weight: .semibold)).foregroundStyle(ZKStyle.mute)
                        .accessibilityLabel(T("list.title"))
                }
                if check.onShelf {
                    Image(systemName: "star.fill").font(.system(size: 13, weight: .semibold)).foregroundStyle(ZKStyle.accent)
                        .accessibilityLabel(T("shelf.kept"))
                }
            }
            HStack(alignment: .center, spacing: 8) {
                StatusPill(status: status)
                Text(([check.date.formatted(.dateTime.day().month(.abbreviated))] + (subtitle.isEmpty ? [] : [subtitle])).joined(separator: " · "))
                    .font(ZKStyle.text(13)).foregroundStyle(ZKStyle.mute).lineLimit(2)
            }
        }
        .foregroundStyle(ZKStyle.ink)
        // Blindtest v3 Nr. 5 (17.12.2026): mehr Luft zwischen den Zeilen, damit die Liste ruhiger wirkt.
        .padding(.vertical, 9)
        .accessibilityElement(children: .combine)
    }

    private var subtitle: String {
        if check.makerAnswered { return T("shelf.answered") }
        if let asked = check.askedMakerAt { return T("shelf.asked.since", asked.formatted(.dateTime.day().month())) }
        return ""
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
