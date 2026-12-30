import SwiftUI
import SwiftData
import PhotoCore
import PhotoCoreShared

/// Heute: das Urteil, darunter dieselbe Stelle als ein Streifen je Check, die Pflege zum Abhaken und ein Knopf.
struct TodayView: View {
    @Environment(\.modelContext) private var context
    @Environment(PlanStore.self) private var planStore
    @Environment(BadgeStore.self) private var badges
    @Environment(CoreServices.self) private var core
    @Query(sort: \HairCheck.date, order: .reverse) private var checks: [HairCheck]
    @Query(sort: \CareLog.date, order: .reverse) private var logs: [CareLog]
    @Query private var treatments: [Treatment]
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var openStep: String?
    @State private var showsAllSteps = false
    @State private var showImport = false
    @State private var showCompare = false

    let now: Date
    let onCheck: () -> Void
    let onCompare: () -> Void

    private var plan: HairPlan? { planStore.plan }
    private var latest: HairCheck? { HairMath.lastCheck(checks) }
    private var routine: [CareItem] { plan?.routine ?? [] }
    private var nextCheck: Date { plan?.nextCheck(after: HairMath.scheduleDate(checks)) ?? now }
    private var daysLeft: Int { HairMath.daysUntil(nextCheck, now: now) }
    private var isDue: Bool { latest == nil || daysLeft <= 0 }

    /// Für das Startbildschirm-Widget: nächster Check und heute Abgehaktes, gleiche Rechnung wie hier.
    private var widgetValues: HairWidgetValues? {
        guard plan != nil else { return nil }
        return HairWidgetValues(nextCheck: nextCheck,
                                routineDone: routine.filter { logs.doneToday($0.id, now: now) }.count,
                                routineTotal: routine.count)
    }

    private var isLarge: Bool { typeSize.isAccessibilitySize }

    /// Checks, die für den Verlauf zählen, ältester zuerst.
    private var trend: [HairCheck] { Array(checks.filter(\.countsForTrend).reversed()) }

    /// Der neueste Check liegt nur Tage hinter dem vorigen: Er prüft Licht und Winkel und füllt keinen neuen Termin.
    private var isProbe: Bool {
        guard let latest, latest.countsForTrend, let before = HairMath.previousReliable(before: latest, in: checks) else { return false }
        return HairMath.isTooSoon(last: before.date, now: latest.date)
    }

    /// Die letzten drei Termine; nach einer Gegenprobe die beiden Fotos, um die es geht.
    private var band: [HairCheck] {
        // Beginnt der Vergleich immer wieder neu, bleibt das allererste Startbild vorn.
        if let first = trend.first, HairMath.isInterrupted(checks) { return [first] + trend.dropFirst().suffix(2) }
        return isProbe ? Array(trend.suffix(2)) : Array(HairMath.strips(trend, plan: plan).suffix(3))
    }

    /// Bis der nächste Check fällig ist, gibt es mit dem Startbild allein nichts zu vergleichen. Ein älteres Foto aus der
    /// Mediathek schließt diese Lücke am ersten Tag, kostet nichts und wird nicht verschickt.
    private var wantsOlderPhoto: Bool { checks.count == 1 && latest != nil && !isDue }
    private var canCompareOlder: Bool {
        checks.contains(where: \.isImported) && HairZone.allCases.contains { HairMath.comparePair(checks, zone: $0) != nil }
    }

    /// Bereich aus dem Fragebogen, sonst der Ansatz (das einzige Pflichtfoto).
    private var zone: HairZone {
        let wanted = plan?.focusZone ?? .hairline
        return band.contains { $0.zonePhoto(wanted) != nil } ? wanted : .hairline
    }

