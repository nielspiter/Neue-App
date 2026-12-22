import WidgetKit
import SwiftUI
import AppIntents
import PhotoCoreShared

/// Widgets für Start- und Sperrbildschirm (Zeilen 186–187 des Abgleichs).
/// - „Dein Tag“ (einstellbar): Noch offen, Gegessen (mit Spanne), Eiweiß oder die Woche; klein, mittel und auf dem
///   Sperrbildschirm (rund, rechteckig, Zeile). Behält die alte Kennung, damit schon platzierte Widgets weiterlaufen.
/// - „Foto“: ein Tipp öffnet gleich die Kamera.
/// Liest nur die kleine Ablage der App-Gruppe; kein Netz, kein Foto, keine Health-Daten.
/// Schutzfall (Merker der App): nur, was gegessen ist; kein Ziel, keine Restzahl, kein „Ziel erreicht“.
/// Paket P7: „Dein Tag“ auch groß, mit Knöpfen „Nochmal“ und „+1 Glas“; dazu das Widget „Schnell eintragen“
/// (`Widget/WidgetIntents.swift`).
@main
struct GainPlateWidgetBundle: WidgetBundle {
    var body: some Widget {
        DayWidget()
        PhotoWidget()
        ActionsWidget()
        // GP-0132 (Nr. 94): Live-Aktivität „Noch offen heute“ (startet nur die App, nur nach eigener Wahl).
        KcalLiveActivity()
    }
}

// MARK: Einstellungen

/// Was das Widget zeigt.
enum DayWidgetFocus: String, AppEnum, CaseIterable {
    case remaining, eaten, protein, week

    static var typeDisplayRepresentation = TypeDisplayRepresentation(name: "widget.focus.type")
    static var caseDisplayRepresentations: [DayWidgetFocus: DisplayRepresentation] = [
        .remaining: DisplayRepresentation(title: "widget.focus.remaining"),
        .eaten: DisplayRepresentation(title: "widget.focus.eaten"),
        .protein: DisplayRepresentation(title: "widget.focus.protein"),
        .week: DisplayRepresentation(title: "widget.focus.week")
    ]
}

struct DayWidgetIntent: WidgetConfigurationIntent {
    static var title: LocalizedStringResource = "widget.config.title"
    static var description = IntentDescription("widget.config.description")

    @Parameter(title: "widget.config.focus", default: .remaining)
    var focus: DayWidgetFocus

    /// Mittleres Widget: Knopf „Foto“. Kleines Widget: Tipp öffnet die Kamera statt „Heute“.
    @Parameter(title: "widget.config.photo", default: true)
    var photoButton: Bool

    init() {}
}

// MARK: Daten

struct DayEntry: TimelineEntry {
    let date: Date
    /// `nil`: Die App wurde noch nicht eingerichtet (kein Ziel).
    let values: GainWidgetValues?
    let week: [GainWidgetDay]
    let calm: Bool
    let focus: DayWidgetFocus
    let photoButton: Bool
    /// Zahlenarm oder Schutzfall (Merker der App, V3): ohne Kalorien und Gewicht, nur „Eintragen“.
    var numberFree: Bool = false
    /// Sperrbildschirm mit Zahlen, nur nach Wahl (V4). Ab Werk ohne Zahlen.
    var lockNumbers: Bool = false
    /// Paket P7: Knöpfe „Nochmal“ und „+1 Glas“ (großes Widget).
    var buttons: WidgetButtonsInfo = .none

    /// Im Schutzfall wird „Noch offen“ zu „Gegessen“ (keine Restzahl).
    var shownFocus: DayWidgetFocus { calm && focus == .remaining ? .eaten : focus }

    /// Woche mit den heutigen Werten an der letzten Stelle (falls die Ablage der Woche älter ist als die des Tages).
    var weekWithToday: [GainWidgetDay] {
        guard let values, var last = week.last else { return week }
        last.kcal = values.eaten
        last.low = values.hasEstimates ? values.low : values.eaten
        last.high = values.hasEstimates ? values.high : values.eaten
        last.target = values.target
        last.logged = last.logged || values.eaten > 0
        return Array(week.dropLast()) + [last]
    }
}

