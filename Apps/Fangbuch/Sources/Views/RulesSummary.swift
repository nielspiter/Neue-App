import SwiftUI
import SwiftData
import PhotoCore

/// Regel einer Art in einer Region: Schonmaß, Schonzeit, Quelle und Stand, oder ehrlich "nicht geprüft".
struct RulesSummary: View {
    let species: FishSpecies
    let region: FishingRegion
    /// Gewässer des Fangs: Am Bodensee und an der Küste zeigen wir keine Zahlen aus der Landestabelle.
    var water = ""
    @AppStorage(ClubRules.storageKey) private var clubRaw = ""
    @State private var editingClub = false

    private var club: ClubRule? { clubRaw.isEmpty ? nil : ClubRules.rule(for: species) }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            tableRules
            if species != .other {
                Button { editingClub = true } label: {
                    FangRow(title: club == nil ? T("club.add") : T("club.title"), detail: club?.summary, ruled: false) {
                        if club == nil { FangChevron() } else { FangChange(word: T("water.at.change")) }
                    }
                }
                .buttonStyle(.plain)
                .sheet(isPresented: $editingClub) { ClubRuleEditor(species: species) }
            }
        }
    }

    @ViewBuilder private var tableRules: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let excluded = WaterScope.exclusion(water: water, region: region) {
                Text(T(excluded)).font(FangStyle.text(.subheadline)).fixedSize(horizontal: false, vertical: true)
            } else if let table = RulesTables.table(for: region) {
                if let rule = table.rule(for: species) {
                    FangFact(title: T("result.rules.min"), value: minText(rule).glued)
                    FangFact(title: T("result.rules.season"), value: seasonText(rule))
                    ForEach(notes(rule), id: \.self) { key in
                        Text(T(key)).font(FangStyle.text(.footnote)).foregroundStyle(FangStyle.sub)
                    }
                } else {
                    Text(T("rules.speciesNotListed")).font(FangStyle.text(.subheadline))
                }
                let proof = table.proof(for: species)
                if proof == nil, table.rule(for: species) != nil {
                    Text(T("rules.unproven"))
                        .font(FangStyle.text(.footnote))
                        .foregroundStyle(FangStyle.sub)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if let scope = table.scopeNote {
                    Text(T(scope))
                        .font(FangStyle.text(.footnote, bold: true))
                        .fixedSize(horizontal: false, vertical: true)
                }
                // Prüftag nur bei belegten Einträgen, sonst nur der Weg zur amtlichen Stelle.
                Link(destination: table.sourceURL) {
                    Text(proof.map { T("rules.proof", table.source, table.version, $0.checked) }
                         ?? T("rules.official", table.source, table.version))
                        .font(FangStyle.text(.subheadline, bold: true))
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(minHeight: 44, alignment: .leading)
                        .contentShape(Rectangle())
                }
                .tint(FangStyle.chartreuse)
            } else {
                Text(T("rules.notVerified", region.phrase))
                    .font(FangStyle.text(.subheadline))
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private func minText(_ rule: FishRule) -> String {
        guard let min = rule.minSizeCm else { return T("result.rules.none") }
        if let max = rule.maxSizeCm { return T("rules.window", min.whole, CatchInsights.cm(max)) }
        return CatchInsights.cm(min)
    }

    private func seasonText(_ rule: FishRule) -> String {
        guard !rule.seasons.isEmpty else { return T("result.rules.none") }
        return rule.seasons.map(\.text).joined(separator: ", ")
    }

    private func notes(_ rule: FishRule) -> [String] {
        var keys = rule.seasons.compactMap(\.area)
        if let area = rule.minSizeArea { keys.append(area) }
        var seen = Set<String>()
        return keys.filter { seen.insert($0).inserted }
    }
}

/// Was auf der Seite „Eigene Regel“ steht, bevor es gesichert ist (reine Logik, getestet).
struct ClubDraft: Equatable {
    var hasMin = false
    var minSize: Double = 30
    var hasSeason = false
    var from = Date.now
    var to = Date.now

    init() {}

    init(rule: ClubRule, now: Date = .now, calendar: Calendar = FangLanguage.calendar()) {
        // Der 29. Februar steht nur in einem Schaltjahr im Kalender, sonst würde daraus beim Sichern der 1. März.
        func date(_ day: Int, _ month: Int) -> Date {
            var year = calendar.component(.year, from: now)
            if day == 29, month == 2 { while year % 4 != 0 || (year % 100 == 0 && year % 400 != 0) { year += 1 } }
            return calendar.date(from: DateComponents(year: year, month: month, day: day)) ?? now
        }
        if let min = rule.minSize {
            hasMin = true
            minSize = min
        }
        if rule.season != nil {
            hasSeason = true
            from = date(rule.fromDay, rule.fromMonth)
            to = date(rule.toDay, rule.toMonth)
        }
    }

    /// Die Regel, die „Sichern“ daraus macht. Abgeschaltete Angaben zählen nicht.
    func rule(calendar: Calendar = FangLanguage.calendar()) -> ClubRule {
        var rule = ClubRule()
        if hasMin { rule.minSizeCm = minSize }
        if hasSeason {
            rule.fromDay = calendar.component(.day, from: from)
            rule.fromMonth = calendar.component(.month, from: from)
            rule.toDay = calendar.component(.day, from: to)
            rule.toMonth = calendar.component(.month, from: to)
        }
        return rule
    }

    /// Ginge beim Schließen etwas verloren? Verglichen wird mit dem Stand beim Öffnen; ein- und wieder ausgeschaltet ist keine Änderung.
    func differs(from start: ClubDraft) -> Bool { rule() != start.rule() }
}

/// Eigene Vereins- oder Gewässerregel für eine Art eintragen (bleibt auf dem iPhone). Gilt erst mit „Sichern“; angefangene Eingaben gehen
/// weder durch Wischen noch durch das Kreuz still verloren.
struct ClubRuleEditor: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    let species: FishSpecies
    @State private var draft = ClubDraft()
    /// Stand beim Öffnen.
    @State private var start = ClubDraft()
    @State private var loaded = false
    @State private var asksDelete = false
    @State private var asksDiscard = false

    var body: some View {
        let hasInput = draft.differs(from: start)
        VStack(spacing: 0) {
            FangHeader(title: species.title, symbol: "xmark", label: T("common.cancel"),
                       action: { if hasInput { asksDiscard = true } else { dismiss() } }) {
                FangLink(title: T("common.save"), action: save)
            }
            Form {
                Section {
                    Toggle(T("club.min"), isOn: $draft.hasMin)
                    if draft.hasMin {
                        Stepper(value: $draft.minSize, in: 5...150, step: 1) { Text(CatchInsights.cm(draft.minSize)).monospacedDigit() }
                    }
                }
                Section {
                    Toggle(T("club.season"), isOn: $draft.hasSeason)
                    if draft.hasSeason {
                        DatePicker(T("club.from"), selection: $draft.from, displayedComponents: .date)
                        DatePicker(T("club.to"), selection: $draft.to, displayedComponents: .date)
                    }
                } footer: {
                    Text(T("club.footer"))
                }
                if ClubRules.rule(for: species) != nil {
                    Section {
                        Button(T("club.delete"), role: .destructive) { asksDelete = true }
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .onAppear(perform: load)
            .alert(T("club.delete.ask", species.title), isPresented: $asksDelete) {
                Button(T("club.delete"), role: .destructive) {
                    ClubRules.set(nil, for: species, context: context)
                    dismiss()
                }
                Button(T("common.cancel"), role: .cancel) {}
            }
        }
        .padding(.top, 10)
        .fangBackground()
        .guardsInput(hasInput, asking: $asksDiscard) { dismiss() }
    }

    private func load() {
        guard !loaded else { return }
        loaded = true
        guard let rule = ClubRules.rule(for: species) else { return }
        let stored = ClubDraft(rule: rule)
        draft = stored
        start = stored
    }

    private func save() {
        ClubRules.set(draft.rule(), for: species, context: context)
        dismiss()
    }
}
