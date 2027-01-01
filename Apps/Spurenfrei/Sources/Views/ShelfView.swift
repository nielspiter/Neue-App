import SwiftUI
import SwiftData
import PhotoCore

/// "Produkte" (Prüfrunde 26.12., D4): gleich die Liste, ohne Kennzahlen davor. Filter Alle / Meiden / Ohne Treffer,
/// die Merkliste über den Stern oben. Alte Prüfungen tragen den Hinweis "Erneut prüfen" in ihrer eigenen Zeile.
struct ShelfView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Query(sort: \Check.date, order: .reverse) private var checks: [Check]
    @AppStorage(AllergyProfile.storageKey) private var answersData = Data()
    @AppStorage(Household.extrasKey) private var extrasData = Data()
    @AppStorage(Household.activeKey) private var activeID = Person.meID
    private var people: [Person] { Household.people(answersData: answersData, extrasData: extrasData) }
    private var person: Person { Household.active(people, id: activeID) }
    let onScan: () -> Void

    @State private var filter: ShelfFilter = .all
    @State private var savedOnly = false
    @State private var search = ""
    @State private var pendingDelete: ShelfGroup?

    private var profile: AllergyProfile { person.profile }

    /// Je Produkt (Marke + Name) eine Zeile, bewertet nach der neuesten Prüfung (D11).
    private var shown: [ShelfGroup] {
        let profile = profile
        let key = Matching.key(search)
        let personID = person.id
        let groups = ShelfGroup.make(checks)
        return groups.filter { group in
            let check = group.latest
            if !key.isEmpty && !Matching.key(check.brand + " " + check.displayName).contains(key) { return false }
            if savedOnly && !group.checks.contains(where: { $0.isFavorite(for: personID) }) { return false }
            guard let analysis = check.analysis else { return filter == .all }
            // Lauf 13 (Z1): eine ältere Rezeptur steht nie unter „Ohne Treffer“.
            if filter == .nothing && ShelfGroup.recheckedLater(group, among: groups) != nil { return false }
            return filter.includes(AllergenCheck.verdict(for: analysis, profile: profile))
        }
    }

    var body: some View {
        NavigationStack {
            Group {
                if checks.isEmpty {
                    VStack(alignment: .leading, spacing: 0) {
                        pageTitle.padding(.horizontal, ShelfView.titleEdge)
                        EmptyStateView(systemImage: RootView.shelfSymbol, title: T("shelf.empty.title"),
                                       message: T("shelf.empty.body"), actionTitle: T("scan.button"), action: onScan)
                    }
                } else {
                    list
                }
            }
            .linenBackground()
            .undoBar()
            // Nur für das Bildschirmfoto „4-produkte-rueckgaengig“ (`-shotUndo YES`): Zeile „Rückgängig“ zeigen.
            .task {
                guard UserDefaults.standard.bool(forKey: "shotUndo") else { return }
                try? await Task.sleep(for: .milliseconds(600))
                if UndoCenter.shared.offer == nil, let last = ShelfGroup.make(checks).last { delete(last) }
            }
            .navigationTitle(T("tab.shelf"))
            // Lauf 7 (D52): keine Systemleiste mehr über dem Titel. Reihenfolge von oben: Titel (Filter, Stern, Export
            // rechts daneben) → Suche → Personen-Chips. Vorher standen die Werkzeuge über der Suche und der Titel
            // erst darunter (y≈210).
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    /// Lauf 7 (D52): Reihenfolge der Kopfzeilen der Liste (getestet).
    enum HeaderPart: String, CaseIterable { case title, search, people }
    static let headerOrder: [HeaderPart] = [.title, .search, .people]

    /// Werkzeuge rechts neben dem Titel (vorher in der Systemleiste).
    /// D21 (Lauf 4): Filter als Menü statt als eigene Zeile über der Liste.
    /// Lauf 12 (L14): statt drei Symbolen (Filter, Stern, Teilen) ein Menü mit Filter, Merkliste und Export.
    /// Lauf 12 (Y1): daneben die Kamera („Neu prüfen“) – die volle Liste hatte keinen Weg zur Kamera.
    /// Lauf 22 (Y8): neben dem Titel nur noch „Neu prüfen“; das Filter-Menü steht als Symbol rechts neben der Suche
    /// (vorher Titel und zwei Pillen in einer Zeile, Titel und Knöpfe stießen fast an).
    enum Tool: String, CaseIterable { case scan, menu }
    static let toolOrder: [Tool] = [.scan]
    /// Lauf 22 (Y8): Filter-Menü neben dem Suchfeld (getestet).
    static let filterBesideSearch = true
    /// Was im Menü steht (getestet).
    enum MenuPart: String, CaseIterable { case filter, saved, export }
    static let menuParts: [MenuPart] = [.filter, .saved, .export]
    /// Lauf 22 (Y8): Kantenlänge des Filter-Knopfs neben der Suche (Tippfläche ≥ 44 pt, so hoch wie das Suchfeld).
    static let filterButtonSize: CGFloat = 44

    @ViewBuilder
    private var tools: some View {
        Button {
                Haptics.tap()
                onScan()
            } label: {
                Label(T("shelf.scan"), systemImage: ShelfView.scanSymbol)
                    .font(theme.font(.subheadline, weight: .semibold))
                    .foregroundStyle(theme.onAccent)
                    .lineLimit(1)
                    .padding(.horizontal, 12)
                    .frame(minHeight: 36)
                    .background(Capsule().fill(theme.accent))
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .fixedSize()
    }

    /// Lauf 22 (Y8): Filter, Merkliste und Export als Symbol-Knopf neben der Suche (Papier wie das Suchfeld, gleich
    /// hoch). Lauf 19 (T12) hatte das Wort „Filter“ dazugesetzt, weil das Symbol allein oben neben dem Titel wie ein
    /// Menü wirkte; neben dem Suchfeld ist es der übliche Platz, VoiceOver sagt weiter „Filter“.
    private var filterMenu: some View {
        Menu {
            Picker(T("shelf.filter"), selection: $filter) {
                ForEach(ShelfFilter.allCases) { Text($0.title).tag($0) }
            }
            .pickerStyle(.inline)
            Toggle(isOn: $savedOnly) {
                Label(T("shelf.filter.saved"), systemImage: "star")
            }
            ShareLink(item: exportText) {
                Label(T("shelf.export"), systemImage: "square.and.arrow.up")
            }
        } label: {
            // Lauf 28 (AK13): unter dem Symbol klein das Wort „Filter“ (das Symbol allein war mehrdeutig, Bild
            // 4-produkte y 160); gleiche Höhe wie das Suchfeld, nur so breit wie nötig.
            VStack(spacing: 1) {
                Image(systemName: ShelfView.menuSymbol(filter: filter, savedOnly: savedOnly))
                    .font(.system(size: ShelfView.filterSymbolSize, weight: .medium))
                Text(T("shelf.filter"))
                    .font(.system(size: ShelfView.filterWordSize, weight: .semibold))
                    .lineLimit(1)
                    .fixedSize()
            }
            .foregroundStyle(theme.accent)
            .padding(.horizontal, 6)
            .frame(minWidth: ShelfView.filterButtonSize, minHeight: ShelfView.filterButtonSize)
            .background(Palette.paper, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .contentShape(Rectangle())
        }
        .tint(theme.accent)
        .accessibilityLabel(T("shelf.filter"))
        .accessibilityValue(savedOnly ? filter.title + ", " + T("shelf.filter.saved") : filter.title)
    }

    /// Lauf 12 (Y1): Zeichen des Kamera-Knopfs in der Kopfzeile.
    static let scanSymbol = "camera"

    /// Lauf 12 (L14): Menü-Symbol, gefüllt, solange ein Filter oder die Merkliste gilt.
    static func menuSymbol(filter: ShelfFilter, savedOnly: Bool) -> String {
        savedOnly ? filterSymbol(.avoid) : filterSymbol(filter)
    }

    /// Werkzeug-Symbol mit 44-pt-Tippfläche.
    private func toolIcon(_ name: String) -> some View {
        Image(systemName: name)
            .font(.system(size: 19, weight: .medium))
            .foregroundStyle(theme.accent)
            .frame(width: 44, height: 44)
            .contentShape(Rectangle())
    }

    /// Export als Text: alle Prüfungen mit Urteil für die gewählte Person, gelesene Zutaten und Spuren-Satz.
    /// Frei, ohne Abo (Daten nie eingesperrt).
    private var exportText: String {
        let theme = theme
        var lines = [T("shelf.export.header", person.name, Date.now.formatted(Date.FormatStyle(date: .abbreviated, time: .omitted).inAppCalendar)), ""]
        for check in checks {
            guard let analysis = check.analysis, analysis.isUsable else { continue }
            let verdict = AllergenCheck.verdict(for: analysis, profile: profile)
            lines.append("• \(check.displayName) (\(check.date.formatted(Date.FormatStyle(date: .abbreviated, time: .omitted).inAppCalendar)))")
            lines.append("  " + ShelfView.exportVerdict(verdict, personName: person.isMe ? nil : person.name, theme: theme))
            if !analysis.ingredients.isEmpty {
                lines.append("  " + T("report.ingredients") + ": " + analysis.ingredients.map(\.text).joined(separator: ", "))
            }
            let traces = analysis.tracesOriginal.isEmpty ? analysis.tracesStatement : analysis.tracesOriginal
            if !traces.isEmpty { lines.append("  " + traces) }
        }
        lines.append("")
        lines.append(T("shelf.export.footer"))
        return lines.joined(separator: "\n")
    }

    /// Titelkante (D33): dieselbe wie auf "Karte" (`AllergyCardScreen`, `AppLayout.edge`).
    static let titleEdge: CGFloat = AppLayout.edge

    /// Lauf 7 (D33-Rest): Die Suche steht im Inhalt unter dem Titel, nicht als Systemsuche in der Leiste darüber.
    static let searchInContent = true

    /// Lauf 20 (U2): Legende der Stufen-Zeichen über der Liste.
    /// Lauf 21 (W4): entfernt – die Zeilen sagen es selbst in Worten („enthalten: …“, „Spuren: …“, „möglich: …“,
    /// „Kein Treffer – keine Garantie“), die dreizeilige Legende war nur Überladung. „Keine Garantie“ bleibt als
    /// eigene Zeile über der Liste (`ListGuaranteeNote`).
    /// Lauf 28 (AK1, Sicherheit): wieder eine Legende, aber nur eine kurze Zeile unter „Keine Garantie“ mit den
    /// Zeichen, die in der gezeigten Liste vorkommen (Bild 4-produkte: „?“ bei Pad Thai stand unerklärt da).
    static let showsStageLegend = true

    /// Lauf 22 (Y7): Jede Zeile trägt dieselbe Zusatzzeile mit dem Datum der letzten Prüfung (`CheckRow.metaLine`).
    static let rowsShowDate = true

    private var pageTitle: some View {
        HStack(alignment: .center, spacing: 8) {
            Text(T("tab.shelf"))
                .font(theme.font(.largeTitle, weight: .bold))
                .foregroundStyle(Palette.ink)
                .accessibilityAddTraits(.isHeader)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
            Spacer(minLength: 0)
            if !checks.isEmpty { tools }
        }
        .padding(.top, 16)
        .padding(.bottom, 12)
    }

    /// Urteilszeile im Export (Lauf 6, K3-Rest): mit dem Namen der Person ("Nicht für Mia: Erdnüsse (enthält)").
    static func exportVerdict(_ verdict: Verdict, personName: String?, theme: Theme) -> String {
        let hits = verdict.hits.map { "\($0.title) (\($0.status.title))" }.joined(separator: ", ")
        // Lauf 26 (AG6): „Für Mia · Nicht geeignet“ (Person bleibt im Text, das Urteil heißt wie im Bericht).
        return VerdictStyle.namedHeadline(verdict, personName: personName, theme: theme) + (hits.isEmpty ? "" : ": " + hits)
    }

    private var list: some View {
        ScrollViewReader { proxy in
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 0) {
                pageTitle
                // Lauf 7 (D33-Rest): Suche als eigenes Feld unter dem Titel. `.searchable` stellte das Feld in der
                // Leiste über den eigenen großen Titel.
                // Lauf 22 (Y8): Filter-Symbol rechts neben der Suche.
                HStack(spacing: 8) {
                    ShelfSearchField(text: $search)
                    filterMenu
                }
                .padding(.bottom, ShelfView.chipSpacing)
                if people.count > 1 {
                    PersonPicker(people: people, activeID: $activeID)
                        .padding(.bottom, ShelfView.chipSpacing)
                }
                // Lauf 11 (H5): „Produkt erneut prüfen“ steht hier statt auf dem Start; die betroffenen Zeilen tragen
                // zusätzlich „Erneut prüfen, älter als drei Monate“. „Zuletzt“ ist die oberste Zeile der Liste.
                let due = ShelfInsights.dueForRecheck(checks)
                let visible = shown
                let dueIDs = Set(due.map { ObjectIdentifier($0) })
                // Lauf 12 (Y7): Zahl passend zur Ansicht (Suche, Filter, Merkliste) oder ausdrücklich „insgesamt“.
                let banner = ShelfView.bannerCount(due: due.count,
                                                   dueShown: visible.filter { dueIDs.contains(ObjectIdentifier($0.latest)) }.count,
                                                   filtered: isFiltered)
                // Lauf 27 (AH5): bei einem Produkt steht sein Name im Hinweis (aus der Ansicht, sonst aus allen fälligen).
                if let banner {
                    let dueVisible = visible.map(\.latest).filter { dueIDs.contains(ObjectIdentifier($0)) }
                    // Lauf 28 (AK13): Ziel des Titels – die erste fällige Zeile der gezeigten Liste.
                    let dueKeys = Set(visible.filter { dueIDs.contains(ObjectIdentifier($0.latest)) }.map(\.id))
                    recheckBanner(banner, names: ShelfView.recheckNames(due: due.map(\.displayName),
                                                                        dueShown: dueVisible.map(\.displayName),
                                                                        filtered: isFiltered),
                                  target: ShelfView.recheckTarget(visible: visible.map(\.id), due: dueKeys),
                                  proxy: proxy)
                }
                // Lauf 19 (T4, Sicherheit): „Keine Garantie – Rezepturen ändern sich.“ fest über den Zeilen (vorher nur
                // im Bericht).
                ListGuaranteeNote()
                    .padding(.bottom, 2)
                let allGroups = ShelfGroup.make(checks)
                // Lauf 20 (U2, Sicherheit): kurze Legende der Zeichen über den Zeilen.
                // AL2: dieselbe feste Legende wie im Bericht.
                if ShelfView.showsStageLegend && !visible.isEmpty {
                    ReceiptLegend(tracesMatter: profile.severity.tracesMatter, marksWords: false)
                        .padding(.bottom, 4)
                }
                if visible.isEmpty {
                    Text(savedOnly ? T("shelf.noSaved") : T("shelf.noMatch"))
                        .font(theme.font(.subheadline))
                        .foregroundStyle(Color.readableSecondary)
                        .padding(.vertical, 20)
                }
                ForEach(visible) { group in
                    NavigationLink { CheckDetailView(check: group.latest, onScan: onScan) } label: {
                        // Lauf 7 (D52): Vorschaubild 56 statt 44 pt (war unscharf) mit Urteils-Abzeichen.
                        // Lauf 12 (Y6): „Erneut prüfen“ nur, wenn die Zeile wirklich erinnert wird.
                        // Lauf 13 (Z1): ältere Zeile derselben Ware mit „Ältere Rezeptur – am … neu geprüft“.
                        CheckRow(check: group.latest, profile: profile, thumbSize: ShelfView.thumbSize,
                                 timesChecked: group.count,
                                 variantNote: ShelfGroup.variantNote(group, among: allGroups), showsBadge: true,
                                 due: dueIDs.contains(ObjectIdentifier(group.latest)),
                                 recheckedLater: ShelfGroup.recheckedLater(group, among: allGroups),
                                 isSaved: group.checks.contains { $0.isFavorite(for: person.id) },
                                 showsDate: ShelfView.rowsShowDate)
                    }
                    .buttonStyle(.plain)
                    .contextMenu {
                        // Nur nachfragen, wenn die Zeile für mehrere Prüfungen steht (Lauf 3, G8). „Rückgängig“ gibt es immer.
                        Button(role: .destructive) {
                            if group.count > 1 { pendingDelete = group } else { delete(group) }
                        } label: { Label(T("common.delete"), systemImage: "trash") }
                    }
                    Divider().padding(.leading, CheckRow.dividerInset(thumbSize: ShelfView.thumbSize))
                }
            }
            .padding(.horizontal, AppLayout.edge)
        }
        }
        .scrollDismissesKeyboard(.immediately)
        .confirmationDialog(T("shelf.delete.title"),
                            isPresented: Binding(get: { pendingDelete != nil }, set: { if !$0 { pendingDelete = nil } }),
                            titleVisibility: .visible, presenting: pendingDelete) { group in
            Button(ShelfGroup.deleteButton(count: group.count), role: .destructive) { delete(group) }
        } message: { group in
            Text(ShelfGroup.deleteMessage(count: group.count))
        }
    }

    /// Gilt gerade eine Suche, ein Filter oder die Merkliste?
    private var isFiltered: Bool {
        savedOnly || filter != .all || !Matching.key(search).isEmpty
    }

    /// Lauf 12 (Y7): Zahl im Hinweisfeld. Ohne Suche/Filter alle fälligen Produkte; mit Suche/Filter die fälligen
    /// in der Ansicht; ist dort keines, aber anderswo, die Gesamtzahl mit „insgesamt“. `nil` = kein Hinweisfeld.
    static func bannerCount(due: Int, dueShown: Int, filtered: Bool) -> (count: Int, overall: Bool)? {
        guard due > 0 else { return nil }
        guard filtered else { return (due, false) }
        if dueShown > 0 { return (dueShown, false) }
        return (due, true)
    }

    /// Lauf 11 (H5): Hinweis auf alte Prüfungen über der Liste (vorher eine Zeile auf dem Start). Tinte, kein Rot:
    /// Rot heißt in der Liste nur „Produkt mit Treffer“ (D32).
    /// Lauf 12 (Y1): Das ganze Feld ist ein Knopf und trägt sichtbar „Jetzt neu fotografieren“ (öffnet die Kamera für
    /// eine Zutatenliste); vorher war es nicht antippbar.
    /// Lauf 28 (AK13): Der Titel („Sesam-Cracker erneut prüfen ↓“) springt beim Tippen zur Zeile des Produkts in der
    /// Liste (sie lag unter der Menüleiste, Bild 4-produkte y 263); „Jetzt neu fotografieren“ öffnet weiter die Kamera.
    private func recheckBanner(_ banner: (count: Int, overall: Bool), names: [String], target: ShelfGroup.Key?,
                               proxy: ScrollViewProxy) -> some View {
        let shape = RoundedRectangle(cornerRadius: ShieldView.tileCorner, style: .continuous)
        return HStack(alignment: .top, spacing: 10) {
            Image(systemName: ShieldView.recheckSymbol)
                .font(.body.weight(.semibold))
                .foregroundStyle(ShieldView.recheckSymbolColor)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                if let target {
                    Button {
                        Haptics.tap()
                        withAnimation(.easeInOut(duration: 0.3)) { proxy.scrollTo(target, anchor: .center) }
                    } label: {
                        recheckTitleRow(banner, names: names, jumps: true)
                    }
                    .buttonStyle(.plain)
                    .accessibilityHint(T("shelf.recheck.jump.hint"))
                } else {
                    recheckTitleRow(banner, names: names, jumps: false)
                }
                Text(ShieldView.recheckDetail(count: banner.count))
                    .font(theme.font(.footnote))
                    .foregroundStyle(Palette.secondaryInk)
                    .fixedSize(horizontal: false, vertical: true)
                Button {
                    Haptics.tap()
                    onScan()
                } label: {
                    Label(T("shelf.recheck.scan"), systemImage: ShelfView.scanSymbol)
                        .font(theme.font(.subheadline, weight: .semibold))
                        .foregroundStyle(theme.accent)
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            Spacer(minLength: 0)
        }
        .padding(12)
        .background(Palette.paper, in: shape)
        .overlay(shape.strokeBorder(Palette.dots, lineWidth: 1))
        .padding(.bottom, ShelfView.chipSpacing)
    }

    /// Lauf 28 (AK13): Titel des Hinweises; mit Pfeil nach unten, wenn er zur Zeile springt.
    private func recheckTitleRow(_ banner: (count: Int, overall: Bool), names: [String], jumps: Bool) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 4) {
            Text(ShelfView.recheckTitle(count: banner.count, overall: banner.overall, names: names))
                .fixedSize(horizontal: false, vertical: true)
                .font(theme.font(.subheadline, weight: .semibold))
                .foregroundStyle(Palette.ink)
            if jumps {
                Image(systemName: ShelfView.jumpSymbol)
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(theme.accent)
                    .accessibilityHidden(true)
            }
        }
        .tapArea(12)
    }

    /// Lauf 28 (AK13): Zeichen „springt zur Zeile“ hinter dem Titel des Hinweises.
    static let jumpSymbol = "arrow.down"

    /// Lauf 28 (AK13): Zeile, zu der der Hinweis springt – die erste fällige Zeile der gezeigten Liste; nil, wenn
    /// keine fällige Zeile gezeigt wird (dann ist der Titel kein Knopf).
    static func recheckTarget(visible: [ShelfGroup.Key], due: Set<ShelfGroup.Key>) -> ShelfGroup.Key? {
        visible.first { due.contains($0) }
    }

    /// „1 Produkt erneut prüfen“ / „3 Produkte erneut prüfen“.
    static func recheckTitle(count: Int) -> String {
        count == 1 ? T("home.recheck.title.one") : T("home.recheck.title", count)
    }

    /// Lauf 12 (Y7): mit „insgesamt“, wenn die Zahl nicht zur Ansicht gehört.
    static func recheckTitle(count: Int, overall: Bool) -> String {
        guard overall else { return recheckTitle(count: count) }
        return count == 1 ? T("shelf.recheck.total.one") : T("shelf.recheck.total", count)
    }

    /// Lauf 27 (AH5): bei genau einem Produkt dessen Name („Hafer-Kekse erneut prüfen“), bei mehreren „n Produkte
    /// erneut prüfen“. Vorher „1 Produkt erneut prüfen“ ohne erkennbares Produkt (Bild 4-produkte, y ≈ 262).
    static func recheckTitle(count: Int, overall: Bool, names: [String]) -> String {
        guard count == 1, names.count == 1, let name = names.first,
              !name.trimmingCharacters(in: .whitespaces).isEmpty else {
            return recheckTitle(count: count, overall: overall)
        }
        return T("shelf.recheck.named", name)
    }

    /// Lauf 27 (AH5): Namen zur Zahl im Hinweis – dieselbe Auswahl wie `bannerCount` (mit Suche/Filter die fälligen in
    /// der Ansicht, sonst alle fälligen).
    static func recheckNames(due: [String], dueShown: [String], filtered: Bool) -> [String] {
        filtered && !dueShown.isEmpty ? dueShown : due
    }

    /// Abstand unter den Personen-Chips (D21).
    static let chipSpacing: CGFloat = 8
    /// Lauf 7 (D52): Vorschaubild 56 pt (vorher 44).
    static let thumbSize: CGFloat = 56

    /// Symbol des Filter-Menüs: gefüllt, solange ein anderer Filter als "Alle" gilt (D21).
    /// Lauf 19 (T12): auch ohne Filter das Filter-Symbol im Kreis (vorher ≡, wirkte wie ein Menü), dazu das Wort.
    static func filterSymbol(_ filter: ShelfFilter) -> String {
        filter == .all ? "line.3.horizontal.decrease.circle" : "line.3.horizontal.decrease.circle.fill"
    }

    /// Lauf 19 (T12): Das Filter-Menü trägt sichtbar das Wort „Filter“ (getestet).
    /// Lauf 22 (Y8): nur noch das Symbol, neben der Suche (VoiceOver-Name „Filter“ bleibt).
    /// Lauf 28 (AK13): Symbol mit dem Wort klein darunter – im 44-pt-Feld neben der Suche, keine zusätzliche Zeile.
    static let filterShowsTitle = true
    /// Lauf 28 (AK13): Symbol 17 pt, Wort 11 pt (zusammen ≈ 33 pt, passt in die 44 pt hohe Tippfläche).
    static let filterSymbolSize: CGFloat = 17
    static let filterWordSize: CGFloat = 11

    /// Löscht alle Prüfungen dieses Produkts (die Zeile steht für alle).
    private func delete(_ group: ShelfGroup) {
        withAnimation { _ = CheckRemoval.remove(group.checks, in: context) }
    }
}

