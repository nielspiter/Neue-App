import SwiftUI
import SwiftData
import PhotoCore

/// Reiter „Ich“: die Zahl der eigenen Fänge, darunter die letzten zwölf Fische nach Länge an einer Latte, dann ruhige Zeilen. Zielfische, Lieblingsköder,
/// Bundesland und Sprache haben eigene Seiten. Danach Abo, Datenschutz und Löschen aus dem Kern. Keine Zeichen, Werte rechts in einer Farbe.
struct ProfileScreen: View {
    enum MeLink: Hashable {
        case log, records, backup, targets, baits, calendar, place
        /// Ein Fang aus dem Fangbuch. Eigener Schritt im Pfad: Als `navigationDestination(item:)` auf der schon geöffneten Seite
        /// kann SwiftUI die Seite unter Last endlos neu erzeugen, sie bliebe weiß.
        case entry(Catch)
    }

    @Environment(\.modelContext) private var context
    @Environment(CoreServices.self) private var core
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query(sort: \Catch.date, order: .reverse) private var catches: [Catch]
    @State private var path: [MeLink] = []
    @Environment(BadgeStore.self) private var badges
    @AppStorage(FangLanguage.key) private var language = ""
    @State private var profile = AnglerProfile(answers: OnboardingStore.load())
    /// Sorgt dafür, dass eine geänderte eigene Regel sofort in der Zeile steht.
    @AppStorage(ClubRules.storageKey) private var clubRaw = ""
    @State private var editedRule: FishSpecies?
    /// Bisherige oder neue Gestaltung (nur in Testversionen wählbar).
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    let onScan: () -> Void

    private var clubRules: [(FishSpecies, ClubRule)] {
        guard !clubRaw.isEmpty else { return [] }
        return FishSpecies.selectable.compactMap { species in ClubRules.rule(for: species).map { (species, $0) } }
    }

