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
    @State private var path = NavigationPath()
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query(sort: \Companion.createdAt) private var companions: [Companion]

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    if let birth {
                        let system = Ephemeris.HouseSystem(rawValue: houses) ?? .placidus
                        let chart = NatalChart(birth: birth, system: system)
                        VStack(alignment: .leading, spacing: 4) {
                            PageTitle(text: birth.name.isEmpty ? T("chart.title") : birth.name)
                            Text(subtitle(birth)).font(InkFont.small()).foregroundStyle(Ink.mute)
                        }
                        VStack(spacing: 14) {
                            BirthWheel(chart: chart, selected: $selected)
                                .frame(width: 280, height: 280)
                                .frame(maxWidth: .infinity)
                            meaning(chart)
                        }
                        BigThree(chart: chart)
                        if chart.ascendant == nil {
                            Text(T("chart.notime")).font(InkFont.small()).foregroundStyle(Ink.mute)
                        }
                        positions(chart, birth: birth, system: system)
                        CompareSection(myBirth: birth)
                    } else {
                        PageTitle(text: T("tab.chart"))
                        SetupCard(onSetup: onSetup)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            .defaultScrollAnchor(ShotArgs.anchor)
            .background(Ink.sheet.ignoresSafeArea())
            .coversStatusBar()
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

    /// Satz zum angetippten Planeten; sonst der Hinweis, dass man tippen kann.
    @ViewBuilder private func meaning(_ chart: NatalChart) -> some View {
        Group {
            if let selected {
                Text(T("meaning.\(selected.rawValue)", TransitText.signs(chart.signs(of: selected)))).foregroundStyle(Ink.ink)
            } else {
                Text(T("chart.wheel.hint")).foregroundStyle(Ink.mute)
            }
        }
        .font(InkFont.text(15))
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity, minHeight: 40, alignment: .top)
        .fixedSize(horizontal: false, vertical: true)
    }

    private func subtitle(_ birth: BirthData) -> String {
        DateText.long(birth.instant, withTime: birth.timeKnown, zone: TimeZone(identifier: birth.timeZoneID) ?? .gmt) + " · " + birth.placeName
    }

    // MARK: Alle Stellungen

    private func positions(_ chart: NatalChart, birth: BirthData, system: Ephemeris.HouseSystem) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Button {
                withAnimation(.easeOut(duration: 0.2)) { showAll.toggle() }
            } label: {
                HStack {
                    Text(T("chart.all")).font(InkFont.title(18)).foregroundStyle(Ink.ink)
                    Spacer()
                    Image(systemName: showAll ? "chevron.up" : "chevron.down").font(.system(size: 13, weight: .semibold)).foregroundStyle(Ink.mute)
                }
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            if showAll {
                ForEach(DailyReading.bodies + [.node], id: \.self) { body in
                    if let longitude = chart.positions[body]?.longitude {
                        row(TransitText.body(body), value: value(chart, body, longitude), house: chart.house(of: longitude),
                            detail: selected == body ? T("meaning.\(body.rawValue)", TransitText.signs(chart.signs(of: body))) : nil,
                            glyph: body) { selected = selected == body ? nil : body }
                    }
                }
                if let asc = chart.ascendant { row(T("chart.asc"), value: TransitText.degree(asc)) }
                if let mc = chart.midheaven { row(T("chart.mc"), value: TransitText.degree(mc)) }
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

    /// Ohne Geburtszeit kein Grad beim Mond (er läuft bis zu 15° am Tag), sonst „14° Zwillinge“.
    private func value(_ chart: NatalChart, _ body: Planet, _ longitude: Double) -> String {
        if chart.reliable[body] == nil || chart.uncertainSigns[body] != nil { return TransitText.signs(chart.signs(of: body)) }
        return TransitText.degree(longitude)
    }

    private func row(_ title: String, value: String, house: Int? = nil, detail: String? = nil, glyph: Planet? = nil, tap: (() -> Void)? = nil) -> some View {
        let big = typeSize.isAccessibilitySize
        let layout = big ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2)) : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 0))
        return Button {
            withAnimation(.easeOut(duration: 0.2)) { tap?() }
        } label: {
            VStack(alignment: .leading, spacing: 6) {
                HStack(alignment: .firstTextBaseline, spacing: 10) {
                    if let glyph { AstroGlyph(planet: glyph, size: 18).alignmentGuide(.firstTextBaseline) { $0[.bottom] - 3 } }
                    layout {
                        Text(title).font(InkFont.text(16, weight: .medium)).foregroundStyle(Ink.ink)
                        if !big { Spacer(minLength: 8) }
                        VStack(alignment: big ? .leading : .trailing, spacing: 2) {
                            Text(value).font(InkFont.text(16)).foregroundStyle(Ink.ink)
                            if let house { Text(T("chart.house", house)).font(InkFont.small()).foregroundStyle(Ink.mute) }
                        }
                    }
                    if big { Spacer(minLength: 0) }
                }
                if let detail {
                    Text(detail).font(InkFont.text(15)).foregroundStyle(Ink.mute).multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Divider().overlay(Ink.line).padding(.top, 6)
            }
            .padding(.top, 10)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .allowsHitTesting(tap != nil)
    }
}

