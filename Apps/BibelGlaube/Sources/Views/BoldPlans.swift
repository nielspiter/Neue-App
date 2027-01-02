import SwiftUI
import SwiftData
import PhotoCore

// „Pläne“ in der neuen Gestaltung (`LookVariant.bold`): die Zahlen zum Plan, die Tagesleiste
// mit der Erklärung der Farben unter dem Buch und die Seite „Abgeschlossen“.

/// Was das Buch und die Zeile darunter zeigen. Reine Rechnung, getestet.
struct PlanFacts: Equatable {
    /// Der nächste offene Tag (0-basiert); bei einem fertigen Plan der letzte.
    let day: Int
    let done: Int
    /// Offene Tage außer dem blauen.
    let ahead: Int
    /// Wort am blauen Blatt: „Heute“, „Morgen“ oder „Tag 6“; `nil` = kein blaues Blatt.
    let nowTitle: String?
    /// Letzter Tag des Plans.
    let end: Date

    init(_ progress: PlanProgress, now: Date, calendar: Calendar = TextLanguage.calendar) {
        let isDue = progress.isDue(now: now, calendar: calendar)
        day = progress.currentDay ?? max(0, progress.length - 1)
        done = progress.doneCount
        ahead = PlanStand.toCome(length: progress.length, done: progress.doneCount)
        nowTitle = isDue ? T("tab.today") : PlanRow.rows(progress, now: now, calendar: calendar).last?.title
        let start = calendar.startOfDay(for: progress.startDate)
        end = calendar.date(byAdding: .day, value: max(0, progress.length - 1), to: start) ?? start
    }

    /// Ein fertiger Plan: alles golden.
    init(finished length: Int) {
        day = max(0, length - 1)
        done = length
        ahead = 0
        nowTitle = nil
        end = .distantPast
    }
}

/// Maße des Buchs auf „Pläne“: Die Bilder haben oben und unten leeren Rand; er wird abgezogen, damit das Buch nah am Kopf und an der Zeile
/// darunter steht. Reine Rechnung, getestet.
enum PlanBookRoom {
    /// Sichtbarer Abstand über und unter dem Buch.
    static let gap: CGFloat = 14

    /// Breite des Bilds; `isShort`: Pläne bis sieben Tage mit dem Buch von „Heute“.
    static func width(page: CGFloat, isLow: Bool, isShort: Bool) -> CGFloat {
        let most: CGFloat = isShort ? (isLow ? 250 : 340) : (isLow ? 320 : 420)
        return min(page, most)
    }

    /// Leerer Rand im Bild als Anteil seiner Breite.
    static func blank(isShort: Bool) -> (top: CGFloat, bottom: CGFloat) {
        isShort ? (top: 0.119, bottom: 0.071) : (top: 0.062, bottom: 0.053)
    }
}

/// Die Tage in der Leiste unter dem Buch: höchstens sieben. Vor dem Tag, der dran ist, stehen bis zu vier frühere, damit Gelesenes immer
/// mit im Bild ist. Reine Rechnung, getestet.
enum PlanStripDays {
    static let most = 7
    static let before = 4

    static func shown(length: Int, day: Int) -> Range<Int> {
        guard length > 0 else { return 0..<0 }
        let first = min(max(0, day - before), max(0, length - most))
        return first..<min(length, first + most)
    }

    /// Was die Leiste wirklich zeichnet. Ist der Plan länger als die Leiste, sieht man das: „… 8 9 10 11 12 13 … 30“.
    struct Window: Equatable {
        let days: Range<Int>
        /// Vor dem ersten Blatt liegen weitere Tage.
        let hasEarlier: Bool
        /// Der letzte Tag des Plans, wenn zwischen ihm und den Blättern davor Tage fehlen.
        let last: Int?
    }

    static func window(length: Int, day: Int) -> Window {
        let all = shown(length: length, day: day)
        guard all.upperBound < length else { return Window(days: all, hasEarlier: all.lowerBound > 0, last: nil) }
        return Window(days: all.lowerBound..<(all.upperBound - 1), hasEarlier: all.lowerBound > 0, last: length - 1)
    }
}

/// Schmale Tagesleiste direkt unter dem Buch, in den Farben seiner Blätter. Tipp öffnet den Tag; die Wochentage stehen unter „Alle Tage“.
struct PlanStrip: View {
    let plan: ReadingPlan
    let progress: PlanProgress
    let onDay: (Int) -> Void

