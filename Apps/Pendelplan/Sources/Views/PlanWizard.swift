import SwiftUI
import PhotoCore

/// Plan-Assistent: Modell → Start → wer beginnt → Übergabezeit → Vorschau mit Tagen und Prozent → speichern.
struct PlanWizard: View {
    @Environment(DataStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize
    var isOnboarding = false
    let onDone: () -> Void

    @State private var step = 0
    @State private var model: PlanModel = .twoTwoFiveFive
    @State private var start: CivilDay = .today
    @State private var starter: ParentRole = .me
    @State private var residence: ParentRole = .me
    @State private var minutes = 16 * 60 + 30
    /// Nur „jedes 2. Wochenende“: Rückgabe am Sonntag (sonst Montag) und ihre Uhrzeit.
    @State private var returnsSunday = true
    @State private var returnMinutes = 18 * 60
    @State private var place = ""
    @State private var otherName = ""
    @State private var custom: [Bool] = Array(repeating: true, count: 7) + Array(repeating: false, count: 7)
    /// Nest: Die Kinder bleiben am selben Ort, die Eltern wechseln (Zusatz zu jedem Rhythmus).
    @State private var nestHome = false
    @State private var loaded = false

    private let steps = 5

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 0) {
                progress
                ScrollView {
                    VStack(alignment: .leading, spacing: 14) {
                        Text(title)
                            .font(Style.head(.title))
                            .foregroundStyle(Style.ink)
                            .fixedSize(horizontal: false, vertical: true)
                            .accessibilityAddTraits(.isHeader)
                        switch step {
                        case 0: modelStep
                        case 1: startStep
                        case 2: starterStep
                        case 3: timeStep
                        default: previewStep
                        }
                    }
                    .padding(.horizontal, Style.gutter)
                    .padding(.vertical, 16)
                }
                buttons
            }
            .timecardBackground()
            .toolbar {
                if !isOnboarding {
                    ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                }
            }
            .onAppear(perform: load)
        }
    }

    // MARK: Ablauf

    private var childNames: [String] { store.data.children.map(\.name).filter { !$0.isEmpty } }

    private var title: String {
        if step == 0, !childNames.isEmpty {
            let list = ListFormatter()
            list.locale = LanguageSettings.locale
            return T(childNames.count == 1 ? "wizard.title.model.one" : "wizard.title.model.many",
                     list.string(from: childNames) ?? "")
        }
        return T("wizard.title.\(step)")
    }

    /// „Schritt 1 von 5“, darunter fünf Abschnitte.
    private var progress: some View {
        VStack(alignment: .trailing, spacing: 8) {
            Text(T("wizard.step", "\(step + 1)", "\(steps)"))
                .font(Style.number(.footnote, weight: .regular))
                .foregroundStyle(Style.mute)
            HStack(spacing: 4) {
                ForEach(0..<steps, id: \.self) { index in
                    Capsule()
                        .fill(index <= step ? Style.ink : Style.hairline)
                        .frame(height: 4)
                }
            }
            .accessibilityHidden(true)
        }
        .padding(.horizontal, Style.gutter)
        .padding(.top, 8)
    }

    private var buttons: some View {
        BottomBar {
            if typeSize >= .xxxLarge {
                nextButton
                if step > 0 { backButton }
            } else {
                HStack(spacing: 10) {
                    if step > 0 { backButton.frame(maxWidth: 130) }
                    nextButton
                }
            }
        }
    }

    private var backButton: some View {
        Button(T("common.back")) { withAnimation { step -= 1 } }
            .buttonStyle(LineButtonStyle())
    }

    private var nextButton: some View {
        Button(step == steps - 1 ? T("wizard.save") : T("common.next")) {
            if step == steps - 1 { save() } else { withAnimation { step += 1 } }
        }
        .buttonStyle(BlockButtonStyle.ink)
        // Ein eigenes Muster braucht Tage bei beiden, sonst gäbe es nie eine Übergabe.
        .disabled(model == .custom && step >= 2 && !(custom.contains(true) && custom.contains(false)))
    }

    private func load() {
        guard !loaded else { return }
        loaded = true
        otherName = store.data.otherParentName
        if let plan = store.data.plan {
            // Ältere Pläne „Nestmodell“ rechnen wie 7/7: als Rhythmus 7/7 mit Nest-Zusatz zeigen.
            model = plan.model == .nest ? .weekly : plan.model
            nestHome = plan.isNest
            start = plan.begins
            starter = plan.starter
            residence = plan.residence
            minutes = plan.handoverMinutes
            if plan.model == .alternateWeekends {
                returnsSunday = plan.weekendReturnsSunday ?? false
                returnMinutes = plan.weekendReturnMinutes ?? plan.handoverMinutes
            }
            place = plan.handoverPlace
            if !plan.customPattern.isEmpty { custom = plan.customPattern }
        }
    }

    private var draft: CarePlan { plan(model) }

    /// Plan aus den Eingaben, für das gewählte Modell und für die Vorschau der anderen.
    private func plan(_ option: PlanModel) -> CarePlan {
        var plan = CarePlan(model: option, start: start, starter: starter, handoverMinutes: minutes)
        plan.residence = residence
        plan.customPattern = custom
        plan.handoverPlace = place.trimmingCharacters(in: .whitespacesAndNewlines)
        plan.nestHome = nestHome ? true : nil
        plan.validFrom = start
        if option == .alternateWeekends {
            // Das Muster beginnt mit dem Freitag des ersten Wochenendes.
            plan.start = start.adding(days: (5 - start.isoWeekday + 7) % 7)
            plan.weekendReturnsSunday = returnsSunday
            plan.weekendReturnMinutes = returnMinutes
        }
        return plan
    }

    private var names: ParentNames {
        let name = otherName.trimmingCharacters(in: .whitespacesAndNewlines)
        return ParentNames(me: T("parent.me"), other: name.isEmpty ? T("parent.other") : name)
    }

    private func save() {
        let plan = draft
        let name = otherName.trimmingCharacters(in: .whitespacesAndNewlines)
        store.update {
            $0.adopt(plan)
            $0.otherParentName = name
        }
        Haptics.success()
        onDone()
        if !isOnboarding { dismiss() }
    }

    // MARK: Schritte

    /// Sechs Vorlagen als ruhige Liste, jede mit einem Band aus 14 Tagen ab Start. Die gewählte ist umrandet, zeigt die
    /// Wochentage und erklärt sich in Alltagssprache („Mo–Mi bei dir, Do–So bei Jana …“), gerechnet aus demselben Plan
    /// wie der Kalender. Darunter das Nest als Zusatz zu jedem Rhythmus.
    private var modelStep: some View {
        VStack(alignment: .leading, spacing: 0) {
            legend
                .padding(.bottom, 10)
            ForEach(PlanModel.templates) { option in
                modelRow(option)
            }
            nestToggle
                .padding(.top, 18)
        }
    }

    /// „14 Tage ab Mo., 14. Dez.“, darunter die Legende mit Farbfeld (Zuhause B zusätzlich gestreift).
    private var legend: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(T("wizard.preview.from", Fmt.dayShort(start)))
            let layout = typeSize >= .xxxLarge ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4))
                : AnyLayout(HStackLayout(spacing: 14))
            layout {
                HStack(spacing: 6) { HomeSwatch(role: .me); Text(T("at.you")) }
                HStack(spacing: 6) { HomeSwatch(role: .other); Text(T("at.other", names(.other))) }
            }
        }
        .font(Style.text(.subheadline))
        .foregroundStyle(Style.mute)
        .fixedSize(horizontal: false, vertical: true)
    }

    /// Nest: Die Kinder bleiben in einer Wohnung, die Eltern wechseln – mit jedem Rhythmus oben.
    private var nestToggle: some View {
        VStack(alignment: .leading, spacing: 4) {
            Toggle(isOn: $nestHome) {
                Text(T("wizard.nest"))
                    .font(Style.text(.body, weight: .semibold))
                    .foregroundStyle(Style.ink)
            }
            .tint(Style.action)
            Text(T("wizard.nest.sub"))
                .font(Style.text(.footnote))
                .foregroundStyle(Style.mute)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func modelRow(_ option: PlanModel) -> some View {
        let selected = model == option
        return Button { model = option } label: {
            VStack(alignment: .leading, spacing: 8) {
                modelText(option, selected: selected)
                strip(option, selected: selected)
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(selected ? Style.card : Color.clear, in: RoundedRectangle(cornerRadius: Style.radius, style: .continuous))
            .overlay {
                if selected {
                    RoundedRectangle(cornerRadius: Style.radius, style: .continuous).stroke(Style.ink, lineWidth: 2)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    private func modelText(_ option: PlanModel, selected: Bool) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(spacing: 6) {
                Text(T("model.\(option.rawValue)"))
                    .font(Style.text(.body, weight: .semibold))
                    .foregroundStyle(Style.ink)
                    .frame(maxWidth: .infinity, alignment: .leading)
                if selected {
                    Image(systemName: "checkmark")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(Style.ink)
                        .accessibilityHidden(true)
                }
            }
            Text(modelDescription(option))
                .font(Style.text(.subheadline))
                .foregroundStyle(Style.mute)
            if selected { selectedExplanation(option) }
        }
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
    }

    private func modelDescription(_ option: PlanModel) -> String {
        guard option == .alternateWeekends else { return T("model.\(option.rawValue).sub") }
        return T(returnsSunday ? "model.alternateWeekends.sub.named" : "model.alternateWeekends.sub.monday", names(residence.opposite))
    }

    /// Alltagssatz der gewählten Vorlage aus dem tatsächlichen Plan: „Mo–Mi bei dir · Do–So bei Jana · …“
    /// und darunter „7 Nächte bei dir, 7 Nächte bei Jana“.
    @ViewBuilder
    private func selectedExplanation(_ option: PlanModel) -> some View {
        let segments = plan(option).cycleSegments()
        if !segments.isEmpty {
            let mine = segments.filter { $0.role == .me }.reduce(0) { $0 + $1.days }
            let total = segments.reduce(0) { $0 + $1.days }
            VStack(alignment: .leading, spacing: 2) {
                if option != .alternateWeekends {
                    Text(segments.prefix(6).map(segmentText).joined(separator: " · ") + (segments.count > 6 ? " …" : ""))
                        .foregroundStyle(Style.ink)
                }
                Text(TN("count.nights", mine) + " " + T("at.you") + ", "
                     + TN("count.nights", total - mine) + " " + T("at.other", names(.other)))
                    .foregroundStyle(Style.mute)
            }
            .font(Style.text(.subheadline))
            .padding(.top, 4)
        }
    }

    private func segmentText(_ segment: PlanSegment) -> String {
        let first = Fmt.weekdayShort(segment.first)
        let days = segment.days == 1 ? first : "\(first)–\(Fmt.weekdayShort(segment.last))"
        return T("wizard.segment", days, segment.role == .me ? T("at.you") : T("at.other", names(.other)))
    }

    /// 14 Tage des Musters als Band, ein Feld je Tag; bei der gewählten Vorlage mit Wochentagen darüber.
    /// „Eigenes Muster“, solange es keines gibt: leerer Rahmen.
    @ViewBuilder
    private func strip(_ option: PlanModel, selected: Bool) -> some View {
        let height: CGFloat = selected ? 28 : Style.miniBandHeight
        if option == .custom && model != .custom && store.data.plan?.model != .custom {
            RoundedRectangle(cornerRadius: 4)
                .stroke(Style.mute, style: StrokeStyle(lineWidth: 1, dash: [3, 2]))
                .frame(height: height)
                .accessibilityHidden(true)
        } else {
            let calculator = PlanCalculator(plan: plan(option))
            HStack(spacing: 2) {
                ForEach(0..<14, id: \.self) { index in
                    let day = start.adding(days: index)
                    VStack(spacing: 3) {
                        if selected {
                            Text(String(Fmt.weekdayShort(day).prefix(1)))
                                .font(.system(size: 13, weight: day.isWeekend ? .semibold : .regular))
                                .foregroundStyle(day.isWeekend ? Style.ink : Style.mute)
                        }
                        HomeFill(role: calculator.caretaker(on: day))
                            .frame(height: height)
                            .clipShape(RoundedRectangle(cornerRadius: 3))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.leading, index == 7 ? 4 : 0)
                }
            }
            .accessibilityHidden(true)
        }
    }

    private var startStep: some View {
        VStack(alignment: .leading, spacing: 12) {
            DayPicker(title: T("wizard.start"), day: $start)
                .datePickerStyle(.graphical)
                .tint(Style.action)
            if model == .alternateWeekends {
                Text(T("wizard.start.weekend", Fmt.day(draft.start)))
                    .font(Style.text(.footnote))
                    .foregroundStyle(Style.mute)
            } else {
                Text(T("wizard.start.hint"))
                    .font(Style.text(.footnote))
                    .foregroundStyle(Style.mute)
            }
            if let old = store.data.plan, start > old.begins {
                Text(T("wizard.start.old", Fmt.day(start)))
                    .font(Style.text(.footnote))
                    .foregroundStyle(Style.ink)
            }
        }
    }

    @ViewBuilder
    private var starterStep: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 6) {
                FieldLabel(T("wizard.other.name"))
                TextField(T("parent.other"), text: $otherName)
                    .textContentType(.givenName)
                    .fieldFrame()
            }
            switch model {
            case .alternateWeekends:
                FieldLabel(T("wizard.residence"))
                rolePicker($residence)
                Text(modelDescription(.alternateWeekends))
                    .font(Style.text(.footnote)).foregroundStyle(Style.mute)
            case .custom:
                FieldLabel(T("wizard.custom"))
                customEditor
            default:
                FieldLabel(T("wizard.starter"))
                rolePicker($starter)
            }
        }
    }

    private func rolePicker(_ selection: Binding<ParentRole>) -> some View {
        let layout = typeSize >= .xxxLarge ? AnyLayout(VStackLayout(spacing: 10)) : AnyLayout(HStackLayout(spacing: 10))
        return layout {
            ForEach(ParentRole.allCases, id: \.self) { role in
                Button { selection.wrappedValue = role } label: {
                    let on = selection.wrappedValue == role
                    HStack(spacing: 6) {
                        if on {
                            Image(systemName: "checkmark").font(.system(size: 15, weight: .bold)).accessibilityHidden(true)
                        }
                        Text(names(role))
                    }
                    .font(Style.text(.body, weight: .semibold))
                    .foregroundStyle(on ? actionText(role) : Style.ink)
                    .padding(8)
                    .frame(maxWidth: .infinity, minHeight: 50)
                    .background(on ? actionFill(role) : Style.card, in: RoundedRectangle(cornerRadius: Style.radius, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: Style.radius, style: .continuous).stroke(on ? Color.clear : Style.line, lineWidth: 1))
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(selection.wrappedValue == role ? .isSelected : [])
            }
        }
    }

    /// Zuhause-Farbe als Knopffläche mit lesbarer Schrift (Koralle dunkel, Kobalt).
    private func actionFill(_ role: ParentRole) -> Color { role == .me ? Style.homeAAction : Style.homeB }
    private func actionText(_ role: ParentRole) -> Color { role == .me ? Style.onHomeAAction : Style.onHome }

    /// Eigenes Muster: Tage antippen, um sie zwischen den Zuhause zu wechseln; Länge 2 bis 28 Tage.
    private var customEditor: some View {
        VStack(alignment: .leading, spacing: 8) {
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 4), count: 7), spacing: 4) {
                ForEach(custom.indices, id: \.self) { index in
                    let day = start.adding(days: index)
                    Button { custom[index].toggle() } label: {
                        VStack(spacing: 0) {
                            Text(Fmt.weekdayShort(day)).font(Style.text(.footnote)).lineLimit(1).minimumScaleFactor(0.7)
                            Text("\(index + 1)").font(Style.number(.footnote))
                        }
                        .foregroundStyle(actionText(custom[index] ? .me : .other))
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .background(actionFill(custom[index] ? .me : .other), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                        .overlay(alignment: .bottom) {
                            // Ohne Farbe unterscheidbar: Tage beim anderen Elternteil mit Strich unten.
                            if !custom[index] {
                                Rectangle().fill(Style.onHome).frame(height: 3).padding(.horizontal, 6).padding(.bottom, 4)
                            }
                        }
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(T("wizard.custom.a11y", "\(index + 1)", names(custom[index] ? .me : .other)))
                }
            }
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            Stepper(TN("wizard.custom.length", custom.count), onIncrement: {
                if custom.count < 28 { custom.append(false) }
            }, onDecrement: {
                if custom.count > 2 { custom.removeLast() }
            })
            Text(T("wizard.custom.hint")).font(Style.text(.footnote)).foregroundStyle(Style.mute)
        }
    }

    private var timeStep: some View {
        VStack(alignment: .leading, spacing: 14) {
            if model == .alternateWeekends {
                MinutesPicker(title: T("wizard.time.friday"), minutes: $minutes)
                Picker(T("wizard.return.day"), selection: $returnsSunday) {
                    Text(Fmt.weekday(CivilDay(2024, 1, 7))).tag(true)
                    Text(Fmt.weekday(CivilDay(2024, 1, 8))).tag(false)
                }
                .pickerStyle(.segmented)
                .accessibilityLabel(T("wizard.return.day"))
                MinutesPicker(title: T("wizard.return.time"), minutes: $returnMinutes)
            } else {
                MinutesPicker(title: T("wizard.time"), minutes: $minutes)
            }
            VStack(alignment: .leading, spacing: 6) {
                FieldLabel(T("wizard.place"))
                TextField(T("wizard.place.example"), text: $place)
                    .fieldFrame()
            }
            Text(T(model == .alternateWeekends ? "wizard.time.hint.weekend" : "wizard.time.hint"))
                .font(Style.text(.footnote)).foregroundStyle(Style.mute)
        }
        .font(Style.text(.body))
    }

    private var previewStep: some View {
        let plan = draft
        let calculator = PlanCalculator(plan: plan)
        let cycle = max(plan.cyclePattern.count, 1)
        let share = calculator.share(in: DayRange(plan.start, plan.start.adding(days: cycle - 1)))
        return VStack(alignment: .leading, spacing: 16) {
            PreviewBand(calculator: calculator, range: DayRange(start, start.adding(days: 13)), otherName: names(.other))
            ShareScale(share: share, names: ParentNames(me: T("bar.me"), other: names(.other)))
            Text(TN("wizard.preview.cycle", cycle))
                .font(Style.text(.footnote))
                .foregroundStyle(Style.mute)
            VStack(alignment: .leading, spacing: 4) {
                KeyValueRow(T("wizard.preview.model"),
                            value: T("model.\(plan.model.rawValue)") + (plan.isNest ? " · " + T("wizard.nest.short") : ""))
                KeyValueRow(T("wizard.preview.start"), value: Fmt.day(start))
                if model == .alternateWeekends {
                    KeyValueRow(T("wizard.time.friday"), value: Fmt.time(plan.handoverMinutes))
                    KeyValueRow(T("wizard.return.time"),
                                value: Fmt.weekday(CivilDay(2024, 1, returnsSunday ? 7 : 8)) + ", " + Fmt.time(returnMinutes))
                } else {
                    KeyValueRow(T("wizard.preview.time"), value: Fmt.time(plan.handoverMinutes))
                }
            }
        }
    }
}
