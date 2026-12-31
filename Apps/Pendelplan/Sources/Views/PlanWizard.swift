import SwiftUI
import PhotoCore

/// Plan-Assistent: Namen → Rhythmus → Beginn → Uhrzeit und Ort → Vorschau → sichern. Die Namen kommen zuerst, weil alle
/// weiteren Fragen sie benutzen. Beim Ändern eines Plans beginnt er beim Rhythmus.
struct PlanWizard: View {
    @Environment(DataStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize
    var isOnboarding = false
    /// Schon auf „Heute“ gewählter Rhythmus; zählt nur, solange es keinen Plan gibt.
    var startModel: PlanModel?
    let onDone: () -> Void

    @State private var step = 0
    @State private var draft = PlanDraft(today: CivilDay(Date()))
    @State private var ownName = ""
    @State private var otherName = ""
    @State private var kids: [KidName] = [KidName(id: UUID(), name: "")]
    @State private var loaded = false
    /// Der neue Plan würde vergangene Tage ändern: vorher fragen.
    @State private var asksPast = false

    /// Vorname eines Kindes im ersten Schritt; `id` = Kennung des Kindes.
    private struct KidName: Identifiable {
        let id: UUID
        var name: String
    }

    private let steps = 5

    var body: some View {
        VStack(spacing: 0) {
            bar
            FooterPage(isPinned: true) {
                VStack(alignment: .leading, spacing: 16) {
                    Text(title)
                        .font(Style.head(.title))
                        .foregroundStyle(Style.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .keepsWords(title, kind: .title)
                        .accessibilityAddTraits(.isHeader)
                    switch step {
                    case 0: nameStep
                    case 1: modelStep
                    case 2: startStep
                    case 3: timeStep
                    default: previewStep
                    }
                }
                .padding(.horizontal, Style.gutter)
                .padding(.top, 8)
            } footer: {
                nextButton
            }
            .id(step)
        }
        .pageBackground()
        // Ab der ersten eigenen Antwort schließt nur noch das Kreuz, nicht ein Wischen.
        .interactiveDismissDisabled(step > firstStep)
        .onAppear(perform: load)
        .confirmationDialog(T("wizard.past.title"), isPresented: $asksPast, titleVisibility: .visible) {
            Button(T("wizard.past.confirm"), role: .destructive, action: save)
            Button(T("common.cancel"), role: .cancel) {}
        } message: {
            Text(pastText ?? "")
        }
    }

    // MARK: Ablauf

    private var isEditing: Bool { store.data.plan != nil }
    /// Erster Schritt dieses Durchlaufs.
    private var firstStep: Int { isEditing ? 1 : 0 }

    private var bar: some View {
        let count = T("wizard.step", "\(step + 1)", "\(steps)")
        let leading: FlowBar.Leading? = step > firstStep ? .back : isOnboarding ? nil : .close
        var trailing: String?
        if isOnboarding { trailing = T("wizard.later") } else if isEditing, step == 1 { trailing = T("wizard.names") }
        return FlowBar(leading: leading, title: count, trailing: trailing, onLeading: {
            if step > firstStep { move(to: step - 1) } else { dismiss() }
        }, onTrailing: {
            if isOnboarding { later() } else { move(to: 0) }
        })
        .padding(.top, isOnboarding ? 0 : 8)
    }

    private func move(to target: Int) { withAnimation(.easeInOut(duration: 0.2)) { step = target } }

    private var kidNames: [String] {
        kids.map { $0.name.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }
    }

    private var title: String {
        guard step == 1, !kidNames.isEmpty else { return T("wizard.title.\(step)") }
        return T(kidNames.count == 1 ? "wizard.title.model.one" : "wizard.title.model.many", Fmt.list(kidNames))
    }

    private var nextButton: some View {
        Button(step == steps - 1 ? T("wizard.save") : T("common.next")) {
            if step == steps - 1 { finish() } else { move(to: step + 1) }
        }
        .buttonStyle(.ink)
        .disabled(step >= 2 && !draft.isComplete)
    }

    private func load() {
        guard !loaded else { return }
        loaded = true
        ownName = store.data.ownName ?? ""
        otherName = store.data.otherParentName
        let known = store.data.children.map { KidName(id: $0.id, name: $0.name) }
        if !known.isEmpty { kids = known }
        draft = store.data.plan.map { PlanDraft(plan: $0, today: store.today) } ?? PlanDraft(today: store.today)
        if !isEditing, let startModel { draft.model = startModel }
        step = firstStep
        // Nur für automatische Bildschirmfotos (`-shotWizardStep 2`).
        let shot = UserDefaults.standard.integer(forKey: "shotWizardStep")
        if shot > 0 { step = min(shot, steps) - 1 }
    }

    /// „Du“ und „Jana“: Beschriftung der Häuser.
    private var names: ParentNames { ParentNames(me: T("bar.me"), other: otherLabel) }
    private var trimmedOther: String { otherName.trimmingCharacters(in: .whitespacesAndNewlines) }
    private var otherLabel: String { trimmedOther.isEmpty ? T("parent.other") : trimmedOther }
    private func place(_ role: ParentRole) -> String { role == .me ? T("at.you") : T("at.other", otherLabel) }

    /// Ohne Plan weiter: Die Namen bleiben trotzdem erhalten.
    private func later() {
        saveNames()
        onDone()
    }

    private func saveNames() {
        let own = ownName.trimmingCharacters(in: .whitespacesAndNewlines)
        let other = otherName.trimmingCharacters(in: .whitespacesAndNewlines)
        let entries = kids
        let today = store.today
        store.update { data in
            data.ownName = own.isEmpty ? nil : own
            data.otherParentName = other
            for entry in entries {
                let name = entry.name.trimmingCharacters(in: .whitespacesAndNewlines)
                guard !name.isEmpty else { continue }
                if let index = data.children.firstIndex(where: { $0.id == entry.id }) {
                    var changed = data.children[index]
                    guard changed.name != name else { continue }
                    changed.name = name
                    data.children[index] = data.children[index].recordingChanges(to: changed, at: Date(), today: today)
                } else {
                    data.children.append(Child(id: entry.id, name: name))
                }
            }
        }
    }

    /// Vergangene Nächte, die der neue Plan ändern würde; nil = er beginnt heute oder später, die Vergangenheit bleibt.
    private var pastChange: Int? { PlanDraft.pastChange(store, adopting: draft.plan()) }

    /// „12 vergangene Nächte ändern sich.“
    private var pastText: String? {
        pastChange.map { $0 > 0 ? TN("wizard.past.nights", $0) : T("wizard.past.none") }
    }

    /// Ändert der Plan Vergangenes, kommt erst die Rückfrage mit der Zahl der Nächte.
    private func finish() {
        if pastChange == nil { save() } else { asksPast = true }
    }

    private func save() {
        saveNames()
        let plan = draft.plan()
        store.update { $0.adopt(plan) }
        Haptics.success()
        onDone()
        if !isOnboarding { dismiss() }
    }

    // MARK: 1 Namen

    private var nameStep: some View {
        VStack(alignment: .leading, spacing: 18) {
            // Die Häuser bekommen ihren Namen beim Tippen; gestrichelt, weil der Plan noch fehlt.
            if !typeSize.isAccessibilitySize {
                EmptyHouses(height: 130, otherName: trimmedOther.isEmpty ? "?" : trimmedOther).padding(.horizontal, -Style.gutter)
            }
            field(T("wizard.other.name"), hint: nil) {
                HStack(spacing: 12) {
                    HouseMark(.other)
                    TextField(T("parent.other"), text: $otherName).textContentType(.givenName)
                }
                .fieldFrame()
            }
            field(T("wizard.kids"), hint: nil) {
                ForEach($kids) { $kid in
                    TextField(T("child.name"), text: $kid.name).textContentType(.givenName).fieldFrame()
                }
                AddRow(text: T("children.add")) { kids.append(KidName(id: UUID(), name: "")) }
            }
            field(T("wizard.own.name"), hint: T("wizard.own.hint")) {
                HStack(spacing: 12) {
                    HouseMark(.me)
                    TextField(T("child.name"), text: $ownName).textContentType(.givenName)
                }
                .fieldFrame()
            }
        }
    }

    private func field<Content: View>(_ label: String, hint: String?, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            FieldLabel(label)
            content()
            if let hint { note(hint) }
        }
    }

    private func note(_ text: String) -> some View {
        Text(text)
            .font(Style.text(.footnote))
            .foregroundStyle(Style.mute)
            .fixedSize(horizontal: false, vertical: true)
    }

    // MARK: 2 Rhythmus

    private var modelStep: some View {
        VStack(alignment: .leading, spacing: 8) {
            if draft.model == .custom, !draft.hasCustomPattern {
                note(T("wizard.custom.later")).softBox()
            } else {
                PatternBox(plan: draft.plan(), names: names, place: place)
            }
            ForEach(PlanModel.templates) { option in
                modelRow(option)
                if option == .alternateWeekends, draft.model == option { weekendChoice }
            }
        }
    }

    private func modelRow(_ option: PlanModel) -> some View {
        let isOn = draft.model == option
        return Button {
            Haptics.tick()
            draft.model = option
        } label: {
            HStack(spacing: 14) {
                RadioMark(isOn: isOn)
                VStack(alignment: .leading, spacing: 1) {
                    Text(T("model.\(option.rawValue)"))
                        .font(Style.text(.body, weight: isOn ? .semibold : .regular))
                        .foregroundStyle(Style.ink)
                    Text(modelDescription(option)).font(Style.text(.footnote)).foregroundStyle(Style.mute)
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                if !typeSize.isAccessibilitySize { miniature(option) }
            }
            .padding(.vertical, 6)
            .frame(minHeight: Style.rowHeight)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .rowRule()
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }

    @ViewBuilder
    private func miniature(_ option: PlanModel) -> some View {
        if option == .custom, !draft.hasCustomPattern {
            Image(systemName: "plus").font(Style.text(.body, weight: .semibold)).foregroundStyle(Style.ink)
                .frame(width: 110, alignment: .trailing)
        } else {
            let plan = draft.plan(option)
            FittedStreet(runs: RangeBand.runs(PatternText.nights(plan)), look: .row).frame(width: 110)
        }
    }

    private func modelDescription(_ option: PlanModel) -> String {
        guard option == .alternateWeekends else { return T("model.\(option.rawValue).sub") }
        let days = draft.returnsSunday ? "model.alternateWeekends.sub.named" : "model.alternateWeekends.sub.monday"
        return T(days, place(draft.residence.opposite))
    }

    /// Bei „Jedes 2. Wochenende“: bei wem die Wochenenden sind.
    private var weekendChoice: some View {
        VStack(alignment: .leading, spacing: 8) {
            FieldLabel(T("wizard.weekend.at"))
            rolePicker(Binding(get: { draft.residence.opposite }, set: { draft.residence = $0.opposite }))
        }
        .padding(.vertical, 8)
    }

    /// Zwei Tasten mit Haus: du oder die andere Person.
    private func rolePicker(_ selection: Binding<ParentRole>) -> some View {
        let layout = typeSize >= .xxxLarge ? AnyLayout(VStackLayout(spacing: 10)) : AnyLayout(HStackLayout(spacing: 10))
        return layout {
            ForEach(ParentRole.allCases, id: \.self) { role in
                let isOn = selection.wrappedValue == role
                Button { selection.wrappedValue = role } label: {
                    HStack(spacing: 8) {
                        HouseMark(role)
                        Text(names(role)).multilineTextAlignment(.leading)
                    }
                    .font(Style.text(.body, weight: .semibold))
                    .foregroundStyle(Style.ink)
                    .padding(8)
                    .frame(maxWidth: .infinity, minHeight: Style.rowHeight)
                    .background(Style.soft, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .overlay {
                        if isOn { RoundedRectangle(cornerRadius: 16, style: .continuous).strokeBorder(Style.ink, lineWidth: 2) }
                    }
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(isOn ? .isSelected : [])
            }
        }
    }

    // MARK: 3 Beginn

    private var startStep: some View {
        VStack(alignment: .leading, spacing: 18) {
            DayPicker(title: T(isEditing ? "wizard.start.change" : "wizard.start"),
                      day: Binding(get: { draft.start }, set: { draft.begin(on: $0) }))
                .font(Style.text(.body))
                .tint(Style.ink)
            pastNote
            if draft.isSameRhythm { rhythmToggle }
            switch draft.model {
            case .alternateWeekends:
                note(T("wizard.start.weekend", Fmt.day(draft.firstWeekend)))
            case .custom:
                field(T("wizard.custom"), hint: T("wizard.custom.hint")) { customEditor }
            default:
                if !draft.continuesRhythm {
                    field(T("wizard.starter"), hint: nil) {
                        rolePicker(Binding(get: { draft.starter }, set: { draft.choose(starter: $0) }))
                    }
                }
            }
            nestToggle
        }
    }

    /// Beim Ändern: bis wann der bisherige Plan gilt, oder wie viele vergangene Nächte sich ändern.
    @ViewBuilder
    private var pastNote: some View {
        if let old = store.data.plan {
            Group {
                if let pastText {
                    Label(pastText, systemImage: "exclamationmark.triangle").foregroundStyle(Style.alert)
                } else if draft.start > old.begins {
                    Text(T("wizard.start.old", Fmt.day(draft.start.adding(days: -1)))).foregroundStyle(Style.ink)
                }
            }
            .font(Style.text(.subheadline))
            .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// Gleicher Rhythmus, nur Uhrzeit oder Ort neu: Die Reihenfolge der Tage läuft weiter, statt neu zu beginnen.
    private var rhythmToggle: some View {
        VStack(alignment: .leading, spacing: 4) {
            Toggle(isOn: $draft.keepsRhythm) {
                Text(T("wizard.rhythm.keep")).font(Style.text(.body)).foregroundStyle(Style.ink)
            }
            .tint(Style.toggleOn)
            note(T("wizard.rhythm.keep.sub"))
        }
    }

    /// Nest: Die Kinder bleiben in einer Wohnung, die Eltern wechseln – mit jedem Rhythmus.
    private var nestToggle: some View {
        VStack(alignment: .leading, spacing: 4) {
            Toggle(isOn: $draft.nestHome) {
                Text(T("wizard.nest")).font(Style.text(.body)).foregroundStyle(Style.ink)
            }
            .tint(Style.toggleOn)
            note(T("wizard.nest.sub"))
        }
        .padding(.top, 8)
    }

    /// Eigenes Muster: Tage antippen, um sie zwischen den Zuhause zu wechseln; Länge 2 bis 28 Tage.
    private var customEditor: some View {
        VStack(alignment: .leading, spacing: 10) {
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 4), count: 7), spacing: 8) {
                ForEach(draft.custom.indices, id: \.self) { index in customDay(index) }
            }
            .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
            Stepper(TN("wizard.custom.length", draft.custom.count), onIncrement: {
                if draft.custom.count < 28 { draft.custom.append(false) }
            }, onDecrement: {
                if draft.custom.count > 2 { draft.custom.removeLast() }
            })
            .font(Style.text(.body))
        }
    }

    private func customDay(_ index: Int) -> some View {
        let role: ParentRole = draft.custom[index] ? .me : .other
        return Button { draft.custom[index].toggle() } label: {
            VStack(spacing: 0) {
                Text(Fmt.weekdayShort(draft.plan().start.adding(days: index))).font(Style.text(.footnote))
                Text(verbatim: "\(index + 1)").font(Style.number(.footnote, weight: .semibold))
            }
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .foregroundStyle(Style.onHome(role))
            .padding(.top, 16)
            .padding(.bottom, 4)
            .frame(maxWidth: .infinity, minHeight: 58)
            // Die Dachform sagt dasselbe wie die Farbe.
            .background { HouseBody(role: role, roof: 14, edge: 4, overhang: 0) }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("wizard.custom.a11y", "\(index + 1)", names(role)))
    }

    // MARK: 4 Uhrzeit und Ort

    private var timeStep: some View {
        VStack(alignment: .leading, spacing: 16) {
            if draft.model == .alternateWeekends {
                MinutesPicker(title: T("wizard.time.friday"), minutes: $draft.minutes)
                Picker(T("wizard.return.day"), selection: $draft.returnsSunday) {
                    Text(Fmt.weekday(CivilDay(2024, 1, 7))).tag(true)
                    Text(Fmt.weekday(CivilDay(2024, 1, 8))).tag(false)
                }
                .pickerStyle(.segmented)
                .accessibilityLabel(T("wizard.return.day"))
                MinutesPicker(title: T("wizard.return.time"), minutes: $draft.returnMinutes)
            } else {
                MinutesPicker(title: T("wizard.time"), minutes: $draft.minutes)
            }
            field(T("wizard.place"), hint: T(draft.model == .alternateWeekends ? "wizard.time.hint.weekend" : "wizard.time.hint")) {
                TextField(T("wizard.place.example"), text: $draft.place).fieldFrame()
            }
        }
        .font(Style.text(.body))
        .tint(Style.ink)
    }

    // MARK: 5 Vorschau

    private var previewStep: some View {
        let plan = draft.plan()
        let cycle = max(plan.cyclePattern.count, 1)
        let share = PlanCalculator(plan: plan).share(in: DayRange(plan.start, plan.start.adding(days: cycle - 1)))
        return VStack(alignment: .leading, spacing: 18) {
            PatternBox(plan: plan, names: names, place: place)
            VStack(alignment: .leading, spacing: 10) {
                ShareHouses(share: share, names: names)
                note(TN("wizard.preview.cycle", cycle))
            }
            VStack(alignment: .leading, spacing: 0) {
                fact(T("wizard.preview.model"), T("model.\(plan.model.rawValue)") + (plan.isNest ? ", " + T("wizard.nest.short") : ""))
                fact(T("wizard.preview.start"), Fmt.day(plan.begins))
                if plan.model == .alternateWeekends {
                    fact(T("wizard.time.friday"), Fmt.time(plan.handoverMinutes))
                    fact(T("wizard.return.time"),
                         Fmt.weekday(CivilDay(2024, 1, draft.returnsSunday ? 7 : 8)) + ", " + Fmt.time(draft.returnMinutes))
                } else {
                    fact(T("wizard.preview.time"), Fmt.time(plan.handoverMinutes))
                }
                if !plan.handoverPlace.isEmpty { fact(T("wizard.place.short"), plan.handoverPlace) }
            }
        }
    }

    private func fact(_ label: String, _ value: String) -> some View {
        RowFace(text: label, value: value, showsArrow: false).rowRule().accessibilityElement(children: .combine)
    }
}

/// Eingaben des Assistenten.
struct PlanDraft {
    var model: PlanModel = .twoTwoFiveFive
    var start: CivilDay
    var starter: ParentRole = .me
    var residence: ParentRole = .me
    var minutes = 16 * 60 + 30
    /// Nur „jedes 2. Wochenende“: Rückgabe am Sonntag (sonst Montag) und ihre Uhrzeit.
    var returnsSunday = true
    var returnMinutes = 18 * 60
    var place = ""
    var custom: [Bool] = Array(repeating: true, count: 7) + Array(repeating: false, count: 7)
    /// Das eigene Muster stammt aus einem gesicherten Plan.
    var hasCustomPattern = false
    var nestHome = false
    /// Der Plan, der geändert wird.
    private(set) var old: CarePlan?
    /// Die Reihenfolge der Tage läuft weiter, solange der Rhythmus derselbe ist.
    var keepsRhythm = true
    private var starterChosen = false

    init(today: CivilDay) { start = today }

    /// Beim Ändern gilt der Plan ab dem nächsten Wechsel (heute zählt mit), sonst ab heute. Ein Plan, der erst noch beginnt,
    /// behält seinen Beginn.
    init(plan: CarePlan, today: CivilDay) {
        old = plan
        // Ältere Pläne „Nestmodell“ rechnen wie 7/7: als Rhythmus 7/7 mit Nest-Zusatz zeigen.
        model = plan.model == .nest ? .weekly : plan.model
        nestHome = plan.isNest
        start = plan.begins > today ? plan.begins
            : PlanCalculator(plan: plan).nextChangeover(after: today)?.day ?? today
        starter = plan.baseCaretaker(on: start)
        residence = plan.residence
        minutes = plan.handoverMinutes
        if plan.model == .alternateWeekends {
            returnsSunday = plan.weekendReturnsSunday ?? false
            returnMinutes = plan.weekendReturnMinutes ?? plan.handoverMinutes
        }
        place = plan.handoverPlace
        if !plan.customPattern.isEmpty {
            custom = plan.customPattern
            hasCustomPattern = plan.model == .custom
        }
    }

    /// Anderer Beginn: Wer beginnt, folgt dem bisherigen Plan, bis man es selbst gewählt hat.
    mutating func begin(on day: CivilDay) {
        start = day
        if let old, !starterChosen { starter = old.baseCaretaker(on: day) }
    }

    mutating func choose(starter role: ParentRole) {
        starter = role
        starterChosen = true
    }

    /// Derselbe Rhythmus wie im bisherigen Plan?
    var isSameRhythm: Bool {
        guard let old, model == (old.model == .nest ? .weekly : old.model) else { return false }
        return model != .custom || custom == old.customPattern
    }

    var continuesRhythm: Bool { keepsRhythm && isSameRhythm }

    /// „Jedes 2. Wochenende“: Freitag des ersten Wochenendes ab dem Beginn.
    var firstWeekend: CivilDay {
        let friday = plan().start
        guard friday < start else { return friday }
        return start.adding(days: (14 - friday.days(until: start) % 14) % 14)
    }

    /// Vergangene Nächte, die sich mit `plan` ändern würden. nil = keine Rückfrage nötig: Es gab bisher keine vergangenen Tage im
    /// Plan, oder der neue beginnt heute oder später.
    @MainActor
    static func pastChange(_ store: DataStore, adopting plan: CarePlan) -> Int? {
        let today = store.today
        guard plan.begins < today, let before = store.calculator, before.firstDay < today else { return nil }
        var changed = store.data
        changed.adopt(plan)
        return store.calculator(for: changed).map { before.changedNights(comparedTo: $0, before: today) }
    }

    /// Ein eigenes Muster braucht Tage bei beiden, sonst gäbe es nie eine Übergabe.
    var isComplete: Bool { model != .custom || (custom.contains(true) && custom.contains(false)) }

    /// Plan aus den Eingaben, für das gewählte Modell oder für die Vorschau eines anderen.
    func plan(_ option: PlanModel? = nil) -> CarePlan {
        let chosen = option ?? model
        var plan = CarePlan(model: chosen, start: start, starter: starter, handoverMinutes: minutes)
        plan.residence = residence
        plan.customPattern = custom
        plan.handoverPlace = place.trimmingCharacters(in: .whitespacesAndNewlines)
        plan.nestHome = nestHome ? true : nil
        plan.validFrom = start
        if chosen == .alternateWeekends {
            // Das Muster beginnt mit dem Freitag des ersten Wochenendes.
            plan.start = start.adding(days: (5 - start.isoWeekday + 7) % 7)
            plan.weekendReturnsSunday = returnsSunday
            plan.weekendReturnMinutes = returnMinutes
        }
        if continuesRhythm, chosen == model, let old {
            // Gleicher Rhythmus: Der alte Anker bleibt, sonst verschöben sich die Tage.
            plan.start = old.start
            plan.starter = old.starter
        }
        return plan
    }
}

/// Zwei Wochen Montag bis Sonntag als Häuser, darunter derselbe Plan als Satz.
struct PatternBox: View {
    let plan: CarePlan
    let names: ParentNames
    let place: (ParentRole) -> String

    var body: some View {
        let nights = PatternText.nights(plan)
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 0) {
                ForEach(0..<7, id: \.self) { index in
                    Text(Fmt.weekdayShort(PatternText.monday(plan).adding(days: index)))
                        .font(Style.text(.footnote, weight: index > 4 ? .semibold : .regular))
                        .foregroundStyle(index > 4 ? Style.ink : Style.mute)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                        .frame(maxWidth: .infinity)
                }
            }
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .accessibilityHidden(true)
            week(Array(nights.prefix(7))).padding(.top, 6)
            week(Array(nights.dropFirst(7))).padding(.top, 12)
            VStack(alignment: .leading, spacing: 4) {
                Text(PatternText.sentence(plan, place: place)).foregroundStyle(Style.ink)
                Text(PatternText.count(plan, place: place)).foregroundStyle(Style.mute)
            }
            .font(Style.text(.subheadline))
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, 12)
        }
        .softBox(padding: 16)
        .accessibilityElement(children: .combine)
    }

    private func week(_ nights: [Bool]) -> some View {
        VStack(spacing: 0) {
            FittedStreet(runs: RangeBand.runs(nights), look: .preview, names: names)
            GroundLine()
        }
    }
}

/// Der Satz unter der Vorschau, gerechnet aus denselben Nächten: zuerst das Wochenende, dann die Werktage.
enum PatternText {
    /// Erster Montag ab Beginn des Musters.
    static func monday(_ plan: CarePlan) -> CivilDay {
        plan.start.adding(days: (8 - plan.start.isoWeekday) % 7)
    }

