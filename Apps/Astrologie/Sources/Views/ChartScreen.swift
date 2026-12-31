import SwiftUI
import SwiftData
import PhotoCore

/// „Mein Horoskop“ (SOLL P1, Bildschirm 2): Geburtsrad, darunter Sonne, Mond, Aszendent in einer Zeile; alle Stellungen auf Wunsch.
/// Darunter Vergleiche mit Freunden (SOLL P5, V4).
struct ChartScreen: View {
    let birth: BirthData?
    let onSetup: () -> Void
    @AppStorage(HouseChoice.key) private var houses = Ephemeris.HouseSystem.placidus.rawValue
    @State private var selected: Planet?
    @State private var showAll = UserDefaults.standard.bool(forKey: "shotAllPositions")
    /// Aufgetippte Zeile für Aszendent oder Himmelsmitte.
    @State private var openPoint: String?
    @State private var path = NavigationPath()
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Query(sort: \Companion.createdAt) private var companions: [Companion]

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if let birth {
                        content(birth)
                    } else {
                        VStack(alignment: .leading, spacing: 18) {
                            PageTitle(text: T("tab.chart"))
                            SetupCard(onSetup: onSetup)
                        }
                        .padding(.horizontal, Ink.gutter)
                    }
                }
                .padding(.bottom, 24)
            }
            .defaultScrollAnchor(ShotArgs.anchor)
            .clearsTabBar()
            .background(Ink.sheet.ignoresSafeArea())
            .coversStatusBar()
            .modifier(UndoHost())
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: Companion.self) { companion in
                if let birth { CompareDetail(mine: birth, companion: companion) }
            }
        }
        .onChange(of: companions.count, initial: true) { _, _ in
            // Nur für Bildschirmfotos (`-shotCompare YES`): ersten Vergleich öffnen.
            if UserDefaults.standard.bool(forKey: "shotCompare"), path.isEmpty, let first = companions.first { path.append(first) }
        }
    }

    @ViewBuilder private func content(_ birth: BirthData) -> some View {
        let system = Ephemeris.HouseSystem(rawValue: houses) ?? .placidus
        let chart = NatalChart(birth: birth, system: system)
        VStack(alignment: .leading, spacing: 4) {
            PageTitle(text: T("chart.title"))
            Text(DateText.birth(birth)).font(InkFont.text(15)).foregroundStyle(Ink.mute)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, Ink.gutter)
        BirthWheel(chart: chart, showsAll: showAll, selected: $selected, resting: .sun).padding(.top, 14)
        VStack(alignment: .leading, spacing: 0) {
            meaning(chart).padding(.bottom, 8)
            BigThree(chart: chart, birth: birth)
            if chart.ascendant == nil {
                Text(T("chart.notime")).font(InkFont.small()).foregroundStyle(Ink.mute)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.vertical, 10)
            }
            positions(chart, birth: birth, system: system)
            CompareSection(myBirth: birth).padding(.top, 28)
        }
        .padding(.horizontal, Ink.gutter)
    }

    /// Deutung des hervorgehobenen Planeten, direkt unter dem Rad; bis zum ersten Antippen ist es die Sonne.
    private func meaning(_ chart: NatalChart) -> some View {
        let body = selected ?? .sun
        return VStack(spacing: 4) {
            Text(TransitText.meaning(chart, body))
                .font(InkFont.text(17)).foregroundStyle(Ink.ink)
            if selected == nil { Text(T("chart.wheel.hint")).font(InkFont.small()).foregroundStyle(Ink.mute) }
        }
        .multilineTextAlignment(.center)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity)
    }

    // MARK: Alle Stellungen

    private func positions(_ chart: NatalChart, birth: BirthData, system: Ephemeris.HouseSystem) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Button {
                withAnimation(reduceMotion ? nil : .easeOut(duration: 0.2)) { showAll.toggle() }
            } label: {
                HStack {
                    Text(T("chart.all")).font(InkFont.text(17)).foregroundStyle(Ink.ink)
                    Spacer()
                    RowArrow(systemImage: showAll ? "chevron.up" : "chevron.down")
                }
                .frame(minHeight: 54)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            if showAll {
                ForEach(DailyReading.bodies + [.node], id: \.self) { body in
                    if let longitude = chart.positions[body]?.longitude {
                        row(TransitText.meaning(chart, body), fine: ChartText.fine(chart, body, longitude), isOpen: selected == body,
                            glyph: body) { selected = selected == body ? nil : body }
                    }
                }
                if let asc = chart.ascendant {
                    row(ChartText.ascendant(asc), fine: ChartText.point(T("chart.asc"), asc), isOpen: openPoint == "asc") {
                        openPoint = openPoint == "asc" ? nil : "asc"
                    }
                }
                if let mc = chart.midheaven {
                    row(ChartText.midheaven(mc), fine: ChartText.point(T("chart.mc"), mc), isOpen: openPoint == "mc") {
                        openPoint = openPoint == "mc" ? nil : "mc"
                    }
                }
                if chart.houses != nil {
                    Text(T(houseNote(birth: birth, system: system))).font(InkFont.small()).foregroundStyle(Ink.mute).padding(.top, 12)
                }
            }
        }
    }

    private func houseNote(birth: BirthData, system: Ephemeris.HouseSystem) -> String {
        let used = Ephemeris.usedSystem(system, latitude: birth.latitude)
        if used != system { return "chart.houses.polar" }
        return used == .placidus ? "chart.houses.note" : "chart.houses.whole"
    }

    /// Eine Zeile ist ein ganzer Satz; Grad und Haus stehen erst nach dem Antippen darunter.
    private func row(_ sentence: String, fine: String, isOpen: Bool, glyph: Planet? = nil, tap: @escaping () -> Void) -> some View {
        Button {
            withAnimation(reduceMotion ? nil : .easeOut(duration: 0.2)) { tap() }
        } label: {
            VStack(alignment: .leading, spacing: 6) {
                HStack(alignment: .firstTextBaseline, spacing: 10) {
                    if let glyph { AstroGlyph(planet: glyph, size: 18).alignmentGuide(.firstTextBaseline) { $0[.bottom] - 3 } }
                    VStack(alignment: .leading, spacing: 4) {
                        Text(sentence).font(InkFont.text(17)).foregroundStyle(Ink.ink)
                        if isOpen { Text(fine).font(InkFont.small()).foregroundStyle(Ink.mute) }
                    }
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                }
                Hairline().padding(.top, 6)
            }
            .padding(.top, 10)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isOpen ? .isSelected : [])
    }
}

