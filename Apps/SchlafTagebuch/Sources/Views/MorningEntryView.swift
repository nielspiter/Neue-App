import SwiftUI
import SwiftData
import PhotoCore

/// Ein Morgen-Eintrag in Arbeit. Erst „Speichern“ ändert das Tagebuch; „Später“ lässt es, wie es war.
struct MorningDraft: Identifiable, Equatable {
    let id = UUID()
    /// `nil` = Nacht nachtragen, sie entsteht erst beim Speichern.
    var night: Night?
    var bed: Date
    var wake: Date
    var feeling = 0
    var latency = Latency.unknown
    /// `nil` = keine Angabe.
    var wakeups: Int?
    var memo = ""
    var notes: Set<EveningNote> = []
    /// „Bettzeit merken“ war vergessen: Vor dem Eintrag fragt die App nach der Bettzeit.
    var asksBedtime = false
    /// Die Aufstehzeit ist nur vermutet: Auch nach ihr fragt die App.
    var asksWake = false
    /// Selbst gewählte Art; `nil` = nach den Zeiten.
    var kind: SleepKind?
    /// Die Uhrzeiten gelten dort, wo geschlafen wurde.
    var bedZone = TimeZone.current
    var wakeZone = TimeZone.current
    /// Kopien aus der Nacht: Sie kann schon gelöscht sein, während das Blatt noch schließt.
    private(set) var nightID: UUID?
    private(set) var alarm: Date?
    private(set) var isUnrated = false
    /// Gerade aufgestanden: Hier wird nicht gelöscht, nur eingetragen.
    var isFresh = false
    /// Vom Wecker unterbrochen und wieder geöffnet: Es steht schon Ungespeichertes darin.
    var wasEdited = false

    init(night: Night, isFresh: Bool = false) {
        self.night = night
        self.isFresh = isFresh
        nightID = night.id
        alarm = night.alarmTime
        isUnrated = night.feeling == 0
        bed = night.bedtime
        wake = night.wakeTime ?? .now
        feeling = night.feeling
        latency = night.latency
        wakeups = night.wakeupCount
        memo = night.memo
        notes = Set(night.notes)
        asksBedtime = night.bedtimeIsOpen
        asksWake = night.wakeTimeIsOpen
        kind = night.chosenKind
        bedZone = night.facts.bedZone ?? .current
        wakeZone = night.wakeTime == nil ? .current : night.facts.wakeZone ?? .current
    }

    init(bed: Date, wake: Date) {
        self.bed = bed
        self.wake = wake
    }

    /// `nights`: alle Einträge des Tagebuchs. Ob es ein Schläfchen ist, hängt davon ab, was sonst an dem Tag steht.
    func isNap(among nights: [Night]) -> Bool {
        let near = nights.filter { $0.id != nightID && abs($0.bedtime.timeIntervalSince(bed)) < 3 * 24 * 3600 }.map(\.facts)
        let own = NightFacts(bedtime: bed, wakeTime: wake, feeling: feeling, bedZone: bedZone, wakeZone: wakeZone, chosenKind: kind, alarm: alarm)
        return SleepDays.naps(near + [own]).last ?? false
    }

    /// Merkt sich nur, was vom Vorschlag abweicht: So stimmt die Art auch, wenn die Zeiten danach geändert werden.
    mutating func choose(_ new: SleepKind, among nights: [Night]) {
        kind = nil
        if isNap(among: nights) != (new == .nap) { kind = new }
    }

    /// Kürzer als vier Stunden: Die Art lässt sich immer umstellen.
    var isShort: Bool { wake.timeIntervalSince(bed) < SleepDays.long }

    /// Die Zeitzone, in der die Uhrzeiten zu lesen sind, falls hier gerade eine andere gilt.
    func foreignZone(_ here: TimeZone = .current) -> TimeZone? {
        if bedZone.secondsFromGMT(for: bed) != here.secondsFromGMT(for: bed) { return bedZone }
        return wakeZone.secondsFromGMT(for: wake) != here.secondsFromGMT(for: wake) ? wakeZone : nil
    }

    /// Der Eintrag gehört hierher, nicht an den Ort, der dabeisteht. Die Nacht selbst verschiebt sich nicht, nur wie man sie liest.
    mutating func use(_ zone: TimeZone) {
        bedZone = zone
        wakeZone = zone
    }

    /// Nur neue oder geänderte Zeiten werden geprüft: Gefühl und Notiz alter Einträge lassen sich immer ändern.
    private var hasNewTimes: Bool {
        guard let night else { return true }
        return night.isOpen || isUnrated || bed != night.bedtime || wake != night.wakeTime
    }

    /// Was gegen das Speichern spricht.
    enum Problem: Equatable {
        case overlap(Night)
        case tooLong

        var text: String { T(self == .tooLong ? "morning.toolong" : "morning.overlap") }
    }

    static let longest: TimeInterval = 24 * 3600