/// Eine Zeile der Produktliste (D11): alle Prüfungen desselben Produkts, neueste zuerst. Gruppiert wird nach Marke
/// und Name wie beim Vergleich "Rezeptur geändert?" (nur Etiketten mit Namen); Gerichte, Speisekarten und Etiketten
/// ohne Namen bleiben einzeln. Lauf 4 (N12): Gleiche Marke und gleicher Name mit deutlich anderer Zutatenliste (andere
/// Sorte, z. B. "Müsli" Beere und Schoko mit gleich gelesenem Namen) wird eine eigene Zeile, damit sich die Sorten
/// nicht verdecken. Eine geänderte Rezeptur mit überwiegend gleichen Zutaten bleibt in derselben Zeile.
struct ShelfGroup: Identifiable {
    enum Key: Hashable {
        case product(String)
        case variant(String, Int)
        case single(ObjectIdentifier)

        /// Fester Text für Kennungen (Mitteilungen); `nil` bei einzelnen Prüfungen.
        var storageID: String? {
            switch self {
            case .product(let product): return product
            case .variant(let product, let index): return product + "#" + String(index)
            case .single: return nil
            }
        }
    }

    let id: Key
    /// Neueste zuerst, nie leer.
    let checks: [Check]

    var latest: Check { checks[0] }
    var count: Int { checks.count }

