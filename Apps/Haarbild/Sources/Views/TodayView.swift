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
    /// Neue Gestaltung zum Testen: die Montage statt der Streifen.
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    /// In der Montage gewählter Bereich.
    @State private var picked: HairZone?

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
        let board = self.board(story)
        VStack(spacing: 0) {
            ScrollViewReader { proxy in
                GeometryReader { geo in
                    ScrollView {
                        PageStack(fold: isLarge ? nil : geo.size.height - 8) {
                            if let board { montagePage(board, size: geo.size) } else { page(story) }
                        }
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
                buttons(story)
                    .padding(.horizontal, Ink.margin)
                    .padding(.top, 10)
                    .padding(.bottom, showsSide(story) ? 6 : 14)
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
        if isLarge { buttons(story).padding(.horizontal, Ink.margin).padding(.top, 16) }
        words(story).padding(.horizontal, Ink.margin)
        routineList
        if isLarge, latest != nil, !isDue, !needsNewPhoto(story) {
            Button(T("today.new", daysLeft), action: onCheck)
                .buttonStyle(InkTextButton())
                .padding(.horizontal, Ink.margin)
                .padding(.top, 14)
                .accessibilityIdentifier("today.check")
        }
        Text(StoryNotes.disclaimer(once: namesPracticeOnce(story))).font(.footnote).foregroundStyle(Ink.muted)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, Ink.margin)
            .padding(.top, 24)
    }

    private func namesPracticeOnce(_ story: HairMath.Story?) -> Bool {
        StoryNotes.namesPracticeOnce(story, counts: latest?.countsForTrend == true)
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
                           showsTreatment: HairMath.showsTreatmentNote(story.verdict, treatments: treatments, plan: plan),
                           isOnlyPlace: namesPracticeOnce(story))
                if let latest, latest.analysis?.hasZones == true {
                    FeelingSection(story: story, feeling: .constant(latest.feeling), hasLoss: latest.hasLoss, asks: false)
                }
            }
            if offersProbe, !needsNewPhoto(story) {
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
            DoctorSection(hint: hint, loss: Binding(get: { latest.hasLoss }, set: { latest.hasLoss = $0; context.sichernOderMelden() }),
                          showsSwitch: latest.showsLossSwitch) {
                latest.declineQuestions()
                context.sichernOderMelden()
            }
        } else if let text = plan?.onsetNote(now: now) {
            DoctorNote(text: text)
        }
    }

    // MARK: Montage (neue Gestaltung)

    /// Was die Montage zeigt.
    private struct Board {
        let story: HairMath.Story
        let zone: HairZone
        let checks: [HairCheck]
    }

    private func pieces(_ zone: HairZone) -> [HairCheck] {
        HairMath.montage(checks, plan: plan) { $0.zoneImage(zone) != nil }
    }

    /// `nil` = bisheriger Aufbau: andere Gestaltung gewählt, größte Schriften oder noch keine zwei Fotos.
    private func board(_ story: HairMath.Story?) -> Board? {
        guard LookVariant.shown(lookRaw) == .bold, !isLarge, let story, let latest else { return nil }
        // Zuerst der Bereich mit der Veränderung, dann der aus dem Fragebogen.
        var wishes: [HairZone] = []
        if let changed = story.change.zone { wishes.append(changed) }
        wishes.append(plan?.focusZone ?? .hairline)
        wishes += HairZone.allCases
        let usable: [HairZone] = wishes.filter { pieces($0).count >= 2 }
        guard let fallback = usable.first else { return nil }
        let standard: HairZone = usable.first { pieces($0).last === latest } ?? fallback
        let zone: HairZone = picked ?? standard
        return Board(story: story, zone: zone, checks: pieces(zone))
    }

    /// Texte zum Stand: ganze Sätze, und ob der Satz zum langsamen Rückgang als kurze Zeile dasteht.
    private struct Reading {
        var lines: [String] = []
        var showsSlowRow = false
        /// Steht hinter „Mehr“.
        var more: [String] = []
    }

    private func reading(_ story: HairMath.Story) -> Reading {
        var result = Reading()
        let counts = latest?.countsForTrend == true
        if isDue { result.lines.append(T("road.due")) }
        if !counts, !story.isInterrupted, let latest {
            // Dieses Foto sagt nichts. Was davor galt, steht weiter da, auch „lichter“ mit dem Rat zur Hautarztpraxis.
            let last: HairCheck? = trend.last
            let stand: HairMath.Story? = last.flatMap { HairMath.story(of: $0, in: checks) }
            let words = OutWords.make(latest, stand: stand, date: last?.date, again: story.unsureInRow >= 2)
            result.lines += words.lines
            result.more = words.more
            return result
        }
        if isProbe { result.lines.append(T("today.probe.d")) }
        if !story.isInterrupted, let sentence = sentence(story) { result.lines.append(sentence) }
        let keepsTreatment = HairMath.showsTreatmentNote(story.verdict, treatments: treatments, plan: plan)
        let notes: [String] = StoryNotes.lines(story, weakReason: latest?.weakReason, showsTreatment: keepsTreatment)
        result.showsSlowRow = StoryNotes.shortensSlow(story)
        let slow: String = T("slow.note")
        result.lines += result.showsSlowRow ? notes.filter { $0 != slow } : notes
        return result
    }

    private var hasDoctorNote: Bool {
        if let latest, DoctorHint(latest) != nil { return true }
        return plan?.onsetNote(now: now) != nil
    }

    private func hasConflict(_ story: HairMath.Story) -> Bool {
        guard let latest, latest.countsForTrend, latest.analysis?.hasZones == true else { return false }
        return FeelingSection.conflict(story, feeling: latest.feeling, hasLoss: latest.hasLoss) != nil
    }

    /// Reihenfolge: Urteil, Fotos, was wichtig ist, Bereiche, Hinweis, Pflege. Jeder Teil steht für sich (`PageStack`).
    @ViewBuilder private func montagePage(_ board: Board, size: CGSize) -> some View {
        let story = board.story
        let isOut = HairMath.needsNewPhoto(story, counts: latest?.countsForTrend == true)
        let least: CGFloat = isOut ? Montage.leastWhenOut : 150
        let isSerious = isOut || hasDoctorNote || story.verdict != .unchanged || hasConflict(story)
        let reading = self.reading(story)
        VStack(alignment: .leading, spacing: 4) {
            Text(title(story)).headline(Montage.titleSize(width: size.width), limit: 38)
            Text(isOut ? outText(story) : photosText(board)).font(.callout).foregroundStyle(Ink.text)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, Ink.margin)
        VStack(spacing: 0) {
            montage(board, height: Montage.photoHeight(page: size.height, hasMoreText: isSerious, least: least))
            SampleNote()
        }
        .padding(.top, 8)
        if isSerious { montageWords(story, reading.lines) }
        if isSerious, hasDoctorNote { doctorNote.padding(.horizontal, Ink.margin).padding(.top, 24) }
        if !isOut { montageTiles(board).padding(.horizontal, Ink.margin).padding(.top, 16) }
        if !isSerious { montageWords(story, reading.lines) }
        if reading.showsSlowRow {
            SlowNoteRow(explainsMedium: !isOut && story.levels.values.contains(.medium))
                .padding(.horizontal, Ink.margin)
                .padding(.top, 14)
        } else if !isOut, story.levels.values.contains(.medium) {
            MediumNote().padding(.horizontal, Ink.margin).padding(.top, 12)
        }
        Group {
            // Zählt das Foto nicht, steht der Schutzhinweis vor den Tipps, damit er auch auf kleinen iPhones gleich zu sehen ist.
            Text(StoryNotes.disclaimer(once: reading.showsSlowRow)).font(.footnote).foregroundStyle(Ink.text)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, Ink.margin)
                .padding(.top, isOut ? 10 : 16)
            if isOut { nextPhotoRules }
            if !reading.more.isEmpty { MoreRow(lines: reading.more).padding(.horizontal, Ink.margin).padding(.top, 4) }
            routineList
            if !isOut, !isDue { nextCheckRows }
        }
    }

    /// Warum es gerade keinen Vergleich gibt.
    private func outText(_ story: HairMath.Story) -> String {
        if story.isInterrupted { return T("interrupted.d") }
        return latest?.outShort ?? T("today.out.d")
    }

    /// Die Tage dazu stehen gleich darunter über den Fotos.
    private func photosText(_ board: Board) -> String {
        switch board.checks.count {
        case 3...: return T("today.photos.3")
        case 2: return T("today.photos.2")
        default: return T("today.photos.1")
        }
    }

    private func montage(_ board: Board, height: CGFloat) -> some View {
        let list = board.checks
        let gaps: [Bool] = zip(list, list.dropFirst()).map { HairMath.hasGap($0, $1, in: checks) }
        let days: String = list.map(\.date.dayMonth).joined(separator: ", ")
        return MontageView(images: list.map { $0.zoneImage(board.zone) }, dates: Montage.dates(list.map(\.date)), gaps: gaps,
                           zone: board.zone, endsWithNewest: list.last === latest, height: height,
                           label: board.zone.title + ". " + photosText(board) + " " + days, onOpen: onCompare)
    }

    private func montageWords(_ story: HairMath.Story, _ lines: [String]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            ForEach(lines, id: \.self) { line in
                AdviceText(text: line, isAdvice: StoryNotes.isUrgent(line, story))
            }
            if let latest, latest.countsForTrend, latest.analysis?.hasZones == true {
                FeelingSection(story: story, feeling: .constant(latest.feeling), hasLoss: latest.hasLoss, asks: false)
            }
        }
        .padding(.horizontal, Ink.margin)
        .padding(.top, lines.isEmpty ? 0 : 14)
    }

    /// Bereich mit Stufe in ganzen Worten („Dichte: mittel“). Hat sich dort etwas getan, steht zuerst die Veränderung, die Stufe nur als
    /// „jetzt: mittel“: „Dichte: mittel“ gleich groß neben „deutlich lichter“ läse sich wie ein Widerspruch. Antippen wechselt die Fotos darüber.
    private func montageTiles(_ board: Board) -> some View {
        let tiles: [ZoneTile] = HairZone.allCases.map { tile($0, board.story) }
        return ZoneTiles(tiles: tiles, selection: Binding(get: { board.zone }, set: { picked = $0 }), height: 56)
    }

    private func tile(_ zone: HairZone, _ story: HairMath.Story) -> ZoneTile {
        guard let image = latest?.zoneImage(zone) else { return ZoneTile(zone: zone, level: T("result.missing")) }
        let level: DensityLevel? = story.levels[zone]
        let trend: HairMath.Trend? = story.change.trends[zone]
        var change: String?
        if trend != .stable {
            change = HairWords.change(old: story.previous[zone], new: level, trend: trend, strong: story.change.strong.contains(zone))
        }
        if change != nil, let level, HairWords.isMove(trend) {
            return ZoneTile(zone: zone, after: image, change: change, leadsWithChange: true, level: HairWords.now(level))
        }
        return ZoneTile(zone: zone, after: image, change: change, step: level, level: level?.label)
    }

    /// Die Überschrift bleibt bei der ersten Regel, die übrigen stehen einzeln.
    @ViewBuilder private var nextPhotoRules: some View {
        let rules: [PhotoRule] = PhotoRule.needed(issues: latest?.analysis?.captureIssues ?? [], correction: latest?.correction ?? "")
        VStack(alignment: .leading, spacing: 4) {
            Text(T("today.fit")).sectionTitle()
            if let first = rules.first { PhotoRuleRow(rule: first, line: false) }
        }
        .padding(.horizontal, Ink.margin)
        .padding(.top, 16)
        ForEach(Array(rules.dropFirst())) { rule in
            PhotoRuleRow(rule: rule, line: true).padding(.horizontal, Ink.margin)
        }
    }

    @ViewBuilder private var nextCheckRows: some View {
        Button(action: onCheck) { LinkRow(title: T("today.new", daysLeft), symbol: "camera") }
            .buttonStyle(.plain)
            .accessibilityHint(T("today.early"))
            .accessibilityIdentifier("today.slot")
            .padding(.horizontal, Ink.margin)
            .padding(.top, 12)
        if offersProbe {
            Button(action: onCheck) { LinkRow(title: T("today.probe")) }
                .buttonStyle(.plain)
                .accessibilityIdentifier("today.probe")
                .padding(.horizontal, Ink.margin)
        }
    }

    // MARK: Nächster Schritt

    /// „Fotos vergleichen“ widerspräche der Überschrift, wenn gerade kein Vergleich möglich ist: Dann hilft ein neues Foto.
    private func needsNewPhoto(_ story: HairMath.Story?) -> Bool {
        guard let latest, !isDue, !wantsOlderPhoto else { return false }
        return HairMath.needsNewPhoto(story, counts: latest.countsForTrend)
    }

    /// Ansehen kann man die Fotos trotzdem, sobald es zwei gibt.
    private func showsSide(_ story: HairMath.Story?) -> Bool {
        needsNewPhoto(story) && HairZone.allCases.contains { HairMath.comparePair(checks, zone: $0) != nil }
    }

    private func buttons(_ story: HairMath.Story?) -> some View {
        VStack(spacing: 4) {
            mainButton(story)
            if showsSide(story) {
                Button(T("today.side")) {
                    if story?.isInterrupted == true { showCompare = true } else { onCompare() }
                }
                .buttonStyle(InkTextButton())
                .accessibilityIdentifier("today.side")
            }
        }
        .frame(maxWidth: .infinity)
    }

    private func mainButton(_ story: HairMath.Story?) -> some View {
        let isNew = needsNewPhoto(story)
        return Button(isNew ? T("result.retake") : mainTitle) {
            if isNew { onCheck() } else { mainAction() }
        }
        .buttonStyle(InkButton())
        .accessibilityIdentifier(isDue || isNew ? "today.check" : wantsOlderPhoto ? "today.older" : "today.compare")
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
            guard context.sichernOderMelden() else { return }
            let stillDone = logs.contains { log in
                log.isOn(moment) && !done.contains { $0 === log }
            }
            Task { await CareReminder.refresh(doneToday: stillDone) }
            return
        }
        let before = HairMath.weekProgress(routine: routine, logs: logs, now: moment)
        let log = CareLog(date: moment, itemID: item.id)
        context.insert(log)
        guard context.sichernOderMelden() else { return }
        Haptics.success()
        if before < 1, HairMath.weekProgress(routine: routine, logs: logs + [log], now: moment) >= 1 {
            core.notePositiveMoment()
        }
        Achievements.evaluate(context: context, badges: badges, plan: plan)
        // Heute abgehakt: heute Abend keine Erinnerung mehr.
        Task { await CareReminder.refresh(doneToday: true) }
    }
}
