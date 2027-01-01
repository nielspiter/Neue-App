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
    @Query private var entries: [DiaryEntry]
    @AppStorage(Stand.key) private var stand = 0
    @AppStorage(StepPlan.wholeKey) private var seedsWholeLawn = false
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    @State private var showsLime = false

    private var isLarge: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        let book = LawnBook(checks: checks, marks: marks, entries: entries, stand: stand)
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
        // In der neuen Gestaltung gibt es beim Ruhenlassen nichts abzuhaken.
        let isRest = task.isRest && !LookVariant.ticksRest(lookRaw)
        let content = ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                picture(task, book)
                VStack(alignment: .leading, spacing: 0) {
                    TitleText(T(task.titleKey))
                    Text(MonthSpan.text(task.months)).font(.subheadline).foregroundStyle(Rasen.mute)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 2)
                    if let block = book.block(task) {
                        Text(block.text).font(.body.weight(.semibold)).foregroundStyle(Rasen.warn)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.top, 14)
                        if case .estimated = block { FeedEstimateButton(estimates: book.estimates).padding(.top, 12) }
                    } else if let slot = asks(task, book) {
                        FeedQuestion(slot: slot).padding(.top, 14)
                    } else if let plan = book.plan(task, wholeLawn: seedsWholeLawn) {
                        amounts(task, plan, book).padding(.top, 14)
                    }
                    if isLarge, !isRest { doneButton(task, book, isDone).padding(.top, 20) }
                    // Beim Dünger stehen Gehalt und Hinweise ausführlich da.
                    if task.feedSlot == nil { StepNoteList(notes: book.notes(task)).padding(.top, 14) }
                    steps(task, book).padding(.top, 14)
                    if task.id == "soil_test" { limeNote.padding(.top, 12) }
                    if task.feedSlot != nil || task.id == "soil_test" { SafetyNotes(iron: task.feedSlot != nil).padding(.top, 12) }
                }
                .padding(.horizontal, Rasen.margin)
                .padding(.top, 10)
                .padding(.bottom, 24)
            }
        }
        Group {
            if isLarge || isRest { content } else { content.bottomBar { doneButton(task, book, isDone) } }
        }
        .rasenSubpage("")
    }

    /// Vor der ersten Gabe: der Gehalt der Packung ist noch nicht bekannt.
    private func asks(_ task: CareTask, _ book: LawnBook) -> FeedSlot? {
        CareCalendar.isDone(task, marks: book.markKeys, year: year, month: month) ? nil : book.asksPack(task)
    }

    @ViewBuilder private func picture(_ task: CareTask, _ book: LawnBook) -> some View {
        if asks(task, book) == nil, let plan = book.plan(task, wholeLawn: seedsWholeLawn), !plan.material.isWater {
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
            if StepPlan.allowsSpot(task) { scopeSwitch(scopeName(book)) }
            BigNumber(parts.value, parts.unit, size: 84)
            if plan.spotParts.isEmpty {
                AmountStepper(value: T("plan.area", Int(plan.area)), hint: T("step.area.lawn"),
                              label: T("calc.area")) { up in changeArea(plan.area, up: up) }
            }
            ForEach(plan.spotParts) { part in
                AmountStepper(value: T("plan.area", Int(part.area)), hint: areaHint(part),
                              label: T("calc.area")) { up in changeSpot(part, up: up) }
            }
            if let dose = plan.dose { FeedSettings(dose: dose, year: book.feed) } else { packRow(plan) }
        }
    }

    @ViewBuilder private func packRow(_ plan: StepPlan) -> some View {
        AmountStepper(value: T(plan.material.isWater ? "plan.per.water" : "plan.per.grams", Int(plan.perSquareMeter)),
                      hint: T("step.source.\(plan.material.rawValue)"), label: T("calc.per")) { up in changePer(plan, up: up) }
        Text(plan.result.warns ? T("calc.warn.\(plan.material.rawValue)") : T("step.pack"))
            .font(.footnote.weight(plan.result.warns ? .semibold : .regular))
            .foregroundStyle(plan.result.warns ? Rasen.warn : Rasen.mute)
            .fixedSize(horizontal: false, vertical: true)
    }

    private func areaHint(_ part: SpotPart) -> String {
        let name = part.name.isEmpty ? T("spot.affected") : part.name
        return SpotArea.isSet(part.name) ? T("step.area.spot", name) : T("step.area.guess", name)
    }

    /// Name der einen betroffenen Stelle, sonst „Betroffene Stellen“.
    private func scopeName(_ book: LawnBook) -> String {
        let parts = book.seedParts
        return parts.count == 1 && !parts[0].name.isEmpty ? parts[0].name : T("spot.affected")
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
                .minimumScaleFactor(0.75)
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

    private func changeSpot(_ part: SpotPart, up: Bool) {
        SpotArea.save(StepPlan.changedArea(part.area, up: up), for: part.name)
        Stand.bump()
    }

    private func changeArea(_ area: Double, up: Bool) {
        var answers = OnboardingStore.load()
        var profile = LawnProfile(answers: answers)
        profile.area = max(StepPlan.changedArea(area, up: up), 5)
        profile.apply(to: &answers)
        OnboardingStore.save(answers)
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
        guard StepPlan.allowsSpot(task) else {
            let soil = task.material == .water && ["sand", "clay"].contains(book.profile.soil.rawValue) ? [T("soil.water.\(book.profile.soil.rawValue)")] : []
            return Sentences.split(T(task.detailKey)) + soil
        }
        var lines = [T("care.overseed.s1"), T("care.overseed.s2"), T("care.overseed.s3"), T("care.overseed.s4"), T("care.overseed.s5")]
        if !seedsWholeLawn, book.seedsInShade {
            lines.insert(T("advice.sun"), at: 0)
        }
        return lines
    }

    private var limeNote: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("calendar.limeAfterTest")).font(.subheadline).foregroundStyle(Rasen.mute)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.bottom, 10)
            Hairline()
            // Direkt zur Menge, ohne Umweg über den Kalender.
            Button { showsLime = true } label: { LinkRow(title: T("calc.title"), value: T("material.lime")) }
                .buttonStyle(.plain)
                .accessibilityIdentifier("step.lime")
            Hairline()
        }
        .sheet(isPresented: $showsLime) { CalculatorView(material: .lime).presentationDetents([.medium, .large]) }
    }

    @ViewBuilder private func doneButton(_ task: CareTask, _ book: LawnBook, _ isDone: Bool) -> some View {
        if book.isByDiary(task, month: month, year: year) {
            NavigationLink(value: Route.diary) { Text(T("step.byDiary")) }
                .buttonStyle(PillStyle(kind: .soft))
                .accessibilityIdentifier("step.done")
        } else {
            Button {
                let isKept = CareMarks.set(task, done: !isDone, month: month, year: year, book: book, context: context, badges: badges)
                if isKept, !isDone { dismiss() }
            } label: { Text(isDone ? T("step.undo") : T("step.markDone", T(task.titleKey))) }
                .buttonStyle(PillStyle(kind: isDone ? .soft : .ink))
                .accessibilityIdentifier("step.done")
        }
    }
}