    /// Rückfrage vor dem Löschen einer Zeile: nennt, wie viele Prüfungen mit Fotos gelöscht werden (Lauf 3, G8).
    static func deleteMessage(count: Int) -> String {
        count == 1 ? T("shelf.delete.message.one") : T("shelf.delete.message", count)
    }

    static func deleteButton(count: Int) -> String {
        count == 1 ? T("common.delete") : T("shelf.delete.all", count)
    }

    static func make(_ checks: [Check]) -> [ShelfGroup] {
        var order: [Key] = []
        var buckets: [Key: [Check]] = [:]
        /// Je Produkt die Sorten: Schlüssel und Zutaten der zuletzt einsortierten (ältesten) Prüfung.
        var variants: [String: [(key: Key, ingredients: Set<String>)]] = [:]
        for check in checks.sorted(by: { $0.date > $1.date }) {
            let grouped = check.kind == .label && !Matching.key(check.productName).isEmpty
            let key: Key
            if grouped {
                let product = check.productKey
                let ingredients = ingredientKeys(check)
                let branded = check.hasBrand
                var known = variants[product] ?? []
                if let index = known.firstIndex(where: { sameRecipe($0.ingredients, ingredients, branded: branded) }) {
                    key = known[index].key
                    if !ingredients.isEmpty { known[index].ingredients = ingredients }
                } else {
                    key = known.isEmpty ? .product(product) : .variant(product, known.count)
                    known.append((key: key, ingredients: ingredients))
                }
                variants[product] = known
            } else {
                key = .single(ObjectIdentifier(check))
            }
            if buckets[key] == nil { order.append(key) }
            buckets[key, default: []].append(check)
        }
        return order.compactMap { key in
            guard let list = buckets[key], !list.isEmpty else { return nil }
            return ShelfGroup(id: key, checks: list)
        }
    }

