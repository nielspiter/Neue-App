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
    /// Neue Gestaltung zum Testen: zwei Fotos übereinander statt der Streifen.
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    /// Aus der neuen Gestaltung geöffnete Einzelansicht.
    @State private var opened: OpenedCheck?

    /// Neue Gestaltung: in der Reihe der Bereiche angetippt; `nil` = der Bereich, um den es im Urteil geht.
    @State private var picked: HairZone?

    private struct OpenedCheck: Identifiable {
        let check: HairCheck
        let zone: HairZone
        var id: HairZone { zone }
    }

    /// Steht das obere Foto gerade hinter der Uhr?
    @State private var isPhotoUp = true

    let now: Date
    /// Kein anderer Bereich und kein Blatt von außen liegt davor: Nur dann bestimmt „Heute“ die Farbe der Uhr.
    let isFront: Bool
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
        let nextAtButton: Bool = showsNextAtButton(board)
        // Neue Gestaltung: Die Seite beginnt ganz oben, das Foto reicht bis unter die Uhr.
        let isBleed: Bool = board != nil
        let bleedEdges: Edge.Set = isBleed ? .top : []
        let isUnderClock: Bool = isBleed && isPhotoUp
        let isCovered: Bool = !isFront || showImport || showCompare || opened != nil
        let hasPhoto: Bool = board?.pair.after != nil
        VStack(spacing: 0) {
            ScrollViewReader { proxy in
                GeometryReader { geo in
                    let clock: CGFloat = geo.safeAreaInsets.top
                    let fold: CGFloat = geo.size.height + (isBleed ? clock : -8)
                    ScrollView {
                        PageStack(fold: isLarge ? nil : fold) {
                            if let board {
                                montagePage(board, size: geo.size, clock: clock, nextAtButton: nextAtButton)
                            } else {
                                page(story)
                            }
                        }
                            .padding(.top, isBleed ? 0 : 8)
                            .padding(.bottom, 24)
                    }
                    .ignoresSafeArea(.container, edges: bleedEdges)
                }
                .task {
                    guard ScreenshotSupport.scrollsToCare else { return }
                    try? await Task.sleep(nanoseconds: 600_000_000)
                    proxy.scrollTo("care", anchor: .top)
                }
            }
            if !isLarge {
                VStack(spacing: 6) {
                    if nextAtButton {
                        Button(action: onCheck) { NextCheckLine(title: T("today.new", daysLeft)) }
                            .buttonStyle(.plain)
                            .accessibilityHint(T("today.early"))
                            .accessibilityIdentifier("today.slot")
                    }
                    buttons(story)
                }
                    .padding(.horizontal, Ink.margin)
                    .padding(.top, nextAtButton ? 4 : 10)
                    .padding(.bottom, showsSide(story) ? 6 : 14)
                    .background(Ink.page)
                    .softEdge()
            }
        }
        .inkPage(isPhotoUp: isUnderClock)
        .clockTone(isUnderClock && hasPhoto && !isCovered ? .light : .system)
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
        routineList()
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
    private func slot() -> some View {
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
        let main: HairZone = withNewest ?? complete.first ?? single ?? wishes[0]
        let mainPair: PhotoPair = pairs[main] ?? PhotoPair()
        // Die Überschrift bleibt beim Urteil, auch wenn ein anderer Bereich angetippt ist.
        var dateLine: String?
        if let story, let latest { dateLine = Montage.dateLine(story, before: mainPair.before, latest: latest) }
        var zone: HairZone = main
        if let picked, pairs[picked]?.after != nil { zone = picked }
        let shown: PhotoPair = pairs[zone] ?? PhotoPair()
        let isOut = latest != nil && HairMath.needsNewPhoto(story, counts: latest?.countsForTrend == true)
        return Board(story: story, zone: zone, pair: shown, dateLine: dateLine, isOut: isOut)
    }

    /// Texte zum Stand: ganze Sätze, und ob der Satz zum langsamen Rückgang als kurze Zeile dasteht.
    private struct Reading {
        var lines: [String] = []
        var showsSlowRow = false
        /// Steht hinter „Mehr“.
        var more: [String] = []
        /// Nach mehreren unsicheren Fotos: ein Rat und der Schutz statt aller Sätze.
        var unsure: UnsureWords?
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
        if isProbe { result.lines.append(T("today.probe.below")) }
        // Steht der Tag schon in der Überschrift, wäre „Wirkt lichter als am …“ dasselbe noch einmal.
        if !story.isInterrupted, board.dateLine == nil, let sentence = sentence(story) { result.lines.append(sentence) }
        if story.verdict == .first, board.pair.before == nil { result.lines.append(wantsOlderPhoto ? T("today.older.d") : T("today.start.below")) }
        let keepsTreatment = HairMath.showsTreatmentNote(story.verdict, treatments: treatments, plan: plan)
        var notes: [String] = StoryNotes.lines(story, weakReason: latest.weakReason, showsTreatment: keepsTreatment)
        if board.dateLine != nil, let start = story.startCheck {
            let repeated: String = T(start.startsNew ? "result.sinceNewStart" : "result.sinceStart", start.date.dayMonth)
            notes.removeAll { $0 == repeated }
        }
        if let unsure = UnsureWords.make(story, notes: notes, others: result.lines) {
            result.lines = []
            result.unsure = unsure
            return result
        }
        result.showsSlowRow = StoryNotes.shortensSlow(story)
        let slow: String = T("slow.note")
        result.lines += result.showsSlowRow ? notes.filter { $0 != slow } : notes
        return result
    }

    /// Der Hinweis auf die Praxis für den gemeinsamen Block: angetippt, auf dem Foto gesehen oder aus dem Fragebogen.
    private var doctorPoint: AdvicePoint? {
        if let latest, let hint = DoctorHint(latest) { return AdvicePoint(title: hint.title, detail: hint.text) }
        return plan?.onsetNote(now: now).map { AdvicePoint(title: T("doctor.title"), detail: $0) }
    }

    private func hasConflict(_ story: HairMath.Story) -> Bool {
        guard let latest, latest.countsForTrend, latest.analysis?.hasZones == true else { return false }
        return FeelingSection.conflict(story, feeling: latest.feeling, hasLoss: latest.hasLoss) != nil
    }

    /// Reihenfolge: zwei Fotos bis unter die Uhr, die drei Bereiche zum Antippen, Urteil, EIN Rat, der Pflichthinweis; darunter fest der Knopf. Alles bis dorthin steht
    /// im ersten Bild, die Fotos nehmen die Höhe, die übrig bleibt (`PageStack`). Was auf die Praxis oder die Behandlung verweist, liegt in einem
    /// gemeinsamen Block (`AdviceBlock`).
    /// - Parameter nextAtButton: „Neuer Check in … Tagen“ steht schon fest über dem Knopf.
    @ViewBuilder private func montagePage(_ board: Board, size: CGSize, clock: CGFloat, nextAtButton: Bool) -> some View {
        let story: HairMath.Story? = board.story
        let reading: Reading = self.reading(board)
        let doctor: AdvicePoint? = doctorPoint
        let advice: MontageAdvice = MontageAdvice.make(doctor: doctor, lines: reading.lines, story: story)
        let namesPractice: Bool = reading.lines.contains { StoryNotes.isPracticeRow($0, story) }
        let isSmall: Bool = !isLarge && Montage.isSmall(page: size.height + (nextAtButton ? Montage.nextLine : 0))
        let lead: Font = isLarge ? .body : .title3
        let between: CGFloat = self.between(board)
        let showsZones: Bool = !board.isOut && story != nil
        let showsNext: Bool = !nextAtButton && hasNextLine(board)
        // Steht kein anderer Rat da, beginnt der erste Satz fett.
        let linesLead: Bool = !advice.isUrgent && !reading.showsSlowRow
        // Nennt kein Rat die Praxis, steht der Pflichthinweis ganz da, größer und in voller Schriftfarbe.
        let needsWhole: Bool = doctor == nil && !reading.showsSlowRow && !namesPractice && reading.unsure == nil
        let look = PhotoLook(between: between, clock: clock, isCompact: isSmall || advice.isUrgent)
        let flex: PageFlex = Montage.flex(width: size.width, isPair: board.pair.isComplete, between: between, isLarge: isLarge,
                                          lead: look.lead, isUrgent: advice.isUrgent)
        let namesZone: Bool = !showsZones && board.pair.after != nil
        montage(board, look).layoutValue(key: PageFlexKey.self, value: flex)
        // Die Auswahl steuert die Fotos, also steht sie direkt darunter; erst dann kommt das Urteil.
        if !isLarge, showsZones, let story { zones(board, story).padding(.top, isSmall ? 8 : 10) }
        caption(board, namesZone: namesZone)
        verdict(board, width: size.width, isSmall: isSmall, hasCaption: namesZone || (isLarge && showsSampleNote(board)))
        // In den größten Schriften steht der Hinweis auf die Praxis noch vor dem Knopf, damit er im ersten Bild beginnt.
        if isLarge, advice.isUrgent { urgentAdvice(advice, lead: lead, isSmall: isSmall) }
        if isLarge { buttons(story).padding(.horizontal, Ink.margin).padding(.top, 16) }
        // In den größten Schriften sind die drei Bereiche so hoch, dass sie Urteil und Knopf aus dem ersten Bild schöben.
        if isLarge, showsZones, let story { zones(board, story).padding(.top, 12) }
        if !isLarge, advice.isUrgent { urgentAdvice(advice, lead: lead, isSmall: isSmall) }
        montageWords(story, advice.lines, leads: linesLead, isSmall: isSmall)
        if let unsure = reading.unsure {
            UnsureAdvice(words: unsure, isSmall: isSmall).padding(.horizontal, Ink.margin).padding(.top, isSmall ? 10 : 16)
        }
        if !advice.isUrgent, let story { conflictNote(story) }
        let isCalm: Bool = doctor == nil && reading.showsSlowRow
        if isCalm {
            // Der Pflichthinweis steht hier schon am Ende.
            CalmAdvice(isSmall: isSmall).padding(.horizontal, Ink.margin).padding(.top, isSmall ? 8 : 12)
        } else {
            disclaimerLine(hasDoctor: doctor != nil, isWhole: needsWhole).padding(.top, isSmall ? 8 : 12)
        }
        // Alles bis hierher muss ins erste Bild; die Luft hält die letzte Zeile vom weichen Rand über dem Knopf fern.
        Color.clear.frame(height: isCalm ? 8 : 12)
            .accessibilityHidden(true)
            .layoutValue(key: PageFitKey.self, value: .must)
        if advice.isUrgent {
            if !asksDoctorQuestion { doctorAnswers.padding(.horizontal, Ink.margin).padding(.top, 12) }
            if let story { conflictNote(story) }
        }
        if doctor != nil, let calm = reading.showsSlowRow ? T("slow.once") : StoryNotes.practiceSentence {
            AdviceText(text: calm, isAdvice: false).padding(.horizontal, Ink.margin).padding(.top, 14)
        }
        if board.isOut, story != nil { nextPhotoRules }
        // Der volle Wortlaut der kurzen Hinweise, ganz unten.
        let more: [String] = Montage.moreLines(reading.more, unsure: reading.unsure, isSlow: isCalm)
        if !more.isEmpty { MoreRow(lines: more).padding(.horizontal, Ink.margin).padding(.top, 4) }
        if showsNext { nextCheckRow.padding(.top, 12) }
        if !isDue, !board.isOut, offersProbe, !wantsBetterPhoto(story) { probeRow }
        // Passt nicht wenigstens die zweite Zeile noch ins erste Bild, beginnt die Pflege erst darunter.
        routineList(room: careSteps.count > 1 ? 80 : 24)
    }

    /// Das Urteil, darunter bei Bedarf, warum es gerade keinen Vergleich gibt.
    /// - Parameter hasCaption: Unter den Fotos steht schon eine kleine Zeile; sonst braucht das Urteil mehr Luft.
    private func verdict(_ board: Board, width: CGFloat, isSmall: Bool, hasCaption: Bool) -> some View {
        let size: CGFloat = Montage.titleSize(width: width, isShort: false)
        let roomy: CGFloat = isSmall ? 14 : 20
        let tight: CGFloat = isSmall ? 4 : 10
        return VStack(alignment: .leading, spacing: 4) {
            Balanced { Text(heading(board)).headline(size, limit: 38) }
            if board.isOut {
                Text(outText(board.story)).font(.callout).foregroundStyle(Ink.text)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.horizontal, Ink.margin)
        .padding(.top, hasCaption ? tight : roomy)
    }

    private func zones(_ board: Board, _ story: HairMath.Story) -> some View {
        zoneRow(board, story).fixedSize(horizontal: false, vertical: true).padding(.horizontal, Ink.margin)
    }

    /// Der Block mit dem Hinweis auf die Praxis. Eine Frage und ihre Antworten gehören zusammen.
    @ViewBuilder private func urgentAdvice(_ advice: MontageAdvice, lead: Font, isSmall: Bool) -> some View {
        AdviceBlock(points: advice.points, lead: lead, isSmall: isSmall).padding(.top, isSmall ? 10 : 14)
        if asksDoctorQuestion { doctorAnswers.padding(.horizontal, Ink.margin).padding(.top, 10) }
    }

    /// Fehlt das zweite Foto, steht der nächste Check schon im leeren Platz; zählt das neueste nicht, hilft nur ein neues.
    private func hasNextLine(_ board: Board) -> Bool { !isDue && !board.isOut && board.pair.isComplete }

    private func showsNextAtButton(_ board: Board?) -> Bool {
        // „Neuer Check in 26 Tagen“ direkt über „Neues Foto machen“ widerspräche sich: Dann steht die Zeile weiter unten.
        guard let board, !isLarge, hasNextLine(board), !wantsBetterPhoto(board.story) else { return false }
        let isUrgent: Bool = doctorPoint != nil || board.story?.verdict == .thinner
        return Montage.showsNextAtButton(screen: UIScreen.main.bounds.height, isUrgent: isUrgent)
    }

    private var asksDoctorQuestion: Bool { latest.flatMap { DoctorHint($0) }?.question != nil }

    /// Der Schalter für starken Ausfall und „Trifft nicht zu“.
    @ViewBuilder private var doctorAnswers: some View {
        if let latest, let hint = DoctorHint(latest), latest.showsLossSwitch || hint.question != nil {
            VStack(alignment: .leading, spacing: 14) {
                if latest.showsLossSwitch {
                    LossSwitch(isOn: Binding(get: { latest.hasLoss }, set: { latest.hasLoss = $0; context.sichernOderMelden() }))
                }
                if hint.question != nil {
                    Button(T("doctor.no")) {
                        latest.declineQuestions()
                        context.sichernOderMelden()
                    }
                    .buttonStyle(InkTextButton())
                    .accessibilityIdentifier("doctor.no")
                }
            }
        }
    }

    /// Was die App nicht ist, immer im ersten Bild: leise unter einem Rat, der die Praxis schon nennt, sonst ganz, in zwei Zeilen: zuerst,
    /// wann in eine Praxis. Vor dem ersten Foto klein, sonst größer.
    private func disclaimerLine(hasDoctor: Bool, isWhole: Bool) -> some View {
        let words: (practice: String?, note: String) = Montage.disclaimerWords(isWhole: isWhole)
        let note: String = words.note + (hasDoctor ? " " + T("doctor.foot") : "")
        return CareNote(practice: words.practice, note: note, isSmall: latest == nil && !isLarge)
            .accessibilityElement(children: .combine)
            .padding(.horizontal, Ink.margin)
            .dynamicTypeSize(...Montage.adviceLimit)
    }

    /// Urteil und Tag in zwei Zeilen: „Kein Unterschied erkennbar / seit 3. November“.
    private func heading(_ board: Board) -> String {
        let title: String = self.title(board.story)
        return board.dateLine.map { title + "\n" + $0 } ?? title
    }

    /// Warum es gerade keinen Vergleich gibt.
    private func outText(_ story: HairMath.Story?) -> String {
        if story?.isInterrupted == true { return T("interrupted.d") }
        return latest?.outShort ?? T("today.out.d")
    }

    /// Linie zwischen zwei Fotos, die sich vergleichen lassen, sonst eine Lücke.
    private func between(_ board: Board) -> CGFloat {
        guard let before = board.pair.before, let after = board.pair.after else { return Montage.line }
        return HairMath.hasGap(before, after, in: checks) ? Montage.gap : Montage.line
    }

    /// Maße der Fotos auf dieser Seite.
    private struct PhotoLook {
        /// Linie oder Lücke zwischen den Fotos.
        let between: CGFloat
        /// Höhe der Uhrzeile, hinter der das obere Foto liegt.
        let clock: CGFloat
        let isCompact: Bool

        var lead: CGFloat { Montage.lead(clock: clock) }
    }

    /// Die Fotos, oben bis unter die Uhr. Die Höhe gibt die Seite vor (`PageFlex`).
    private func montage(_ board: Board, _ look: PhotoLook) -> some View {
        let clock: CGFloat = look.clock
        return photos(board, look)
            .onGeometryChange(for: Bool.self) { proxy in
                let frame: CGRect = proxy.frame(in: .global)
                // Auch beim Herunterziehen liegt die Seite hinter der Uhr, nicht das Foto.
                return frame.minY < 12 && frame.maxY > clock
            } action: { isPhotoUp = $0 }
    }

    /// Oben alt, unten neu, immer derselbe Ausschnitt (`HairZone.pair`), der Tag steht auf jedem Foto. Lassen sich die beiden nicht
    /// vergleichen, ist die helle Fuge dazwischen viel breiter. Die Linie ist bewusst nicht blau: Sie ist nur die Grenze der Fotos, nicht der Haaransatz.
    @ViewBuilder private func photos(_ board: Board, _ look: PhotoLook) -> some View {
        if let before = board.pair.before, let after = board.pair.after {
            let first: String = Montage.day(before.date, comparedTo: after.date)
            let second: String = newestDay(after, comparedTo: before.date)
            Button { open(board.zone, after) } label: {
                pairOfPhotos(board, look, before: before, after: after, first: first, second: second)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(spoken(T("today.pair.stacked.a11y", board.zone.title, first, second), board))
            .accessibilityHint(T("timeline.open.hint"))
            .accessibilityIdentifier("today.montage")
        } else {
            // Derselbe Aufbau wie mit zwei Fotos: oben eines, darunter gleich hoch der leere Rahmen für das nächste.
            GeometryReader { geo in
                let part: CGFloat = max((geo.size.height - look.between - look.lead) / 2, 0)
                VStack(spacing: 0) {
                    onlyPhoto(board, look).frame(height: part + look.lead)
                    Rectangle().fill(Ink.page).frame(height: look.between)
                    emptyPlace(board, look).frame(height: part)
                }
                .frame(width: geo.size.width)
            }
        }
    }

    /// Der leere Rahmen: Vor dem ersten Foto tut ein Tipp dasselbe wie der Hauptknopf.
    private func emptyPlace(_ board: Board, _ look: PhotoLook) -> some View {
        let isFirst: Bool = latest == nil
        let title: String
        if isFirst { title = T("today.slot.first") } else if isDue { title = T("today.slot.next") } else { title = T("today.new", daysLeft) }
        let label: String
        if isFirst { label = T("today.first.cta") } else if isDue { label = T("today.due.cta") } else { label = title }
        return Button(action: onCheck) {
            EmptyPhotoPlace(zone: board.zone, title: title, day: isDue ? nil : nextCheck.dayMonth, isCompact: look.isCompact)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
        .accessibilityHint(isFirst ? title : T("today.early"))
        .accessibilityIdentifier("today.slot")
    }

    /// Liegen dort Beispielbilder? Vor dem ersten Foto immer, sonst nur mit Beispieldaten.
    private func showsSampleNote(_ board: Board) -> Bool { board.pair.after == nil || ScreenshotSupport.showsSamples }

    /// Der Hinweis auf die Beispielbilder, unten rechts auf dem Foto; in den größten Schriften steht er darunter (`caption`).
    private func photoNote(_ board: Board) -> String? { showsSampleNote(board) && !isLarge ? T("q.examples") : nil }

    /// Was auf dem Foto steht, auch für VoiceOver.
    private func spoken(_ text: String, _ board: Board) -> String { photoNote(board).map { text + " " + $0 } ?? text }

    /// Der verglichene Ausschnitt ist in beiden Fotos gleich hoch; nur das obere zeigt zusätzlich den Streifen hinter der Uhr.
    private func pairOfPhotos(_ board: Board, _ look: PhotoLook, before: HairCheck, after: HairCheck, first: String, second: String) -> some View {
        let crop: PhotoCrop = Montage.crop(board.zone, story: board.story)
        let lead: CGFloat = look.lead
        return GeometryReader { geo in
            let part: CGFloat = max((geo.size.height - look.between - lead) / 2, 0)
            VStack(spacing: 0) {
                DatedPhoto(image: before.zoneImage(board.zone), day: first, crop: crop, lead: lead, clock: look.clock, isCompact: look.isCompact)
                    .frame(height: part + lead)
                Rectangle().fill(Ink.page).frame(height: look.between)
                DatedPhoto(image: after.zoneImage(board.zone), day: second, crop: crop, lead: lead, isCompact: look.isCompact, note: photoNote(board))
                    .frame(height: part)
            }
            .frame(width: geo.size.width)
        }
    }

    /// Das Startbild, solange es noch kein zweites Foto gibt, oder ein Beispiel dafür.
    @ViewBuilder private func onlyPhoto(_ board: Board, _ look: PhotoLook) -> some View {
        if let only = board.pair.after {
            let day: String = only.date.dayMonth
            Button { open(board.zone, only) } label: {
                DatedPhoto(image: only.zoneImage(board.zone), day: day, crop: board.zone.pair, lead: look.lead, clock: look.clock, isCompact: look.isCompact,
                           note: photoNote(board))
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(spoken(board.zone.title + ", " + day + ".", board))
            .accessibilityHint(T("timeline.open.hint"))
            .accessibilityIdentifier("today.montage")
        } else {
            // Vor dem ersten Foto ein Beispiel, wie das Startbild aussehen soll; darauf steht, dass es mit KI erzeugt ist.
            DatedPhoto(image: DemoArt.question(board.zone), day: board.zone.title, crop: board.zone.pair, lead: look.lead, clock: look.clock,
                       isCompact: look.isCompact, note: photoNote(board))
                .allowsHitTesting(false)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(spoken(board.zone.title + ".", board))
        }
    }

    /// Unter den Fotos: welcher Bereich das ist, wenn die Reihe der Bereiche fehlt. In den größten Schriften auch der Hinweis auf die
    /// Beispielbilder, sonst steht er auf dem Foto.
    @ViewBuilder private func caption(_ board: Board, namesZone: Bool) -> some View {
        if isLarge, showsSampleNote(board) { ExampleNote().dynamicTypeSize(...DynamicTypeSize.xxLarge) }
        if namesZone {
            zoneName(board, font: isLarge ? .subheadline.weight(.medium) : .footnote, color: isLarge ? Ink.text : Ink.muted)
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func zoneName(_ board: Board, font: Font, color: Color) -> some View {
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

    /// Jeder Satz ist ein eigener Teil der Seite: So endet das erste Bild nie mitten in einem Schutzhinweis.
    /// - Parameter leads: Der erste Satz führt den Rat an und ist fett; der dringendste steht dann vorn.
    private func montageWords(_ story: HairMath.Story?, _ lines: [String], leads: Bool, isSmall: Bool) -> some View {
        let urgent: [String] = lines.filter { line in story.map { StoryNotes.isUrgent(line, $0) } ?? false }
        let ordered: [String] = leads ? urgent + lines.filter { !urgent.contains($0) } : lines
        return ForEach(ordered, id: \.self) { line in
            let isFirst: Bool = line == ordered.first
            AdviceText(text: line, isAdvice: leads && isFirst)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, Ink.margin)
                .padding(.top, isFirst ? (isSmall ? 10 : 16) : 8)
        }
    }

    /// Eigener Eindruck und Fotos passen nicht zusammen.
    @ViewBuilder private func conflictNote(_ story: HairMath.Story) -> some View {
        if let latest, hasConflict(story) {
            FeelingSection(story: story, feeling: .constant(latest.feeling), hasLoss: latest.hasLoss, asks: false)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, Ink.margin)
        }
    }

    /// Ansatz, Oberkopf, Wirbel, der gezeigte gefüllt; weicht ein Ergebnis ab, steht es darunter. Antippen zeigt diesen Bereich in den großen Fotos.
    private func zoneRow(_ board: Board, _ story: HairMath.Story) -> some View {
        let row: AnyLayout = isLarge ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8)) : AnyLayout(HStackLayout(alignment: .top, spacing: 8))
        var words: [HairZone: String] = [:]
        for zone in HairZone.allCases { words[zone] = Montage.word(zone, story: story, hasPhoto: latest?.zoneImage(zone) != nil) }
        let shown: [HairZone: String] = Montage.shownWords(words, story: story)
        return row {
            ForEach(HairZone.allCases) { zone in
                ZoneStatus(zone: zone, result: words[zone] ?? "", word: shown[zone], isShown: zone == board.zone) { picked = zone }
                    .disabled(pair(zone, story).after == nil)
            }
        }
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
        .layoutValue(key: PageFitKey.self, value: .wish)
        ForEach(Array(rules.dropFirst())) { rule in
            PhotoRuleRow(rule: rule, line: true).padding(.horizontal, Ink.margin)
                .layoutValue(key: PageFitKey.self, value: .wish)
        }
    }

    /// Fehlt das zweite Foto noch, steht der nächste Check schon im leeren Platz und diese Zeile entfällt.
    private var nextCheckRow: some View {
        Button(action: onCheck) { NextCheckRow(title: T("today.new", daysLeft)) }
            .buttonStyle(.plain)
            .accessibilityHint(T("today.early"))
            .accessibilityIdentifier("today.slot")
            .padding(.horizontal, Ink.margin)
    }

    private var probeRow: some View {
        Button(action: onCheck) { LinkRow(title: T("today.probe")) }
            .buttonStyle(.plain)
            .accessibilityIdentifier("today.probe")
            .padding(.horizontal, Ink.margin)
    }

    // MARK: Nächster Schritt

    /// „Fotos vergleichen“ widerspräche der Überschrift, wenn gerade kein Vergleich möglich ist: Dann hilft ein neues Foto.
    private func needsNewPhoto(_ story: HairMath.Story?) -> Bool {
        guard let latest, !isDue, !wantsOlderPhoto else { return false }
        return HairMath.needsNewPhoto(story, counts: latest.countsForTrend)
    }

    /// Neue Gestaltung, schon mehrmals zu unsicher: Ein besseres Foto hilft mehr als „Fotos vergleichen“. Nur, wenn noch ein Check frei ist;
    /// die Fotos öffnet weiter ein Tipp darauf oder „Vergleich“ in der Leiste.
    private func wantsBetterPhoto(_ story: HairMath.Story?) -> Bool {
        guard LookVariant.shown(lookRaw) == .bold, let story, latest?.countsForTrend == true, !isDue, !wantsOlderPhoto else { return false }
        return core.gate.canScan && UnsureWords.applies(story)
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
        let isNew: Bool = needsNewPhoto(story) || wantsBetterPhoto(story)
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
    /// - Parameter room: Platz, den der erste Teil unter sich im ersten Bild braucht (`PageRoomKey`).
    @ViewBuilder private func routineList(room: CGFloat = 0) -> some View {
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
        .layoutValue(key: PageRoomKey.self, value: room)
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
