import SwiftUI
import UIKit
import SwiftData
import PhotoCore

/// Startseite „Heute“: zuerst, ob die neueste Tageszeit im Ziel ist, dann ihre zwei Zahlen groß neben ihrem Strich mit beiden Grenzen.
/// Darunter die Messwoche: sieben Tage in zwei Spuren, was noch kommt, ist blass, und in einer Zeile, wie oft das Ziel erreicht war.
/// Vor der ersten Messung und in der Pause vor der zweiten steht dort die richtige Haltung (`PostureFigure`).
/// Gezeigt wird das Mittel der Tageszeit (Messwoche: je 2 Werte morgens und abends).
/// Keine Deutung: nur Vergleich mit dem selbst eingetragenen Ziel.
struct TodayView: View {
    let readings: [Reading]
    let onAdd: () -> Void
    let onGuide: () -> Void
    let onSettings: () -> Void
    /// Steht die neue Gestaltung da? Dann malt `RootView` den Grund bis unter die Leiste.
    @Binding var isOnSky: Bool
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    @Environment(People.self) private var people
    @Environment(VeryHighNotes.self) private var notes
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// 0 bis 1: Nach einer neuen Messung wächst der Strich von heute.
    @State private var grown: CGFloat = 1

    private var target: TargetRange? { people.active.homeTarget }
    private var isLarge: Bool { dynamicTypeSize.isAccessibilitySize }
    private var isBold: Bool { LookVariant.shown(lookRaw) == .bold }

    var body: some View {
        // Einmal je Minute neu: Tageswechsel und „zweite Messung“ stimmen auch, wenn die App offen liegen bleibt.
        TimelineView(.everyMinute) { timeline in
            content(now: AppClock.at(timeline.date))
        }
        .background(isOnSky ? Color.clear : Praxis.paper)
        .onChange(of: readings.first?.date) { old, new in
            guard Self.grows(from: old, to: new), let newest = readings.first, !reduceMotion else { return }
            // Nach einem sehr hohen Wert zählt der Hinweis. Der Strich steht dann einfach da.
            guard !Insights.isVeryHigh(systolic: newest.systolic, diastolic: newest.diastolic) else { return }
            let isOwn = newest.healthID.isEmpty
            grown = 0
            Task {
                // Einen Schritt später, damit der Strich sicher bei null beginnt.
                withAnimation(.easeOut(duration: 0.6).delay(0.35)) {
                    grown = 1
                } completion: {
                    // Leise spürbar: Der Strich ist am unteren Wert angekommen. Nicht, wenn die Messung von selbst aus Apple Health kam.
                    if isOwn { Haptics.tap() }
                }
            }
        }
    }

    /// Nur eine neue Messung lässt den Strich wachsen, auch die allererste. Wird die neueste gelöscht, steht die davor sofort da.
    static func grows(from old: Date?, to new: Date?) -> Bool {
        guard let new else { return false }
        guard let old else { return true }
        return new > old
    }

    @ViewBuilder
    private func content(now: Date) -> some View {
        let values = readings.map(\.value)
        // Der Hinweis steht, bis er geschlossen wird.
        let urgent = notes.current(values, person: people.activeID, now: now)
        if isBold, let urgent {
            BoldVeryHighPage(reading: urgent, all: values, target: target, now: now, onAdd: onAdd,
                             onClose: { notes.close(readings.map(\.value), person: people.activeID) }, onSettings: onSettings)
                .onAppear { isOnSky = false }
        } else {
            regular(values, urgent: urgent, now: now)
        }
    }