struct DayProvider: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> DayEntry {
        DayEntry(date: .now, values: .sample, week: GainWidgetDay.sampleWeek, calm: false, focus: .remaining, photoButton: true,
                 buttons: .sample)
    }

    func snapshot(for configuration: DayWidgetIntent, in context: Context) async -> DayEntry {
        let entry = makeEntry(configuration, now: .now)
        guard context.isPreview, entry.values == nil else { return entry }
        return DayEntry(date: .now, values: .sample, week: GainWidgetDay.sampleWeek, calm: false,
                        focus: configuration.focus, photoButton: configuration.photoButton, buttons: .sample)
    }

    func timeline(for configuration: DayWidgetIntent, in context: Context) async -> Timeline<DayEntry> {
        let now = Date()
        let calendar = Calendar.current
        let entry = makeEntry(configuration, now: now)
        var entries = [entry]
        // Um Mitternacht beginnt ein neuer Tag: Ziel bleibt, Gegessenes steht wieder bei null, die Woche rückt nach.
        let midnight = calendar.startOfDay(for: calendar.date(byAdding: .day, value: 1, to: now) ?? now)
        if entry.values != nil { entries.append(makeEntry(configuration, now: midnight)) }
        return Timeline(entries: entries, policy: .after(midnight))
    }

    private func makeEntry(_ configuration: DayWidgetIntent, now: Date) -> DayEntry {
        let store = GainWidget.store
        // Paket P7: Knöpfe, die noch auf die App warten, zählen schon mit (die Zahl stimmt gleich nach dem Tipp).
        let pending: [WidgetAction] = WidgetActionStore.queue(WidgetActionStore.groupDefaults)
        let values: GainWidgetValues? = GainWidgetValues.read(from: store, now: now)
            .map { WidgetActionStore.valuesWithPending($0, pending: pending, now: now) }
        return DayEntry(date: now, values: values,
                        week: GainWidget.readWeek(from: store, now: now), calm: GainWidget.readCalm(from: store),
                        focus: configuration.focus, photoButton: configuration.photoButton,
                        numberFree: GainWidget.readNumberFree(from: store),
                        lockNumbers: GainWidget.readLockNumbers(from: store),
                        buttons: WidgetButtonsInfo.read(now: now))
    }
}

extension GainWidgetValues {
    static let sample = GainWidgetValues(target: 3100, eaten: 2100, low: 1800, high: 2400, hasEstimates: true,
                                         protein: 110, proteinTarget: 150, proteinLow: 85, proteinHigh: 135)
}

extension GainWidgetDay {
    static var sampleWeek: [GainWidgetDay] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)
        let kcal: [Double] = [2900, 3150, 2700, 3300, 3050, 2600, 2100]
        return kcal.enumerated().compactMap { index, value in
            guard let day = calendar.date(byAdding: .day, value: index - 6, to: today) else { return nil }
            return GainWidgetDay(day: day, kcal: value, low: value, high: value, target: 3100, logged: true)
        }
    }
}

// MARK: Widget „Dein Tag“

struct DayWidget: Widget {
    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: GainWidget.kind, intent: DayWidgetIntent.self, provider: DayProvider()) { entry in
            DayWidgetView(entry: entry)
                .containerBackground(for: .widget) { Color(.systemBackground) }
        }
        .configurationDisplayName(W("widget.name"))
        .description(W("widget.description"))
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge, .accessoryRectangular, .accessoryInline,
                            .accessoryCircular])
    }
}

struct DayWidgetView: View {
    @Environment(\.widgetFamily) private var family
    @Environment(\.isLuminanceReduced) private var luminanceReduced
    @Environment(\.showsWidgetContainerBackground) private var showsContainerBackground
    let entry: DayEntry