/// Sonne, Mond, Aszendent in einer Zeile, ohne Kästen (D4).
struct BigThree: View {
    let chart: NatalChart
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let layout = typeSize >= .xLarge ? AnyLayout(VStackLayout(alignment: .leading, spacing: 14)) : AnyLayout(HStackLayout(alignment: .top, spacing: 12))
        layout {
            item(T("body.sun"), TransitText.signs(chart.signs(of: .sun)), T("chart.pillar.sun"))
            item(T("body.moon"), TransitText.signs(chart.signs(of: .moon)), T("chart.pillar.moon"))
            item(T("chart.asc"), chart.ascendant.map { TransitText.sign(Sign(longitude: $0)) } ?? "–", T("chart.pillar.asc"))
        }
    }

    private func item(_ title: String, _ value: String, _ meaning: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            HStack(spacing: 5) {
                Circle().fill(Ink.sun).frame(width: 6, height: 6)
                Text(title).font(InkFont.small()).foregroundStyle(Ink.mute)
            }
            Text(value).font(InkFont.text(17, weight: .semibold)).foregroundStyle(Ink.ink)
                // Ein einzelnes Wort bleibt in einer Zeile, sonst bräche „Boogschutter“ mitten im Wort um.
                .lineLimit(value.contains(" ") ? 3 : 1).minimumScaleFactor(0.7)
            Text(meaning).font(InkFont.small()).foregroundStyle(Ink.mute)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}

// MARK: Vergleiche

/// Vergleiche (SOLL P5/V4): Personen eintippen, Synastrie auf dem Gerät, ohne Einzelkauf.
struct CompareSection: View {
    let myBirth: BirthData
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Environment(CoreServices.self) private var core
    @Query(sort: \Companion.createdAt) private var companions: [Companion]
    @State private var adding = false
    @State private var saveFailed = false
    /// Gratis: 2 Vergleiche (Bezahlseite, SOLL 2); mit Plus alle.
    static let freeCompanions = 2

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(T("compare.title")).font(InkFont.title(20)).foregroundStyle(Ink.ink).accessibilityAddTraits(.isHeader)
            if companions.isEmpty {
                Text(T("compare.empty")).font(InkFont.text(15)).foregroundStyle(Ink.mute)
            }
            ForEach(companions) { companion in
                NavigationLink(value: companion) {
                    HStack {
                        Text(companion.displayName).font(InkFont.text(16)).foregroundStyle(Ink.ink)
                        Spacer()
                        if let birth = companion.birth {
                            Text(TransitText.signs(NatalChart(birth: birth).signs(of: .sun))).font(InkFont.small()).foregroundStyle(Ink.mute)
                        }
                        Image(systemName: "chevron.right").font(.system(size: 12)).foregroundStyle(Ink.mute)
                    }
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                Divider().overlay(Ink.line)
            }
            InkLink(title: T("compare.add"), systemImage: "plus") {
                if companions.count < Self.freeCompanions || core.purchases.hasAccess { adding = true } else { core.isPaywallPresented = true }
            }
        }
        .sheet(isPresented: $adding) {
            CompanionForm { birth in
                let person = Companion(name: birth.name, birth: birth)
                context.insert(person)
                adding = false
                do {
                    try context.save()
                    Achievements.evaluate(days: 0, companions: companions.count + 1, badges: badges)
                } catch {
                    context.delete(person)
                    saveFailed = true
                }
            } onCancel: {
                adding = false
            }
        }
        .alert(T("diary.save.failed"), isPresented: $saveFailed) { Button("OK", role: .cancel) {} }
    }
}