    /// Kopf: „12 Fänge“, rechts „7 Arten“ und „seit April 2026“, darunter die eigenen Fische. Ohne Fänge ein Satz zum Anfangen.
    private var summaryHeader: some View {
        let large = typeSize.isAccessibilitySize
        let layout = large ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4)) : AnyLayout(HStackLayout(alignment: .bottom))
        return VStack(alignment: .leading, spacing: 0) {
            FangTabTitle(text: T("tab.me"), subtitle: catches.isEmpty ? T("me.summary.empty") : nil, onScan: onScan)
            if let since = Self.since(catches) {
                layout {
                    BigNumber(number: String(catches.count), unit: T("me.count.unit", catches.count), size: large ? 68 : 76)
                    if !large { Spacer(minLength: 8) }
                    VStack(alignment: large ? .leading : .trailing, spacing: 0) {
                        Text(T("records.species.count", CatchInsights.speciesCount(catches)))
                        Text(T("me.since", since))
                    }
                    .font(FangStyle.font(15))
                    .foregroundStyle(FangStyle.sub)
                    .padding(.bottom, large ? 0 : 6)
                }
                .padding(.top, 10)
                .accessibilityElement(children: .combine)
                if !large {
                    if let text = Self.shoalText(catches) {
                        Text(text).font(FangStyle.font(15)).foregroundStyle(FangStyle.sub).padding(.top, 8)
                    }
                    OwnShoal(catches: catches).padding(.top, 14)
                }
                Button(T("me.log.open")) { path.append(.log) }
                    .buttonStyle(FangSoftButtonStyle())
                    .padding(.top, 18)
            }
        }
    }

    /// Seitlicher Rand der Listenzeilen, die der Kern selbst zeichnet.
    nonisolated static let listInset: CGFloat = 16

    /// Monat des ersten Fangs („April 2026“), ohne Fänge `nil`.
    static func since(_ catches: [Catch]) -> String? {
        catches.map(\.date).min()?.formatted(.dateTime.month(.wide).year().locale(FangLanguage.locale).local(WaterTime.calendar))
    }

    /// „11 am Lineal, 1 ohne Länge“: warum weniger Fische hängen, als oben gezählt sind. Hängen alle da, `nil` (reine Logik, getestet).
    static func shoalText(_ catches: [Catch]) -> String? {
        let hung = OwnShoal(catches: catches).fish.count
        guard hung > 0, hung < catches.count else { return nil }
        let without = catches.filter { $0.lengthCm <= 0 }.count
        guard hung + without == catches.count else { return T("me.shoal.latest", hung) }
        return CatchTable.list(T("me.shoal.hung", hung), T("me.shoal.without", without))
    }

    /// „Hecht, 78 cm“: der längste gemessene Fang mit bestätigter Art, sonst leer.
    static func longest(_ catches: [Catch]) -> String {
        guard let best = catches.filter(\.countsAsRecord).max(by: { $0.lengthCm < $1.lengthCm }) else { return "" }
        return CatchTable.list(best.displaySpecies, CatchInsights.cm(best.lengthCm).glued)
    }

    var body: some View {
        NavigationStack(path: $path) {
            CoreSettingsView(appSectionFirst: true, onDeleteAllData: deleteAll) {
                Section {
                    summaryHeader
                        .padding(.top, 10)
                        .padding(.bottom, 18)
                        .meRow()
                    mainRows
                }
                .listRowBackground(FangStyle.paper)
                rulesSection.listRowBackground(FangStyle.paper)
                if LookVariant.isTestBuild { lookSection.listRowBackground(FangStyle.paper) }
            }
            .listStyle(.plain)
            // Die Zeilen des Kerns haben 16 pt Rand; mit diesen 4 beginnen sie, wo Titel und eigene Zeilen beginnen.
            .padding(.horizontal, FangStyle.gutter - ProfileScreen.listInset)
            .environment(\.defaultMinListRowHeight, 49)
            // Alle Zeilen ohne Zeichen, auch die des Kerns: eine Liste, ein Rand.
            .labelStyle(.titleOnly)
            .scrollContentBackground(.hidden)
            .fangBackground()
            .fangTopBar(line: false)
            .navigationTitle(T("tab.me"))
            .toolbar(.hidden, for: .navigationBar)
            .sheet(item: $editedRule) { ClubRuleEditor(species: $0) }
            .onAppear {
                // Nach dem Einlesen einer Sicherung stehen Bundesland, Zielfische und Köder neu im Speicher.
                profile = AnglerProfile(answers: OnboardingStore.load())
                if let link = ScreenshotSupport.startLink, path.isEmpty { path = ScreenshotSupport.startPath(link, context: context) }
            }
            .navigationDestination(for: MeLink.self) { link in
                switch link {
                case .log: LogView(onScan: onScan, embedded: true, onEntry: { open(.entry($0)) }, onBackup: { open(.backup) })
                case .records: RecordsView(onScan: onScan)
                case .backup: BackupView()
                case .entry(let item): CatchDetailView(item: item)
                case .calendar: SeasonCalendarView(region: profile.region, targets: profile.targets)
                case .place: placePage
                case .targets:
                    ChoicePage(title: T("profile.section.targets"), footer: profile.region.hasProvenRules ? T("profile.targets.footer") : nil,
                               items: FishSpecies.targets, selection: $profile.targets, species: { $0 }, name: \.title)
                case .baits:
                    ChoicePage(title: T("profile.section.baits"), footer: T("profile.baits.footer"),
                               items: Bait.allCases.filter { $0 != .other }, selection: $profile.baits, species: { _ in nil }, name: \.title)
                }
            }
            .onChange(of: profile) { _, new in
                var answers = OnboardingStore.load()
                new.apply(to: &answers)
                OnboardingStore.save(answers)
                // Neues Bundesland ohne belegte Schonzeit: Der Schalter verschwindet, also auch die alten Termine.
                if !new.region.hasProvenRules, UserDefaults.standard.bool(forKey: SeasonReminders.enabledKey) {
                    Task { await SeasonReminders.reschedule(profile: new, port: .silent) }
                }
            }
        }
    }

    @ViewBuilder private var mainRows: some View {
        // Mit Fängen führt der Knopf unter den Fischen ins Fangbuch.
        if catches.isEmpty { link(T("me.log"), String(catches.count), .log) }
        link(T("me.records.short"), Self.longest(catches), .records)
        link(T("profile.section.targets"), String(profile.targets.count), .targets)
        // Der Stand der Gratis-Fotos steht dabei; wer das Abo hat, braucht die Zeile nicht.
        if !core.purchases.hasAccess {
            Button { core.isPaywallPresented = true } label: { valueRow(T("me.plus"), FreePhotos.text(core), symbol: "chevron.right") }
                .meRow()
        }
        link(T("backup.title"), "", .backup)
        link(T("me.place"), profile.region.title, .place)
    }

    /// Bundesland und Sprache stellt man einmal ein, darum liegen sie auf einer eigenen Seite.
    private var placePage: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                choice(T("profile.region"), profile.region.title) {
                    Picker(T("profile.region"), selection: $profile.region) {
                        ForEach(FishingRegion.allCases) { Text($0.title).tag($0) }
                    }
                }
                choice(T("settings.language"), language.isEmpty ? T("settings.language.system") : FangLanguage.nativeName(language)) {
                    Picker(T("settings.language"), selection: $language) {
                        Text(T("settings.language.system")).tag("")
                        ForEach(FangLanguage.codes, id: \.self) { Text(FangLanguage.nativeName($0)).tag($0) }
                    }
                }
            }
            .buttonStyle(.plain)
            .padding(.horizontal, FangStyle.gutter)
            .padding(.top, 6)
        }
        .fangBackground()
        .fangSubpage(T("me.place"))
    }

    /// Legt eine Seite über die offene; ein Doppeltipp legt keine zweite gleiche darüber.
    static func path(_ path: [MeLink], adding link: MeLink) -> [MeLink] {
        path.last == link ? path : path + [link]
    }

    private func open(_ link: MeLink) { path = Self.path(path, adding: link) }

    /// Zeile, die eine Seite öffnet. Eigener Pfeil statt dem der Liste, damit alle Zeilen am selben Rand enden.
    private func link(_ title: String, _ value: String, _ target: MeLink) -> some View {
        Button { path.append(target) } label: { valueRow(title, value, symbol: "chevron.right") }
            .meRow()
    }

    /// Zeile mit Auswahl aus einem Menü.
    private func choice<Options: View>(_ title: String, _ value: String, @ViewBuilder options: () -> Options) -> some View {
        Menu(content: options) { valueRow(title, value, symbol: "chevron.up.chevron.down") }
            .meRow()
    }

    /// Nur in Testversionen: bisherige oder neue Gestaltung.
    private var lookSection: some View {
        Section {
            choice(T("look.title"), (LookVariant(rawValue: lookRaw) ?? .classic).title) {
                Picker(T("look.title"), selection: $lookRaw) {
                    ForEach(LookVariant.allCases) { Text($0.title).tag($0.rawValue) }
                }
            }
        }
    }

    private var rulesSection: some View {
        Section {
            // Überschrift und Hinweis sind eigene Zeilen: So beginnen sie genau dort, wo die Zeilen beginnen.
            FangLabel(T("me.section.rules"))
                .padding(.top, 24)
                .padding(.bottom, 4)
                .meRow()
            link(T("profile.section.baits"), String(profile.baits.count), .baits)
            link(T("calendar.title"), "", .calendar)
            // Ohne belegte Schonzeit gibt es keine Erinnerung, also auch keinen Schalter.
            if profile.region.hasProvenRules {
                SeasonReminderToggle(profile: profile)
                    .padding(.vertical, 8)
                    .frame(maxWidth: .infinity, minHeight: 49, alignment: .leading)
                    .overlay(alignment: .bottom) { Rectangle().fill(FangStyle.hairline).frame(height: FangStyle.hair) }
                    .meRow()
            }
            ForEach(clubRules, id: \.0) { entry in
                Button { editedRule = entry.0 } label: {
                    valueRow(T("me.club", entry.0.title), entry.1.summary, symbol: "chevron.right")
                }
                .meRow()
            }
            VStack(alignment: .leading, spacing: 8) {
                if let table = RulesTables.table(for: profile.region) {
                    Link(destination: table.sourceURL) {
                        Text(table.coverageText)
                            .multilineTextAlignment(.leading)
                            .frame(minHeight: 44, alignment: .leading)
                            .contentShape(Rectangle())
                    }
                    .foregroundStyle(FangStyle.chartreuse)
                } else {
                    Text(T("rules.notVerified", profile.region.phrase))
                }
                Text(T("me.book.footer"))
            }
            .font(FangStyle.font(13))
            .foregroundStyle(FangStyle.sub)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, 12)
            .padding(.bottom, 8)
            .meRow()
        }
    }

    private func valueRow(_ title: String, _ value: String, symbol: String?) -> some View {
        HStack(spacing: 10) {
            FangStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(title).font(FangStyle.text(.body)).foregroundStyle(FangStyle.ink)
                Spacer(minLength: 0)
                if !value.isEmpty {
                    Text(value).font(FangStyle.text(.body)).foregroundStyle(FangStyle.sub).monospacedDigit()
                        .multilineTextAlignment(typeSize.isAccessibilitySize ? .leading : .trailing)
                }
            }
            if let symbol { FangChevron(symbol: symbol) }
        }
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity, minHeight: 49, alignment: .leading)
        .overlay(alignment: .bottom) { Rectangle().fill(FangStyle.hairline).frame(height: FangStyle.hair) }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private func deleteAll() {
        do {
            try CatchStore.deleteEverything(context: context, badges: badges)
            FangLanguage.syncSystem()
        } catch {
            UserDefaults.standard.set(true, forKey: LocalData.deleteFailedKey)
        }
    }
}

