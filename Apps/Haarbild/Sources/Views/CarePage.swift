import SwiftUI
import SwiftData
import PhotoCore

/// Pflege: was zwischen den Fotos abgehakt wurde, die Schritte der Routine, die Angaben dazu und der eigene Stand.
struct CarePage: View {
    @Environment(PlanStore.self) private var planStore
    @Query private var logs: [CareLog]
    @State private var editMode = EditMode.inactive
    @State private var undo: RoutineUndo?

    private static let rowInsets = EdgeInsets(top: 12, leading: Ink.margin, bottom: 12, trailing: Ink.margin)

    var body: some View {
        ScrollViewReader { proxy in
            list.task {
                guard ScreenshotSupport.scrollsToHairType else { return }
                try? await Task.sleep(for: .milliseconds(600))
                proxy.scrollTo("answers", anchor: .top)
            }
        }
    }

    private func changeRoutine(_ change: (inout [CareItem]) -> Void) {
        guard let before = planStore.plan?.routine else { return }
        var after = before
        change(&after)
        guard after != before else { return }
        planStore.plan?.routine = after
        undo = RoutineUndo(before: before, after: after)
    }

    private var list: some View {
        List {
            if let plan = planStore.plan {
                Section {
                    CareBand(plan: plan)
                        .listRowInsets(EdgeInsets())
                        .listRowSeparator(.hidden)
                    Text(T("profile.routine")).sectionTitle()
                        .listRowInsets(EdgeInsets(top: 24, leading: Ink.margin, bottom: 6, trailing: Ink.margin))
                        .listRowSeparator(.hidden)
                    ForEach(plan.routine) { item in
                        RoutineRow(item: item, done: logs.count(for: item.id, inWeekOf: CoreClock.now))
                            .listRowInsets(Self.rowInsets)
                            // Die Trennlinie endet mit dem Wert statt daneben.
                            .alignmentGuide(.listRowSeparatorTrailing) { $0[.trailing] }
                    }
                    .onDelete { offsets in changeRoutine { $0.remove(atOffsets: offsets) } }
                    if let undo, let before = undo.restored(plan.routine) {
                        Button(T("common.undo")) {
                            planStore.plan?.routine = before
                            self.undo = nil
                        }
                        .fontWeight(.medium)
                        .listRowInsets(Self.rowInsets)
                        .accessibilityIdentifier("care.undo")
                    }
                    Button(T("profile.routine.reset")) {
                        changeRoutine { $0 = plan.base }
                    }
                    .fontWeight(.medium)
                    .listRowInsets(Self.rowInsets)
                } footer: {
                    Text(T("profile.routine.footer")).font(.footnote).foregroundStyle(Ink.muted)
                }
                .listRowBackground(Ink.page)
                Section {
                    HairAnswers(plan: plan) { change in planStore.plan?.answer(change) }
                        .id("answers")
                        .listRowInsets(Self.rowInsets)
                        .listRowSeparator(.hidden)
                }
                .listRowBackground(Ink.page)
            }
            Section {
                NavigationLink { ProgressPage() } label: { Text(T("progress.title")) }
                    .listRowInsets(Self.rowInsets)
            }
            .listRowBackground(Ink.page)
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .foregroundStyle(Ink.text)
        .background(Ink.page.ignoresSafeArea())
        .environment(\.editMode, $editMode)
        .navigationTitle(T("profile.care"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            // Löschen geht auch ohne Wischen. Eigene Taste, damit sie der Sprachwahl der App folgt.
            if planStore.plan?.routine.isEmpty == false {
                Button(editMode.isEditing ? T("common.done") : T("common.edit")) {
                    editMode = editMode.isEditing ? .inactive : .active
                }
                .accessibilityIdentifier("care.edit")
            }
        }
        .toolbar(.visible, for: .navigationBar)
        // Deckend, sonst schimmert weggerollter Text hinter Uhr und Zurück-Knopf durch.
        .toolbarBackground(Ink.page, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
    }
}

/// Stand der Routine vor und nach dem Löschen oder Zurücksetzen. Zurück geht es nur, solange seither nichts anderes geschah.
struct RoutineUndo: Equatable {
    let before: [CareItem]
    let after: [CareItem]

    func restored(_ current: [CareItem]) -> [CareItem]? { current == after ? before : nil }
}

/// Angaben, nach denen sich die Routine richtet: Haartyp, Wäschen, bisherige Pflege. Freiwillig und jederzeit änderbar.
private struct HairAnswers: View {
    let plan: HairPlan
    let onChange: ((inout HairPlan) -> Void) -> Void

    private func washes(_ count: Int) -> String { "\(count) " + T("q.washes.unit") }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("care.hair")).sectionTitle()
            Text(T("q.washes.sub")).font(.subheadline).foregroundStyle(Ink.muted)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 4)
                .padding(.bottom, 10)
            Hairline()
            Text(T("q.type.title")).font(.body.weight(.semibold)).foregroundStyle(Ink.text)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.vertical, 14)
            HairTypePhotos(chosen: plan.hairType) { id in onChange { $0.hairType = id } }
            ExampleNote()
                .padding(.horizontal, -Ink.margin)
                .padding(.bottom, 14)
            Menu {
                Picker(T("q.washes.title"), selection: Binding(get: { plan.washesAnswered ? plan.washesPerWeek : 0 }, set: { new in
                    onChange { plan in
                        plan.washesPerWeek = new
                        plan.hasWashes = true
                    }
                })) {
                    ForEach(1...7, id: \.self) { Text(washes($0)).tag($0) }
                }
            } label: {
                LinkRow(title: T("q.washes.title"), value: plan.washesAnswered ? washes(plan.washesPerWeek) : T("care.open"),
                        symbol: "chevron.up.chevron.down")
            }
            .accessibilityIdentifier("care.washes")
            Hairline()
            Text(T("q.care.title")).font(.body.weight(.semibold)).foregroundStyle(Ink.text).padding(.vertical, 14)
            ForEach(AppRecipe.currentCare) { option in
                let isOn = plan.currentCare.contains(option.id)
                Button { toggle(option) } label: {
                    AnswerRow(option: option, isOn: isOn, isTight: true) { EmptyView() }
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(isOn ? .isSelected : [])
                .accessibilityIdentifier("care.now.\(option.id)")
            }
            Hairline()
        }
        .padding(.top, 12)
    }

    private func toggle(_ option: OnboardingOption) {
        Haptics.tick()
        let chosen = HairQuestions.toggled(option, in: AppRecipe.currentCare, chosen: plan.currentCare)
        onChange { $0.currentCare = OnboardingAnswers(values: ["care": chosen ?? ""]).list("care") }
    }
}