    var body: some View {
        let story = latest.flatMap { HairMath.story(of: $0, in: checks) }
        VStack(spacing: 0) {
            ScrollViewReader { proxy in
                GeometryReader { geo in
                    ScrollView {
                        PageStack(fold: isLarge ? nil : geo.size.height - 8) { page(story) }
                            .padding(.top, 8)
                            .padding(.bottom, 24)
                    }
                }
                .task {
                    guard ScreenshotSupport.scrollsToCare else { return }
                    try? await Task.sleep(nanoseconds: 600_000_000)
                    proxy.scrollTo("care", anchor: .top)
                }
            }
            if !isLarge {
                mainButton
                    .padding(.horizontal, Ink.margin)
                    .padding(.top, 10)
                    .padding(.bottom, 14)
                    .background(Ink.page)
                    .softEdge()
            }
        }
        .inkPage()
        .sheet(isPresented: $showImport, onDismiss: { if canCompareOlder { showCompare = true } }) {
            ImportPhotosSheet().presentationBackground(Ink.page)
        }
        .fullScreenCover(isPresented: $showCompare) { ComparePage() }
        .onChange(of: widgetValues, initial: true) { _, values in values?.write(to: HairWidget.store) }
        // Am neuen Tag steht im Widget sonst noch der Stand von gestern.
        .onChange(of: now) { _, _ in widgetValues?.write(to: HairWidget.store) }
    }