    /// Lauf 5 (K6): Die Zeile, zu der eine Prüfung gehört, genau wie in der Produktliste gebildet. Darüber laufen auch
    /// "Rezeptur geändert", die Erinnerungen und "Alle löschen" im Detail, damit sich Sorten nirgends vermischen.
    static func group(of check: Check, in checks: [Check]) -> ShelfGroup? {
        var list = checks
        if !list.contains(where: { $0 === check }) { list.append(check) }
        return make(list).first { group in group.checks.contains { $0 === check } }
    }

    /// Die anderen Prüfungen derselben Zeile (Etiketten mit Namen), neueste zuerst.
    static func others(of check: Check, in checks: [Check]) -> [Check] {
        guard check.kind == .label, !Matching.key(check.productName).isEmpty else { return [] }
        let siblings: [Check] = group(of: check, in: checks)?.checks ?? []
        return siblings.filter { $0 !== check }
    }

    /// D27 (Lauf 4): Stehen zwei Zeilen mit gleicher Marke und gleichem Namen da (andere Sorte), nennt die Unterzeile
    /// Zutaten, die nur diese Sorte hat ("Sorte mit Kiwi, Süßmolkenpulver"). Sonst `nil`.
    static func variantNote(_ group: ShelfGroup, among groups: [ShelfGroup]) -> String? {
        let check = group.latest
        guard check.kind == .label, !Matching.key(check.productName).isEmpty else { return nil }
        let siblings = groups.filter { $0.id != group.id && $0.latest.kind == .label && $0.latest.productKey == check.productKey }
        guard !siblings.isEmpty else { return nil }
        var others = Set<String>()
        for sibling in siblings { others.formUnion(ingredientKeys(sibling.latest)) }
        let ingredients: [Ingredient] = check.analysis?.ingredients ?? []
        var names: [String] = []
        for ingredient in ingredients {
            let name = AllergenCheck.shownName(ingredient.text)
            let key = Matching.key(name)
            if !key.isEmpty && !others.contains(key) { names.append(name) }
        }
        guard !names.isEmpty else { return nil }
        return T("shelf.row.variant", names.prefix(2).joined(separator: ", "))
    }

