import SwiftUI
import SwiftData
import PhotoCore

// Neue Gestaltung (`LookVariant.bold`) des Tagebuchs: eine Nacht groß im Tal. Das Wort in der Sonne ist die eigene Angabe vom Morgen, ihre
// Höhe folgt ihm. Darunter die letzten sieben Tage zum Wählen; die ganze Liste mit Monatskalender steht hinter „Alle Nächte“.

/// Maße der Seite. Höhen ohne die Statusleiste.
struct DiarySky: Equatable {
    let horizon: CGFloat
    let radius: CGFloat
    /// Mitte der Sonne über dem Horizont.
    let lift: CGFloat
    /// Höhe des Tals; darunter stehen die sieben Tage auf dem Grund.
    let hill: CGFloat
    let isShort: Bool

    /// Mitte der Sonne je Gefühl in Radien; ohne Angabe steht dort ein leerer Platz.
    private static let lifts: [CGFloat] = [0.55, -0.62, -0.3, 0.1, 0.55, 0.85]

    static func share(_ feeling: Int) -> CGFloat { lifts.indices.contains(feeling) ? lifts[feeling] : lifts[0] }

    /// `text` und `ground` = gemessene Höhen der Schrift über der Sonne und des Inhalts unter dem Tal. Reicht der Platz nicht, schrumpft erst
    /// die Sonne, dann rollt die Seite.
    static func make(size: CGSize, text: CGFloat, ground: CGFloat, feeling: Int, isBig: Bool) -> DiarySky {
        let isShort: Bool = size.height < 640
        let hill: CGFloat = isShort || isBig ? 58 : 92
        let gap: CGFloat = isShort || isBig ? 12 : 14
        let share: CGFloat = Self.share(feeling)
        // Der Horizont bleibt beim Wählen einer anderen Nacht stehen: Er rechnet immer mit der höchsten Sonne.
        let least: CGFloat = text + gap + 60 * (1 + Self.share(5))
        let horizon: CGFloat = max(min(size.height * (isShort ? 0.6 : 0.52), size.height - hill - ground), least)
        // Auf dem kleinen iPhone bekommt die Sonne den Platz, der unten sonst leer bliebe.
        let most: CGFloat = isShort ? 104 : min(128, size.width * 0.29)
        let radius: CGFloat = min(most, (horizon - text - gap) / (1 + share))
        return DiarySky(horizon: horizon, radius: radius, lift: radius * share, hill: hill, isShort: isShort)
    }

    /// Passt das Wort in den sichtbaren Teil der Sonne? Bei „Schlecht“ ist er zu flach, dann steht es darüber am Himmel.
    var holdsWord: Bool { lift + radius >= wordSize * 1.3 }
    var wordSize: CGFloat { min(isShort ? 34 : 46, radius * 0.42) }

    /// Mitte des Worts über dem Horizont.
    var wordLift: CGFloat {
        guard holdsWord else { return lift + radius + wordSize * 0.75 }
        return lift > radius * 0.5 ? lift + radius * 0.24 : (lift + radius) / 2
    }

    /// So breit ist die Sonne auf der Höhe des Worts.
    var wordWidth: CGFloat {
        let away: CGFloat = min(radius, abs(wordLift - lift) + wordSize * 0.4)
        return max(40, 2 * (radius * radius - away * away).squareRoot() - 12)
    }
}

/// Was auf der Seite steht (reine Rechnung).
enum DiaryDay {
    /// Die letzten sieben Tage, heute zuletzt.
    static func week(today: Date, calendar: Calendar) -> [Date] {
        let start = calendar.startOfDay(for: today)
        return (-6...0).compactMap { calendar.date(byAdding: .day, value: $0, to: start) }
    }

    /// Der gezeigte Tag: der angetippte, sonst der jüngste mit Eintrag.
    static func shown(_ chosen: Date?, days: [Date]) -> Date? {
        if let chosen, days.contains(chosen) { return chosen }
        return days.max()
    }

    /// „Donnerstag, 31. Dezember“, „Do., 31. Dezember“, „Do., 31. Dez.“: Gezeigt wird das erste, das neben den Knopf passt.
    static func titles(_ day: Date) -> [String] {
        let all: [String] = [
            day.local(.dateTime.weekday(.wide).day().month(.wide)),
            day.local(.dateTime.weekday(.abbreviated).day().month(.wide)),
            day.local(.dateTime.weekday(.abbreviated).day().month(.abbreviated))
        ]
        return all.reduce(into: []) { if !$0.contains($1) { $0.append($1) } }
    }