    @MainActor
    func problem(in context: ModelContext) -> Problem? {
        guard hasNewTimes else { return nil }
        if wake.timeIntervalSince(bed) > Self.longest { return .tooLong }
        let finished = FetchDescriptor<Night>(predicate: #Predicate { $0.wakeTime != nil }, sortBy: [SortDescriptor(\.bedtime, order: .reverse)])
        let others = ((try? context.fetch(finished)) ?? []).filter { $0.id != night?.id }
        let same = others.first { other in
            guard let end = other.wakeTime else { return false }
            return other.bedtime < wake && end > bed
        }
        return same.map { .overlap($0) }
    }

    /// Vergessene Nacht: der jüngste Morgen ohne Eintrag, 23:00 bis 7:00 als Vorschlag.
    static func missed(existing wakeDates: [Date], now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> MorningDraft {
        let taken = Set(wakeDates.map { calendar.startOfDay(for: $0) })
        var day = calendar.startOfDay(for: now)
        while taken.contains(day), let before = calendar.date(byAdding: .day, value: -1, to: day) { day = before }
        return missed(on: day, now: now, calendar: calendar)
    }

    /// Ein Tag ohne zählende Nacht: der Eintrag, dem noch eine Zeit fehlt, sonst einer zum Nachtragen.
    static func forDay(_ day: Date, among nights: [Night], now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> MorningDraft {
        let open = nights.first { $0.wakeTime != nil && $0.isOpen && SleepDays.day($0.facts, calendar) == day }
        return open.map { MorningDraft(night: $0) } ?? missed(on: day, now: now, calendar: calendar)
    }

    /// Vergessene Nacht, die am Morgen von `date` endete.
    static func missed(on date: Date, now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> MorningDraft {
        let day = calendar.startOfDay(for: date)
        let bed = calendar.date(byAdding: .hour, value: -1, to: day) ?? day
        let wake = calendar.date(bySettingHour: 7, minute: 0, second: 0, of: day) ?? day
        return MorningDraft(bed: bed, wake: min(wake, max(now, bed)))
    }

    @MainActor
    @discardableResult
    func save(in context: ModelContext) -> Night { write(in: context) { try? $0.save() } }

    /// Speichert oder meldet den Fehler. Dann steht das Tagebuch wieder da wie vorher, und der nächste Versuch legt nichts doppelt an.
    @MainActor
    func store(in context: ModelContext, commit: ((ModelContext) throws -> Void)? = nil) throws -> Night {
        let before = night.map { ($0, MorningDraft(night: $0), $0.wakeTime, $0.wakeZoneID) }
        let target = write(in: context) { _ in }
        do {
            try (commit ?? DiaryStore.commit)(context)
            DiaryStore.shared.hasFailed = false
            return target
        } catch {
            if let (night, old, wakeTime, wakeZoneID) = before {
                old.fill(night)
                night.bedtimeIsOpen = old.asksBedtime
                night.wakeTimeIsOpen = old.asksWake
                night.wakeTime = wakeTime
                night.wakeZoneID = wakeZoneID
            } else {
                context.delete(target)
            }
            throw error
        }
    }

    @MainActor
    private func write(in context: ModelContext, commit: (ModelContext) -> Void) -> Night {
        let target = night ?? Night(bedtime: bed)
        if night == nil { context.insert(target) }
        fill(target)
        commit(context)
        return target
    }

    private func fill(_ target: Night) {
        target.bedtime = bed
        target.bedZoneID = bedZone.identifier
        target.bedtimeIsOpen = false
        target.getUp(at: max(wake, bed), zone: wakeZone)
        target.chosenKind = kind
        target.feeling = feeling
        target.latency = latency
        target.wakeupCount = wakeups
        target.memo = memo
        target.notes = EveningNote.ordered(notes)
    }
}

/// Morgen-Eintrag: Fünf Wörter in einer Leiste, ein Tipp genügt; die Sonne darüber zeigt die Wahl und ist selbst kein Knopf. Alles
/// Weitere freiwillig. Nichts ist vorausgewählt. Dient auch zum Ändern und Nachtragen.
struct MorningEntryView: View {
    @State var draft: MorningDraft
    /// Nach dem Speichern: die Nacht und ob sie im Tagebuch neu ist.
    var onSaved: (Night, Bool) -> Void = { _, _ in }
    /// Nach jeder Änderung der ungespeicherte Stand; `nil` = nichts geändert.
    var onEdit: (MorningDraft?) -> Void = { _ in }
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Environment(CoreServices.self) private var core
    @Environment(UndoCenter.self) private var undo
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var editTimes = false
    @State private var confirmLeave = false
    @State private var extra: Extra?
    @State private var original: MorningDraft?
    @State private var problem: MorningDraft.Problem?
    @State private var saveFailed = false
    @State private var deleteFailed = false
    @State private var confirmDecline = false
    @State private var confirmOpen: Night?
    @Query private var nights: [Night]
    @AppStorage(LookVariant.key) private var look = ""

    enum Extra: String, Identifiable {
        case latency, wakeups, evening, memo
        var id: String { rawValue }
    }

    private var isNew: Bool { draft.night == nil }
    /// „Später“ nur, solange das Gefühl noch fehlt; beim Ändern alter Nächte heißt es „Abbrechen“.
    private var isOpen: Bool { draft.isUnrated }
    private var isChanged: Bool { draft.wasEdited || (original.map { $0 != draft } ?? false) }
    /// Fünf Wörter nebeneinander passen nur bis zu einer mittleren Schrift.
    private var usesList: Bool { typeSize >= .xxLarge }

    private func clock(_ date: Date, _ zone: TimeZone) -> String { date.local(date: .omitted, time: .shortened, zone: zone) }

    private var isNap: Bool { draft.isNap(among: nights) }

    var body: some View {
        Group { pages }
            .alert(T("diary.deletefailed"), isPresented: $deleteFailed) { Button(T("common.done"), role: .cancel) {} }
            .confirmationDialog(T("morning.decline.confirm"), isPresented: $confirmDecline, titleVisibility: .visible) {
                Button(T("morning.decline"), role: .destructive, action: decline)
                Button(T("common.cancel"), role: .cancel) {}
            }
            .confirmationDialog(T("alarm.discard.title"), isPresented: $confirmLeave, titleVisibility: .visible) {
                Button(T("alarm.discard"), role: .destructive) { dismiss() }
                Button(T("alarm.keep"), role: .cancel) {}
            }
            .onAppear { if original == nil { original = draft } }
            .onChange(of: draft) { _, _ in onEdit(isChanged ? draft : nil) }
    }

    /// „Später“ und „Abbrechen“: Eingetragenes geht nicht still verloren.
    private func leave() {
        if isChanged { confirmLeave = true } else { dismiss() }
    }

    @ViewBuilder private var pages: some View {
        if draft.asksBedtime {
            TimeQuestion(asks: .bed, draft: draft, isNap: isNap, onLater: { dismiss() }, onDecline: { confirmDecline = true }) { bed in
                draft.bed = bed
                withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.2)) { draft.asksBedtime = false }
            }
        } else if draft.asksWake {
            TimeQuestion(asks: .wake, draft: draft, isNap: isNap, onLater: leave) { wake in
                draft.wake = wake
                withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.2)) { draft.asksWake = false }
            }
        } else {
            entry
        }
    }