/// Die Haarstruktur wählt man am Foto: Glatt, wellig, lockig und kraus nebeneinander, bei größerer Schrift zu zweit.
private struct HairTypePhotos: View {
    let chosen: String
    let onPick: (String) -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let count = typeSize >= .xLarge ? 2 : 4
        let columns: [GridItem] = Array(repeating: GridItem(.flexible(), spacing: 2, alignment: .top), count: count)
        LazyVGrid(columns: columns, spacing: 12) {
            ForEach(AppRecipe.hairTypes) { option in tile(option) }
        }
    }

    private func tile(_ option: OnboardingOption) -> some View {
        let isOn = chosen == option.id
        return Button {
            Haptics.tick()
            onPick(option.id)
        } label: {
            VStack(spacing: 6) {
                Image(uiImage: DemoArt.hairType(option.id))
                    .resizable()
                    .aspectRatio(1, contentMode: .fit)
                    .overlay { if isOn { Rectangle().strokeBorder(Ink.text, lineWidth: 3) } }
                HStack(spacing: 4) {
                    if isOn { Image(systemName: "checkmark").font(.footnote.weight(.bold)) }
                    Text(option.title).font(.subheadline.weight(isOn ? .semibold : .regular))
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .foregroundStyle(Ink.text)
            }
            .frame(maxWidth: .infinity, minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(option.title)
        .accessibilityAddTraits(isOn ? .isSelected : [])
        .accessibilityIdentifier("care.hairType.\(option.id)")
    }
}

/// Ein Schritt mit seiner Woche: so viele Felder wie geplant (täglich = die ganze Breite), gefüllt ist, was abgehakt wurde.
private struct RoutineRow: View {
    let item: CareItem
    let done: Int

    private var planned: Int { min(max(item.timesPerWeek, 1), 7) }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            PairRow(title: item.shownTitle, value: T("care.week", min(done, planned), planned), line: false)
            WeekStrips(planned: planned, done: min(done, planned)).frame(height: 10)
        }
    }
}