/// Lage der eigenen Fische auf „Ich“: alle im selben Maßstab, der längste links, in einer oder zwei Reihen. Reine Logik, getestet.
enum ShoalMath {
    /// So viele der letzten Fänge hängen dort.
    static let most = 12
    /// Platz für Zahlen und Latte links.
    static let left: CGFloat = 40
    /// Kleinste Luft zwischen zwei Fischen: Kein Fisch überdeckt einen anderen.
    static let gap: CGFloat = 4

    /// Punkte je Zentimeter: Der längste Fisch ist 170 Punkte lang, ein einzelner kleiner nicht größer als 3 Punkte je Zentimeter.
    static func scale(longest: Double) -> CGFloat { min(170 / CGFloat(max(longest, 1)), 3) }

    /// Verteilt die Fische der Reihe nach auf Anschläge, jeder bekommt seine volle Breite.
    static func rows(_ widths: [CGFloat], room: CGFloat) -> [Range<Int>] {
        var rows: [Range<Int>] = []
        var start = 0
        var used: CGFloat = 0
        for (index, width) in widths.enumerated() {
            if index > start, used + gap + width > room {
                rows.append(start..<index)
                start = index
                used = width
            } else {
                used += (index > start ? gap : 0) + width
            }
        }
        if start < widths.count { rows.append(start..<widths.count) }
        return rows
    }