    /// „Nicht eintragen“: Der Vorschlag verschwindet, das Tagebuch bleibt, wie es war.
    private func decline() {
        guard let night = draft.night else { return dismiss() }
        if NightStart.decline(night, in: context) { dismiss() } else { deleteFailed = true }
    }

    /// Löscht sofort. Danach steht „Rückgängig“ über der Menüleiste.
    private func delete() {
        guard let night = draft.night else { return dismiss() }
        let backup = NightBackup(night)
        let text = T(isNap ? "undo.nap" : "undo.night")
        guard DiaryStore.remove([night], in: context) else {
            deleteFailed = true
            return
        }
        // Gemerkt, solange es diese Seite noch gibt.
        let diary = context
        undo.propose(text) { try DiaryStore.restore(backup, in: diary) }
        Haptics.tick()
        dismiss()
    }

    private var isBig: Bool { typeSize.isAccessibilitySize }

    private var entry: some View {
        GeometryReader { proxy in
            ScrollViewReader { reader in
                ScrollView {
                    if isBig { page.steadyIndicator(height: proxy.size.height) } else { page }
                }
                .softBottom(onlyBig: true)
                .shotScroll()
                // Sehr große Schrift: Die angeschnittene nächste Zeile und der stehende Rollbalken zeigen, dass es weitergeht.
                .scrollIndicators(isBig ? .hidden : .automatic)
                .coordinateSpace(name: SteadyIndicator.space)
                .onChange(of: problem) { _, found in if found != nil { show(problemWith: reader) } }
            }
        }
        .bottomAction(staysFixed: true) { saveButton }
        .nachtBackground()
        .nachtSheet()
        .alert(T("morning.savefailed"), isPresented: $saveFailed) { Button(T("common.done"), role: .cancel) {} }
        .onChange(of: draft) { old, new in recheck(old, new) }
        .confirmationDialog(T("morning.overlap.leave"), isPresented: Binding(get: { confirmOpen != nil }, set: { if !$0 { confirmOpen = nil } }),
                            titleVisibility: .visible, presenting: confirmOpen) { other in
            Button(T("morning.overlap.open"), role: .destructive) { open(other) }
            Button(T("alarm.keep"), role: .cancel) {}
        }
        .sheet(item: $extra) { item in
            switch item {
            case .latency: LatencySheet(latency: $draft.latency)
            case .wakeups: WakeupsSheet(count: $draft.wakeups)
            case .evening: EveningSheet(title: T("morning.evening"), selection: $draft.notes)
            case .memo: MemoSheet(text: $draft.memo)
            }
        }
        .onAppear {
            if isNew { editTimes = true }
            #if DEBUG
            if UserDefaults.standard.string(forKey: "shotOpen") == "overlap" { problem = draft.problem(in: context) }
            #endif
        }
        // Mit begonnenem Eintrag schließt ein Wischen nicht versehentlich.
        .interactiveDismissDisabled(isChanged)
    }