    /// 14 Nächte ab diesem Montag; `true` = bei dir.
    static func nights(_ plan: CarePlan) -> [Bool] {
        let first = monday(plan)
        return (0..<14).map { plan.baseCaretaker(on: first.adding(days: $0)) == .me }
    }

    /// „Jedes zweite Wochenende bei dir, immer am Stück. Mo und Di bei dir, Mi und Do bei Jana, Fr im Wechsel.“
    /// Bei Mustern, die sich nicht alle zwei Wochen wiederholen, stimmt so ein Satz nicht: dann nur die Länge.
    static func sentence(_ plan: CarePlan, place: (ParentRole) -> String) -> String {
        let cycle = plan.cyclePattern.count
        guard cycle > 0, 14 % cycle == 0 else { return TN("wizard.repeats", cycle) }
        let nights = Self.nights(plan)
        return weekend(nights, place: place) + " " + weekdays(nights, place: place)
    }

    private static func weekend(_ nights: [Bool], place: (ParentRole) -> String) -> String {
        guard nights[5] == nights[6], nights[12] == nights[13] else { return T("wizard.weekend.split") }
        if nights[5] != nights[12] { return T("wizard.weekend.every2", place(.me)) }
        return T("wizard.weekend.all", place(nights[5] ? .me : .other))
    }