    /// Lauf 13 (Z1): Wie `ShelfInsights.recheckedLater`, für die fertigen Zeilen der Liste (ohne erneutes Gruppieren):
    /// Datum der neuesten Prüfung gleicher Marke und gleichen Namens in einer anderen, neueren Zeile.
    static func recheckedLater(_ group: ShelfGroup, among groups: [ShelfGroup]) -> Date? {
        let check = group.latest
        guard check.kind == .label, check.hasBrand, !Matching.key(check.productName).isEmpty else { return nil }
        let dates: [Date] = groups.filter { other in
            other.id != group.id && other.latest.kind == .label && other.latest.hasBrand
                && other.latest.productKey == check.productKey && other.latest.date > check.date
        }.map(\.latest.date)
        return dates.max()
    }

    /// Lauf 13 (Z1): Unterzeile einer älteren Zeile. Lauf 14 (AB4): „Gleicher Name, andere Zutaten – zuletzt am …
    /// geprüft“ statt „Ältere Rezeptur – am … neu geprüft“ (zwei echte Sorten hießen sonst „ältere Rezeptur“).
    static func olderRecipeNote(_ date: Date) -> String {
        T("shelf.row.older", date.formatted(Date.FormatStyle(date: .abbreviated, time: .omitted).inAppCalendar))
    }