/// Die Fotos der letzten Termine, unter jedem die Zahl der Schritte seit dem Foto davor. So steht neben jedem Vergleich,
/// was in dieser Zeit gemacht wurde. Eine Wirkung wird damit nicht behauptet.
struct CareBand: View {
    let plan: HairPlan
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query(sort: \HairCheck.date) private var checks: [HairCheck]
    @Query private var logs: [CareLog]

    private var isLarge: Bool { typeSize.isAccessibilitySize }

    /// Eine Spalte: Tag, Foto und Zahl.
    private struct Column: Identifiable {
        let id: Int
        let day: String
        let count: String
        let isNewest: Bool
    }

    private var places: [HairCheck] { HairMath.perPlace(checks.filter(\.countsForTrend), plan: plan) }

    private func columns(_ all: [HairCheck], _ band: [HairCheck], now: Date) -> [Column] {
        var result: [Column] = []
        for (index, check) in band.enumerated() {
            let position = all.count - band.count + index
            var count = T("care.strip.start")
            if position > 0 {
                count = T("profile.care.steps", HairMath.careCount(logs, from: all[position - 1].date, to: check.date))
            }
            result.append(Column(id: index, day: check.date.shortDay, count: count, isNewest: index == band.count - 1))
        }
        if let last = band.last {
            let next = plan.nextCheck(after: HairMath.scheduleDate(checks))
            let day = HairMath.daysUntil(next, now: now) <= 0 ? now.shortDay : next.shortDay
            result.append(Column(id: band.count, day: day, count: T("care.strip.now", sinceLast(last, now: now)), isNewest: false))
        }
        return result
    }

    private func sinceLast(_ check: HairCheck, now: Date) -> Int { HairMath.careCount(logs, from: check.date, to: now) }

    var body: some View {
        let now = CoreClock.now
        let all = places
        let band = Array(all.suffix(3))
        VStack(alignment: .leading, spacing: 0) {
            if let last = band.last {
                Text(T("care.since", sinceLast(last, now: now))).headline().padding(.horizontal, Ink.margin)
                let shown = columns(all, band, now: now)
                if isLarge {
                    // Auch in größter Schrift steht über jeder Spalte ihr Tag, auch über dem leeren Platz.
                    labels(shown, \.day, muted: true).padding(.top, 16)
                    strip(band).padding(.top, 7)
                    ForEach(shown) { column in
                        PairRow(title: column.day, value: column.count, line: false).padding(.horizontal, Ink.margin).padding(.top, 10)
                    }
                } else {
                    labels(shown, \.day, muted: true).padding(.top, 16)
                    strip(band).padding(.top, 7)
                    labels(shown, \.count, muted: false).padding(.top, 8)
                }
                SampleNote()
                Text(T("care.strip.note")).font(.subheadline).foregroundStyle(Ink.muted)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, Ink.margin)
                    .padding(.top, 12)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 8)
    }

    private func strip(_ band: [HairCheck]) -> some View {
        let wanted = plan.focusZone
        let zone: HairZone = band.contains { $0.zonePhoto(wanted) != nil } ? wanted : .hairline
        let images: [UIImage?] = band.map { $0.zoneImage(zone) } + [nil]
        return StripBand(images: images, zone: zone, height: 160)
    }

    private func labels(_ columns: [Column], _ text: KeyPath<Column, String>, muted: Bool) -> some View {
        HStack(spacing: 2) {
            ForEach(columns) { column in
                Text(column[keyPath: text])
                    .fontWeight(column.isNewest && muted ? .semibold : .regular)
                    .foregroundStyle(muted && !column.isNewest ? Ink.muted : Ink.text)
                    .padding(.trailing, 4)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .padding(.horizontal, Ink.margin)
        .font(.subheadline)
        .lineLimit(1)
        .minimumScaleFactor(0.7)
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
    }
}