    private func regular(_ values: [ReadingValue], urgent: ReadingValue?, now: Date) -> some View {
        // Nach einem sehr hohen Wert gilt Ruhe und nach 30 Minuten noch einmal, nicht die Pause von einer Minute. Auch ohne den Hinweis.
        let isResting = urgent != nil || Insights.veryHigh(values, now: now) != nil
        let due = !isResting ? Insights.secondReadingDue(dates: readings.map(\.date), now: now) : nil
        let next = !isResting && due == nil && !readings.isEmpty
            ? Self.next(values, plan: ReminderPlan.load(), now: now) : nil
        let shapes = isResting || due != nil ? [] : boldShapes(values, now: now)
        // Ist in der neuen Gestaltung heute noch etwas offen, steht die Zeile gleich unter den Körpern statt über dem Knopf.
        let line = !isLarge && shapes.contains { $0.mean == nil } ? nil : next
        return VStack(spacing: 0) {
            // Neue Gestaltung: „Im Ziel“ führt, der Name der Seite steht leiser darüber.
            PageHead(title: T("tab.today"), size: isBold ? 22 : 32) {
                RoundButton(symbol: "gearshape", label: T("settings.open"), action: onSettings)
                    .accessibilityIdentifier("settings.open")
            }
            // Größte Schrift: Die Seite rollt unter dem Titel durch, eine klare Kante trennt beide.
            .overlay(alignment: .bottom) { if isLarge { Rectangle().fill(Praxis.line).frame(height: 1) } }
            GeometryReader { geo in
                ScrollView {
                    page(now: now, due: due, urgent: urgent, isResting: isResting, next: isLarge ? line : nil, below: line == nil ? next : nil,
                         shapes: shapes, size: geo.size)
                        .frame(minHeight: geo.size.height, alignment: .top)
                }
                .scrollBounceBehavior(.basedOnSize)
                .defaultScrollAnchor(Self.anchor)
                // Nur wo die Seite rollt, trennt eine Linie sie vom festen Knopf.
                .overlay(alignment: .bottom) {
                    if isLarge || rolls(shapes, size: geo.size) { Rectangle().fill(Praxis.line).frame(height: 1) }
                }
            }
            VStack(alignment: .leading, spacing: 12) {
                if !isLarge, let line { nextLine(line) }
                addButton(due)
            }
            .padding(.horizontal, Praxis.gutter)
            .padding(.top, 10)
            .padding(.bottom, 12)
        }
        .onChange(of: !shapes.isEmpty, initial: true) { _, isBold in isOnSky = isBold }
    }

    // MARK: Neue Gestaltung

    /// Die Körper der neuen Gestaltung. Leer: Es gilt die bisherige Seite, auch vor der ersten Messung, in der Pause, nach einem sehr
    /// hohen Wert und wenn die Zahlen nicht in den Körper passen.
    private func boldShapes(_ values: [ReadingValue], now: Date) -> [BoldPulse.Item] {
        guard isBold, let sitting = Insights.newestSitting(values) else { return [] }
        let found = BoldPulse.items(values, sitting: sitting, plan: ReminderPlan.load(), now: now)
        return BoldPulse.isShown(found.compactMap(\.mean), target: target) ? found : []
    }

    /// Schriftgröße der Zahlen auf der bisherigen Seite bei derselben Höhe. Dort steht über dem Knopf noch die Zeile zur nächsten Messung.
    static func digits(_ page: CGFloat) -> CGFloat {
        let line = Praxis.lineHeight(Praxis.size(17)) + 12
        let hero = heights(page - line).hero
        return min((hero - 26) / 2 / InkMetrics("0", size: 100).height * 100, 124)
    }

    private func boldHeights(_ shapes: [BoldPulse.Item], size: CGSize) -> BoldPulse.Heights {
        let means = shapes.compactMap(\.mean)
        let newest = shapes.first(where: \.isNewest)?.mean
        let need = newest.map { mean in
            BoldPulse.figures(mean.shown(target), size: Self.digits(size.height), width: BoldPulse.width(size.width),
                              label: BoldPulse.label(isLarge: isLarge), hasNames: true).need
        }
        // Ist heute noch etwas offen, steht darunter die Zeile zur nächsten Messung.
        let hasNext = !isLarge && shapes.contains { $0.mean == nil }
        return BoldPulse.heights(size.height, share: BoldPulse.Scale.share(means, target: target), need: need ?? 0,
                                 hasExcess: !excess(newest).isEmpty, next: hasNext ? Praxis.lineHeight(Self.nextSize) + Self.nextGap : 0)
    }

    private func rolls(_ shapes: [BoldPulse.Item], size: CGSize) -> Bool {
        guard shapes.isEmpty else { return boldHeights(shapes, size: size).isScrolling }
        return size.height < Self.around + Self.leastHero + Self.leastWeek
    }

