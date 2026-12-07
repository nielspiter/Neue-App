import WidgetKit
import SwiftUI
import AppIntents
import PhotoCoreShared

// Paket P7 (Restliste Nr. 40): Knöpfe im Widget über App Intents (iOS 17): „Nochmal“ (letzte Mahlzeit noch einmal)
// und „+1 Glas“ (nur wenn Wasser in der App eingeschaltet ist, nie im Schutzfall). Schutzfall und zahlenarm (GP-0163):
// kein Mahlzeitname, keine Gläserzahl, in allen Widgets mit Knöpfen. Ein Knopf läuft im Widget, ohne die
// App zu öffnen: Er legt nur einen Auftrag in der App-Gruppe ab (`WidgetActionStore`). Die App übernimmt ihn beim
// nächsten Öffnen ins Tagebuch; bis dahin zählt das Widget ihn schon mit. Kein Netz, keine Zahl im Knopf.

/// „Nochmal“: die zuletzt eingetragene Mahlzeit noch einmal, mit der Uhrzeit des Tipps.
struct RepeatLastMealIntent: AppIntent {
    static var title: LocalizedStringResource = "p7.intent.repeat.title"
    static var description = IntentDescription("p7.intent.repeat.description")
    /// Nur für den Knopf im Widget, nicht als eigener Kurzbefehl.
    static var isDiscoverable: Bool = false

    @Parameter(title: "p7.intent.repeat.meal")
    var mealID: String

    init() {}

    init(mealID: String) {
        self.mealID = mealID
    }

    func perform() async throws -> some IntentResult {
        WidgetActionStore.enqueueRepeat(mealID: mealID, defaults: WidgetActionStore.groupDefaults)
        WidgetCenter.shared.reloadAllTimelines()
        return .result()
    }
}

/// „+1 Glas“ Wasser. Ohne Ziel, ohne Aufforderung.
struct AddWaterGlassIntent: AppIntent {
    static var title: LocalizedStringResource = "p7.intent.water.title"
    static var description = IntentDescription("p7.intent.water.description")
    static var isDiscoverable: Bool = false

    init() {}

    func perform() async throws -> some IntentResult {
        WidgetActionStore.enqueueWater(defaults: WidgetActionStore.groupDefaults)
        WidgetCenter.shared.reloadAllTimelines()
        return .result()
    }
}

// MARK: Was die Knöpfe zeigen

/// Stand der Knöpfe, gelesen aus der App-Gruppe.
struct WidgetButtonsInfo: Equatable {
    var lastMeal: WidgetLastMeal?
    var waterOn: Bool
    var glasses: Int
    /// „Nochmal“ gerade getippt: kurz „Vorgemerkt“ statt des Namens.
    var repeatDone: Bool

    static let none = WidgetButtonsInfo(lastMeal: nil, waterOn: false, glasses: 0, repeatDone: false)

    static let sample = WidgetButtonsInfo(
        lastMeal: WidgetLastMeal(id: "sample", name: W("p7.widget.sampleMeal"), kcal: 650, low: 550, high: 750, protein: 40,
                                 proteinLow: 32, proteinHigh: 48, estimated: true),
        waterOn: true, glasses: 3, repeatDone: false)

    var isEmpty: Bool { lastMeal == nil && !waterOn }

    static func read(now: Date = Date()) -> WidgetButtonsInfo {
        let defaults: UserDefaults? = WidgetActionStore.groupDefaults
        let pending: [WidgetAction] = WidgetActionStore.queue(defaults)
        let waterOn: Bool = WidgetActionStore.waterOn(defaults)
        let stored: Int = WidgetActionStore.storedGlasses(defaults, now: now)
        return WidgetButtonsInfo(lastMeal: WidgetActionStore.lastMeal(defaults), waterOn: waterOn,
                                 glasses: waterOn ? WidgetActionStore.shownGlasses(stored: stored, pending: pending, now: now) : 0,
                                 repeatDone: WidgetActionStore.recentRepeat(pending, now: now))
    }
}

/// Die Knöpfe „Nochmal“ und „+1 Glas“, neben- oder untereinander.
struct WidgetActionButtons: View {
    let info: WidgetButtonsInfo
    var vertical: Bool = false
    /// StandBy/gedimmt (GP-0162), Schutzfall und zahlenarm (GP-0163): „Nochmal“ ohne Mahlzeitnamen.
    var hidesMealName: Bool = false
    /// Schutzfall und zahlenarm (GP-0163): „+1 Glas“ ohne Gläserzahl.
    var hidesGlassCount: Bool = false