/// Sätze und Kleingedrucktes der Stellungen.
enum ChartText {
    /// „14° Zwillinge, 3. Haus“. Ohne Geburtszeit kein Grad beim Mond (er läuft bis zu 15° am Tag), dann nur die möglichen Zeichen.
    static func fine(_ chart: NatalChart, _ body: Planet, _ longitude: Double) -> String {
        let open = chart.reliable[body] == nil || chart.uncertainSigns[body] != nil
        let value = open ? TransitText.signs(chart.signs(of: body)) : TransitText.degree(longitude)
        let house = chart.house(of: longitude).map { T("chart.house", $0) }
        return [TransitText.body(body), value, house].compactMap { $0 }.joined(separator: ", ")
    }

    static func point(_ name: String, _ longitude: Double) -> String { name + ", " + TransitText.degree(longitude) }

    static func ascendant(_ longitude: Double) -> String {
        T("chart.in", T("chart.asc"), TransitText.sign(TransitText.sign(of: longitude))) + ". " + T("chart.asc.meaning")
    }

    static func midheaven(_ longitude: Double) -> String {
        T("chart.mc.meaning", TransitText.sign(TransitText.sign(of: longitude)))
    }
}

/// Sonne, Mond und Aszendent als Zeilen; Antippen sagt, wofür sie stehen.
struct BigThree: View {
    let chart: NatalChart
    let birth: BirthData
    @State private var open: String?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(spacing: 0) {
            row("sun", title: T("chart.in", T("body.sun"), TransitText.signs(chart.signs(of: .sun))), note: T("chart.pillar.sun"),
                text: TransitText.meaning(chart, .sun)) { AstroGlyph(planet: .sun, size: 20) }
            row("moon", title: T("chart.in", T("body.moon"), TransitText.signs(chart.signs(of: .moon))), note: T("chart.pillar.moon"),
                text: TransitText.meaning(chart, .moon)) { AstroGlyph(planet: .moon, size: 20) }
            if let longitude = chart.ascendant {
                let edge = AscendantEdge(birth: birth)
                row("asc", title: T("chart.in", T("chart.asc"), TransitText.sign(Sign(longitude: longitude))),
                    note: [T("chart.pillar.asc"), edge?.note].compactMap { $0 }.joined(separator: " "),
                    text: [T("chart.asc.meaning"), edge?.text].compactMap { $0 }.joined(separator: " ")) {
                    Image(systemName: "arrow.left").font(.system(size: 16, weight: .semibold)).foregroundStyle(Ink.midnight).accessibilityHidden(true)
                }
            }
        }
    }

    private func row<Mark: View>(_ id: String, title: String, note: String, text: String, @ViewBuilder mark: () -> Mark) -> some View {
        let isOpen = open == id
        let icon = mark()
        return VStack(spacing: 0) {
            Button {
                withAnimation(reduceMotion ? nil : .easeOut(duration: 0.2)) { open = isOpen ? nil : id }
            } label: {
                HStack(spacing: 12) {
                    icon.frame(width: 22)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(title).font(InkFont.text(17, weight: .semibold)).foregroundStyle(Ink.ink)
                        Text(note).font(InkFont.small()).foregroundStyle(Ink.mute)
                        if isOpen { Text(text).font(InkFont.text(15)).foregroundStyle(Ink.ink).padding(.top, 4) }
                    }
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 8)
                    RowArrow(systemImage: isOpen ? "chevron.up" : "chevron.down")
                }
                .padding(.vertical, 8)
                .frame(minHeight: 58)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .combine)
            Hairline()
        }
    }
}

