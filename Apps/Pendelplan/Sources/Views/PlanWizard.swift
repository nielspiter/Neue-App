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
                    VStack(alignment: .leading, spacing: 16) {
                        Text(T("wizard.step", "\(step + 1)", "\(steps)"))
                            .font(Style.number(.footnote, weight: .regular))
                            .foregroundStyle(Style.mute)
                        Text(T("wizard.title.\(step)"))
                            .font(Style.head(.title2))
                            .foregroundStyle(Style.ink)
                        switch step {
                        case 0: modelStep
                        case 1: startStep
                        case 2: starterStep
                        case 3: timeStep
                        default: previewStep
                        }
                    }
                    .padding(16)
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

    private var progress: some View {
        HStack(spacing: 4) {
            ForEach(0..<steps, id: \.self) { index in
                Rectangle()
                    .fill(index <= step ? Style.action : Style.mute.opacity(0.3))
                    .frame(height: 4)
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
        .accessibilityHidden(true)
    }

    private var buttons: some View {
        HStack(spacing: 10) {
            if step > 0 {
                Button(T("common.back")) { withAnimation { step -= 1 } }
                    .buttonStyle(LineButtonStyle())
                    .frame(maxWidth: 140)
            }
            Button(step == steps - 1 ? T("wizard.save") : T("common.next")) {
                if step == steps - 1 { save() } else { withAnimation { step += 1 } }
            }
            .buttonStyle(BlockButtonStyle())
            .disabled(model == .custom && !custom.contains(true) && step >= 2)
        }
        .padding(16)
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

    private var modelStep: some View {
        VStack(spacing: 10) {
            ForEach(PlanModel.allCases) { option in
                Button { model = option } label: {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text(T("model.\(option.rawValue)"))
                                .font(Style.text(.body, weight: .semibold))
                                .foregroundStyle(Style.ink)
                            Spacer()
                            Image(systemName: model == option ? "checkmark.square.fill" : "square")
                                .foregroundStyle(model == option ? Style.action : Style.mute)
                                .accessibilityHidden(true)
                        }
                        Text(T("model.\(option.rawValue).sub"))
                            .font(Style.text(.footnote))
                            .foregroundStyle(Style.mute)
                            .multilineTextAlignment(.leading)
                        miniPreview(option)
                    }
                    .ticket(punched: false)
                    .overlay(RoundedRectangle(cornerRadius: Style.radius)
                        .stroke(model == option ? Style.action : Color.clear, lineWidth: 3))
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(model == option ? .isSelected : [])
            }
        }
    }

    /// 14 Tage des Musters als kleines Band.
    private func miniPreview(_ option: PlanModel) -> some View {
        let pattern = option == .custom ? custom : PlanModel.pattern(option)
        return HStack(spacing: 1) {
            ForEach(0..<14, id: \.self) { index in
                let first = pattern.isEmpty ? true : pattern[index % pattern.count]
                Rectangle().fill(first ? Style.homeA : Style.homeB).frame(height: 10)
            }
        }
        .accessibilityHidden(true)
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