    var body: some View {
        let layout = vertical ? AnyLayout(VStackLayout(alignment: .leading, spacing: 6)) : AnyLayout(HStackLayout(spacing: 6))
        layout {
            if let meal = info.lastMeal {
                // Ohne Namen in der Ablage (Schutzfall, GP-0163) nie „Nochmal: “ mit leerem Namen.
                let hideName: Bool = hidesMealName || meal.name.isEmpty
                Button(intent: RepeatLastMealIntent(mealID: meal.id)) {
                    chip(info.repeatDone ? W("p7.widget.repeat.done") : (hideName ? W("p7.widget.repeat.hidden") : W("p7.widget.repeat", meal.name)),
                         symbol: info.repeatDone ? "checkmark" : "arrow.counterclockwise")
                }
                .buttonStyle(.plain)
                .accessibilityLabel(hideName ? W("p7.widget.repeat.hidden.a11y") : W("p7.widget.repeat.a11y", meal.name))
            }
            if info.waterOn {
                Button(intent: AddWaterGlassIntent()) {
                    chip(hidesGlassCount ? W("p7.widget.water.plain") : W("p7.widget.water", info.glasses), symbol: "drop.fill")
                }
                .buttonStyle(.plain)
                .accessibilityLabel(hidesGlassCount ? W("p7.widget.water.plain.a11y") : W("p7.widget.water.a11y", info.glasses))
            }
        }
    }

    private func chip(_ text: String, symbol: String) -> some View {
        Label(text, systemImage: symbol)
            .font(.caption.weight(.semibold))
            .lineLimit(1)
            .minimumScaleFactor(0.8)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .frame(maxWidth: vertical ? .infinity : nil, alignment: .leading)
            .background(Capsule().fill(DayWidgetView.accent.opacity(0.14)))
            .foregroundStyle(DayWidgetView.accent)
    }
}

// MARK: Widget „Schnell eintragen“

/// Eigenes kleines und mittleres Widget nur mit Knöpfen: „Nochmal“, „+1 Glas“ und (mittel) „Foto“.
struct ActionsWidget: Widget {
    static let kind = "GainPlateActions"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: Self.kind, provider: ActionsProvider()) { entry in
            ActionsWidgetView(entry: entry)
                .containerBackground(for: .widget) { Color(.systemBackground) }
                .widgetURL(GainWidget.Link.today)
        }
        .configurationDisplayName(W("p7.widget.actions.name"))
        .description(W("p7.widget.actions.description"))
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

struct ActionsEntry: TimelineEntry {
    let date: Date
    let info: WidgetButtonsInfo
    /// Schutzfall oder zahlenarm (Merker der App, GP-0163): ohne Mahlzeitnamen und ohne Gläserzahl.
    var numberFree: Bool = false
}

struct ActionsProvider: TimelineProvider {
    func placeholder(in context: Context) -> ActionsEntry { ActionsEntry(date: .now, info: .sample) }

    func getSnapshot(in context: Context, completion: @escaping (ActionsEntry) -> Void) {
        let info = WidgetButtonsInfo.read()
        completion(ActionsEntry(date: .now, info: context.isPreview && info.isEmpty ? .sample : info,
                                numberFree: GainWidget.readNumberFree(from: GainWidget.store)))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<ActionsEntry>) -> Void) {
        let now = Date()
        let calendar = Calendar.current
        // Nach Mitternacht beginnen die Gläser bei null; nach zwei Minuten verschwindet „Vorgemerkt“.
        let midnight = calendar.startOfDay(for: calendar.date(byAdding: .day, value: 1, to: now) ?? now)
        let info = WidgetButtonsInfo.read(now: now)
        let numberFree: Bool = GainWidget.readNumberFree(from: GainWidget.store)
        var entries = [ActionsEntry(date: now, info: info, numberFree: numberFree)]
        if info.repeatDone, let later = calendar.date(byAdding: .minute, value: 2, to: now), later < midnight {
            entries.append(ActionsEntry(date: later, info: WidgetButtonsInfo.read(now: later), numberFree: numberFree))
        }
        entries.append(ActionsEntry(date: midnight, info: WidgetButtonsInfo.read(now: midnight), numberFree: numberFree))
        completion(Timeline(entries: entries, policy: .after(midnight)))
    }
}

struct ActionsWidgetView: View {
    @Environment(\.widgetFamily) private var family
    @Environment(\.isLuminanceReduced) private var luminanceReduced
    @Environment(\.showsWidgetContainerBackground) private var showsContainerBackground
    let entry: ActionsEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Label("GainPlate", systemImage: "fork.knife")
                .font(.caption.weight(.semibold))
                .foregroundStyle(DayWidgetView.accent)
            Spacer(minLength: 0)
            if entry.info.isEmpty {
                Text(W("p7.widget.actions.empty")).font(.footnote).foregroundStyle(.secondary).lineLimit(3)
            } else {
                WidgetActionButtons(info: entry.info, vertical: family == .systemSmall,
                                    hidesMealName: !GainWidget.showsMealName(standByLike: GainWidget.isStandByLike(
                                        luminanceReduced: luminanceReduced, showsContainerBackground: showsContainerBackground),
                                                                             numberFree: entry.numberFree),
                                    hidesGlassCount: !GainWidget.showsGlassCount(numberFree: entry.numberFree))
            }
            if family == .systemMedium {
                Link(destination: GainWidget.Link.scan) {
                    Label(W("widget.photo.button"), systemImage: "camera.fill")
                        .font(.caption.weight(.semibold))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Capsule().fill(DayWidgetView.accent.opacity(0.14)))
                        .foregroundStyle(DayWidgetView.accent)
                }
            }
            Spacer(minLength: 0)
            if entry.info.lastMeal != nil {
                Text(W("p7.widget.later")).font(.caption2).foregroundStyle(.secondary).lineLimit(2)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    }
}