/// Der Aszendent wandert in vier Minuten um etwa ein Grad. Liegt eine Zeichengrenze innerhalb von fünf Minuten, sagt die App das dazu.
struct AscendantEdge: Equatable {
    /// Das Nachbarzeichen und ob der Aszendent noch davor steht.
    let neighbour: Sign
    let isBefore: Bool

    init?(birth: BirthData) {
        guard birth.timeKnown else { return nil }
        func sign(_ minutes: Double) -> Sign {
            let jd = Ephemeris.julianDay(birth.instant.addingTimeInterval(minutes * 60))
            return Sign(longitude: Ephemeris.angles(jdUT: jd, latitude: birth.latitude, longitude: birth.longitude).ascendant)
        }
        let now = sign(0), later = sign(5), earlier = sign(-5)
        if later != now {
            self.init(neighbour: later, isBefore: true)
        } else if earlier != now {
            self.init(neighbour: earlier, isBefore: false)
        } else {
            return nil
        }
    }

    init(neighbour: Sign, isBefore: Bool) {
        self.neighbour = neighbour
        self.isBefore = isBefore
    }

    var note: String { T(isBefore ? "chart.asc.before" : "chart.asc.after", TransitText.sign(neighbour)) }
    var text: String { T("chart.asc.edge", TransitText.sign(neighbour)) }
}

// MARK: Vergleiche