    /// Zwei Reihen teilen die Fische so, dass beide möglichst gleich voll sind, statt einer vollen und einer fast leeren.
    static func balanced(_ widths: [CGFloat], rows: [Range<Int>]) -> [Range<Int>] {
        guard rows.count == 2 else { return rows }
        func used(_ row: Range<Int>) -> CGFloat { widths[row].reduce(0, +) + gap * CGFloat(row.count - 1) }
        func fuller(_ cut: Int) -> CGFloat { max(used(0..<cut), used(cut..<widths.count)) }
        let cut = (1..<widths.count).min { fuller($0) < fuller($1) } ?? rows[0].upperBound
        return [0..<cut, cut..<widths.count]
    }

    /// Maßstab und Reihen. Passen nicht alle nebeneinander, hängen sie kleiner an zwei Anschlägen; nur sehr viele breite brauchen drei.
    static func plan(_ lengths: [Double], ratios: [CGFloat], room: CGFloat) -> (scale: CGFloat, rows: [Range<Int>]) {
        let full = scale(longest: lengths.max() ?? 0)
        func hung(_ scale: CGFloat) -> [Range<Int>] {
            let widths: [CGFloat] = zip(lengths, ratios).map { CGFloat($0) * scale * $1 }
            return balanced(widths, rows: rows(widths, room: room))
        }
        let single = hung(full)
        if single.count <= 1 { return (full, single) }
        for share in [0.82, 0.76, 0.7] as [CGFloat] where hung(full * share).count <= 2 {
            return (full * share, hung(full * share))
        }
        return (full * 0.7, hung(full * 0.7))
    }