    private var page: some View {
        VStack(alignment: .leading, spacing: 0) {
            header
            question.padding(.top, 14)
            if usesList {
                feelingList.padding(.top, 12)
            } else {
                if isBold {
                    // Der weiche Rand des Bilds liegt ganz im Abstand unter der Frage und nie vor ihr.
                    boldSun.padding(.top, Self.boldGap).zIndex(-1)
                    feelingBar.padding(.top, 12)
                } else {
                    sun.padding(.top, 12)
                    feelingBar.padding(.top, 20)
                }
            }
            rows.padding(.top, usesList ? 24 : 14)
            if !isNew, !draft.isFresh { deleteButton.padding(.top, 20) }
        }
        .padding(.horizontal, Metrics.side)
        .padding(.top, 12)
        .padding(.bottom, isBig ? Metrics.softEdge(isBig: true) : 20)
    }

    private var deleteButton: some View {
        Button(action: delete) {
            Text(T(isNap ? "nap.delete" : "morning.delete")).font(Typo.text(16)).foregroundStyle(Palette.danger)
                .frame(maxWidth: .infinity, minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private var header: some View {
        HStack(spacing: 12) {
            RoundHeadButton(label: isOpen ? T("morning.later") : T("common.cancel"), action: leave)
            Spacer(minLength: 0)
            Text(draft.wake.local(.dateTime.weekday(.wide).day().month(.wide), zone: draft.wakeZone)).font(Typo.text(17)).foregroundStyle(Palette.muted)
                .multilineTextAlignment(.trailing)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// Eine Zeile, solange die Schrift dafür nur wenig kleiner werden muss; sonst umbrochen in voller Größe.
    private var question: some View {
        let text = T("morning.feeling")
        return ViewThatFits(in: .horizontal) {
            PageTitle(text, size: 28).lineLimit(1).fixedSize()
            PageTitle(text, size: 26).lineLimit(1).fixedSize()
            PageTitle(text, size: 24).lineLimit(1).fixedSize()
            PageTitle(text, size: 28)
        }
    }

    private var saveButton: some View {
        Button(T("morning.save"), action: save)
            .buttonStyle(MainButtonStyle())
            .disabled(!Self.canSave(feeling: draft.feeling, problem: problem))
    }

    /// Solange die Zeiten nicht passen, führt nur der Weg darunter weiter.
    static func canSave(feeling: Int, problem: MorningDraft.Problem?) -> Bool { Feeling.range.contains(feeling) && problem == nil }

    /// Direkt unter den Zeiten: warum es so nicht geht, mit dem Weg zum vorhandenen Eintrag.
    private func problemNote(_ problem: MorningDraft.Problem) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(problem.text).font(Typo.text(16, bold: true)).foregroundStyle(Palette.danger)
                .fixedSize(horizontal: false, vertical: true)
            if case let .overlap(other) = problem {
                Button(T("morning.overlap.open")) { if isChanged { confirmOpen = other } else { open(other) } }.buttonStyle(QuietButtonStyle())
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.bottom, 14)
        .id(Self.problemID)
    }

    private static let problemID = "zeiten"

    /// Erst wenn die Meldung im Aufbau steht, lässt sich zu ihr rollen.
    private func show(problemWith reader: ScrollViewProxy) {
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 250_000_000)
            withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.2)) { reader.scrollTo(Self.problemID) }
        }
    }

    /// Neue Zeiten werden sofort geprüft; eine Meldung bleibt, bis sie passen.
    private func recheck(_ old: MorningDraft, _ new: MorningDraft) {
        guard problem != nil || old.bed != new.bed || old.wake != new.wake else { return }
        problem = new.problem(in: context)
    }

    private func open(_ other: Night) {
        problem = nil
        editTimes = false
        draft = MorningDraft(night: other)
        original = draft
    }