    /// Jeder Teil steht für sich, damit das erste Bild nie mitten in einer Zeile endet. Der Pflichthinweis kommt zuletzt.
    @ViewBuilder private func page(_ story: HairMath.Story?) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            if !isLarge { Text(now.longDay).font(.subheadline).foregroundStyle(Ink.muted) }
            Text(title(story)).headline()
        }
        .padding(.horizontal, Ink.margin)
        VStack(spacing: 0) {
            strips
            SampleNote()
        }
        .padding(.top, 16)
        if isLarge { mainButton.padding(.horizontal, Ink.margin).padding(.top, 16) }
        words(story).padding(.horizontal, Ink.margin)
        routineList
        if isLarge, latest != nil, !isDue {
            Button(T("today.new", daysLeft), action: onCheck)
                .buttonStyle(InkTextButton())
                .padding(.horizontal, Ink.margin)
                .padding(.top, 14)
                .accessibilityIdentifier("today.check")
        }
        Text(T("disclaimer")).font(.footnote).foregroundStyle(Ink.muted)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, Ink.margin)
            .padding(.top, 24)
    }

    /// Was zu den Streifen zu sagen ist: ein Satz, sonst nur, was wirklich ansteht.
    private func words(_ story: HairMath.Story?) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(bandText).font(isLarge ? .body : .subheadline).foregroundStyle(isLarge ? Ink.text : Ink.muted)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 14)
            if let reason = latest?.trendExclusion {
                Text(reason).font(.body.weight(.medium)).foregroundStyle(Ink.text)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 12)
            }
            if let story, latest?.countsForTrend == true {
                if let sentence = sentence(story) {
                    Text(sentence).font(.body).foregroundStyle(Ink.text)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 12)
                }
                StoryNotes(story: story, weakReason: latest?.weakReason,
                           showsTreatment: HairMath.showsTreatmentNote(story.verdict, treatments: treatments, plan: plan))
                if let latest, latest.analysis?.hasZones == true {
                    FeelingSection(story: story, feeling: .constant(latest.feeling), hasLoss: latest.hasLoss, asks: false)
                }
            }
            if offersProbe {
                Button(action: onCheck) { LinkRow(title: T("today.probe"), line: false) }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("today.probe")
            }
            doctorNote.padding(.top, 24)
        }
    }

    private func title(_ story: HairMath.Story?) -> String {
        guard let story else { return T("today.first.title") }
        if story.startsNew || story.isInterrupted { return story.title }
        return story.verdict == .first && latest?.countsForTrend == true ? T("today.start.title") : story.title
    }

    /// Seit wann, oder was der nächste Check klärt. Ohne Veränderung sagt die Überschrift schon alles.
    private func sentence(_ story: HairMath.Story) -> String? {
        if story.isInterrupted { return T("interrupted.d") }
        switch story.verdict {
        case .thinner: return story.previousDate.map { T("result.thinner", $0.dayMonth) }
        case .denser: return story.previousDate.map { T("result.denser", $0.dayMonth) }
        case .pending: return T("verdict.pending.d")
        case .first: return story.startsNew ? T("result.newStart") : nil
        case .unchanged, .notComparable: return nil
        }
    }

    // MARK: Streifen

    @ViewBuilder private var strips: some View {
        let band = self.band, zone = self.zone
        let images = band.map { $0.zoneImage(zone) }
        if isLarge {
            if !images.isEmpty {
                Button(action: onCompare) {
                    VStack(spacing: 7) {
                        days(images.count)
                        StripBand(images: images, zone: zone, height: 120)
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(stripsLabel)
            }
        } else {
            VStack(spacing: 7) {
                days(band.count + 1)
                StripBand(images: images + [nil], zone: zone, height: 266, due: isDue && !band.isEmpty ? band.count : nil, outlines: false)
                    .overlay {
                        HStack(spacing: 2) {
                            ForEach(0...band.count, id: \.self) { index in
                                if index == band.count {
                                    slot.frame(maxWidth: .infinity)
                                } else {
                                    Color.clear.contentShape(Rectangle()).onTapGesture(perform: onCompare)
                                        .frame(maxWidth: .infinity)
                                        .accessibilityHidden(true)
                                }
                            }
                        }
                        .padding(.horizontal, Ink.margin)
                    }
            }
        }
    }

    /// Über jedem Streifen sein Tag, auch in größter Schrift.
    private func days(_ count: Int) -> some View {
        HStack(spacing: 2) {
            ForEach(0..<count, id: \.self) { index in
                day(index).frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .padding(.horizontal, Ink.margin)
        .accessibilityHidden(true)
    }

    private func day(_ index: Int) -> some View {
        let band = self.band
        let isNewest = isDue ? index == band.count : index == band.count - 1
        let text = index < band.count ? band[index].date.shortDay : isDue ? now.shortDay : nextCheck.shortDay
        return Text(text)
            .font(.subheadline.weight(isNewest ? .semibold : .regular))
            .foregroundStyle(isNewest ? Ink.text : Ink.muted)
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .padding(.trailing, 4)
            .dynamicTypeSize(...(isLarge ? DynamicTypeSize.accessibility1 : DynamicTypeSize.xLarge))
    }

    /// Der nächste Platz: öffnet die Kamera, auch vor dem Termin.
    private var slot: some View {
        Button(action: onCheck) {
            VStack(spacing: 8) {
                Image(systemName: "camera")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundStyle(Ink.text)
                    .frame(width: 44, height: 44)
                    .background(Ink.page, in: Circle())
                Text(isDue ? T("today.slot.now") : T("today.slot", daysLeft))
                    .font(.subheadline)
                    .foregroundStyle(Ink.muted)
                    .multilineTextAlignment(.center)
                    .minimumScaleFactor(0.7)
                    .dynamicTypeSize(...DynamicTypeSize.xLarge)
            }
            .padding(.horizontal, 10)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(isDue ? T("today.due.cta") : T("today.new", daysLeft))
        .accessibilityHint(T("today.early"))
        .accessibilityIdentifier("today.slot")
    }

    private var stripsLabel: String {
        guard let first = band.first, let last = band.last, first !== last else { return zone.title }
        return "\(zone.title), " + T("today.range", first.date.dayMonth, last.date.dayMonth)
    }

    /// Ein Satz unter den Streifen. Die Tage stehen über den Streifen.
    private var bandText: String {
        guard let first = band.first, let last = band.last else {
            return latest == nil ? T("today.first.d") : T("today.noband")
        }
        if first === last { return wantsOlderPhoto ? T("today.older.d") : T("today.start.d") }
        if isProbe { return T("today.probe.d") }
        return T("today.strips.\(zone.rawValue)")
    }

    @ViewBuilder private var doctorNote: some View {
        if let latest, let hint = DoctorHint(latest) {
            DoctorSection(hint: hint, loss: Binding(get: { latest.hasLoss }, set: { latest.hasLoss = $0; try? context.save() }),
                          showsSwitch: latest.showsLossSwitch) {
                latest.declineQuestions()
                try? context.save()
            }
        } else if let text = plan?.onsetNote(now: now) {
            DoctorNote(text: text)
        }
    }

    // MARK: Nächster Schritt

    private var mainButton: some View {
        Button(mainTitle, action: mainAction)
            .buttonStyle(InkButton())
            .accessibilityIdentifier(isDue ? "today.check" : wantsOlderPhoto ? "today.older" : "today.compare")
    }

    private func mainAction() {
        if isDue { onCheck() } else if wantsOlderPhoto { showImport = true } else if trend.count < 2, canCompareOlder { showCompare = true } else { onCompare() }
    }

    /// Eine Gegenprobe kostet ohne Abo einen Gratis-Check, deshalb steht sie nur mit Abo (auch in den Gratis-Tagen) da.
    private var offersProbe: Bool { core.purchases.hasAccess && latest?.countsForTrend == true && !isDue && !isProbe }

    private var mainTitle: String {
        if latest == nil { return T("today.first.cta") }
        if isDue { return T("today.due.cta") }
        if wantsOlderPhoto { return T("today.older") }
        return isLarge ? T("today.compare.short") : T("today.compare")
    }

    // MARK: Routine

    private var careSteps: [CareItem] { HairMath.careOrder(routine, logs: logs, now: now) }

    /// Überschrift und erste Zeile gehören zusammen, die übrigen Zeilen stehen einzeln.
    @ViewBuilder private var routineList: some View {
        let steps = careSteps
        let shown = showsAllSteps || steps.count <= 3 ? steps : Array(steps.prefix(2))
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                Text(T("today.routine")).sectionTitle()
                Spacer(minLength: 0)
                if steps.count > 3, !isLarge { allButton(steps.count) }
            }
            .padding(.bottom, 2)
            if let first = shown.first {
                careRow(first, line: false)
            } else {
                Text(T("today.routine.empty")).font(.body).foregroundStyle(Ink.muted)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 8)
            }
        }
        .padding(.horizontal, Ink.margin)
        .padding(.top, 24)
        .id("care")
        ForEach(Array(shown.dropFirst())) { item in
            careRow(item, line: true).padding(.horizontal, Ink.margin)
        }
        if steps.count > 3, isLarge { allButton(steps.count).padding(.horizontal, Ink.margin) }
    }

    private func careRow(_ item: CareItem, line: Bool) -> some View {
        CareRow(item: item,
                doneThisWeek: logs.count(for: item.id, inWeekOf: now),
                doneToday: logs.doneToday(item.id, now: now),
                isOpen: openStep == item.id,
                line: line,
                onToggle: { toggle(item) },
                onOpen: { openStep = openStep == item.id ? nil : item.id })
    }

    private func allButton(_ count: Int) -> some View {
        Button { showsAllSteps.toggle() } label: {
            HStack(spacing: 6) {
                Text(showsAllSteps ? T("today.less") : T("today.all", count))
                Image(systemName: showsAllSteps ? "chevron.up" : "chevron.down").font(.footnote.weight(.semibold))
            }
            .font(isLarge ? .body : .subheadline)
            .foregroundStyle(Ink.muted)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("today.all")
    }

    private func toggle(_ item: CareItem) {
        let moment = CoreClock.now
        let done = logs.filter { $0.itemID == item.id && $0.isOn(moment) }
        if !done.isEmpty {
            done.forEach { context.delete($0) }
            try? context.save()
            let stillDone = logs.contains { log in
                log.isOn(moment) && !done.contains { $0 === log }
            }
            Task { await CareReminder.refresh(doneToday: stillDone) }
            return
        }
        let before = HairMath.weekProgress(routine: routine, logs: logs, now: moment)
        let log = CareLog(date: moment, itemID: item.id)
        context.insert(log)
        try? context.save()
        Haptics.success()
        if before < 1, HairMath.weekProgress(routine: routine, logs: logs + [log], now: moment) >= 1 {
            core.notePositiveMoment()
        }
        Achievements.evaluate(context: context, badges: badges, plan: plan)
        // Heute abgehakt: heute Abend keine Erinnerung mehr.
        Task { await CareReminder.refresh(doneToday: true) }
    }
}