/// Vergleiche (SOLL P5/V4): Personen eintippen, Synastrie auf dem Gerät, ohne Einzelkauf.
struct CompareSection: View {
    let myBirth: BirthData
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Environment(CoreServices.self) private var core
    @Environment(UndoCenter.self) private var undo: UndoCenter?
    @Query(sort: \Companion.createdAt) private var companions: [Companion]
    @State private var adding = false
    @State private var saveFailed = false
    /// Gratis: 2 Vergleiche (Bezahlseite, SOLL 2); mit Plus alle.
    static let freeCompanions = 2

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(T("compare.title")).font(InkFont.text(20, weight: .semibold)).foregroundStyle(Ink.ink).accessibilityAddTraits(.isHeader)
            if companions.isEmpty {
                Text(T("compare.empty")).font(InkFont.text(15)).foregroundStyle(Ink.mute).fixedSize(horizontal: false, vertical: true)
            }
            ForEach(companions) { companion in
                NavigationLink(value: companion) {
                    HStack {
                        Text(companion.displayName).font(InkFont.text(17)).foregroundStyle(Ink.ink)
                        Spacer()
                        if let birth = companion.birth {
                            Text(TransitText.signs(NatalChart(birth: birth).signs(of: .sun))).font(InkFont.small()).foregroundStyle(Ink.mute)
                        }
                        RowArrow()
                    }
                    .frame(minHeight: 54)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                Hairline()
            }
            InkLink(title: T("compare.add"), systemImage: "plus") {
                // Wer neu eingibt, holt nichts mehr zurück: Sonst stünden gratis mehr als zwei Personen da.
                undo?.clear()
                if companions.count < Self.freeCompanions || core.purchases.hasAccess { adding = true } else { core.isPaywallPresented = true }
            }
        }
        .sheet(isPresented: $adding) {
            CompanionForm { birth in
                let person = Companion(name: birth.name, birth: birth)
                context.insert(person)
                do {
                    try context.save()
                    adding = false
                    Achievements.evaluate(days: 0, companions: companions.count + 1, badges: badges)
                } catch {
                    context.delete(person)
                    saveFailed = true
                }
            } onCancel: {
                adding = false
            }
            // Im Blatt: Klappt das Sichern nicht, bleibt es mit allen Angaben offen.
            .alert(T("diary.save.failed"), isPresented: $saveFailed) { Button("OK", role: .cancel) {} }
        }
    }
}

extension Companion {
    var displayName: String { name.isEmpty ? T("compare.someone") : name }
}

/// Eingabe einer Person zum Vergleich, neu oder zum Ändern: dieselben Felder wie bei den eigenen Daten; der Ort ist nur mit Uhrzeit nötig.
struct CompanionForm: View {
    let title: String
    let onSave: (BirthData) -> Void
    let onCancel: () -> Void
    @State private var draft: BirthDraft
    private let initial: BirthDraft

    init(existing: BirthData? = nil, onSave: @escaping (BirthData) -> Void, onCancel: @escaping () -> Void) {
        title = T(existing == nil ? "compare.add" : "diary.edit")
        self.onSave = onSave
        self.onCancel = onCancel
        let start = existing.map(BirthDraft.init(birth:)) ?? BirthDraft(timeKnown: false)
        initial = start
        _draft = State(initialValue: start)
    }

    var body: some View {
        NavigationStack {
            BirthForm(draft: $draft, note: T("compare.form.note"), needsPlace: false)
                .background(Ink.sheet.ignoresSafeArea())
                .navigationTitle(title)
                .navigationBarTitleDisplayMode(.inline)
                // Angefangene Angaben gehen nicht durch Wegwischen verloren; „Abbrechen“ schließt.
                .interactiveDismissDisabled(draft != initial)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel"), action: onCancel) }
                    ToolbarItem(placement: .confirmationAction) {
                        Button(T("common.save")) { if let birth = draft.birthData(needsPlace: false) { onSave(birth) } }
                            .disabled(draft.birthData(needsPlace: false) == nil)
                    }
                }
        }
    }
}

/// Rechnung hinter einem Vergleich: die stärksten Winkel zwischen zwei Menschen. Fehlt eine Geburtszeit, bleibt deren Mond draußen.
struct Synastry {
    let links: [Aspect]
    /// Anteil der Konjunktionen (0…1): Beide betonen dasselbe. Das ist weder leicht noch gegensätzlich, sondern ähnlich.
    let sameness: Double
    /// Anteil leichter Verbindungen unter den übrigen (0…1).
    let harmony: Double

    init(_ mine: NatalChart, _ theirs: NatalChart) {
        links = Array(Aspects.between(mine.reliable, theirs.reliable).filter { $0.a != .node && $0.b != .node }.prefix(8))
        let others = links.filter { $0.kind != .conjunction }
        sameness = links.isEmpty ? 0 : Double(links.count - others.count) / Double(links.count)
        harmony = others.isEmpty ? 0.5 : Double(others.filter { !$0.kind.isTense }.count) / Double(others.count)
    }