    private func save() {
        if let found = draft.problem(in: context) {
            problem = found
            withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.2)) { editTimes = true }
            UIAccessibility.post(notification: .announcement, argument: found.text)
            return
        }
        let isFirst = isNew || isOpen
        guard let night = try? draft.store(in: context) else {
            saveFailed = true
            return
        }
        core.notePositiveMoment()
        dismiss()
        onSaved(night, isFirst)
    }

    // MARK: Gefühl

    private func choose(_ value: Int) {
        Haptics.tick()
        withAnimation(reduceMotion ? nil : .easeOut(duration: 0.35)) { draft.feeling = value }
    }

    /// In den flachen Sonnen ist weniger Platz.
    static func wordSize(_ feeling: Int) -> CGFloat {
        switch feeling {
        case 1: return 26
        case 2: return 28
        default: return 44
        }
    }

    /// Sind die Zeiten aufgeklappt, gehört der Platz ihnen: Sonne klein, damit keine Zeile angeschnitten ist.
    private var isCompact: Bool { isNew || editTimes }

    static func sunRadius(isCompact: Bool, isSmall: Bool) -> CGFloat {
        if isCompact { return isSmall ? 44 : 52 }
        return isSmall ? 84 : 126
    }

    /// Zeigt die Wahl: je besser, desto höher. Vor der Wahl steht dort ein blasser Umriss ohne Wort.
    private var sun: some View {
        let radius = Self.sunRadius(isCompact: isCompact, isSmall: UIScreen.main.bounds.height < 700)
        let isChosen = Feeling.range.contains(draft.feeling)
        let visible = SunShape.visible(Double(draft.feeling))
        // Oben Platz für die ganz aufgegangene Sonne, die leicht über dem Horizont schwebt.
        return SunScene(visible: visible, radius: radius, height: radius * 2.18)
            .overlay(alignment: .bottom) {
                Group {
                    if !isChosen {
                        SunOutline(radius: radius).transition(.opacity)
                    } else if !isCompact || draft.feeling > 2 {
                        // In den flachen kleinen Sonnen ist kein Platz für ein Wort; es steht darunter in der Leiste.
                        SunWord(text: Feeling.title(draft.feeling), visible: visible, radius: radius,
                                size: isCompact ? 22 : Self.wordSize(draft.feeling))
                            .offset(y: draft.feeling == 5 ? -radius * 0.16 : 0)
                            .id(draft.feeling)
                            .transition(.opacity)
                    }
                }
            }
            // Erst mit der Wahl wird es Morgen.
            .background { HorizonGlow().opacity(isChosen ? 1 : 0) }
            .padding(.horizontal, -Metrics.side)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }

    private var isBold: Bool { LookVariant.make(look) == .bold }

    /// So weit ragt das Bild der neuen Gestaltung oben über seinen Platz hinaus, um weich auszulaufen; der Abstand zur Frage ist größer.
    static let boldEdge: CGFloat = 30
    static let boldGap: CGFloat = boldEdge + 4

    /// Neue Gestaltung: dieselbe Sonne hinter dem Kamm des Tals wie auf den anderen Seiten statt auf einer geraden Linie, von Rand zu Rand.
    /// Oben läuft der Himmel in den Grund aus, unten das Tal.
    private var boldSun: some View {
        let radius: CGFloat = Self.sunRadius(isCompact: isCompact, isSmall: UIScreen.main.bounds.height < 700) * 0.92
        let isChosen = Feeling.range.contains(draft.feeling)
        let lift: CGFloat = isChosen ? DawnPlus.lift(Double(draft.feeling)) * radius : -radius * 1.3
        let height: CGFloat = radius * 2.1
        // Der weiche Rand oben liegt hinter dem Abstand zur Frage, nicht auf der Sonne.
        let edge: CGFloat = Self.boldEdge, hill: CGFloat = 30
        return Color.clear
            .frame(height: height + hill)
            .frame(maxWidth: .infinity)
            .overlay(alignment: .bottom) {
                GeometryReader { proxy in
                    boldMorning(width: proxy.size.width, horizon: height + edge, edge: edge, radius: radius, lift: lift, isChosen: isChosen)
                }
                .frame(height: height + edge + hill)
            }
            .overlay(alignment: .bottom) {
                if isChosen, !isCompact || draft.feeling > 2 {
                    boldWord(radius: radius, lift: lift)
                        .padding(.bottom, hill)
                        .id(draft.feeling)
                        .transition(.opacity)
                }
            }
            .padding(.horizontal, -Metrics.side)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }

    private func boldMorning(width: CGFloat, horizon: CGFloat, edge: CGFloat, radius: CGFloat, lift: CGFloat, isChosen: Bool) -> some View {
        // Nur der Rand über der höchsten Sonne läuft aus.
        let soft: CGFloat = edge / (horizon + 30)
        return DawnPicture(width: width, horizon: horizon, fadeStart: 6, fadeLength: 24, isDusk: !isChosen) {
            // Vor der Wahl nur ein blasser Umriss, tief genug, dass der Kamm seine gerade Unterkante verdeckt.
            SunOutline(radius: radius)
                .opacity(isChosen ? 0 : 1)
                .position(x: width / 2, y: horizon - radius + 12)
            DawnSun(center: CGPoint(x: width / 2, y: horizon - lift), radius: radius, glow: isChosen ? 0.7 : 0)
        }
        .mask {
            LinearGradient(stops: [.init(color: .clear, location: 0), .init(color: .black, location: soft)], startPoint: .top, endPoint: .bottom)
        }
    }

    /// Das Wort mittig im sichtbaren Teil der Sonne, vor dem Kamm.
    private func boldWord(radius: CGFloat, lift: CGFloat) -> some View {
        let visible: Double = min(1, Double((radius + lift) / (2 * radius)))
        let rest: CGFloat = max(0, lift - radius)
        return SunWord(text: Feeling.title(draft.feeling), visible: visible, radius: radius,
                       size: isCompact ? 22 : Self.wordSize(draft.feeling))
            .padding(.bottom, rest)
    }

    /// Die eine Bedienung: fünf Wörter, so breit wie ihr Text. Passen sie nicht in eine Reihe, brechen sie als Pillen um.
    private var feelingBar: some View {
        ViewThatFits(in: .horizontal) {
            bar(size: 15, inset: 10)
            bar(size: 14.5, inset: 10)
            bar(size: 13.5, inset: 9)
            FlowLayout(spacing: 8) {
                ForEach(Array(Feeling.range), id: \.self) { value in
                    word(value) { ChipLabel(text: Feeling.title(value), on: draft.feeling == value) }
                }
            }
        }
    }

    private func bar(size: CGFloat, inset: CGFloat) -> some View {
        HStack(spacing: 0) {
            ForEach(Array(Feeling.range), id: \.self) { value in
                let on = draft.feeling == value
                if value > 1 { Spacer(minLength: 0) }
                word(value) {
                    Text(Feeling.title(value))
                        .font(Typo.scaled(size, weight: on ? .semibold : .regular))
                        .foregroundStyle(on ? Palette.onPick : Palette.ink)
                        .fixedSize()
                        .padding(.horizontal, inset)
                        // „Gut“ soll keine Kugel werden.
                        .frame(minWidth: 62, minHeight: 48)
                        .background(on ? Palette.pick : .clear, in: Capsule())
                        .contentShape(Rectangle())
                }
            }
        }
        .background(Palette.card, in: Capsule())
    }

    private func word<Label: View>(_ value: Int, @ViewBuilder label: () -> Label) -> some View {
        let content = label()
        return Button { choose(value) } label: { content }
            .buttonStyle(.plain)
            .accessibilityLabel(Feeling.title(value))
            .accessibilityAddTraits(draft.feeling == value ? .isSelected : [])
    }

    /// Große Schrift: untereinander, dieselbe Reihenfolge wie in der Leiste.
    private var feelingList: some View {
        VStack(spacing: 6) {
            ForEach(Array(Feeling.range), id: \.self) { value in
                let on = draft.feeling == value
                Button { choose(value) } label: {
                    HStack(spacing: 20) {
                        SunMark(value, radius: 23, tint: on ? nil : Palette.quiet)
                        Text(Feeling.title(value)).font(Typo.text(18, bold: on)).foregroundStyle(Palette.ink)
                            .lineLimit(2).minimumScaleFactor(0.7).multilineTextAlignment(.leading)
                        Spacer(minLength: 0)
                    }
                    .padding(.horizontal, 14)
                    .frame(maxWidth: .infinity, minHeight: 78)
                    .overlay {
                        if on { RoundedRectangle(cornerRadius: 24, style: .continuous).strokeBorder(Palette.ink, lineWidth: 2) }
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(Feeling.title(value))
                .accessibilityAddTraits(on ? [.isSelected, .isButton] : .isButton)
                .accessibilityAction { choose(value) }
            }
        }
    }

    // MARK: Zeiten und Freiwilliges

    private var rows: some View {
        VStack(spacing: 0) {
            // Zeit im Bett, nicht Schlaf.
            Button { withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.2)) { editTimes.toggle() } } label: {
                ListRow(title: T("morning.inbed", SleepMath.durationText(max(0, draft.wake.timeIntervalSince(draft.bed)))), line: false) {
                    RowText(text: clock(draft.bed, draft.bedZone) + "–" + clock(draft.wake, draft.wakeZone))
                }
            }
            .accessibilityHint(T("morning.times.hint"))
            if editTimes { timePickers.padding(.bottom, 12) }
            if let problem { problemNote(problem) }
            if showsKind { kindRow }
            Button { extra = .latency } label: {
                ListRow(T("morning.asleep"), draft.latency == .unknown ? T("morning.add") : T("latency.value", draft.latency.title))
            }
            Button { extra = .wakeups } label: {
                ListRow(T("morning.wakeups"), draft.wakeups.map { WakeupsSheet.text($0) } ?? T("morning.add"))
            }
            Button { extra = .evening } label: {
                ListRow(T("morning.evening"), noteText.isEmpty ? T("morning.add") : noteText)
            }
            Button { extra = .memo } label: {
                ListRow(title: T("morning.memo")) {
                    Text(draft.memo.isEmpty ? T("morning.add") : draft.memo).font(Typo.text(16)).lineLimit(2)
                }
            }
        }
        .buttonStyle(.plain)
    }

    /// Bei jedem kurzen Schlaf, bei selbst gewählter Art und beim Ändern der Zeiten.
    private var showsKind: Bool { draft.isShort || isNap || draft.kind != nil || editTimes }

    private var kindRow: some View {
        Toggle(isOn: Binding(get: { isNap }, set: { draft.choose($0 ? .nap : .night, among: nights) })) {
            VStack(alignment: .leading, spacing: 2) {
                Text(T("kind.nap")).font(Typo.text(17)).foregroundStyle(Palette.ink)
                Text(T("kind.nap.sub")).font(Typo.text(15)).foregroundStyle(Palette.muted)
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
        }
        .tint(Palette.toggle)
        .toggleFlush()
        .padding(.vertical, 10)
        .frame(minHeight: 56)
        .overlay(alignment: .top) { Hairline() }
    }

    private var timePickers: some View {
        VStack(spacing: 4) {
            DatePicker(T("morning.times.bed"), selection: $draft.bed, in: ...draft.wake, displayedComponents: [.date, .hourAndMinute])
                .environment(\.timeZone, draft.bedZone)
            DatePicker(T("morning.times.wake"), selection: $draft.wake, in: draft.bed...max(draft.bed, ShotClock.now()), displayedComponents: [.date, .hourAndMinute])
                .environment(\.timeZone, draft.wakeZone)
            if let zone = draft.foreignZone() { zoneRow(zone) }
        }
        .font(Typo.text(16))
        .tint(Palette.ink)
        .nachtCard(padding: 12)
    }

    /// Anderswo geschlafen: für welchen Ort die Uhrzeiten gelten. Stimmt er nicht, etwa bei alten Einträgen, genügt ein Tipp.
    private func zoneRow(_ zone: TimeZone) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(T("zone.now", Self.city(zone))).font(Typo.text(15)).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
            Button(T("zone.use", Self.city(.current))) { draft.use(.current) }.buttonStyle(QuietButtonStyle())
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 6)
    }

    /// Der Ort in der Sprache der App: „Europe/Vienna“ → „Wien“.
    static func city(_ zone: TimeZone, locale: Locale = AppSprache.locale) -> String {
        if zone.identifier.contains("/"), !zone.identifier.hasPrefix("Etc/") {
            let format = DateFormatter()
            format.locale = locale
            format.timeZone = zone
            format.dateFormat = "VVV"
            let name = format.string(from: .now)
            if !name.isEmpty { return name }
        }
        return (zone.identifier.split(separator: "/").last.map(String.init) ?? zone.identifier).replacingOccurrences(of: "_", with: " ")
    }

    private var noteText: String {
        EveningNote.ordered(draft.notes).map(\.title).joined(separator: ", ")
    }
}