    private static func weekdays(_ nights: [Bool], place: (ParentRole) -> String) -> String {
        let mine = (0..<5).filter { nights[$0] && nights[$0 + 7] }
        let theirs = (0..<5).filter { !nights[$0] && !nights[$0 + 7] }
        let mixed = (0..<5).filter { nights[$0] != nights[$0 + 7] }
        var parts: [String] = []
        if !mine.isEmpty { parts.append(T("wizard.segment", days(mine), place(.me))) }
        if !theirs.isEmpty { parts.append(T("wizard.segment", days(theirs), place(.other))) }
        if !mixed.isEmpty { parts.append(T("wizard.segment.mixed", days(mixed))) }
        return Fmt.capitalized(parts.joined(separator: ", ")) + "."
    }

    /// „Mo und Di“ oder ab drei zusammenhängenden Tagen „Mo–Fr“.
    static func days(_ indices: [Int]) -> String {
        let monday = CivilDay(2024, 1, 1)
        let names = indices.map { Fmt.weekdayShort(monday.adding(days: $0)) }
        if let first = indices.first, let last = indices.last, indices.count > 2, last - first == indices.count - 1 {
            return "\(names[0])–\(names[names.count - 1])"
        }
        return Fmt.list(names)
    }

    /// „7 Nächte bei dir, 7 Nächte bei Jana“ über einen Durchlauf.
    static func count(_ plan: CarePlan, place: (ParentRole) -> String) -> String {
        let cycle = max(plan.cyclePattern.count, 1)
        let mine = (0..<cycle).filter { plan.baseCaretaker(on: plan.start.adding(days: $0)) == .me }.count
        return TN("count.nights", mine) + " " + place(.me) + ", " + TN("count.nights", cycle - mine) + " " + place(.other)
    }
}