    /// Verbindungen nach Art, die engste Art zuerst: ein Satz je Art statt achtmal derselbe Satz.
    struct Group: Identifiable {
        let kind: AspectKind
        let links: [Aspect]
        var id: Int { Int(kind.rawValue) }
    }

    var groups: [Group] {
        Self.groups(links)
    }

    /// Wie viele Verbindungen zuerst zu sehen sind.
    static let shown = 3
    /// Die engsten Verbindungen in der Reihenfolge, in der sie unter der Zeichnung stehen: Platz 0 trägt dort die 1.
    var top: [Aspect] { Self.groups(Array(links.prefix(Self.shown))).flatMap(\.links) }

    static func groups(_ links: [Aspect]) -> [Group] {
        var order: [AspectKind] = []
        for link in links where !order.contains(link.kind) { order.append(link.kind) }
        return order.map { kind in Group(kind: kind, links: links.filter { $0.kind == kind }) }
    }

    /// Wofür die beiden Planeten stehen: „Zuneigung und Tatkraft“; bei gleichen Planeten nur einmal.
    static func topics(_ link: Aspect) -> String {
        let a = T("topic.\(link.a.rawValue)"), b = T("topic.\(link.b.rawValue)")
        return (link.a == link.b ? a : T("compare.topics", a, b)).firstUpper
    }

    var key: String {
        if sameness >= 0.5 { return "compare.same" }
        return harmony >= 0.6 ? "compare.easy" : (harmony <= 0.3 ? "compare.growth" : "compare.mixed")
    }
}