/// „Wann waren Sie im Bett?“ und „Wann sind Sie aufgestanden?“: Die App rät keine Zeit, sie fragt. Der Vorschlag steht schon da; erst „Eintrag
/// speichern“ auf der nächsten Seite macht ihn gültig.
struct TimeQuestion: View {
    enum Asks { case bed, wake }

    let asks: Asks
    let draft: MorningDraft
    let isNap: Bool
    let onLater: () -> Void
    /// „Nicht eintragen“; `nil` = steht nicht da.
    let onDecline: (() -> Void)?
    let onNext: (Date) -> Void
    @State private var hour: Int
    @State private var minute: Int
    @Environment(\.dynamicTypeSize) private var typeSize

    init(asks: Asks, draft: MorningDraft, isNap: Bool = false, onLater: @escaping () -> Void, onDecline: (() -> Void)? = nil, onNext: @escaping (Date) -> Void) {
        self.asks = asks
        self.draft = draft
        self.isNap = isNap
        self.onLater = onLater
        self.onDecline = onDecline
        self.onNext = onNext
        let parts = Self.calendar(asks, draft).dateComponents([.hour, .minute], from: asks == .bed ? draft.bed : draft.wake)
        _hour = State(initialValue: parts.hour ?? (asks == .bed ? 23 : 7))
        _minute = State(initialValue: parts.minute ?? 0)
    }