    /// GP-0370 (P9): Kobalt wie in der App (hell 2447D6, dunkel 8AA2FF), vorher Orange der alten Fassung.
    static let accent = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(red: 0x8A / 255, green: 0xA2 / 255, blue: 1, alpha: 1)
            : UIColor(red: 0x24 / 255, green: 0x47 / 255, blue: 0xD6 / 255, alpha: 1)
    })

    var body: some View {
        content
            .widgetURL(tapURL)
    }

    /// Mittleres Widget: Fläche öffnet „Heute“, der Knopf „Foto“ die Kamera. Kleines Widget: wie eingestellt.
    private var tapURL: URL {
        family == .systemSmall && entry.photoButton ? GainWidget.Link.scan : GainWidget.Link.today
    }

    private var isLockScreen: Bool {
        family == .accessoryInline || family == .accessoryCircular || family == .accessoryRectangular
    }

    /// StandBy/gedimmt: Zahlen wie auf dem Sperrbildschirm (GP-0162).
    private var standByLike: Bool {
        GainWidget.isStandByLike(luminanceReduced: luminanceReduced, showsContainerBackground: showsContainerBackground)
    }

    /// Schutzprüfung der App (F5): zahlenarm und Schutzfall überall ohne Zahlen; Sperrbildschirm nur nach Wahl.
    private var hidesNumbers: Bool {
        GainWidget.hidesNumbers(numberFree: entry.numberFree, lockNumbers: entry.lockNumbers, isLockScreen: isLockScreen,
                                standByLike: standByLike)
    }

    /// GP-0163: Mahlzeitname nur ohne StandBy, Schutzfall und zahlenarme Ansicht.
    private var hidesMealName: Bool {
        !GainWidget.showsMealName(standByLike: standByLike, numberFree: entry.numberFree)
    }

    /// GP-0163: Gläserzahl nur ohne Schutzfall und zahlenarme Ansicht.
    private var hidesGlassCount: Bool { !GainWidget.showsGlassCount(numberFree: entry.numberFree) }

    @ViewBuilder private var content: some View {
        if entry.values != nil && hidesNumbers {
            neutral
        } else if let values = entry.values {
            switch family {
            case .accessoryInline: Text(inlineText(values))
            case .accessoryCircular: circular(values)
            case .accessoryRectangular: rectangular(values)
            case .systemMedium: medium(values)
            case .systemLarge: large(values)
            default: small(values, focus: entry.shownFocus)
            }
        } else {
            switch family {
            case .accessoryInline: Text(W("widget.setup.short"))
            default:
                VStack(alignment: .leading, spacing: 4) {
                    Label("Kalorama", systemImage: "fork.knife").font(.caption.weight(.semibold))
                    Text(W("widget.setup")).font(.footnote)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }

    /// Ohne Zahlen: nur der Weg zum Eintragen (V3, Widget im Schutzfall und zahlenarm; Sperrbildschirm ab Werk).
    @ViewBuilder private var neutral: some View {
        switch family {
        case .accessoryInline:
            Text(W("prot4.widget.neutral.short"))
        case .accessoryCircular:
            ZStack {
                AccessoryWidgetBackground()
                Image(systemName: "fork.knife").font(.title3.weight(.semibold))
            }
            .accessibilityLabel(W("prot4.widget.neutral.short"))
        case .accessoryRectangular:
            VStack(alignment: .leading, spacing: 2) {
                Label("Kalorama", systemImage: "fork.knife").font(.caption.weight(.semibold))
                Text(W("prot4.widget.neutral")).font(.footnote)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        default:
            VStack(alignment: .leading, spacing: 4) {
                header
                Spacer(minLength: 0)
                Text(W("prot4.widget.neutral")).font(.headline)
                Spacer(minLength: 0)
                // Paket P7: auch ohne Zahlen eintragen (Knöpfe ohne Zahl zu Kalorien). Schutzfall und zahlenarm
                // (GP-0163): ohne Mahlzeitnamen und ohne Gläserzahl.
                if family == .systemLarge, !entry.buttons.isEmpty {
                    WidgetActionButtons(info: entry.buttons, vertical: true, hidesMealName: hidesMealName,
                                        hidesGlassCount: hidesGlassCount)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        }
    }

    // MARK: Zahlen

    private func number(_ value: Double) -> String {
        value.formatted(.number.precision(.fractionLength(0)))
    }

    /// „ca. 1.850“: eine Zahl mit „ca.“ statt einer Spanne (Entscheidung Niels 2.12.2026), gerundet wie in der App.
    private func approxKcal(_ value: Double) -> String {
        W("widget.ca", number(ApproxDisplay.kcal(value)))
    }

    /// Zahl mit „ca.“ nach der gemeinsamen Regel (`ApproxShown`, getestet in der App).
    private func shownText(_ shown: ApproxShown) -> String {
        shown.approx ? W("widget.ca", number(shown.value)) : number(shown.value)
    }

    /// „ca. 420“ bei Schätzungen, sonst „420“.
    private func remainingNumber(_ v: GainWidgetValues) -> String {
        shownText(v.remainingShown)
    }

    /// Gegessen: „ca. 2.100“ bei Schätzungen, sonst die gezählte Zahl.
    private func eatenText(_ v: GainWidgetValues) -> String {
        shownText(v.eatenShown)
    }

    private func eatenShort(_ v: GainWidgetValues) -> String {
        eatenText(v)
    }

    private func proteinEatenText(_ v: GainWidgetValues) -> String {
        shownText(v.proteinEatenShown)
    }

    private func inlineText(_ v: GainWidgetValues) -> String {
        switch entry.shownFocus {
        case .protein:
            if entry.calm { return W("widget.inline.protein.eaten", proteinEatenText(v)) }
            return v.proteinReached ? W("widget.protein.done") : proteinShortText(v)
        case .eaten, .week:
            return W("widget.inline.eaten", eatenText(v))
        case .remaining:
            return v.reached ? W("widget.reached") : W("widget.inline", remainingNumber(v))
        }
    }

    /// Eiweiß mit „ca.“, solange Schätzungen drin sind („Eiweiß: noch ca. 40 g“), sonst die feste Zahl.
    private func proteinSpanText(_ v: GainWidgetValues) -> String {
        if v.proteinReached { return W("widget.protein.done") }
        guard v.proteinEstimated else { return W("widget.protein", number(v.proteinRemaining)) }
        let open: Double = max(ApproxDisplay.protein(v.proteinRemaining), ApproxDisplay.proteinStep)
        return W("widget.protein.approx", number(open))
    }

    /// Kurz für die Sperrbildschirm-Zeile: „Eiweiß: noch ca. 40 g“ bei Schätzungen.
    private func proteinShortText(_ v: GainWidgetValues) -> String {
        proteinSpanText(v)
    }

    /// Zeile unter der großen Zahl: Eiweiß. Im Schutzfall nur, was gegessen ist.
    private func proteinFooter(_ v: GainWidgetValues) -> String? {
        if entry.calm { return v.protein > 0 ? W("widget.protein.eaten", proteinEatenText(v)) : nil }
        return v.proteinTarget > 0 ? proteinSpanText(v) : nil
    }

    // MARK: Startbildschirm

    private var header: some View {
        Label("Kalorama", systemImage: "fork.knife")
            .font(.caption.weight(.semibold))
            .foregroundStyle(Self.accent)
    }

    @ViewBuilder
    private func small(_ v: GainWidgetValues, focus: DayWidgetFocus) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            header
            Spacer(minLength: 0)
            switch focus {
            case .remaining: remainingBlock(v)
            case .eaten: eatenBlock(v)
            case .protein: proteinBlock(v)
            case .week: weekBlock(compact: true)
            }
            Spacer(minLength: 0)
            if focus != .protein, focus != .week, let footer = proteinFooter(v) {
                Text(footer).font(.caption2.weight(.medium)).lineLimit(2)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    }

    private func remainingBlock(_ v: GainWidgetValues) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            if v.reached {
                Image(systemName: "checkmark.seal.fill").font(.title).foregroundStyle(Self.accent)
                Text(W("widget.reached")).font(.headline)
            } else {
                Text(remainingNumber(v))
                    .font(.system(size: 34, weight: .bold, design: .rounded))
                    .minimumScaleFactor(0.6)
                    .lineLimit(1)
                Text(W("widget.kcalLeft")).font(.caption).foregroundStyle(.secondary)
                if v.hasEstimates {
                    Text(W("widget.estimates"))
                        .font(.caption2).foregroundStyle(.secondary)
                }
            }
        }
    }

    private func eatenBlock(_ v: GainWidgetValues) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(eatenText(v))
                .font(.system(size: 30, weight: .bold, design: .rounded))
                .minimumScaleFactor(0.5)
                .lineLimit(1)
            Text(W("widget.kcalEaten")).font(.caption).foregroundStyle(.secondary)
            if !entry.calm {
                Text(W("widget.ofTarget", number(v.target))).font(.caption2).foregroundStyle(.secondary)
            }
        }
    }

    private func proteinBlock(_ v: GainWidgetValues) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(proteinEatenText(v) + " g")
                .font(.system(size: 30, weight: .bold, design: .rounded))
                .minimumScaleFactor(0.5)
                .lineLimit(1)
            Text(W("widget.proteinEaten")).font(.caption).foregroundStyle(.secondary)
            if !entry.calm, v.proteinTarget > 0 {
                Text(proteinSpanText(v)).font(.caption2).foregroundStyle(.secondary).lineLimit(2)
            }
        }
    }

    /// Sieben Balken (gegessen je Tag), heute betont. Ohne Schutzfall eine feine Linie auf Höhe des Ziels.
    private func weekBlock(compact: Bool) -> some View {
        let days = entry.weekWithToday
        return VStack(alignment: .leading, spacing: 4) {
            WidgetWeekBars(days: days, showsTarget: !entry.calm, accent: Self.accent)
                .frame(height: compact ? 62 : 74)
            if let average = GainWidgetDay.average(days) {
                let estimated = days.contains(where: \.hasRange)
                Text(W("widget.week.average", estimated ? approxKcal(average) : number(average)))
                    .font(.caption2).foregroundStyle(.secondary).lineLimit(1)
            } else {
                Text(W("widget.week.empty")).font(.caption2).foregroundStyle(.secondary).lineLimit(2)
            }
        }
    }

    private func medium(_ v: GainWidgetValues) -> some View {
        HStack(alignment: .top, spacing: 16) {
            small(v, focus: entry.shownFocus)
            VStack(alignment: .leading, spacing: 6) {
                if entry.shownFocus == .week {
                    Spacer(minLength: 0)
                    if entry.calm { eatenBlock(v) } else { remainingBlock(v) }
                } else {
                    Text(W("widget.week.title")).font(.caption.weight(.semibold)).foregroundStyle(.secondary)
                    weekBlock(compact: false)
                }
                Spacer(minLength: 0)
                if entry.photoButton {
                    Link(destination: GainWidget.Link.scan) {
                        Label(W("widget.photo.button"), systemImage: "camera.fill")
                            .font(.caption.weight(.semibold))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(Capsule().fill(Self.accent.opacity(0.14)))
                            .foregroundStyle(Self.accent)
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        }
    }

    // MARK: Paket P7: großes Widget

    /// Groß: oben die Hauptzahl wie eingestellt und daneben Eiweiß (oder Gegessen), darunter die Woche, unten die
    /// Knöpfe „Nochmal“, „+1 Glas“ und „Foto“. Im Schutzfall wie überall ohne Ziel und ohne Restzahl.
    private func large(_ v: GainWidgetValues) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            header
            HStack(alignment: .top, spacing: 16) {
                largeMain(v)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Group {
                    if entry.shownFocus == .protein { eatenBlock(v) } else { proteinBlock(v) }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            Divider()
            Text(W("widget.week.title")).font(.caption.weight(.semibold)).foregroundStyle(.secondary)
            weekBlock(compact: false)
            Spacer(minLength: 0)
            HStack(spacing: 6) {
                if !entry.buttons.isEmpty {
                    WidgetActionButtons(info: entry.buttons, hidesMealName: hidesMealName, hidesGlassCount: hidesGlassCount)
                }
                Spacer(minLength: 0)
                if entry.photoButton {
                    Link(destination: GainWidget.Link.scan) {
                        Image(systemName: "camera.fill")
                            .font(.caption.weight(.semibold))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(Capsule().fill(Self.accent.opacity(0.14)))
                            .foregroundStyle(Self.accent)
                    }
                    .accessibilityLabel(W("widget.photo.button"))
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

    @ViewBuilder
    private func largeMain(_ v: GainWidgetValues) -> some View {
        switch entry.shownFocus {
        case .remaining: remainingBlock(v)
        case .eaten: eatenBlock(v)
        case .protein: proteinBlock(v)
        case .week:
            if entry.calm { eatenBlock(v) } else { remainingBlock(v) }
        }
    }

    // MARK: Sperrbildschirm

    private func rectangular(_ v: GainWidgetValues) -> some View {
        VStack(alignment: .leading, spacing: 1) {
            Label("Kalorama", systemImage: "fork.knife").font(.caption2.weight(.semibold))
            if entry.shownFocus == .week {
                WidgetWeekBars(days: entry.weekWithToday, showsTarget: !entry.calm, accent: .primary)
                    .frame(height: 30)
            } else {
                Text(inlineText(v)).font(.headline).lineLimit(1).minimumScaleFactor(0.7)
                if entry.shownFocus != .protein, !v.reached || entry.calm, let footer = proteinFooter(v) {
                    Text(footer).font(.caption2).lineLimit(1).minimumScaleFactor(0.8)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder
    private func circular(_ v: GainWidgetValues) -> some View {
        if entry.calm {
            // Schutzfall: kein Füllstand gegen ein Ziel, nur das Gegessene.
            ZStack {
                AccessoryWidgetBackground()
                VStack(spacing: 0) {
                    Image(systemName: "fork.knife").font(.caption2)
                    Text(entry.shownFocus == .protein ? number(v.protein) + "g" : eatenShort(v)).minimumScaleFactor(0.4).lineLimit(1)
                }
                .padding(4)
            }
        } else if entry.shownFocus == .protein {
            Gauge(value: min(v.protein / max(v.proteinTarget, 1), 1)) {
                Text("g")
            } currentValueLabel: {
                Text(v.proteinReached ? "✓" : number(v.proteinRemaining)).minimumScaleFactor(0.5)
            }
            .gaugeStyle(.accessoryCircularCapacity)
        } else {
            Gauge(value: min(v.eaten / max(v.target, 1), 1)) {
                Image(systemName: "fork.knife")
            } currentValueLabel: {
                Text(entry.shownFocus == .remaining ? (v.reached ? "✓" : remainingNumber(v)) : eatenShort(v))
                    .minimumScaleFactor(0.4)
                    .lineLimit(1)
            }
            .gaugeStyle(.accessoryCircularCapacity)
        }
    }
}

/// Wochenbalken: Höhe = gegessen, heller Teil = Spanne der Schätzung. Leere Tage als flacher Strich.
struct WidgetWeekBars: View {
    let days: [GainWidgetDay]
    let showsTarget: Bool
    let accent: Color

    var body: some View {
        GeometryReader { geo in
            let top = max(days.map { max($0.high, showsTarget ? $0.target : 0) }.max() ?? 0, 1) * 1.1
            let barWidth = max((geo.size.width - CGFloat(days.count - 1) * 4) / CGFloat(max(days.count, 1)), 2)
            ZStack(alignment: .bottomLeading) {
                if showsTarget, let target = days.last?.target, target > 0 {
                    Rectangle()
                        .fill(Color.secondary.opacity(0.5))
                        .frame(height: 1)
                        .offset(y: -geo.size.height * CGFloat(target / top))
                }
                HStack(alignment: .bottom, spacing: 4) {
                    ForEach(Array(days.enumerated()), id: \.offset) { index, day in
                        let isToday = index == days.count - 1
                        ZStack(alignment: .bottom) {
                            if day.hasRange {
                                RoundedRectangle(cornerRadius: 2)
                                    .fill((isToday ? accent : Color.secondary).opacity(0.25))
                                    .frame(height: max(geo.size.height * CGFloat(day.high / top), 2))
                            }
                            RoundedRectangle(cornerRadius: 2)
                                .fill(isToday ? accent : Color.secondary.opacity(0.6))
                                .frame(height: max(geo.size.height * CGFloat((day.hasRange ? day.low : day.kcal) / top), 2))
                        }
                        .frame(width: barWidth)
                    }
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(W("widget.week.a11y"))
    }
}

// MARK: Widget „Foto“

struct PhotoWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: GainWidget.photoKind, provider: PhotoProvider()) { _ in
            PhotoWidgetView()
                .containerBackground(for: .widget) { Color(.systemBackground) }
                .widgetURL(GainWidget.Link.scan)
        }
        .configurationDisplayName(W("widget.photo.name"))
        .description(W("widget.photo.description"))
        .supportedFamilies([.systemSmall, .accessoryCircular])
    }
}

struct PhotoEntry: TimelineEntry { let date: Date }

struct PhotoProvider: TimelineProvider {
    func placeholder(in context: Context) -> PhotoEntry { PhotoEntry(date: .now) }
    func getSnapshot(in context: Context, completion: @escaping (PhotoEntry) -> Void) { completion(PhotoEntry(date: .now)) }
    func getTimeline(in context: Context, completion: @escaping (Timeline<PhotoEntry>) -> Void) {
        completion(Timeline(entries: [PhotoEntry(date: .now)], policy: .never))
    }
}

struct PhotoWidgetView: View {
    @Environment(\.widgetFamily) private var family

    var body: some View {
        if family == .accessoryCircular {
            ZStack {
                AccessoryWidgetBackground()
                Image(systemName: "camera.fill").font(.title3)
            }
            .accessibilityLabel(W("widget.photo.button"))
        } else {
            VStack(alignment: .leading, spacing: 6) {
                Label("Kalorama", systemImage: "fork.knife")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(DayWidgetView.accent)
                Spacer(minLength: 0)
                Image(systemName: "camera.fill")
                    .font(.system(size: 30, weight: .semibold))
                    .foregroundStyle(DayWidgetView.accent)
                Text(W("widget.photo.button")).font(.headline)
                Text(W("widget.photo.hint")).font(.caption2).foregroundStyle(.secondary).lineLimit(2)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        }
    }
}

/// Übersetzte Texte des Widgets (eigene Datei Localizable.strings im Widget, DE und EN).
func W(_ key: String, _ args: CVarArg...) -> String {
    let format = NSLocalizedString(key, comment: "")
    return args.isEmpty ? format : String(format: format, arguments: args)
}