    /// Zutaten einer Prüfung in Abgleich-Schreibung, ohne Prozentangaben.
    static func ingredientKeys(_ check: Check) -> Set<String> {
        guard let analysis = check.analysis else { return [] }
        let keys: [String] = analysis.ingredients.map { Matching.key(AllergenCheck.shownName($0.text)) }
        return Set(keys.filter { !$0.isEmpty })
    }

    /// Dieselbe Sorte? Mindestens die Hälfte aller Zutaten beider Listen ist gleich. Ohne gelesene Zutaten zählt nur
    /// Marke und Name.
    static func sameRecipe(_ a: Set<String>, _ b: Set<String>) -> Bool {
        guard !a.isEmpty, !b.isEmpty else { return true }
        let shared = a.intersection(b).count
        let all = a.union(b).count
        return Double(shared) * 2 >= Double(all)
    }

    /// Lauf 12 (Y5): Ohne gelesene Marke ist „gleicher Name“ zu wenig (zwei Hersteller nennen ihr Müsli gleich).
    /// Dann nur dieselbe Zeile, wenn beide Listen gelesen sind und mindestens 80 % aller Zutaten übereinstimmen.
    /// Mit Marke gilt die Hälfte wie bisher (`sameRecipe(_:_:)`).
    static func sameRecipe(_ a: Set<String>, _ b: Set<String>, branded: Bool) -> Bool {
        if branded { return sameRecipe(a, b) }
        guard !a.isEmpty, !b.isEmpty else { return false }
        let shared = a.intersection(b).count
        let all = a.union(b).count
        return Double(shared) >= unbrandedShare * Double(all)
    }

    /// Lauf 12 (Y5): Anteil gleicher Zutaten ohne Marke.
    static let unbrandedShare: Double = 0.8
}