    private func excess(_ mean: Average?) -> [String] {
        guard let mean, let target else { return [] }
        return Excess(mean, target: target).lines
    }

    /// Das Urteil groß, von wann die Messung ist, dann ihr Körper zwischen den Ziellinien.
    private func bold(_ sitting: Insights.Sitting, shapes: [BoldPulse.Item], now: Date, plan: BoldPulse.Heights, page: CGFloat,
                      next: String?) -> some View {
        let over = isLarge ? excess(sitting.mean).joined(separator: "\n") : ""
        let isUpperOver = !isLarge && (target.map { Excess(sitting.mean, target: $0).upper > 0 } ?? false)
        return VStack(alignment: .leading, spacing: 0) {
            if let target, let isUnder = Insights.verdict(sitting, target: target) {
                let size = Praxis.size(plan.verdict, relativeTo: .largeTitle, max: 76)
                HStack(spacing: 10) {
                    // Haken oder Pfeil nach oben: Das Urteil ist auch ohne Farbe zu erkennen.
                    StatusMark(isUnder: isUnder, size: size * 0.72)
                    Text(T(isUnder ? "today.under" : "today.notunder"))
                        .font(.system(size: size, weight: .semibold)).kerning(-1.8)
                        .foregroundStyle(Praxis.ink)
                        .lineLimit(1).minimumScaleFactor(0.45)
                        .accessibilityIdentifier("today.verdict")
                }
            } else {
                verdict(sitting, base: 28, isResting: false)
            }
            caption(sitting, now: now).padding(.top, 2)
            if !over.isEmpty {
                // Steht schon im Satz, den VoiceOver zu den Zahlen sagt.
                Text(over).font(Praxis.text(15, .semibold, relativeTo: .footnote)).foregroundStyle(Praxis.over)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 2)
                    .accessibilityHidden(true)
            }
            BoldPulseHero(items: shapes, target: target, height: isLarge ? max(plan.hero, 270) : plan.hero,
                          most: isLarge ? 88 : Self.digits(page), progress: grown, meta: Self.unitText(sitting))
                .padding(.horizontal, -Praxis.gutter)
                .padding(.top, 14 + (isUpperOver ? BoldPulse.overLine : 0))
            // Über die ganze Breite: neben den Körpern bräche der Satz in schmale Zeilen.
            if let next { nextLine(next).padding(.top, Self.nextGap) }
        }
    }

    /// Nur für automatische Bildschirmfotos (`-shotScroll end`): gleich ganz unten.
    private static var anchor: UnitPoint? {
        #if DEBUG
        if UserDefaults.standard.string(forKey: "shotScroll") == "end" { return .bottom }
        #endif
        return nil
    }

    /// Alles auf der Seite außer dem großen Strich und den zwei Spuren der Woche: Urteil, Zeile zur Messung, Überschrift und Zählzeile der Woche und Abstände.
    static let around: CGFloat = 245
    static let leastHero: CGFloat = 118
    static let leastWeek: CGFloat = 68
    /// In der Pause: alles außer dem großen Strich, mit dem Block „Zweite Messung in“.
    private static let waiting: CGFloat = 234
    /// Höhe des Bilds in der Pause: groß, wo Platz ist, sonst so klein, dass die Seite möglichst nicht rollt.
    private static func picture(_ page: CGFloat) -> CGFloat { min(max(page - waiting - 150, 140), 196) }

    /// Höhe des großen Strichs und der Woche: so viel, dass die Seite ohne Rollen passt. Der Strich von heute bekommt immer mehr.
    /// Wo Platz ist, bleibt ein Teil frei, damit Zahlen und Woche nicht aneinanderstoßen.
    static func heights(_ page: CGFloat) -> (hero: CGFloat, week: CGFloat) {
        let free = page - around
        let room = free - min(max((free - 230) / 2, 0), 32)
        let week = min(max(min(room * 0.47, room - leastHero), leastWeek), 150)
        return (min(max(room - week, leastHero), 200), week)
    }

    private func page(now: Date, due: Date?, urgent: ReadingValue?, isResting: Bool, next: String?, below: String?,
                      shapes: [BoldPulse.Item], size: CGSize) -> some View {
        let sitting = Insights.newestSitting(readings.map(\.value))
        let plan = Self.heights(size.height)
        // In der Pause steht statt der Woche nur, was jetzt zählt: ruhig sitzen bleiben.
        let paused = min(max(size.height - Self.waiting - Self.picture(size.height), Self.leastHero), 200)
        let look = shapes.isEmpty ? nil : boldHeights(shapes, size: size)
        let hero: CGFloat = urgent != nil ? 132 : (due == nil ? plan.hero : paused)
        return VStack(alignment: .leading, spacing: 0) {
            if let sitting, let look {
                bold(sitting, shapes: shapes, now: now, plan: look, page: size.height, next: below)
            } else if let sitting {
                result(sitting, now: now, height: hero, page: size.height, isResting: isResting)
            } else {
                if !isLarge { Spacer(minLength: 0) }
                start(size: size)
            }
            if sitting == nil {
                Spacer(minLength: 0)
            } else if let urgent {
                VeryHighNotice(value: "\(urgent.pressure), \(Self.when(urgent.date, now: now))",
                               onClose: { notes.close(readings.map(\.value), person: people.activeID) })
                    .padding(.top, isLarge ? 28 : 20)
            } else if let due {
                SecondReadingBlock(due: due, picture: Self.picture(size.height)).padding(.top, isLarge ? 36 : 24)
                Spacer(minLength: 0)
            } else {
                Spacer(minLength: isLarge ? 28 : 14)
                if let next { nextLine(next).padding(.bottom, 28) }
                week(now: now, height: look?.week ?? plan.week, look: look)
                if hidesInWeek(now: now, besides: isResting ? nil : sitting) { SingleHighNote().padding(.top, 6) }
                Spacer(minLength: 0)
            }
        }
        .padding(.horizontal, Praxis.gutter)
        // Neue Gestaltung: Der Platz steht über der Zeile zur nächsten Messung statt am Rand unten (`BoldPulse.around`).
        .padding(.bottom, look == nil || isLarge ? 16 : 8)
    }

    // MARK: Neueste Tageszeit

    /// Zuerst das Urteil für beide Werte, dann von wann sie sind, dann die zwei Zahlen groß neben ihrem Strich.
    @ViewBuilder
    private func result(_ sitting: Insights.Sitting, now: Date, height: CGFloat, page: CGFloat, isResting: Bool) -> some View {
        if isLarge { large(sitting, now: now, page: page, isResting: isResting) } else { normal(sitting, now: now, height: height, isResting: isResting) }
    }

    /// Urteil über das Mittel. Nicht nach einem sehr hohen Wert und nicht „Im Ziel“, wenn einer in dieser Tageszeit liegt:
    /// Mit den Messungen danach kann das Mittel im Ziel liegen, und „Im Ziel“
    /// über dem Hinweis wäre eine Entwarnung. Bei einem Ziel für die Praxis steht hier, warum es kein Urteil gibt.
    @ViewBuilder
    private func verdict(_ sitting: Insights.Sitting, base: CGFloat, isResting: Bool) -> some View {
        if isResting {
            EmptyView()
        } else if let target {
            if let isUnder = Insights.verdict(sitting, target: target) {
                GoalSentence(isUnder: isUnder, base: base).padding(.top, isLarge ? 0 : 6)
            } else {
                SingleHighNote().padding(.top, isLarge ? 0 : 6)
            }
        } else if people.active.practiceTarget != nil {
            PracticeReason(person: people.active).padding(.top, isLarge ? 0 : 6)
        }
    }

    private func normal(_ sitting: Insights.Sitting, now: Date, height: CGFloat, isResting: Bool) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            verdict(sitting, base: 28, isResting: isResting)
            caption(sitting, now: now).padding(.top, 4)
            MeasureFigure(mean: sitting.mean, part: sitting.part, target: target, height: height, progress: grown)
                .padding(.top, 22)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(Spoken.mean(sitting.mean, target: target, meta: Self.unitText(sitting)))
                .accessibilityIdentifier("today.value")
        }
    }

    /// Größte Schrift: dieselbe Reihenfolge, erst wann gemessen wurde, dann die Zahlen untereinander neben ihrem Strich mit beiden Grenzen, danach jede Angabe in ihrer Zeile.
    private func large(_ sitting: Insights.Sitting, now: Date, page: CGFloat, isResting: Bool) -> some View {
        let details = Self.details(sitting)
        let excess = target.map { Excess(sitting.mean, target: $0).lines } ?? []
        // Was über den Zahlen steht: Rand, Urteil und Tageszeit in je einer Zeile, mit ihren Abständen.
        let line = Praxis.lineHeight(Praxis.size(17)) + 10
        let judged = isResting || target == nil ? 0 : Praxis.lineHeight(Praxis.size(22, relativeTo: .title2, max: 53)) + 10
        return VStack(alignment: .leading, spacing: 10) {
            verdict(sitting, base: 22, isResting: isResting)
            when(sitting, now: now)
            LargeMeasure(mean: sitting.mean, part: sitting.part, target: target, progress: grown, room: page - 20 - line - judged)
                .accessibilityIdentifier("today.value")
            if !excess.isEmpty {
                // Steht schon im Satz, den VoiceOver zu den Zahlen sagt.
                Text(excess.joined(separator: "\n"))
                    .font(Praxis.text(15, .semibold, relativeTo: .footnote)).foregroundStyle(Praxis.over)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityHidden(true)
            }
            if !details.isEmpty {
                Text(details.joined(separator: "\n"))
                    .font(Praxis.text(15, relativeTo: .footnote)).foregroundStyle(Praxis.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.top, 16)
    }

    /// Eine Zeile unter dem Urteil: „Heute Morgen im Mittel, Puls 69“. Fehlt die zweite Messung oder ist der Wert von einem anderen Tag, steht
    /// es dabei. Aus wie vielen Messungen das Mittel ist, nennen das Tagesblatt und VoiceOver.
    private func caption(_ sitting: Insights.Sitting, now: Date) -> some View {
        let isToday = Calendar.current.isDate(sitting.date, inSameDayAs: now)
        let hasMean = sitting.mean.count > 1 && isToday && (sitting.part == .morning || sitting.part == .evening)
        let pulse = sitting.mean.pulse > 0 ? [T("today.pulse", sitting.mean.pulse)] : []
        let lead = hasMean ? T(sitting.part == .morning ? "today.avg.morning" : "today.avg.evening") : Self.when(sitting, now: now)
        let rest = (hasMean ? pulse : Self.details(sitting)).map { ", " + $0 }.joined()
        let size: CGFloat = isToday ? 17 : 15
        return (Text(lead).font(Praxis.text(size, .semibold)) + Text(rest).font(Praxis.text(size)))
            .foregroundStyle(Praxis.ink)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityLabel(([Self.when(sitting, now: now)] + Self.details(sitting)).joined(separator: ", "))
            .accessibilityIdentifier("today.caption")
    }

    /// Größte Schrift: „Morgens“ in einer eigenen Zeile über den Zahlen.
    private func when(_ sitting: Insights.Sitting, now: Date) -> some View {
        Text(Self.when(sitting, now: now)).font(Praxis.text(17, .semibold)).foregroundStyle(Praxis.ink)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityIdentifier("today.caption")
    }

    /// Aus wie vielen Messungen und welcher Puls.
    static func details(_ sitting: Insights.Sitting) -> [String] {
        [countText(sitting), sitting.mean.pulse > 0 ? T("today.pulse", sitting.mean.pulse) : ""].filter { !$0.isEmpty }
    }

    /// „Mittel aus 2 Messungen“ oder „1 von 2 Messungen“. Tagsüber und nachts gehört eine einzelne Messung zu keinem Paar.
    static func countText(_ sitting: Insights.Sitting) -> String {
        let count = sitting.mean.count
        if count > 1 { return TN("today.meanof", count) }
        return sitting.part == .morning || sitting.part == .evening ? T("count.readings.of", count, Insights.readingsPerSitting) : ""
    }

    /// „mmHg, Puls 69“
    static func unitText(_ sitting: Insights.Sitting) -> String {
        sitting.mean.pulse > 0 ? "mmHg, " + T("today.pulse", sitting.mean.pulse) : "mmHg"
    }

    /// Heute „Morgens“, sonst mit Datum. Sonst sähe eine alte Messung wie eine von heute aus.
    static func when(_ sitting: Insights.Sitting, now: Date, calendar: Calendar = TextLanguage.calendar) -> String {
        guard calendar.isDate(sitting.date, inSameDayAs: now) else {
            return "\(sitting.date.weekdayDay), \(sitting.part.title.lowercased(with: LanguageChoice.locale))"
        }
        return sitting.part.title
    }

    /// Heute „Heute 7:40“, sonst mit Datum. Für eine einzelne Messung.
    static func when(_ date: Date, now: Date, calendar: Calendar = TextLanguage.calendar) -> String {
        let time = date.shown(date: .omitted, time: .shortened)
        return calendar.isDate(date, inSameDayAs: now) ? "\(T("tab.today"))\u{00A0}\(time)" : "\(date.weekdayDay), \(time)"
    }

    /// Noch keine Messung: wie man richtig sitzt, und darunter der erste Schritt. Größte Schrift: erst der Text, dann das Bild.
    private func start(size: CGSize) -> some View {
        let wide = min(size.width - 2 * Praxis.gutter, 353)
        let fitting = max(size.height - Self.startText, 200) * PostureGuide.size.width / PostureGuide.size.height
        let picture = PostureGuide(width: isLarge ? wide : min(wide, fitting)).frame(maxWidth: .infinity)
        return VStack(alignment: .leading, spacing: 24) {
            if !isLarge { picture }
            firstStep
            if isLarge { picture }
        }
        .padding(.top, 12)
    }

    private var firstStep: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(T("today.empty.title")).font(Praxis.text(28, .semibold, relativeTo: .title2, max: 38)).foregroundStyle(Praxis.ink)
                .accessibilityAddTraits(.isHeader)
            Text(T("today.empty.message")).font(Praxis.text(17)).foregroundStyle(Praxis.mute)
            Button(action: onGuide) {
                HStack(spacing: 6) {
                    Text(T("guide.open")).multilineTextAlignment(.leading)
                    Chevron()
                }
            }
            .buttonStyle(QuietButtonStyle())
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    /// Text und Abstände unter dem Bild.
    private static let startText: CGFloat = 196

    // MARK: Die Woche

    /// Immer dieselbe Zeichnung: die laufende Messwoche ab ihrem ersten Tag, danach die letzten sieben Tage. Größte Schrift: eine Liste mit den Werten. Wer in den letzten sieben Tagen nur tagsüber oder nachts
    /// gemessen hat, sieht diese Messungen.
    @ViewBuilder
    private func week(now: Date, height: CGFloat, look: BoldPulse.Heights?) -> some View {
        let values = readings.map(\.value)
        let columns = Self.runningWeek(values, now: now) ?? Insights.weekColumns(values, now: now)
        if isLarge {
            largeWeek(columns, now: now)
        } else {
            sevenDays(columns, now: now, height: height, look: look)
        }
    }

    /// Zählt in dieser Woche eine Tageszeit nicht, obwohl ihr Punkt im Ziel steht? Was schon beim Urteil oben steht, nicht noch einmal.
    private func hidesInWeek(now: Date, besides sitting: Insights.Sitting?) -> Bool {
        let values = readings.map(\.value)
        let week = (Self.runningWeek(values, now: now) ?? Insights.weekColumns(values, now: now)).flatMap(\.readings)
        return Insights.hidesVeryHigh(week.filter { !(sitting?.readings.contains($0) ?? false) }, target: target)
    }

    private static func runningWeek(_ values: [ReadingValue], now: Date) -> [WeekColumn]? {
        guard let running = Insights.measuringWeek(values, now: now) else { return nil }
        let hasOnlyOther = Insights.weekCount(running) == 0 && !Insights.within(values, days: 7, now: now).isEmpty
        return hasOnlyOther ? nil : running
    }

    /// Oberer und unterer Wert je in ihrer Spur mit ihrer Grenze; was sie verfehlt, steht darüber und nennt seinen Wert. Darunter eine
    /// Zeile, die zählt und zugleich die zwei Farben erklärt.
    /// Rollt die neue Seite, steht die Zeile vor den Spuren und ist gleich zu sehen.
    private func sevenDays(_ columns: [WeekColumn], now: Date, height: CGFloat, look: BoldPulse.Heights?) -> some View {
        let mornings = columns.filter { Insights.average($0.readings, .morning) != nil }.count
        let evenings = columns.filter { Insights.average($0.readings, .evening) != nil }.count
        let measured = columns.flatMap(\.readings)
        let isLineFirst = look?.isScrolling ?? false
        return VStack(alignment: .leading, spacing: 0) {
            weekHead(columns).padding(.bottom, 4)
            if isLineFirst, !measured.isEmpty { WeekLine(readings: measured, target: target).padding(.bottom, 4) }
            WeekTracks(days: columns, height: height, target: target, showsValues: true, now: now,
                       zone: look == nil ? Praxis.zone : BoldSky.zone, isAiry: look != nil)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(T("week.spoken", mornings, evenings))
            if !isLineFirst, !measured.isEmpty { WeekLine(readings: measured, target: target).padding(.top, 6) }
        }
    }

    /// „Ihre Messwoche“ und rechts „24 von 28 Messungen“. In langen Sprachen werden beide etwas kleiner.
    @ViewBuilder
    private func weekHead(_ columns: [WeekColumn]) -> some View {
        let count = Insights.weekCount(columns)
        if count == 0 {
            weekTitle(T("week.title"))
        } else {
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                Text(T("week.measuring")).font(Praxis.text(17, .semibold)).foregroundStyle(Praxis.ink)
                    .accessibilityAddTraits(.isHeader)
                Spacer(minLength: 0)
                Text(T("count.readings.of", count, Insights.weekGoal)).font(Praxis.text(15, relativeTo: .footnote)).foregroundStyle(Praxis.mute)
            }
            .lineLimit(1).minimumScaleFactor(0.7)
        }
    }

    private func largeWeek(_ columns: [WeekColumn], now: Date) -> some View {
        let count = Insights.weekCount(columns)
        return VStack(alignment: .leading, spacing: 12) {
            weekTitle(T(count == 0 ? "week.title" : "week.measuring"))
            if count > 0 {
                Text(T("count.readings.of", count, Insights.weekGoal)).font(Praxis.text(17)).foregroundStyle(Praxis.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
            WeekSentences(readings: columns.flatMap(\.readings), target: target)
            WeekList(days: columns, target: target, now: now).padding(.top, 8)
        }
    }

    private func weekTitle(_ text: String) -> some View {
        Text(text).font(Praxis.text(17, .semibold)).foregroundStyle(Praxis.ink)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }

    // MARK: Was als Nächstes kommt

    /// Neue Gestaltung: Schrift der Zeile und ihr Abstand zu den Körpern.
    private static var nextSize: CGFloat { Praxis.size(20, relativeTo: .title3) }
    private static let nextGap: CGFloat = 16

    @ViewBuilder
    private func nextLine(_ text: String) -> some View {
        if isBold, !isLarge {
            // Eine Zeile, damit die Höhe der Seite stimmt. Lange Sprachen werden etwas kleiner.
            Text(text).font(.system(size: Self.nextSize, weight: .semibold)).foregroundStyle(Praxis.ink)
                .lineLimit(1).minimumScaleFactor(0.7)
                .accessibilityIdentifier("today.next")
        } else {
            Text(text).font(Praxis.text(17, .semibold)).foregroundStyle(Praxis.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier("today.next")
        }
    }

    /// „Nächste Messung heute, 19:30“. Die Uhrzeit ist die der eigenen Erinnerung und steht nur da, solange sie noch kommt. Wer nur an
    /// eine Tageszeit erinnert werden will, bekommt auch hier nur diese.
    static func next(_ readings: [ReadingValue], plan: ReminderPlan, now: Date, calendar: Calendar = TextLanguage.calendar) -> String {
        func isWanted(_ part: Daypart) -> Bool { !plan.isOn || plan.timeText(part) != nil }
        func isMissing(_ part: Daypart) -> Bool {
            !readings.contains { $0.daypart == part && calendar.isDate($0.date, inSameDayAs: now) }
        }
        if isWanted(.morning), calendar.component(.hour, from: now) < 12, isMissing(.morning) {
            if let time = plan.timeText(.morning), !plan.isPast(.morning, now: now, calendar: calendar) { return T("next.today", time) }
            return T("next.today.morning")
        }
        if isWanted(.evening), isMissing(.evening) {
            if let time = plan.timeText(.evening), !plan.isPast(.evening, now: now, calendar: calendar) { return T("next.today", time) }
            return T("next.today.evening")
        }
        let part: Daypart = isWanted(.morning) ? .morning : .evening
        if let time = plan.timeText(part) { return T("next.tomorrow", time) }
        return T("next.tomorrow.morning")
    }

    /// Solange die Pause läuft, ist der Knopf weiß: tippbar, falls schon gemessen wurde. Danach ist er der Hauptknopf.
    @ViewBuilder
    private func addButton(_ due: Date?) -> some View {
        if let due {
            TimelineView(.periodic(from: due.addingTimeInterval(-Insights.secondReadingPause), by: 1)) { timeline in
                Button(action: onAdd) { Text(isLarge ? T("entry.add.short") : T("entry.add.second")) }
                    .buttonStyle(ActionButtonStyle(isPrimary: AppClock.at(timeline.date) >= due, isShort: isLarge))
                    .accessibilityLabel(T("entry.add.second"))
                    .accessibilityIdentifier("today.add")
            }
        } else {
            Button(action: onAdd) { Text(isLarge ? T("entry.add.short") : T("entry.add")) }
                .buttonStyle(ActionButtonStyle(isShort: isLarge))
                .accessibilityLabel(T("entry.add"))
                .accessibilityIdentifier("today.add")
        }
    }
}

/// Pause vor der zweiten Messung: Der Zähler läuft ab der ersten, danach steht da, dass es jetzt geht. Daneben, wie man dabei sitzt.
struct SecondReadingBlock: View {
    let due: Date
    /// Höhe des Bilds.
    var picture: CGFloat = 140
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        TimelineView(.periodic(from: due.addingTimeInterval(-Insights.secondReadingPause), by: 1)) { timeline in
            block(Self.remaining(until: due, now: AppClock.at(timeline.date)))
        }
    }

    static func remaining(until due: Date, now: Date) -> Int { max(Int(due.timeIntervalSince(now).rounded(.up)), 0) }
    static func clock(_ seconds: Int) -> String { String(format: "%d:%02d", seconds / 60, seconds % 60) }

    private func block(_ remaining: Int) -> some View {
        VStack(alignment: .leading, spacing: 13) {
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                Text(remaining > 0 ? T("second.wait") : T("second.now"))
                    .font(Praxis.text(22, .semibold, relativeTo: .title2, max: 34)).foregroundStyle(Praxis.ink)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                if remaining > 0 {
                    Text(verbatim: Self.clock(remaining))
                        .font(.system(size: Praxis.size(34, relativeTo: .title, max: 48))).monospacedDigit()
                        .foregroundStyle(Praxis.ink)
                        .fixedSize()
                }
            }
            .accessibilityElement(children: .combine)
            GeometryReader { geo in
                let share = 1 - min(CGFloat(remaining) / CGFloat(Insights.secondReadingPause), 1)
                Capsule().fill(Praxis.line)
                    .overlay(alignment: .leading) { Capsule().fill(Praxis.dusk).frame(width: max(geo.size.width * share, 8)) }
            }
            .frame(height: 8)
            .accessibilityHidden(true)
            HStack(alignment: .center, spacing: 14) {
                Text(T("second.why")).font(Praxis.text(17)).foregroundStyle(Praxis.mute)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                // Größte Schrift: Der Text braucht die ganze Breite.
                if !dynamicTypeSize.isAccessibilitySize { PostureFigure(height: picture) }
            }
        }
        .onChange(of: remaining == 0) { _, isDone in
            guard isDone else { return }
            Haptics.tick()
            AccessibilityNotification.Announcement(T("second.now")).post()
        }
    }
}