    /// „23:12 bis 7:01 im Bett, Sport am Abend“. Bei eigenen Notizen ohne „am Abend“: Niemand weiß, ob das stimmt.
    static func detail(_ night: Night) -> String {
        let facts = night.facts
        var parts: [String] = []
        if !night.isOpen, let wake = night.wakeTime {
            let from: String = night.bedtime.local(date: .omitted, time: .shortened, zone: facts.bedZone)
            let to: String = wake.local(date: .omitted, time: .shortened, zone: facts.wakeZone)
            parts.append(T("diary.sky.times", from, to))
        }
        let notes = night.notes
        if !notes.isEmpty {
            let names: String = notes.map(\.title).joined(separator: ", ")
            parts.append(notes.contains(where: \.isOwn) ? names : T("diary.sky.evening", names))
        }
        return parts.joined(separator: ", ")
    }
}

struct DiarySkyPage: View {
    /// Alle beendeten Einträge, die jüngsten zuerst; mindestens einer.
    let nights: [Night]
    /// Gerade eingetragen: Ihre Sonne geht einmal auf.
    let fresh: UUID?
    let onEdit: (MorningDraft) -> Void
    let onAll: () -> Void

    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// Tag des Aufstehens.
    @State private var chosen: Date?
    @State private var textHeight: CGFloat = 0
    @State private var groundHeight: CGFloat = 0
    @State private var isScrolled = false
    @State private var isRisen = false

    private var isBig: Bool { typeSize.isAccessibilitySize }

    private var calendar: Calendar {
        var calendar = AppSprache.calendar()
        calendar.locale = AppSprache.locale
        return calendar
    }

    var body: some View {
        let calendar = self.calendar
        let entries: [Date: Night] = DiaryCalendar.byDay(nights, calendar: calendar)
        let day: Date? = DiaryDay.shown(chosen, days: Array(entries.keys))
        // Nur Schläfchen: Dann steht das jüngste da.
        let night: Night? = day.flatMap { entries[$0] } ?? nights.first
        GeometryReader { proxy in
            if let night { page(proxy, night: night, day: day, entries: entries, calendar: calendar) }
        }
        .onAppear {
            withAnimation(reduceMotion ? nil : .easeOut(duration: 0.9)) { isRisen = true }
        }
    }

    private func page(_ proxy: GeometryProxy, night: Night, day: Date?, entries: [Date: Night], calendar: Calendar) -> some View {
        let size = proxy.size, top = proxy.safeAreaInsets.top
        let feeling: Int = Feeling.range.contains(night.feeling) ? night.feeling : 0
        // Vor der ersten Messung übliche Werte, damit nichts springt.
        let plan = DiarySky.make(size: size, text: textHeight > 0 ? textHeight : 150, ground: groundHeight > 0 ? groundHeight : 240,
                                 feeling: feeling, isBig: isBig)
        return ScrollView {
            VStack(spacing: 0) {
                words(night, day: day, isShort: plan.isShort)
                    .readsHeight($textHeight)
                    .frame(height: plan.horizon, alignment: .top)
                    .overlay { sunWord(night, feeling: feeling, plan: plan) }
                ground(shownDay: day, entries: entries, calendar: calendar, isShort: plan.isShort)
                    .readsHeight($groundHeight)
                    .padding(.top, plan.hill)
            }
            .skyPicture(top: top) { picture(plan, feeling: feeling, isDown: night.id == fresh && !isRisen, width: size.width, top: top) }
            .tracksScroll($isScrolled)
        }
        .coordinateSpace(name: SkyPage.space)
        .softBottom()
        .shotScroll()
        .scrollBounceBehavior(.basedOnSize)
        .modifier(SkyPage(isScrolled: isScrolled))
    }

    private func picture(_ plan: DiarySky, feeling: Int, isDown: Bool, width: CGFloat, top: CGFloat) -> some View {
        let horizon: CGFloat = top + plan.horizon
        let start: CGFloat = plan.hill * 0.28
        let lift: CGFloat = isDown ? -plan.radius * 1.3 : plan.lift
        return DawnPicture(width: width, horizon: horizon, fadeStart: start, fadeLength: plan.hill - start) {
            if feeling > 0 {
                DawnSun(center: CGPoint(x: width / 2, y: horizon - lift), radius: plan.radius)
            } else {
                DashedSun(radius: plan.radius, ink: Palette.skyIdle).position(x: width / 2, y: horizon - lift)
            }
        }
    }

