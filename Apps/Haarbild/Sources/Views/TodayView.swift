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
    /// Neue Gestaltung zum Testen: zwei Fotos nebeneinander statt der Streifen.
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    /// Aus der neuen Gestaltung geöffnete Einzelansicht.
    @State private var opened: OpenedCheck?

    /// Neue Gestaltung: Unterkante der übrigen Bereiche auf der Seite. Liegt sie unter dem ersten Bild, sagt es eine Zeile unter den Fotos.
    @State private var zonesEnd: CGFloat = 0
    private static let pageSpace = "todayPage"

    private struct OpenedCheck: Identifiable {
        let check: HairCheck
        let zone: HairZone
        var id: HairZone { zone }
    }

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
                            if let board {
                                montagePage(board, size: geo.size) {
                                    withAnimation(.easeInOut(duration: 0.3)) { proxy.scrollTo("zones", anchor: .center) }
                                }
                            } else {
                                page(story)
                            }
                        }
                            .coordinateSpace(name: Self.pageSpace)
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
        .sheet(item: $opened) { item in
            NavigationStack {
                CheckDetailView(check: item.check, zone: item.zone)
                    .toolbar {
                        ToolbarItem(placement: .topBarTrailing) { CloseButton { opened = nil } }
                    }
            }
            .presentationBackground(Ink.page)
        }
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
                                    slot().frame(maxWidth: .infinity)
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
    /// - Parameter isWide: Über die ganze Breite ist Platz für „Neuer Check in 26 Tagen“ statt nur „noch 26 Tage“.
    private func slot(isWide: Bool = false) -> some View {
        Button(action: onCheck) {
            VStack(spacing: 8) {
                Image(systemName: "camera")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundStyle(Ink.text)
                    .frame(width: 44, height: 44)
                    .background(Ink.page, in: Circle())
                Text(isDue ? T("today.slot.now") : T(isWide ? "today.new" : "today.slot", daysLeft))
                    .font(isWide ? .callout.weight(.medium) : .subheadline)
                    .foregroundStyle(isWide ? Ink.text : Ink.muted)
                    .multilineTextAlignment(.center)
                    .minimumScaleFactor(0.7)
                    .dynamicTypeSize(...(isWide ? DynamicTypeSize.accessibility1 : DynamicTypeSize.xLarge))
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

    /// Was die neue Gestaltung zeigt.
    private struct Board {
        /// `nil` = es gibt noch keinen Check, den man lesen kann.
        let story: HairMath.Story?
        let zone: HairZone
        let pair: PhotoPair
        /// Zweite Zeile der Überschrift: „seit 3. November“.
        let dateLine: String?
        /// Das neueste Foto zählt nicht, oder es ist gerade kein Vergleich möglich.
        let isOut: Bool
    }

    private func pair(_ zone: HairZone, _ story: HairMath.Story?) -> PhotoPair {
        HairMath.photoPair(checks, story: story) { $0.zoneImage(zone) != nil }
    }

    /// `nil` = bisherige Gestaltung gewählt.
    private func board(_ story: HairMath.Story?) -> Board? {
        guard LookVariant.shown(lookRaw) == .bold else { return nil }
        // Zuerst der Bereich mit der Veränderung, dann der aus dem Fragebogen.
        var wishes: [HairZone] = []
        if let changed = story?.change.zone { wishes.append(changed) }
        wishes.append(plan?.focusZone ?? .hairline)
        wishes += HairZone.allCases
        var pairs: [HairZone: PhotoPair] = [:]
        for zone in HairZone.allCases { pairs[zone] = pair(zone, story) }
        let complete: [HairZone] = wishes.filter { pairs[$0]?.isComplete == true }
        let withNewest: HairZone? = complete.first { pairs[$0]?.after === latest }
        let single: HairZone? = wishes.first { pairs[$0]?.after != nil }
        let zone: HairZone = withNewest ?? complete.first ?? single ?? wishes[0]
        let shown: PhotoPair = pairs[zone] ?? PhotoPair()
        var dateLine: String?
        if let story, let latest { dateLine = Montage.dateLine(story, before: shown.before, latest: latest) }
        let isOut = latest != nil && HairMath.needsNewPhoto(story, counts: latest?.countsForTrend == true)
        return Board(story: story, zone: zone, pair: shown, dateLine: dateLine, isOut: isOut)
    }

    /// Texte zum Stand: ganze Sätze, und ob der Satz zum langsamen Rückgang als kurze Zeile dasteht.
    private struct Reading {
        var lines: [String] = []
        var showsSlowRow = false
        /// Steht hinter „Mehr“.
        var more: [String] = []
    }

    private func reading(_ board: Board) -> Reading {
        var result = Reading()
        guard let latest else {
            result.lines = [T("today.first.d")]
            return result
        }
        guard let story = board.story else {
            result.lines = [latest.trendExclusion, T("today.noband")].compactMap { $0 }
            return result
        }
        if isDue { result.lines.append(T("road.due")) }
        if !latest.countsForTrend, !story.isInterrupted {
            // Dieses Foto sagt nichts. Was davor galt, steht weiter da, auch „lichter“ mit dem Rat zur Hautarztpraxis.
            let last: HairCheck? = trend.last
            let stand: HairMath.Story? = last.flatMap { HairMath.story(of: $0, in: checks) }
            let words = OutWords.make(latest, stand: stand, date: last?.date, again: story.unsureInRow >= 2)
            result.lines += words.lines
            result.more = words.more
            return result
        }
        if isProbe { result.lines.append(T(isLarge ? "today.probe.below" : "today.probe.d")) }
        // Steht der Tag schon in der Überschrift, wäre „Wirkt lichter als am …“ dasselbe noch einmal.
        if !story.isInterrupted, board.dateLine == nil, let sentence = sentence(story) { result.lines.append(sentence) }
        if story.verdict == .first, board.pair.before == nil { result.lines.append(wantsOlderPhoto ? T("today.older.d") : T(isLarge ? "today.start.below" : "today.start.d")) }
        let keepsTreatment = HairMath.showsTreatmentNote(story.verdict, treatments: treatments, plan: plan)
        var notes: [String] = StoryNotes.lines(story, weakReason: latest.weakReason, showsTreatment: keepsTreatment)
        if board.dateLine != nil, let start = story.startCheck {
            let repeated: String = T(start.startsNew ? "result.sinceNewStart" : "result.sinceStart", start.date.dayMonth)
            notes.removeAll { $0 == repeated }
        }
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

    /// Reihenfolge: Urteil, zwei Fotos, die übrigen Bereiche, was zu tun ist, Hinweis, nächster Check, Pflege. Jeder Teil steht für sich
    /// (`PageStack`). Ein eigener Hinweis auf die Praxis steht gleich unter den Fotos. Bei „lichter“, auf kleinen iPhones und bei sehr großer
    /// Schrift kommen Rat und Pflichthinweis vor den übrigen Bereichen, damit sie im ersten Bild stehen.
    @ViewBuilder private func montagePage(_ board: Board, size: CGSize, onZones: @escaping () -> Void) -> some View {
        let story = board.story
        let reading = self.reading(board)
        let namesPractice: Bool = reading.lines.contains { StoryNotes.isPracticeRow($0, story) }
        let isSmall: Bool = Montage.isSmall(page: size.height)
        let adviceFirst: Bool = isLarge || namesPractice || isSmall
        let lead: Font = isLarge ? .body : isSmall ? .title3 : .title2
        // Auf kleinen iPhones steht der Pflichthinweis direkt unter dem Rat zur Hautarztpraxis, die Zeile zur Behandlung gleich danach.
        let late: [String] = namesPractice && isSmall ? reading.lines.filter { $0 == T("treat.keep") } : []
        let height: CGFloat = isLarge ? 180 : Montage.photoHeight(page: size.height, isTight: isTight(board), title: title(story), hasAdvice: namesPractice)
        let jumps: Bool = adviceFirst && !isLarge && !board.isOut && zonesEnd > size.height - 8
        VStack(alignment: .leading, spacing: 4) {
            Text(heading(board)).headline(Montage.titleSize(width: size.width), limit: 38)
            if board.isOut {
                Text(outText(story)).font(.callout).foregroundStyle(Ink.text)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.horizontal, Ink.margin)
        VStack(spacing: 0) {
            montage(board, height: height)
            caption(board, jumps: jumps, onZones: onZones)
        }
        .padding(.top, 12)
        if isLarge { buttons(story).padding(.horizontal, Ink.margin).padding(.top, 16) }
        if hasDoctorNote { doctorNote.padding(.horizontal, Ink.margin).padding(.top, 14) }
        if !adviceFirst, !board.isOut, let story { zoneWords(board, story).padding(.horizontal, Ink.margin).padding(.top, 14) }
        montageWords(story, reading.lines.filter { !late.contains($0) }, lead: lead)
        // Ein Block mit klarer Rangfolge: groß der Rat, darunter kleiner, was die App nicht ist.
        if reading.showsSlowRow {
            SlowNoteRow(lead: lead).padding(.horizontal, Ink.margin).padding(.top, 16)
        } else if !namesPractice, let practice = StoryNotes.practiceSentence {
            PracticeNote(text: practice).padding(.horizontal, Ink.margin).padding(.top, 14)
        }
        Text(StoryNotes.disclaimer(once: reading.showsSlowRow || namesPractice || StoryNotes.practiceSentence != nil))
            .font(.subheadline).foregroundStyle(Ink.text)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, Ink.margin)
            .padding(.top, 8)
            .padding(.bottom, late.isEmpty ? 12 : 4)
        ForEach(late, id: \.self) { line in
            montageLine(line, story, lead: lead).padding(.horizontal, Ink.margin).padding(.top, 8).padding(.bottom, 12)
        }
        if adviceFirst, !board.isOut, let story { zoneWords(board, story).padding(.horizontal, Ink.margin).padding(.top, 6).padding(.bottom, 12) }
        Group {
            if board.isOut, story != nil { nextPhotoRules }
            if !reading.more.isEmpty { MoreRow(lines: reading.more).padding(.horizontal, Ink.margin).padding(.top, 4) }
            if !isDue, !board.isOut { nextCheckRows(board) }
            routineList
        }
    }

    /// Urteil und Tag in zwei Zeilen: „Kein Unterschied erkennbar / seit 3. November“.
    private func heading(_ board: Board) -> String {
        let title: String = self.title(board.story)
        return board.dateLine.map { title + "\n" + $0 } ?? title
    }

    /// Steht unter den Fotos mehr als Rat und Bereiche, sind sie etwas niedriger.
    private func isTight(_ board: Board) -> Bool {
        if board.isOut || hasDoctorNote { return true }
        guard let story = board.story else { return false }
        return story.verdict == .pending || hasConflict(story)
    }

    /// Warum es gerade keinen Vergleich gibt.
    private func outText(_ story: HairMath.Story?) -> String {
        if story?.isInterrupted == true { return T("interrupted.d") }
        return latest?.outShort ?? T("today.out.d")
    }

    /// Links alt, rechts neu, immer derselbe Ausschnitt (`HairZone.pair`), darüber die Tage. Lassen sich die beiden nicht vergleichen, bleibt
    /// eine Lücke ohne hellblaue Linie. Bei sehr großer Schrift liegen sie übereinander, die Tage stehen dann auf den Fotos.
    @ViewBuilder private func montage(_ board: Board, height: CGFloat) -> some View {
        if let before = board.pair.before, let after = board.pair.after {
            let hasGap = HairMath.hasGap(before, after, in: checks)
            let first: String = Montage.day(before.date, comparedTo: after.date)
            let second: String = newestDay(after, comparedTo: before.date)
            let edge: Color = hasGap ? Color.clear : after === latest ? Ink.signal : Ink.page
            Button { open(board.zone, after) } label: {
                VStack(spacing: 6) {
                    if !isLarge { PairDays(first: first, second: second) }
                    sides(height: height, edge: edge, width: hasGap ? Montage.gap : Montage.line) {
                        DatedPhoto(image: before.zoneImage(board.zone), zone: board.zone, day: isLarge ? first : nil)
                    } second: {
                        DatedPhoto(image: after.zoneImage(board.zone), zone: board.zone, day: isLarge ? second : nil)
                    }
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T(isLarge ? "today.pair.stacked.a11y" : "today.pair.a11y", board.zone.title, first, second))
            .accessibilityHint(T("timeline.open.hint"))
            .accessibilityIdentifier("today.montage")
        } else {
            VStack(spacing: 6) {
                if !isLarge, let only = board.pair.after {
                    PairDays(first: only.date.dayMonth, second: isDue ? now.dayMonth : nextCheck.dayMonth, isOpen: true)
                }
                // Hellblau nur, wenn hier heute das neueste Foto beginnt.
                sides(height: height, edge: isDue && board.pair.after != nil ? Ink.signal : Ink.page, width: Montage.line) {
                    onlyPhoto(board)
                } second: {
                    slot(isWide: true).background(Ink.slot)
                }
            }
        }
    }

    /// Zwei gleich große Hälften mit der Kante dazwischen: nebeneinander, bei sehr großer Schrift übereinander.
    private func sides<First: View, Second: View>(height: CGFloat, edge: Color, width: CGFloat, @ViewBuilder first: () -> First,
                                                  @ViewBuilder second: () -> Second) -> some View {
        let layout = isLarge ? AnyLayout(VStackLayout(spacing: 0)) : AnyLayout(HStackLayout(spacing: 0))
        return layout {
            first().frame(maxWidth: .infinity).frame(height: height)
            Rectangle().fill(edge).frame(width: isLarge ? nil : width, height: isLarge ? width : height)
            second().frame(maxWidth: .infinity).frame(height: height)
        }
    }

    /// Das Startbild, solange es noch kein zweites Foto gibt, oder der blasse Umriss.
    @ViewBuilder private func onlyPhoto(_ board: Board) -> some View {
        if let only = board.pair.after {
            let day: String = only.date.dayMonth
            Button { open(board.zone, only) } label: {
                DatedPhoto(image: only.zoneImage(board.zone), zone: board.zone, day: isLarge ? day : nil)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(board.zone.title + ", " + day)
            .accessibilityHint(T("timeline.open.hint"))
            .accessibilityIdentifier("today.montage")
        } else {
            ZStack {
                Ink.slot
                ZoneOutline(zone: board.zone)
            }
        }
    }

    /// Unter den Fotos: welcher Bereich das ist. Liegen die übrigen Bereiche erst unter dem ersten Bild, führt ein Wort dorthin.
    @ViewBuilder private func caption(_ board: Board, jumps: Bool, onZones: @escaping () -> Void) -> some View {
        if isLarge {
            SampleNote()
            zoneName(board, font: .subheadline.weight(.medium), color: Ink.text)
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                .frame(maxWidth: .infinity, alignment: .leading)
        } else if jumps, let story = board.story {
            let text: String = moreZones(board, story)
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .firstTextBaseline, spacing: 0) {
                    zoneName(board).fixedSize()
                    Spacer(minLength: 0)
                    zonesLink(text, action: onZones).fixedSize()
                    SampleNote()
                }
                // Mit dem Beispiel-Hinweis reicht der Platz nicht immer für beides; VoiceOver nennt den Bereich weiter.
                HStack(alignment: .firstTextBaseline, spacing: 0) {
                    zonesLink(text, action: onZones).fixedSize().padding(.leading, 8)
                    SampleNote()
                }
                VStack(alignment: .leading, spacing: 2) {
                    HStack(alignment: .firstTextBaseline, spacing: 0) {
                        zoneName(board)
                        Spacer(minLength: 0)
                        SampleNote()
                    }
                    zonesLink(text, action: onZones).padding(.leading, 8)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        } else {
            HStack(alignment: .firstTextBaseline, spacing: 0) {
                zoneName(board)
                Spacer(minLength: 0)
                SampleNote()
            }
        }
    }

    private func zoneName(_ board: Board, font: Font = .footnote, color: Color = Ink.muted) -> some View {
        Text(board.zone.title).font(font).foregroundStyle(color)
            .padding(.leading, Ink.margin)
            .padding(.top, 8)
            // Das Foto sagt es VoiceOver schon.
            .accessibilityHidden(board.pair.after != nil)
    }

    /// „29. Dezember, neu“; ein älteres Foto heißt nie „neu“.
    private func newestDay(_ check: HairCheck, comparedTo other: Date) -> String {
        let day: String = Montage.day(check.date, comparedTo: other)
        return check === latest ? T("today.photo.new", day) : day
    }

    private func open(_ zone: HairZone, _ check: HairCheck) { opened = OpenedCheck(check: check, zone: zone) }

    /// Jeder Satz und jeder Rat ist ein eigener Teil der Seite: So endet das erste Bild nie mitten in einem Schutzhinweis.
    @ViewBuilder private func montageWords(_ story: HairMath.Story?, _ lines: [String], lead: Font) -> some View {
        ForEach(lines, id: \.self) { line in
            montageLine(line, story, lead: lead)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, Ink.margin)
                .padding(.top, line == lines.first ? 16 : 12)
        }
        if let story, let latest, hasConflict(story) {
            FeelingSection(story: story, feeling: .constant(latest.feeling), hasLoss: latest.hasLoss, asks: false)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, Ink.margin)
        }
    }

    @ViewBuilder private func montageLine(_ line: String, _ story: HairMath.Story?, lead: Font) -> some View {
        if StoryNotes.isPracticeRow(line, story) {
            AdviceRow(title: T("advice.practice"), detail: T("advice.practice.d"), lead: lead)
        } else if line == T("treat.keep") {
            AdviceRow(title: T("advice.treat"), detail: T("advice.treat.d"))
        } else {
            AdviceText(text: line, isAdvice: story.map { StoryNotes.isUrgent(line, $0) } ?? false)
        }
    }

    /// Die beiden anderen Bereiche als kleine Bilder mit Wort, bei sehr großer Schrift untereinander.
    private func zoneWords(_ board: Board, _ story: HairMath.Story) -> some View {
        let others: [HairZone] = HairZone.allCases.filter { $0 != board.zone }
        let row = isLarge ? AnyLayout(VStackLayout(alignment: .leading, spacing: 14)) : AnyLayout(HStackLayout(alignment: .top, spacing: 12))
        return row {
            ForEach(others) { zone in
                let image: UIImage? = latest?.zoneImage(zone)
                ZoneWord(zone: zone, image: image, word: Montage.word(zone, story: story, hasPhoto: image != nil),
                         isMove: HairWords.isMove(story.change.trends[zone])) {
                    if let latest { open(zone, latest) }
                }
            }
        }
        .background {
            GeometryReader { geo in
                let end: CGFloat = geo.frame(in: .named(Self.pageSpace)).maxY
                Color.clear.onChange(of: end, initial: true) { _, new in zonesEnd = new }
            }
        }
        .id("zones")
    }

    /// „Oberkopf · Wirbel“: Die übrigen Bereiche stehen hinter dem Rat und liegen auf kleinen iPhones erst nach dem Rollen. Hat sich dort
    /// auch etwas verändert, steht es schon hier.
    private func moreZones(_ board: Board, _ story: HairMath.Story) -> String {
        let names: [String] = HairZone.allCases.filter { $0 != board.zone }.map { zone -> String in
            guard HairWords.isMove(story.change.trends[zone]) else { return zone.title }
            return zone.title + ": " + Montage.word(zone, story: story, hasPhoto: latest?.zoneImage(zone) != nil)
        }
        return names.joined(separator: " · ")
    }

    private func zonesLink(_ text: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 5) {
                Text(text).multilineTextAlignment(.leading)
                Image(systemName: "arrow.down").accessibilityHidden(true)
            }
            .font(.footnote.weight(.semibold))
            .foregroundStyle(Ink.text)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("today.zones")
        // Tippfläche 44, im Aufbau nur so hoch wie die Zeile.
        .padding(.vertical, -12)
        .padding(.leading, 12)
        .padding(.trailing, ScreenshotSupport.showsSamples ? 0 : Ink.margin)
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

    @ViewBuilder private func nextCheckRows(_ board: Board) -> some View {
        // Fehlt das zweite Foto noch, steht der nächste Check schon im leeren Platz.
        if board.pair.isComplete {
            Button(action: onCheck) { NextCheckRow(title: T("today.new", daysLeft)) }
                .buttonStyle(.plain)
                .accessibilityHint(T("today.early"))
                .accessibilityIdentifier("today.slot")
                .padding(.horizontal, Ink.margin)
        }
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