    /// Linke Kante je Fisch einer Reihe, dazwischen höchstens `most` Punkte Luft.
    static func starts(_ widths: [CGFloat], room: CGFloat, most: CGFloat = 14) -> [CGFloat] {
        guard widths.count > 1 else { return widths.map { _ in 0 } }
        let free = room - widths.reduce(0, +)
        let space = min(max(free / CGFloat(widths.count - 1), 0), most)
        var x: CGFloat = 0
        return widths.map { width in
            defer { x += width + space }
            return x
        }
    }
}

/// Die letzten zwölf Fänge mit Länge hängen nach Größe an der Latte, alle im selben Maßstab und keiner über dem anderen. Vorgelesen werden
/// Zahl und Rekord darüber und darunter.
struct OwnShoal: View {
    let fish: [Catch]
    @State private var width: CGFloat = 353

    init(catches: [Catch]) {
        let measured = catches.filter { $0.lengthCm > 0 }.prefix(ShoalMath.most)
        fish = measured.sorted { $0.lengthCm > $1.lengthCm }
    }

    var body: some View {
        if !fish.isEmpty {
            let plan = ShoalMath.plan(fish.map(\.lengthCm), ratios: fish.map { FishPicture.of($0).ratio }, room: width - ShoalMath.left)
            VStack(alignment: .leading, spacing: 8) {
                ForEach(plan.rows, id: \.lowerBound) { row in
                    shelf(Array(fish[row]), scale: plan.scale, air: plan.rows.count > 1 ? 24 : 14)
                }
            }
            .frame(maxWidth: .infinity, alignment: .topLeading)
            .readsWidth($width)
            .accessibilityHidden(true)
        }
    }

    /// Eine Reihe an ihrem eigenen Anschlag. `air`: größte Luft zwischen zwei Fischen; mehrere Reihen füllen damit ihre Breite.
    private func shelf(_ items: [Catch], scale: CGFloat, air: CGFloat) -> some View {
        let widths = items.map { CGFloat($0.lengthCm) * scale * FishPicture.of($0).ratio }
        let starts = ShoalMath.starts(widths, room: width - ShoalMath.left, most: air)
        return ZStack(alignment: .topLeading) {
            ShoalScale(top: HangMath.shelfTop(items.first?.lengthCm ?? 0), scale: scale)
            ForEach(Array(items.enumerated()), id: \.offset) { index, item in
                HungFish(picture: .of(item), length: CGFloat(item.lengthCm) * scale)
                    .offset(x: ShoalMath.left + starts[index], y: HangMath.zero)
            }
        }
        .frame(maxWidth: .infinity, alignment: .topLeading)
    }
}

/// Die Latte neben den eigenen Fischen, im Seitenrand der Liste: Anschlag oben, Striche alle fünf, Zahlen alle zwanzig Zentimeter.
private struct ShoalScale: View {
    let top: Double
    let scale: CGFloat

    var body: some View {
        let copy = self
        Canvas { context, size in copy.draw(&context, size) }
            .frame(height: HangMath.zero + CGFloat(top) * scale + HangingScale.foot)
            .frame(maxWidth: .infinity)
    }