extension Companion {
    var displayName: String { name.isEmpty ? T("compare.someone") : name }
}

/// Eingabe einer Person zum Vergleich: dieselben Felder wie bei den eigenen Daten; der Ort ist nur mit Uhrzeit nötig.
struct CompanionForm: View {
    let onSave: (BirthData) -> Void
    let onCancel: () -> Void
    @State private var draft = BirthDraft(timeKnown: false)

    var body: some View {
        NavigationStack {
            BirthForm(draft: $draft, note: T("compare.form.note"), needsPlace: false)
                .background(Ink.sheet.ignoresSafeArea())
                .navigationTitle(T("compare.add"))
                .navigationBarTitleDisplayMode(.inline)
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

/// Ergebnis eines Vergleichs: gemeinsamer Kreis, Sonne/Mond/Aszendent der Person und die stärksten Verbindungen mit Satz.
struct CompareDetail: View {
    let mine: BirthData
    let companion: Companion
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var selected: Planet?
    @State private var confirmDelete = false
    @State private var isGone = false

    var body: some View {
        ScrollView {
            if !isGone, let theirBirth = companion.birth {
                let me = NatalChart(birth: mine), them = NatalChart(birth: theirBirth)
                let result = Synastry(me, them)
                VStack(alignment: .leading, spacing: 20) {
                    Text(T(result.key, companion.displayName)).font(InkFont.lead(22)).foregroundStyle(Ink.ink)
                    VStack(spacing: 8) {
                        BirthWheel(chart: me, other: them, selected: $selected)
                            .frame(maxWidth: 320)
                            .frame(maxWidth: .infinity)
                        Text(T("compare.rings", companion.displayName)).font(InkFont.small()).foregroundStyle(Ink.mute)
                            .frame(maxWidth: .infinity)
                    }
                    BigThree(chart: them)
                    if !theirBirth.timeKnown { Text(T("compare.notime", companion.displayName)).font(InkFont.small()).foregroundStyle(Ink.mute) }
                    ForEach(result.groups) { group in
                        VStack(alignment: .leading, spacing: 10) {
                            VStack(alignment: .leading, spacing: 2) {
                                InkLabel(text: T("compare.aspect", TransitText.aspect(group.kind).firstUpper, Int(group.kind.rawValue)))
                                Text(T("compare.kind.\(group.kind)")).font(InkFont.text(17, weight: .semibold)).foregroundStyle(Ink.ink)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            ForEach(Array(group.links.enumerated()), id: \.offset) { _, link in
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(Synastry.topics(link)).font(InkFont.text(16)).foregroundStyle(Ink.ink)
                                    Text(T("compare.pair", TransitText.body(link.a), TransitText.body(link.b), companion.displayName))
                                        .font(InkFont.small()).foregroundStyle(Ink.mute)
                                }
                                .fixedSize(horizontal: false, vertical: true)
                                .accessibilityElement(children: .combine)
                            }
                        }
                    }
                    Button(role: .destructive) { confirmDelete = true } label: {
                        Text(T("compare.delete")).font(InkFont.text(15)).foregroundStyle(.red).frame(minHeight: 44).contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
                .padding(20)
            }
        }
        .background(Ink.sheet.ignoresSafeArea())
        .navigationTitle(isGone ? "" : companion.displayName)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
        .confirmationDialog(T("compare.delete"), isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(T("compare.delete"), role: .destructive) {
                isGone = true
                context.delete(companion)
                try? context.save()
                dismiss()
            }
            Button(T("common.cancel"), role: .cancel) {}
        }
    }
}