/// Eine gespeicherte Prüfung, neu bewertet mit dem aktuellen Profil.
struct CheckDetailView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.theme) private var theme
    @Query private var all: [Check]
    @AppStorage(AllergyProfile.storageKey) private var answersData = Data()
    @AppStorage(Household.extrasKey) private var extrasData = Data()
    @AppStorage(Household.activeKey) private var activeID = Person.meID
    private var people: [Person] { Household.people(answersData: answersData, extrasData: extrasData) }
    private var person: Person { Household.active(people, id: activeID) }
    let check: Check
    /// Lauf 12 (Y1): Kamera für eine neue Prüfung (nil = kein Knopf).
    var onScan: (() -> Void)? = nil

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    private var isBold: Bool { LookVariant.isBold(lookRaw, dynamicTypeSize) }
    @State private var confirmDelete = false
    @State private var correcting = false
    /// Neue Gestaltung: zweite Ebene mit Zutatenliste, Fundstellen und Hinweisen; „berichtigen“ öffnet sich darüber.
    @State private var showsDetails = false
    @State private var correctingInDetails = false
    /// Lauf 25 (AE1): Begründungen liegen unter der Kante (gemeldet von `ReasonEdgeHint`).
    @State private var moreReasons: ReasonEdgeHint.More = .nothing
    @State private var barTop: CGFloat?

    var body: some View {
        ScrollViewReader { proxy in
        ScrollView {
            if let analysis = check.analysis {
                VStack(alignment: .leading, spacing: 18) {
                    // Lauf 23 (Z5): „Merken“ rechts neben der Personenwahl wie im Bericht nach dem Foto.
                    PersonRow(people: people, activeID: $activeID, check: check, siblings: olderChecks)
                    // Lauf 13 (Z1): dieselbe Ware wurde später mit anderen Zutaten geprüft: Hinweis vor dem Urteil.
                    if let later = ShelfInsights.recheckedLater(check, in: all) {
                        Label(CheckDetailView.olderRecipeText(later), systemImage: CheckRow.olderSymbol)
                            .font(theme.font(.subheadline, weight: .semibold))
                            .foregroundStyle(CheckRow.olderColor)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    report(analysis, part: .answer)
                    // Lauf 14 (AB1): Frist ab der neuesten Prüfung gleicher Marke und gleichen Namens.
                    if ShelfInsights.isDue(check, in: all) {
                        VStack(alignment: .leading, spacing: 10) {
                            Label(T("detail.old"), systemImage: "clock.arrow.circlepath")
                                .font(.footnote.weight(.semibold))
                                // Bei schwerer Allergie rot: eine alte Prüfung ist dann keine ruhige Nebensache (D6).
                                .foregroundStyle(person.profile.severity.tracesMatter ? Palette.redInk : Palette.amberInk)
                            // Lauf 12 (Y1): von der alten Prüfung direkt zur Kamera.
                            if let onScan {
                                Button(action: onScan) {
                                    Label(T("shelf.recheck.scan"), systemImage: ShelfView.scanSymbol)
                                }
                                .mainButtonStyle()
                            }
                        }
                    }
                }
                // Lauf 28 (AK3/AK4): Unterkante des Inhalts für „Weiterer Inhalt ↓“.
                .reportsContentEnd(onScreen: isBold)
                .padding(.horizontal, AppLayout.edge)
                .padding(.bottom, 24)
            }
        }
        // Lauf 24 (AB2, Sicherheit): wie nach dem Foto der Hinweis auf weitere Begründungen über der Menüleiste.
        // Lauf 25 (AE1): als eigene Leiste unter dem Inhalt (nie über dem Text), nur solange Begründungen darunter liegen.
        // Lauf 28 (AK3/AK4): auch, solange anderer Inhalt darunter liegt („Weiterer Inhalt ↓“).
        .modifier(ReasonEdgeHint(more: $moreReasons, barTop: isBold ? barTop.map { $0 - CheckDetailView.boldBarEdge } : nil))
        .safeAreaInset(edge: .bottom) {
            if isBold {
                boldBar(proxy)
            } else if moreReasons != .nothing {
                ReasonMoreButton(proxy: proxy, more: moreReasons)
                    .padding(.horizontal, AppLayout.edge)
                    .padding(.vertical, 4)
                    .background(CheckResultView.barBackground)
                    .overlay(alignment: .top) {
                        Rectangle()
                            .fill(Palette.dots)
                            .frame(height: CheckResultView.barLine)
                            .accessibilityHidden(true)
                    }
            }
        }
        }
        .pageGround(isBold)
        .navigationTitle(check.displayName)
        .navigationBarTitleDisplayMode(.inline)
        // Lauf 24 (AB5): Kopfleiste im Papierton wie der Bericht nach dem Foto.
        .toolbarBackground(isBold ? BoldLook.ground : CheckResultView.headerBackground, for: .navigationBar)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                // Eine einzelne Prüfung geht sofort, mit „Rückgängig“; bei mehreren wählt man, welche.
                Button(role: .destructive) {
                    if olderChecks.isEmpty { delete([check]) } else { confirmDelete = true }
                } label: { Image(systemName: "trash") }
                    .accessibilityLabel(T("common.delete"))
            }
        }
        .sheet(isPresented: $correcting) { correction }
        .sheet(isPresented: $showsDetails) {
            if let analysis = check.analysis {
                ReportDetails { report(analysis, part: .details) }
                    .sheet(isPresented: $correctingInDetails) { correction }
            }
        }
        .confirmationDialog(T("detail.delete.title"), isPresented: $confirmDelete, titleVisibility: .visible) {
            // Klar benannt (Lauf 3, G8): "Nur diese Prüfung" oder alle Prüfungen dieses Produkts.
            Button(olderChecks.isEmpty ? T("common.delete") : T("detail.delete.only"), role: .destructive) {
                delete([check])
            }
            if !olderChecks.isEmpty {
                Button(ShelfGroup.deleteButton(count: olderChecks.count + 1), role: .destructive) {
                    delete(olderChecks + [check])
                }
            }
        } message: {
            Text(CheckDetailView.deleteMessage(older: olderChecks.count))
        }
    }

    /// Der Bericht: `.answer` auf der Seite, `.details` in der zweiten Ebene (nur neue Gestaltung).
    private func report(_ analysis: AllergenAnalysis, part: CheckReport.Part) -> CheckReport {
        let previous: Check? = ShelfInsights.previous(of: check, in: all)
        return CheckReport(
            analysis: analysis, profile: person.profile,
            productName: check.productName, brand: check.brand,
            photos: check.photo.flatMap(UIImage.init(data:)).map { [$0] } ?? [],
            changes: previous.flatMap { $0.analysis }.map { ShelfInsights.changes(from: $0, to: analysis, custom: person.profile.custom) },
            previousDate: previous?.date,
            personName: person.isMe ? nil : person.name,
            onCorrect: analysis.kind == .label ? { startCorrection(part) } : nil,
            // Datum steht im Beleg-Kopf (Lauf 5), nicht mehr als eigene Zeile darunter.
            date: check.date,
            // Lauf 9: Querverweis auf die anderen Personen wie direkt nach dem Foto.
            others: people.filter { $0.id != person.id }.map { CrossCheck.make(person: $0, analysis: analysis, theme: theme) },
            onSwitchPerson: { id in activeID = id },
            // Lauf 12 (Y8): der Vermerk nennt die damals gewählte Person, nicht die jetzt gewählte.
            readFor: ReadFor.make(storedID: check.readForID ?? "", storedName: check.readForName ?? "",
                                  active: person, people: people),
            part: part
        )
    }

    /// Ein Blatt kann nur von der Ebene aufgehen, die gerade oben liegt.
    private func startCorrection(_ part: CheckReport.Part) {
        if part == .details { correctingInDetails = true } else { correcting = true }
    }

    @ViewBuilder
    private var correction: some View {
        if let analysis = check.analysis {
            CorrectionView(photo: check.photo.flatMap(UIImage.init(data:)), analysis: analysis) { new in
                check.update(new)
                return context.keep(tells: false)
            }
        }
    }

    static let boldBarEdge: CGFloat = 6

    /// Neue Gestaltung: ruhige Schutzsätze und Zeile zur zweiten Ebene, immer sichtbar über der Menüleiste.
    @ViewBuilder
    private func boldBar(_ proxy: ScrollViewProxy) -> some View {
        if let analysis = check.analysis {
            let verdict: Verdict = AllergenCheck.verdict(for: analysis, profile: person.profile)
            let words: BoldWords = CheckReport.boldWords(verdict, profile: person.profile, personName: person.isMe ? nil : person.name,
                                                         theme: theme)
            VStack(spacing: 4) {
                if moreReasons != .nothing { ReasonMoreButton(proxy: proxy, more: moreReasons, isBold: true) }
                // Wie im Ergebnis nach dem Foto: gemessen ohne „Weiterer Inhalt ↓“.
                VStack(alignment: .leading, spacing: 4) {
                    SafetyFoot(lines: words.quiet)
                    ReportRow(analysis: analysis, verdict: verdict, productName: check.productName) { showsDetails = true }
                }
                .reportsTop($barTop)
            }
            .padding(.horizontal, AppLayout.edge)
            .padding(.vertical, CheckDetailView.boldBarEdge)
            .background(BoldLook.ground)
            .overlay(alignment: .top) {
                Rectangle()
                    .fill(BoldLook.line)
                    .frame(height: CheckResultView.barLine)
                    .accessibilityHidden(true)
            }
        }
    }

    /// Weitere Prüfungen desselben Produkts und derselben Sorte (wie in der Produktliste gruppiert, Lauf 5, K6).
    private var olderChecks: [Check] {
        ShelfGroup.others(of: check, in: all)
    }

    /// Lauf 13 (Z1): Hinweis im Detail einer älteren Rezeptur.
    static func olderRecipeText(_ date: Date) -> String {
        T("detail.older", date.formatted(Date.FormatStyle(date: .abbreviated, time: .omitted).inAppCalendar))
    }

    /// Text der Rückfrage: sagt, ob ältere Prüfungen bleiben.
    static func deleteMessage(older: Int) -> String {
        older == 0 ? T("detail.delete.message.one") : T("detail.delete.message", older)
    }

    private func delete(_ list: [Check]) {
        // Nicht gelöscht: Die Seite bleibt offen, `RootView` sagt es.
        if CheckRemoval.remove(list, in: context) { dismiss() }
    }
}