/// Ergebnis eines Vergleichs: die drei engsten Verbindungen als Zeichnung mit Satz. Einen Tipp tiefer: ganzer Kreis, Sonne/Mond/Aszendent
/// der Person und alle übrigen Verbindungen.
struct CompareDetail: View {
    let mine: BirthData
    let companion: Companion
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(UndoCenter.self) private var undo: UndoCenter?
    @State private var selected: Planet?
    /// Welche der drei engsten Verbindungen in der Zeichnung kräftig ist.
    @State private var picked = 0
    @State private var editing = UserDefaults.standard.bool(forKey: "shotEditPerson")
    @State private var saveFailed = false
    @State private var editFailed = false
    @State private var isGone = false
    @State private var showsAll = UserDefaults.standard.bool(forKey: "shotAllLinks")
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ScrollView {
            if !isGone, let theirBirth = companion.birth {
                let me = NatalChart(birth: mine), them = NatalChart(birth: theirBirth)
                let result = Synastry(me, them)
                VStack(alignment: .leading, spacing: 20) {
                    Headline(text: T(result.key, companion.displayName))
                    LinkDisc(links: result.top, mine: me, theirs: them, name: companion.displayName, selected: $picked)
                        .padding(.horizontal, -Ink.gutter)
                    linkList(Synastry.groups(result.top), isNumbered: true)
                    Text(T("compare.limit")).font(InkFont.small()).foregroundStyle(Ink.mute).fixedSize(horizontal: false, vertical: true)
                    allLinksToggle
                    if showsAll { everything(result, me: me, them: them, theirBirth: theirBirth) }
                    Button(role: .destructive, action: delete) {
                        Text(T("compare.delete")).font(InkFont.text(15)).foregroundStyle(Ink.danger).frame(minHeight: 44).contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
                .padding(20)
            }
        }
        .clearsTabBar()
        .background(Ink.sheet.ignoresSafeArea())
        .navigationTitle(isGone ? "" : companion.displayName)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
        .toolbar {
            ToolbarItem(placement: .primaryAction) { Button(T("diary.edit")) { editing = true } }
        }
        .sheet(isPresented: $editing) {
            CompanionForm(existing: companion.birth) { birth in
                do { try companion.update(birth, context: context) } catch {
                    editFailed = true
                    return
                }
                editing = false
                // Andere Angaben, andere Verbindungen: Die Auswahl von vorher passt nicht mehr.
                picked = 0
                selected = nil
            } onCancel: {
                editing = false
            }
            // Im Blatt: Klappt das Sichern nicht, bleibt es mit allen Angaben offen.
            .alert(T("diary.save.failed"), isPresented: $editFailed) { Button("OK", role: .cancel) {} }
        }
        .alert(T("diary.save.failed"), isPresented: $saveFailed) { Button("OK", role: .cancel) {} }
    }

    private func delete() {
        let backup = CompanionBackup(companion)
        let name = companion.displayName
        let store = context
        isGone = true   // Die Ansicht darf die gelöschte Person nicht mehr lesen.
        do {
            try companion.delete(context: store)
            undo?.propose(T("undo.person", name)) { try backup.restore(context: store) }
            dismiss()
        } catch {
            isGone = false
            saveFailed = true
        }
    }

    // MARK: Teile

    private var allLinksToggle: some View {
        VStack(spacing: 0) {
            Hairline()
            Button {
                withAnimation(reduceMotion ? nil : .easeOut(duration: 0.2)) { showsAll.toggle() }
            } label: {
                HStack {
                    Text(T("compare.all")).font(InkFont.text(17)).foregroundStyle(Ink.ink).multilineTextAlignment(.leading)
                    Spacer(minLength: 8)
                    RowArrow(systemImage: showsAll ? "chevron.up" : "chevron.down")
                }
                .frame(minHeight: 54)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            Hairline()
        }
    }

    /// Der ganze Kreis beider Menschen und die Verbindungen, die oben fehlen.
    private func everything(_ result: Synastry, me: NatalChart, them: NatalChart, theirBirth: BirthData) -> some View {
        VStack(alignment: .leading, spacing: 20) {
            linkList(Synastry.groups(Array(result.links.dropFirst(Synastry.shown))), isNumbered: false)
            VStack(spacing: 8) {
                BirthWheel(chart: me, other: them, selected: $selected)
                    // Die Scheibe reicht bis an den Rand, der Text nicht.
                    .padding(.horizontal, -Ink.gutter)
                Text(T("compare.rings", companion.displayName)).font(InkFont.small()).foregroundStyle(Ink.mute)
                    .frame(maxWidth: .infinity)
            }
            BigThree(chart: them, birth: theirBirth)
            if !theirBirth.timeKnown { Text(T("compare.notime", companion.displayName)).font(InkFont.small()).foregroundStyle(Ink.mute) }
        }
    }

    /// Verbindungen nach Art: erst, was es im Alltag heißt, dann das Fachwort. Die Nummern stehen auch in der Zeichnung.
    private func linkList(_ groups: [Synastry.Group], isNumbered: Bool) -> some View {
        VStack(alignment: .leading, spacing: 20) {
            ForEach(Array(groups.enumerated()), id: \.element.id) { place, group in
                let before = groups.prefix(place).reduce(0) { $0 + $1.links.count }
                VStack(alignment: .leading, spacing: 10) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(T("compare.kind.\(group.kind)")).font(InkFont.text(17, weight: .semibold)).foregroundStyle(Ink.ink)
                        Text(TransitText.term(group.kind)).font(InkFont.small()).foregroundStyle(Ink.mute)
                    }
                    .fixedSize(horizontal: false, vertical: true)
                    ForEach(Array(group.links.enumerated()), id: \.offset) { i, link in
                        if isNumbered {
                            pickRow(link, place: before + i)
                        } else {
                            linkRow(link, number: nil)
                        }
                    }
                }
            }
        }
    }

    /// Antippen macht die Verbindung in der Zeichnung kräftig.
    private func pickRow(_ link: Aspect, place: Int) -> some View {
        Button { picked = place } label: {
            linkRow(link, number: place + 1)
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(picked == place ? .isSelected : [])
    }

    private func linkRow(_ link: Aspect, number: Int?) -> some View {
        HStack(alignment: .top, spacing: 12) {
            if let number { NumberMark(number: number, isOn: number == picked + 1) }
            VStack(alignment: .leading, spacing: 2) {
                Text(Synastry.topics(link)).font(InkFont.text(17)).foregroundStyle(Ink.ink)
                Text(T("compare.pair", TransitText.body(link.a), TransitText.body(link.b), companion.displayName))
                    .font(InkFont.small()).foregroundStyle(Ink.mute)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .combine)
    }
}