    // MARK: Über der Sonne

    private func words(_ night: Night, day: Date?, isShort: Bool) -> some View {
        let titles: [String] = DiaryDay.titles(day ?? night.facts.wakeDay(calendar))
        let title: String = titles[0]
        let detail: String = DiaryDay.detail(night)
        // Ein Schläfchen kommt hier nur vor, wenn sonst nichts im Tagebuch steht.
        let isNap: Bool = day == nil
        return VStack(alignment: .leading, spacing: 0) {
            ViewThatFits(in: .horizontal) {
                // Neben „Ändern“ bleibt das Datum einzeilig: erst der Wochentag kürzer, dann auch der Monat.
                ForEach(titles, id: \.self) { text in
                    HStack(spacing: 12) {
                        heading(text, isShort: isShort).lineLimit(1).fixedSize().accessibilityLabel(title)
                        Spacer(minLength: 0)
                        change(night)
                    }
                }
                HStack(alignment: .top, spacing: 12) {
                    heading(title, isShort: isShort).fixedSize(horizontal: false, vertical: true).padding(.top, 9)
                    Spacer(minLength: 0)
                    change(night)
                }
            }
            if isNap { Text(T("kind.nap")).font(Typo.title(17)) }
            if night.isOpen {
                Text(night.bedtimeIsOpen ? T("diary.bed.missing") : T("diary.wake.missing")).font(Typo.title(28))
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 8)
            } else if let inBed = night.inBed {
                BigClock(text: SleepMath.durationText(inBed), size: isShort ? 54 : 76)
                    .padding(.top, isShort ? 6 : 12)
            }
            if !detail.isEmpty {
                Text(detail).font(Typo.scaled(isShort ? 16 : 17, weight: .regular)).monospacedDigit()
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, isShort ? 6 : 12)
            }
        }
        .foregroundStyle(Palette.ink)
        .multilineTextAlignment(.leading)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, Metrics.side)
        .padding(.top, isShort ? 6 : 4)
    }

    private func heading(_ title: String, isShort: Bool) -> some View {
        Text(title).font(Typo.scaled(isShort ? 18 : 20, weight: .semibold, limit: 34)).accessibilityAddTraits(.isHeader)
    }

    private func change(_ night: Night) -> some View {
        Button { onEdit(MorningDraft(night: night)) } label: { PillLabel(text: T("morning.times.hint"), fill: Palette.skyButton).fixedSize() }
            .buttonStyle(.plain)
    }

    /// Nur die eigene Angabe. Fehlt sie, fragt hier ein Knopf danach; die App vergibt nie selbst ein Wort.
    private func sunWord(_ night: Night, feeling: Int, plan: DiarySky) -> some View {
        GeometryReader { proxy in
            let center = CGPoint(x: proxy.size.width / 2, y: plan.horizon - (feeling > 0 ? plan.wordLift : plan.lift))
            if feeling > 0 {
                Text(Feeling.title(feeling))
                    .font(.system(size: plan.wordSize, weight: .semibold))
                    .tracking(-plan.wordSize * 0.02)
                    .foregroundStyle(plan.holdsWord ? Palette.onAccent : Palette.ink)
                    .lineLimit(1).minimumScaleFactor(0.4)
                    .frame(width: plan.holdsWord ? plan.wordWidth : proxy.size.width - 2 * Metrics.side)
                    .position(center)
                    .opacity(night.id == fresh && !isRisen ? 0 : 1)
            } else {
                Button { onEdit(MorningDraft(night: night)) } label: {
                    Text(T("morning.feeling")).font(Typo.scaled(16, weight: .semibold, limit: 26)).foregroundStyle(Palette.ink)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal, 18).padding(.vertical, 8)
                        .frame(minHeight: 44)
                        .background(Palette.skyButton, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .frame(maxWidth: proxy.size.width - 2 * Metrics.side)
                .position(center)
            }
        }
    }

    // MARK: Unter dem Tal

    private func ground(shownDay: Date?, entries: [Date: Night], calendar: Calendar, isShort: Bool) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            // Bei sehr großer Schrift genügt die Liste, sie zeigt dieselben Nächte.
            if !isBig {
                // Jede Minute geprüft: Nach Mitternacht rückt die Woche weiter.
                TimelineView(.everyMinute) { timeline in
                    week(DiaryDay.week(today: timeline.date, calendar: calendar), shownDay: shownDay, entries: entries, isShort: isShort)
                }
                .padding(.top, isShort ? 4 : 6)
                // Was die Höhe bedeutet, steht immer an der Woche: Ohne den Satz bliebe sie ein Rätsel.
                Text(T("diary.legend")).font(Typo.scaled(14, weight: .regular)).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 8)
            }
            ways(count: entries.count, isShort: isShort).padding(.top, isShort ? 4 : 7)
        }
        .padding(.horizontal, Metrics.side)
        .padding(.bottom, Metrics.softEdge(isBig: isBig))
    }

    /// Kleines iPhone: beide Wege nebeneinander, wenn die Wörter passen.
    @ViewBuilder private func ways(count: Int, isShort: Bool) -> some View {
        if isShort, !isBig {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 16) {
                    Button(action: onAll) { WayLabel(text: T("diary.all")).fixedSize() }
                    Spacer(minLength: 0)
                    Button(action: add) { WayLabel(text: T("diary.add.text")).fixedSize() }.accessibilityLabel(T("diary.add"))
                }
                rows(count: count)
            }
            .buttonStyle(.plain)
        } else {
            rows(count: count).buttonStyle(.plain)
        }
    }

    private func rows(count: Int) -> some View {
        VStack(spacing: 0) {
            Button(action: onAll) { ListRow(T("diary.all"), count > 0 ? Double(count).whole : nil, height: 46) }
            Button(action: add) { ListRow(T("diary.add"), height: 46) }
        }
    }

    private func add() { onEdit(.missed(existing: nights.mainDays())) }

    // MARK: Sieben Tage

    private func week(_ days: [Date], shownDay: Date?, entries: [Date: Night], isShort: Bool) -> some View {
        HStack(spacing: 0) {
            ForEach(days, id: \.self) { day in
                cell(day, night: entries[day], isShown: day == shownDay, isToday: day == days.last, radius: isShort ? 17 : 19)
            }
        }
    }

    private func cell(_ day: Date, night: Night?, isShown: Bool, isToday: Bool, radius: CGFloat) -> some View {
        Button { pick(day, night: night) } label: {
            VStack(spacing: 0) {
                sun(night, radius: radius).frame(height: radius * 2.35, alignment: .bottom)
                Rectangle().fill(Palette.skyline).frame(height: 2)
                VStack(spacing: 0) {
                    Text(day.local(.dateTime.weekday(.abbreviated))).font(Typo.scaled(13, weight: .regular, limit: 16))
                        .foregroundStyle(isShown ? Palette.onPick : Palette.muted)
                    Text(day.local(.dateTime.day(.defaultDigits))).font(Typo.scaled(16, weight: isShown || isToday ? .semibold : .medium, limit: 19))
                        .monospacedDigit()
                        .foregroundStyle(isShown ? Palette.onPick : Palette.ink)
                }
                .lineLimit(1).minimumScaleFactor(0.6)
                .padding(.horizontal, 3)
                .frame(maxWidth: 46, minHeight: 44)
                .background(isShown ? Palette.pick : .clear, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                .padding(.top, 8)
            }
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(day.local(.dateTime.weekday(.wide).day().month(.wide)))
        .accessibilityValue(night.map { Feeling.title($0.feeling) } ?? T("diary.day.missing"))
        .accessibilityAddTraits(isShown ? [.isButton, .isSelected] : .isButton)
        .accessibilityAction { pick(day, night: night) }
    }

    /// Fehlt die Nacht: gestrichelter Kreis. Eingetragen, aber ohne Angabe zum Morgen: glatter Kreis.
    @ViewBuilder private func sun(_ night: Night?, radius: CGFloat) -> some View {
        let empty: CGFloat = radius * 2 - 6
        if let night, Feeling.range.contains(night.feeling) {
            SunMark(night.feeling, radius: radius, horizon: nil, width: radius * 2)
        } else {
            Circle().strokeBorder(Palette.horizon, style: StrokeStyle(lineWidth: 1.6, dash: night == nil ? [4, 3] : []))
                .frame(width: empty, height: empty)
                .padding(.bottom, 7)
        }
    }

    /// Eine Nacht zeigt sich oben, ein leerer Tag lässt sich nachtragen.
    private func pick(_ day: Date, night: Night?) {
        guard night != nil else { onEdit(.missed(on: day)); return }
        Haptics.tick()
        withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.3)) { chosen = day }
    }
}