    private func draw(_ context: inout GraphicsContext, _ size: CGSize) {
        let line: CGFloat = 24
        context.fill(Path(CGRect(x: line, y: 0, width: 1, height: HangMath.zero + CGFloat(top) * scale)), with: .color(FangStyle.tick))
        for cm in stride(from: 5, through: Int(top), by: 5) {
            let y = HangMath.zero + CGFloat(cm) * scale
            let major = cm % 20 == 0
            context.fill(Path(CGRect(x: line, y: y - 0.5, width: major ? 12 : 6, height: 1)), with: .color(FangStyle.tick))
            if major {
                let number = Text(String(cm)).font(.system(size: 13).monospacedDigit()).foregroundColor(FangStyle.sub)
                context.draw(number, at: CGPoint(x: line - 7, y: y), anchor: .trailing)
            }
        }
        context.fill(Path(CGRect(x: 0, y: 0, width: size.width, height: 2)), with: .color(FangStyle.ink))
    }
}

private extension View {
    /// Zeile ohne Systemlinie, am Rand der Kern-Zeilen.
    func meRow() -> some View {
        buttonStyle(.plain)
            .listRowInsets(EdgeInsets(top: 0, leading: ProfileScreen.listInset, bottom: 0, trailing: ProfileScreen.listInset))
            .listRowSeparator(.hidden)
    }
}

/// Auswahl mehrerer Dinge auf eigener Seite (Zielfische, Lieblingsköder): große Zeilen, Haken rechts, Fische mit Zeichnung.
struct ChoicePage<Item: Hashable>: View {
    let title: String
    let footer: String?
    let items: [Item]
    @Binding var selection: [Item]
    /// Fisch zur Zeile, `nil` = nur Text.
    let species: (Item) -> FishSpecies?
    let name: (Item) -> String

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                if let footer {
                    Text(footer)
                        .font(FangStyle.font(15))
                        .foregroundStyle(FangStyle.sub)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.bottom, 10)
                }
                ForEach(items, id: \.self) { item in
                    row(item)
                }
            }
            .padding(.horizontal, FangStyle.gutter)
            .padding(.top, 14)
            .padding(.bottom, 24)
        }
        .fangBackground()
        .fangSubpage(title)
    }

    private func row(_ item: Item) -> some View {
        let chosen = selection.contains(item)
        return Button {
            Haptics.tick()
            if chosen { selection.removeAll { $0 == item } } else { selection.append(item) }
        } label: {
            HStack(spacing: 14) {
                if let fish = species(item) { FishThumb(picture: .drawing(.of(fish))) }
                Text(name(item)).font(FangStyle.text(.body, bold: chosen)).wholeWords(name(item))
                Spacer(minLength: 0)
                Image(systemName: "checkmark")
                    .font(.body.weight(.semibold))
                    .foregroundStyle(FangStyle.chartreuse)
                    .opacity(chosen ? 1 : 0)
            }
            .foregroundStyle(FangStyle.ink)
            .frame(minHeight: 56)
            .padding(.vertical, 6)
            .overlay(alignment: .bottom) { Rectangle().fill(FangStyle.hairline).frame(height: FangStyle.hair) }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(chosen ? .isSelected : [])
    }
}

/// Was die App neben den Fängen auf dem iPhone merkt.
enum LocalData {
    /// Wird mit „Alle Daten löschen“ entfernt. Die Zähler der Bestimmungen (`AnalysisQuota`) bleiben, das sagt der Löschdialog.
    static let keys = [WaterView.waterKey, Bait.storageKey, ClubRules.storageKey, ClubRules.damagedKey, saveFailedKey, SeasonReminders.enabledKey, FangLanguage.key,
                       LookVariant.storageKey]

    /// Merker für die Meldung „Nicht gelöscht“ (nur bis zum Schließen der Meldung an).
    static let deleteFailedKey = "fangbuch.deleteFailed"
    /// Merker für „Nicht gespeichert“: Beim Verlassen eines Fangs ist dessen Seite schon weg, darum meldet es die App oben.
    static let saveFailedKey = "fangbuch.saveFailed"

    static func clear(_ defaults: UserDefaults = .standard) {
        for key in keys { defaults.removeObject(forKey: key) }
    }
}
