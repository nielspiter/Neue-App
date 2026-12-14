import SwiftUI
import PhotoCore

/// Plan-Assistent: Modell → Start → wer beginnt → Übergabezeit → Vorschau mit Tagen und Prozent → speichern.
struct PlanWizard: View {
    @Environment(DataStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    var isOnboarding = false
    let onDone: () -> Void

    @State private var step = 0
    @State private var model: PlanModel = .twoTwoFiveFive
    @State private var start: CivilDay = .today
    @State private var starter: ParentRole = .me
    @State private var residence: ParentRole = .me
    @State private var minutes = 16 * 60 + 30
    @State private var place = ""
    @State private var otherName = ""
    @State private var custom: [Bool] = Array(repeating: true, count: 7) + Array(repeating: false, count: 7)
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

    /// „SCHRITT 1 VON 5“ rechts, darunter fünf kräftige Abschnitte.
    private var progress: some View {
        VStack(alignment: .trailing, spacing: 8) {
            Text(T("wizard.step", "\(step + 1)", "\(steps)").uppercased())
                .font(Style.number(.footnote, weight: .regular))
                .tracking(1.4)
                .foregroundStyle(Style.mute)
            HStack(spacing: 4) {
                ForEach(0..<steps, id: \.self) { index in
                    Rectangle()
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
        HStack(spacing: 10) {
            if step > 0 {
                Button(T("common.back")) { withAnimation { step -= 1 } }
                    .buttonStyle(LineButtonStyle())
                    .frame(maxWidth: 120)
            }
            Button(step == steps - 1 ? T("wizard.save") : T("wizard.next.\(step)")) {
                if step == steps - 1 { save() } else { withAnimation { step += 1 } }
            }
            .buttonStyle(BlockButtonStyle.ink)
            .disabled(model == .custom && !custom.contains(true) && step >= 2)
        }
        .padding(.horizontal, Style.gutter)
        .padding(.vertical, 12)
    }

    private func load() {
        guard !loaded else { return }
        loaded = true
        otherName = store.data.otherParentName
        if let plan = store.data.plan {
            model = plan.model
            start = plan.start
            starter = plan.starter
            residence = plan.residence
            minutes = plan.handoverMinutes
            place = plan.handoverPlace
            if !plan.customPattern.isEmpty { custom = plan.customPattern }
        }
    }

    private var draft: CarePlan {
        var plan = CarePlan(model: model, start: start, starter: starter, handoverMinutes: minutes)
        plan.residence = residence
        plan.customPattern = custom
        plan.handoverPlace = place.trimmingCharacters(in: .whitespacesAndNewlines)
        if model == .alternateWeekends {
            // Das Muster beginnt mit dem Freitag des ersten Wochenendes.
            plan.start = start.adding(days: (5 - start.isoWeekday + 7) % 7)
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
            $0.plan = plan
            $0.otherParentName = name
        }
        Haptics.success()
        onDone()
        if !isOnboarding { dismiss() }
    }

    // MARK: Schritte

    /// Entwurf assistent-2 „Liste mit Bändern“: alle Modelle als ruhige Liste, je Modell ein Mini-Band auf derselben
    /// Tagesachse (14 Tage ab Start), das gewählte umrandet, darunter das Ergebnis als Waage.
    private var modelStep: some View {
        VStack(alignment: .leading, spacing: 0) {
            legend
                .padding(.bottom, 10)
            weekdayAxis
                .padding(.bottom, 4)
            ForEach(PlanModel.allCases) { option in
                modelRow(option)
            }
            modelResult
                .padding(.top, 18)
        }
    }

    /// „Vorschau: 14 Tage ab Mo., 14. Dez. ■ bei dir ■ bei Jana“
    private var legend: some View {
        (Text(T("wizard.preview.from", Fmt.dayShort(start)) + " ")
            + Text(verbatim: "■ ").foregroundStyle(Style.homeA) + Text(T("at.you") + "  ")
            + Text(verbatim: "■ ").foregroundStyle(Style.homeB) + Text(T("at.other", names(.other))))
            .font(Style.text(.subheadline))
            .foregroundStyle(Style.mute)
            .fixedSize(horizontal: false, vertical: true)
    }

    /// Wochentage einmal oben, ausgerichtet an den Mini-Bändern.
    private var weekdayAxis: some View {
        HStack(spacing: 10) {
            Spacer(minLength: 0)
            HStack(spacing: 1) {
                ForEach(0..<14, id: \.self) { index in
                    Text(String(Fmt.weekdayShort(start.adding(days: index)).prefix(1)))
                        .font(Style.number(.footnote, weight: .regular))
                        .foregroundStyle(Style.mute)
                        .frame(maxWidth: .infinity)
                        .padding(.leading, index == 7 ? 4 : 0)
                }
            }
            .frame(width: miniBandWidth)
            .lineLimit(1)
            .minimumScaleFactor(0.5)
        }
        .padding(.horizontal, 12)
        .accessibilityHidden(true)
    }

    @ScaledMetric(relativeTo: .body) private var miniBandWidth: CGFloat = 132

    private func modelRow(_ option: PlanModel) -> some View {
        let selected = model == option
        return Button { model = option } label: {
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .center, spacing: 10) {
                    modelText(option, selected: selected)
                    Spacer(minLength: 0)
                    miniPreview(option).frame(width: miniBandWidth)
                }
                VStack(alignment: .leading, spacing: 8) {
                    modelText(option, selected: selected)
                    miniPreview(option)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(selected ? Style.card : Color.clear, in: RoundedRectangle(cornerRadius: Style.radius))
            .overlay {
                if selected {
                    RoundedRectangle(cornerRadius: Style.radius).stroke(Style.ink, lineWidth: 2)
                }
            }
            .overlay(alignment: .bottom) {
                if !selected { Rectangle().fill(Style.hairline).frame(height: 1) }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    private func modelText(_ option: PlanModel, selected: Bool) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(spacing: 6) {
                if selected {
                    Image(systemName: "checkmark")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(Style.homeA)
                        .accessibilityHidden(true)
                }
                Text(T("model.\(option.rawValue)"))
                    .font(Style.text(.body, weight: .bold))
                    .foregroundStyle(Style.ink)
            }
            Text(option == .alternateWeekends ? T("model.alternateWeekends.sub.named", names(residence.opposite))
                 : T("model.\(option.rawValue).sub"))
                .font(Style.text(.footnote))
                .foregroundStyle(Style.mute)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// 14 Tage des Musters als kleines Band, mit Kerbe zwischen den Wochen. Beim Nestmodell wechseln die Eltern,
    /// die Farben zeigen, wer im Nest ist. „Eigenes“ ohne Muster: gestrichelter Rahmen.
    @ViewBuilder
    private func miniPreview(_ option: PlanModel) -> some View {
        let pattern = option == .custom ? custom : PlanModel.pattern(option)
        let calculator = PlanCalculator(plan: previewPlan(option))
        if option == .custom && model != .custom && store.data.plan?.model != .custom {
            RoundedRectangle(cornerRadius: 1)
                .stroke(Style.mute, style: StrokeStyle(lineWidth: 1, dash: [3, 2]))
                .frame(height: Style.miniBandHeight)
                .accessibilityHidden(true)
        } else {
            HStack(spacing: 1) {
                ForEach(0..<14, id: \.self) { index in
                    let day = start.adding(days: index)
                    let mine = pattern.isEmpty ? true : calculator.caretaker(on: day) == .me
                    Rectangle()
                        .fill(mine ? Style.homeA : Style.homeB)
                        .frame(height: Style.miniBandHeight)
                        .padding(.leading, index == 7 ? 4 : 0)
                }
            }
            .accessibilityHidden(true)
        }
    }

    /// Plan nur für die Vorschau eines Modells (gleicher Start, gleiche Rollen).
    private func previewPlan(_ option: PlanModel) -> CarePlan {
        var plan = CarePlan(model: option, start: start, starter: starter, handoverMinutes: minutes)
        plan.residence = residence
        plan.customPattern = custom
        if option == .alternateWeekends {
            plan.start = start.adding(days: (5 - start.isoWeekday + 7) % 7)
        }
        return plan
    }

    /// Ergebnis über einen ganzen Zyklus: „bei dir 50 % · 50 % bei Jana“, Waage, Rechenweg in Nächten.
    private var modelResult: some View {
        let plan = previewPlan(model)
        let cycle = max((plan.model == .custom ? plan.customPattern.count : PlanModel.pattern(plan.model).count), 1)
        let share = PlanCalculator(plan: plan).share(in: DayRange(plan.start, plan.start.adding(days: cycle - 1)))
        return VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .firstTextBaseline) {
                Text(T("at.you") + " ").font(Style.text(.body)) + Text(Fmt.percent(share.percentMe)).font(Style.number(.title3))
                Spacer(minLength: 8)
                Text(Fmt.percent(share.percentOther)).font(Style.number(.title3))
                    + Text(" " + T("at.other", names(.other))).font(Style.text(.body))
            }
            .foregroundStyle(Style.ink)
            GeometryReader { proxy in
                let left = proxy.size.width * CGFloat(share.percentMe) / 100
                ZStack(alignment: .topLeading) {
                    HStack(spacing: 0) {
                        Rectangle().fill(Style.homeA).frame(width: left)
                        Rectangle().fill(Style.homeB)
                    }
                    .frame(height: 10)
                    Triangle().fill(Style.ink)
                        .frame(width: 14, height: 10)
                        .offset(x: proxy.size.width / 2 - 7, y: 11)
                }
            }
            .frame(height: 22)
            .accessibilityHidden(true)
            Text(T("wizard.result.nights", "\(share.me)", "\(share.total)"))
                .font(Style.text(.footnote))
                .foregroundStyle(Style.mute)
        }
        .accessibilityElement(children: .combine)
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
        }
    }

    @ViewBuilder
    private var starterStep: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 6) {
                FieldLabel(T("wizard.other.name"))
                TextField(T("parent.other"), text: $otherName)
                    .textContentType(.givenName)
                    .font(Style.text(.body))
                    .padding(12)
                    .overlay(RoundedRectangle(cornerRadius: Style.radius).stroke(Style.line, lineWidth: 1))
            }
            switch model {
            case .alternateWeekends:
                FieldLabel(T("wizard.residence"))
                rolePicker($residence)
                Text(T("wizard.residence.hint", names(residence.opposite)))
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
        HStack(spacing: 10) {
            ForEach(ParentRole.allCases, id: \.self) { role in
                Button { selection.wrappedValue = role } label: {
                    Text(names(role))
                        .font(Style.text(.body, weight: .semibold))
                        .foregroundStyle(selection.wrappedValue == role ? Style.onHome : Style.ink)
                        .frame(maxWidth: .infinity, minHeight: 50)
                        .background(selection.wrappedValue == role ? Style.home(role) : Color.clear,
                                    in: RoundedRectangle(cornerRadius: Style.radius))
                        .overlay(RoundedRectangle(cornerRadius: Style.radius).stroke(Style.home(role), lineWidth: 2))
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(selection.wrappedValue == role ? .isSelected : [])
            }
        }
    }

    /// Eigenes Muster: Tage antippen, um sie zwischen den Zuhause zu wechseln; Länge 2 bis 28 Tage.
    private var customEditor: some View {
        VStack(alignment: .leading, spacing: 8) {
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 4), count: 7), spacing: 4) {
                ForEach(custom.indices, id: \.self) { index in
                    let day = start.adding(days: index)
                    Button { custom[index].toggle() } label: {
                        VStack(spacing: 0) {
                            Text(Fmt.weekdayShort(day)).font(Style.text(.caption2))
                            Text("\(index + 1)").font(Style.number(.footnote))
                        }
                        .foregroundStyle(Style.onHome)
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .background(custom[index] ? Style.homeA : Style.homeB, in: RoundedRectangle(cornerRadius: 2))
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(T("wizard.custom.a11y", "\(index + 1)", names(custom[index] ? .me : .other)))
                }
            }
            Stepper(T("wizard.custom.length", "\(custom.count)"), onIncrement: {
                if custom.count < 28 { custom.append(false) }
            }, onDecrement: {
                if custom.count > 2 { custom.removeLast() }
            })
            Text(T("wizard.custom.hint")).font(Style.text(.footnote)).foregroundStyle(Style.mute)
        }
    }

    private var timeStep: some View {
        VStack(alignment: .leading, spacing: 14) {
            MinutesPicker(title: T("wizard.time"), minutes: $minutes)
                .font(Style.text(.body))
            VStack(alignment: .leading, spacing: 6) {
                FieldLabel(T("wizard.place"))
                TextField(T("wizard.place.example"), text: $place)
                    .font(Style.text(.body))
                    .padding(12)
                    .overlay(RoundedRectangle(cornerRadius: Style.radius).stroke(Style.line, lineWidth: 1))
            }
            Text(T("wizard.time.hint")).font(Style.text(.footnote)).foregroundStyle(Style.mute)
        }
    }

    private var previewStep: some View {
        let plan = draft
        let calculator = PlanCalculator(plan: plan)
        let cycle = max((plan.model == .custom ? plan.customPattern.count : PlanModel.pattern(plan.model).count), 1)
        let share = calculator.share(in: DayRange(plan.start, plan.start.adding(days: cycle - 1)))
        return VStack(alignment: .leading, spacing: 16) {
            PendelBar(calculator: calculator, start: plan.start)
            ShareScale(share: share, names: names)
            Text(T("wizard.preview.cycle", "\(cycle)"))
                .font(Style.text(.footnote))
                .foregroundStyle(Style.mute)
            VStack(alignment: .leading, spacing: 4) {
                KeyValueRow(T("wizard.preview.model"), value: T("model.\(plan.model.rawValue)"))
                KeyValueRow(T("wizard.preview.start"), value: Fmt.day(plan.start))
                KeyValueRow(T("wizard.preview.time"), value: Fmt.time(plan.handoverMinutes))
            }
        }
    }
}