/// Suchfeld der Produktliste unter dem Titel (Lauf 7, D33-Rest), statt `.searchable` in der Leiste.
struct ShelfSearchField: View {
    @Environment(\.theme) private var theme
    @Binding var text: String

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(Palette.secondaryInk)
                .accessibilityHidden(true)
            TextField(T("shelf.search"), text: $text)
                .font(theme.font(.body))
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .submitLabel(.search)
            if !text.isEmpty {
                Button {
                    text = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(Palette.secondaryInk)
                        .tapArea(13)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(T("shelf.search.clear"))
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        // Lauf 22 (Y8): mindestens so hoch wie der Filter-Knopf daneben.
        .frame(minHeight: ShelfView.filterButtonSize)
        // Lauf 7 (D52): Papier auf dem kühlgrauen Grund (das helle Grau #EEF1F4 hob sich kaum ab).
        .background(Palette.paper, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}

/// Filter der Produktliste. "Meiden" folgt dem Urteil: Spuren zählen nur bei schwerer Allergie.
enum ShelfFilter: String, CaseIterable, Identifiable {
    case all, avoid, nothing
    var id: String { rawValue }
    var title: String { T("shelf.filter.\(rawValue)") }

    func includes(_ verdict: Verdict) -> Bool {
        switch self {
        case .all: return true
        case .avoid: return verdict.avoid
        case .nothing: return verdict.level == .nothingFound
        }
    }
}
