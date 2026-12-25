import SwiftUI
import SwiftData
import PhotoCore

/// Ein Pflegeschritt: wie viel, für welche Fläche, und wie es geht. Alle Zahlen rechnet das iPhone.
struct StepView: View {
    let taskID: String
    let month: Int
    let year: Int

    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(BadgeStore.self) private var badges
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query(sort: \LawnCheck.date, order: .reverse) private var checks: [LawnCheck]
    @Query private var marks: [CareMark]
    @AppStorage(Stand.key) private var stand = 0
    @AppStorage(StepPlan.wholeKey) private var seedsWholeLawn = false

    private var isLarge: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        let book = LawnBook(checks: checks, marks: marks, stand: stand)
        if let task = book.tasks.first(where: { $0.id == taskID }) {
            page(task, book)
        } else {
            // Der Schritt gehört nach geänderten Angaben nicht mehr zum Plan.
            EmptyStateView(systemImage: "calendar", title: T("step.gone"), message: T("calendar.rest"))
                .frame(maxHeight: .infinity)
                .rasenSubpage("")
        }
    }

    @ViewBuilder private func page(_ task: CareTask, _ book: LawnBook) -> some View {
        let isDone = CareCalendar.isDone(task, marks: book.markKeys, year: year, month: month)
        let content = ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                picture(task, book)
                VStack(alignment: .leading, spacing: 0) {
                    TitleText(T(task.titleKey))
                    Text(MonthSpan.text(task.months)).font(.subheadline).foregroundStyle(Rasen.mute)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 2)
                    if let plan = book.plan(task, wholeLawn: seedsWholeLawn) { amounts(task, plan, book).padding(.top, 14) }
                    if isLarge { doneButton(task, book, isDone).padding(.top, 20) }
                    steps(task, book).padding(.top, 14)
                    if task.id == "soil_test" { limeNote.padding(.top, 12) }
                }
                .padding(.horizontal, Rasen.margin)
                .padding(.top, 10)
                .padding(.bottom, 24)
            }
        }
        Group {
            if isLarge { content } else { content.bottomBar { doneButton(task, book, isDone) } }
        }
        .rasenSubpage("")
    }

    @ViewBuilder private func picture(_ task: CareTask, _ book: LawnBook) -> some View {
        if let plan = book.plan(task, wholeLawn: seedsWholeLawn), !plan.material.isWater {
            SpreadView(material: plan.material, perSquareMeter: plan.perSquareMeter, height: 172)
                .animation(.easeInOut(duration: 0.25), value: plan.perSquareMeter)
        } else if task.id == "first_mow" || task.id == "last_mow" {
            StripView(height: 128, progress: 0.45)
        }
    }

    // MARK: Mengen

    private func amounts(_ task: CareTask, _ plan: StepPlan, _ book: LawnBook) -> some View {
        let parts = plan.parts
        return VStack(alignment: .leading, spacing: 10) {
            if StepPlan.allowsSpot(task), !book.seedSpot.isEmpty { scopeSwitch(book.seedSpot) }
            BigNumber(parts.value, parts.unit, size: 84)
            stepper(value: T("plan.area", Int(plan.area)), hint: areaHint(plan),
                    label: T("calc.area")) { up in changeArea(plan, up: up) }
            stepper(value: T(plan.material.isWater ? "plan.per.water" : "plan.per.grams", Int(plan.perSquareMeter)),
                    hint: T("step.source.\(plan.material.rawValue)"), label: T("calc.per")) { up in changePer(plan, up: up) }
            Text(plan.result.warns ? T("calc.warn.\(plan.material.rawValue)") : T("step.pack"))
                .font(.footnote.weight(plan.result.warns ? .semibold : .regular))
                .foregroundStyle(plan.result.warns ? Rasen.warn : Rasen.mute)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func areaHint(_ plan: StepPlan) -> String {
        guard let spot = plan.spot else { return T("step.area.lawn") }
        return SpotArea.isSet(spot) ? T("step.area.spot", spot) : T("step.area.guess", spot)
    }

    /// „Am Zaun“ oder „Ganzer Rasen“.
    private func scopeSwitch(_ spot: String) -> some View {
        let layout = isLarge ? AnyLayout(VStackLayout(spacing: 4)) : AnyLayout(HStackLayout(spacing: 0))
        return layout {
            scopeOption(spot, isOn: !seedsWholeLawn) { seedsWholeLawn = false }
            scopeOption(T("spot.whole"), isOn: seedsWholeLawn) { seedsWholeLawn = true }
        }
        .padding(4)
        .background(Rasen.soft, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
    }

    private func scopeOption(_ title: String, isOn: Bool, action: @escaping () -> Void) -> some View {
        Button {
            Haptics.tick()
            withAnimation(.easeInOut(duration: 0.2)) { action() }
        } label: {
            Text(title).font(.subheadline.weight(.semibold))
                .foregroundStyle(isOn ? Rasen.ink : Rasen.mute)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .padding(.horizontal, 10)
                .frame(maxWidth: .infinity, minHeight: 44)
                .background {
                    if isOn {
                        RoundedRectangle(cornerRadius: 20, style: .continuous).fill(Rasen.bg)
                            .shadow(color: .black.opacity(0.1), radius: 3, y: 1)
                    }
                }
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }

    private func stepper(value: String, hint: String, label: String, change: @escaping (Bool) -> Void) -> some View {
        HStack(spacing: 12) {
            stepButton("minus") { change(false) }
            VStack(spacing: 0) {
                Text(value).font(.body.weight(.semibold)).monospacedDigit().foregroundStyle(Rasen.ink)
                Text(hint).font(.footnote).foregroundStyle(Rasen.mute)
            }
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity)
            stepButton("plus") { change(true) }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(label)
        .accessibilityValue("\(value), \(hint)")
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment: change(true)
            case .decrement: change(false)
            @unknown default: break
            }
        }
    }

    private func stepButton(_ symbol: String, action: @escaping () -> Void) -> some View {
        Button {
            Haptics.tick()
            action()
        } label: { RoundIcon(symbol: symbol) }
            .buttonStyle(.plain)
            .buttonRepeatBehavior(.enabled)
    }

    private func changeArea(_ plan: StepPlan, up: Bool) {
        let next = StepPlan.changedArea(plan.area, up: up)
        if let spot = plan.spot {
            SpotArea.save(next, for: spot)
        } else {
            var answers = OnboardingStore.load()
            var profile = LawnProfile(answers: answers)
            profile.area = max(next, 5)
            profile.apply(to: &answers)
            OnboardingStore.save(answers)
        }
        Stand.bump()
    }

    private func changePer(_ plan: StepPlan, up: Bool) {
        let range = plan.material.range
        let next = plan.perSquareMeter + (up ? plan.material.step : -plan.material.step)
        PackValue.save(min(max(next, range.lowerBound), range.upperBound), for: plan.material)
        Stand.bump()
    }

    // MARK: So geht es

    private func steps(_ task: CareTask, _ book: LawnBook) -> some View {
        let lines = stepLines(task, book)
        return VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(lines.enumerated()), id: \.offset) { index, line in
                if index > 0 { Hairline() }
                Text(line).font(.body).foregroundStyle(Rasen.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.vertical, 10)
                    .frame(minHeight: 44, alignment: .leading)
            }
        }
    }

    private func stepLines(_ task: CareTask, _ book: LawnBook) -> [String] {
        guard StepPlan.allowsSpot(task) else { return Sentences.split(T(task.detailKey)) }
        var lines = [T("care.overseed.s1"), T("care.overseed.s2"), T("care.overseed.s3"), T("care.overseed.s4")]
        if let analysis = book.latest?.analysis, !seedsWholeLawn || book.seedSpot.isEmpty, Advice.isShade(analysis, profile: book.profile) {
            lines.insert(T("advice.sun"), at: 0)
        }
        return lines
    }

    private var limeNote: some View {
        Text(T("calendar.limeAfterTest")).font(.subheadline).foregroundStyle(Rasen.mute)
            .fixedSize(horizontal: false, vertical: true)
    }

    private func doneButton(_ task: CareTask, _ book: LawnBook, _ isDone: Bool) -> some View {
        Button {
            CareMarks.set(task, done: !isDone, month: month, year: year, marks: marks, context: context, badges: badges)
            if !isDone { dismiss() }
        } label: { Text(isDone ? T("step.undo") : T("step.markDone", T(task.titleKey))) }
            .buttonStyle(PillStyle(kind: isDone ? .soft : .ink))
            .accessibilityIdentifier("step.done")
    }
}