    private static func calendar(_ asks: Asks, _ draft: MorningDraft) -> Calendar {
        Calendar.current.moved(to: asks == .bed ? draft.bedZone : draft.wakeZone)
    }

    /// Die gewählte Uhrzeit als Zeitpunkt. Bettzeit: eine Uhrzeit nach der Aufstehzeit meint den Vortag. Aufstehzeit: nach der Bettzeit und nicht
    /// in der Zukunft, sonst `nil`.
    static func pick(_ asks: Asks, draft: MorningDraft, hour: Int, minute: Int, now: Date) -> Date? {
        let calendar = Self.calendar(asks, draft)
        switch asks {
        case .bed: return AlarmPlan.lastTime(hour: hour, minute: minute, before: draft.wake, calendar: calendar)
        case .wake: return AlarmPlan.nearest(hour: hour, minute: minute, to: draft.wake, after: draft.bed, now: now, calendar: calendar)
        }
    }

    private var picked: Date? { Self.pick(asks, draft: draft, hour: hour, minute: minute, now: ShotClock.now()) }
    private var bed: Date { asks == .bed ? picked ?? draft.bed : draft.bed }
    private var wake: Date { asks == .wake ? picked ?? draft.wake : draft.wake }

    private var title: String { T(asks == .bed ? "bed.ask.title" : "wake.ask.title") }
    private var detail: String {
        guard asks == .bed else { return T("wake.ask.sub") }
        return T(isNap ? "bed.ask.nap.sub" : "bed.ask.sub")
    }

    private func clock(_ date: Date, _ zone: TimeZone) -> String { date.local(date: .omitted, time: .shortened, zone: zone) }