    var body: some View {
        let window = PlanStripDays.window(length: plan.length, day: progress.currentDay ?? max(0, plan.length - 1))
        HStack(spacing: 6) {
            if window.hasEarlier { gap }
            ForEach(plan.days[window.days], id: \.index) { cell($0) }
            if let last = window.last, let day = plan.days[safe: last] {
                gap
                cell(day)
            }
        }
    }

    /// Hier fehlen Tage: Die Leiste ist nur ein Ausschnitt des Plans.
    private var gap: some View {
        Text(verbatim: "…").font(.system(size: 17, weight: .semibold)).foregroundStyle(Palette.muted)
            .fixedSize()
            .accessibilityHidden(true)
    }

    private func cell(_ day: PlanDay) -> some View {
        let isDone = progress.completed.contains(day.index)
        let isCurrent = day.index == progress.currentDay
        return Button { onDay(day.index) } label: {
            LeafCell(text: "\(day.index + 1)", isDone: isDone, isCurrent: isCurrent, height: 34, size: 15)
                .overlay {
                    if !isDone && !isCurrent { PlanKey.edge(5) }
                }
                // Schmal zu sehen, aber 44 Punkt hoch zu treffen.
                .padding(.vertical, 5)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(T("plan.day", day.index + 1)), \(day.label)")
        .accessibilityValue(isDone ? T("week.read") : T("plan.open"))
        .accessibilityAddTraits(isCurrent ? .isSelected : [])
    }
}

/// Ein Eintrag der Farberklärung: Farbe und Wort.
struct PlanKeyItem: Equatable, Hashable {
    enum Tone: Hashable { case read, now, open }
    let tone: Tone
    let text: String

    /// Nur Farben, die gerade vorkommen: „Gelesen“, „Heute“ (oder „Morgen“, „Tag 7“), „Offen“.
    static func items(_ facts: PlanFacts) -> [PlanKeyItem] {
        var made: [PlanKeyItem] = []
        if facts.done > 0 { made.append(PlanKeyItem(tone: .read, text: capital(T("week.read")))) }
        if let now = facts.nowTitle { made.append(PlanKeyItem(tone: .now, text: now)) }
        if facts.ahead > 0 { made.append(PlanKeyItem(tone: .open, text: capital(T("plan.open")))) }
        return made
    }

    private static func capital(_ text: String) -> String {
        String(text.prefix(1)).uppercased(with: AppLang.locale) + String(text.dropFirst())
    }
}

/// Erklärt die Farben der Blätter in einer Zeile; reicht die Breite nicht, stehen die Einträge untereinander.
struct PlanKey: View {
    let items: [PlanKeyItem]
    @ScaledMetric(relativeTo: .footnote) private var side: CGFloat = 12

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 18) {
                ForEach(items, id: \.self) { entry($0).fixedSize() }
            }
            VStack(alignment: .leading, spacing: 4) {
                ForEach(items, id: \.self) { entry($0) }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func entry(_ item: PlanKeyItem) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 6) {
            swatch(item.tone)
                .frame(width: side, height: side)
                .accessibilityHidden(true)
            Text(item.text)
                .font(.footnote)
                .foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    @ViewBuilder
    private func swatch(_ tone: PlanKeyItem.Tone) -> some View {
        let shape = RoundedRectangle(cornerRadius: 3, style: .continuous)
        switch tone {
        case .read: shape.fill(Palette.gold)
        case .now: shape.fill(Palette.accent)
        case .open: shape.fill(Palette.leaf).overlay { Self.edge(3) }
        }
    }

    /// Feiner Rand offener Blätter: Auf dem hellen Himmel wären sie sonst kaum zu sehen.
    static func edge(_ radius: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: radius, style: .continuous).strokeBorder(Palette.ring.opacity(0.5), lineWidth: 1)
    }
}

/// „Abgeschlossen“: alle fertigen Pläne, der neueste zuerst. Tippen öffnet den Durchgang: ansehen, letzten Tag zurücknehmen oder noch
/// einmal beginnen.
struct FinishedPlansPage: View {
    let plans: [PlanEnrollment]
    let onOpen: (String) -> Void

    var body: some View {
        let sorted = plans.sorted { ($0.finishedAt ?? .distantPast) > ($1.finishedAt ?? .distantPast) }
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 0) {
                ForEach(sorted) { e in
                    Button { onOpen(e.planID) } label: {
                        LineRow(title: e.plan?.title ?? e.planID,
                                detail: e.finishedAt?.text(Date.FormatStyle(date: .abbreviated, time: .omitted)))
                    }
                    .buttonStyle(.plain)
                    .hairlineBelow()
                }
            }
            .scrollEdges()
            .padding(.horizontal, 24)
            .padding(.bottom, 28)
        }
        .subPage(T("plans.finished"))
    }
}