    var body: some View {
        GeometryReader { page in
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                HStack(spacing: 12) {
                    RoundHeadButton(label: T("morning.later"), action: onLater)
                    Spacer(minLength: 0)
                    Text(wake.local(.dateTime.weekday(.wide).day().month(.wide), zone: draft.wakeZone)).font(Typo.text(17)).foregroundStyle(Palette.muted)
                        .multilineTextAlignment(.trailing)
                        .fixedSize(horizontal: false, vertical: true)
                }
                PageTitle(title, size: 28).padding(.top, 14)
                Text(detail).font(Typo.text(17)).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 8)
                Spacer(minLength: 24)
                TimeWheel(hour: $hour, minute: $minute)
                Spacer(minLength: 20)
                PlanLine { EmptyView() }
                if picked == nil { notPossible.padding(.top, 10) } else { times.padding(.top, 10) }
                Spacer(minLength: 0)
                InlineAction { next.padding(.top, 24) }
            }
            .padding(.horizontal, Metrics.side)
            .padding(.top, 12)
            .padding(.bottom, 20)
            .frame(minHeight: typeSize.isAccessibilitySize ? nil : page.size.height, alignment: .top)
        }
        .scrollBounceBehavior(.basedOnSize)
        }
        .bottomAction { next }
        .nachtBackground()
        .nachtSheet()
        // Am Rad gezogen wird senkrecht: Das Blatt darf dabei nicht zugehen.
        .interactiveDismissDisabled()
    }

    /// Warum es mit dieser Uhrzeit nicht weitergeht.
    private var notPossible: some View {
        Text(T("wake.ask.invalid", clock(draft.bed, draft.bedZone))).font(Typo.text(16, bold: true)).foregroundStyle(Palette.danger)
            .fixedSize(horizontal: false, vertical: true)
    }

    private var times: some View {
        let length = Text(T("morning.inbed", SleepMath.durationText(wake.timeIntervalSince(bed)))).font(Typo.text(17, bold: true))
        return ViewThatFits(in: .horizontal) {
            HStack(spacing: 8) {
                Text(clock(bed, draft.bedZone)).fixedSize()
                Spacer(minLength: 0)
                length.fixedSize()
                Spacer(minLength: 0)
                Text(clock(wake, draft.wakeZone)).fixedSize()
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(clock(bed, draft.bedZone) + "–" + clock(wake, draft.wakeZone))
                length
            }
        }
        .font(Typo.text(17)).monospacedDigit().foregroundStyle(Palette.ink)
        .accessibilityElement(children: .combine)
    }

    private var next: some View {
        VStack(spacing: 4) {
            Button(T("intro.next")) { if let picked { onNext(picked) } }
                .buttonStyle(MainButtonStyle())
                .disabled(picked == nil)
            if let onDecline { Button(T("morning.decline"), action: onDecline).buttonStyle(TextButtonStyle()) }
        }
    }
}

/// Wie lange das Einschlafen gedauert hat, geschätzt und freiwillig. Noch einmal tippen nimmt die Angabe zurück.
struct LatencySheet: View {
    @Binding var latency: Latency
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        FittedSheet {
            VStack(alignment: .leading, spacing: 12) {
                SheetHeader(title: T("morning.asleep")) { dismiss() }
                Text(T("morning.optional")).font(Typo.text(16)).foregroundStyle(Palette.muted)
                VStack(spacing: 0) {
                    ForEach(Latency.allCases.filter { $0 != .unknown }) { value in
                        Button { latency = latency == value ? .unknown : value } label: {
                            OptionRow(title: T("latency.value", value.title), on: latency == value)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding(.horizontal, Metrics.side)
            .padding(.vertical, 20)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

/// Wie oft nachts wach. „Keine Angabe“ bleibt möglich und ist nicht dasselbe wie „gar nicht“.
struct WakeupsSheet: View {
    @Binding var count: Int?
    @Environment(\.dismiss) private var dismiss

    static func text(_ count: Int) -> String {
        switch count {
        case 0: return T("wakeups.0")
        case 1: return T("wakeups.1")
        default: return T("wakeups.n", count)
        }
    }

    private var step: Binding<Int> { Binding(get: { count ?? -1 }, set: { count = $0 < 0 ? nil : $0 }) }

    var body: some View {
        FittedSheet {
            VStack(alignment: .leading, spacing: 24) {
                SheetHeader(title: T("morning.wakeups")) { dismiss() }
                Stepper(value: step, in: -1...20) {
                    Text(count.map { Self.text($0) } ?? T("morning.wakeups.open")).font(Typo.title(21))
                        .foregroundStyle(count == nil ? Palette.muted : Palette.ink)
                }
            }
            .padding(.horizontal, Metrics.side)
            .padding(.vertical, 20)
        }
    }
}

/// Freie Notiz zur Nacht.
struct MemoSheet: View {
    @Binding var text: String
    @Environment(\.dismiss) private var dismiss
    @FocusState private var isFocused: Bool

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                SheetHeader(title: T("morning.memo")) { dismiss() }
                TextField(T("morning.memo.placeholder"), text: $text, axis: .vertical)
                    .lineLimit(3...8)
                    .focused($isFocused)
                    .nachtCard()
            }
            .padding(.horizontal, Metrics.side)
            .padding(.vertical, 20)
        }
        .scrollDismissesKeyboard(.interactively)
        .nachtBackground()
        .presentationDetents([.medium, .large])
        .nachtSheet()
        .onAppear { isFocused = true }
    }
}
