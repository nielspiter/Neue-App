import WidgetKit
import SwiftUI

/// Komplikationen auf dem Zifferblatt (Zeile 192 des Abgleichs): heute gegessen (mit Spanne) und Eiweiß.
/// Liest nur die Ablage, die die Uhr-App aus den Werten des iPhones schreibt. Kein Netz.
/// Schutzfall: kein Füllstand gegen ein Ziel, keine Restzahl. GP-0163: Zahlen nur nach Wahl wie auf dem Sperrbildschirm
/// des iPhones (`complicationShowsNumbers`), nie zahlenarm oder im Schutzfall; dann nur der Weg zum Eintragen.
@main
struct GainPlateWatchWidgetBundle: WidgetBundle {
    var body: some Widget { WatchDayComplication() }
}

struct WatchDayEntry: TimelineEntry {
    let date: Date
    let day: WatchDaySnapshot?
}

struct WatchDayProvider: TimelineProvider {
    private func load(now: Date) -> WatchDaySnapshot? {
        WatchDaySnapshot.decode(UserDefaults(suiteName: WatchDaySnapshot.appGroup)?.data(forKey: WatchDaySnapshot.storageKey))?
            .current(now: now)
    }

    func placeholder(in context: Context) -> WatchDayEntry {
        WatchDayEntry(date: .now, day: .sample)
    }

    func getSnapshot(in context: Context, completion: @escaping (WatchDayEntry) -> Void) {
        let day = load(now: .now)
        completion(WatchDayEntry(date: .now, day: context.isPreview ? (day ?? .sample) : day))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<WatchDayEntry>) -> Void) {
        let now = Date()
        let calendar = Calendar.current
        let midnight = calendar.startOfDay(for: calendar.date(byAdding: .day, value: 1, to: now) ?? now)
        var entries = [WatchDayEntry(date: now, day: load(now: now))]
        if let next = load(now: midnight) { entries.append(WatchDayEntry(date: midnight, day: next)) }
        completion(Timeline(entries: entries, policy: .after(midnight)))
    }
}

extension WatchDaySnapshot {
    static let sample = WatchDaySnapshot(day: Date(), kcal: 2100, kcalLow: 1800, kcalHigh: 2400, estimated: true,
                                         protein: 110, proteinLow: 85, proteinHigh: 135, kcalTarget: 3100,
                                         proteinTarget: 150, calm: false, lockNumbers: true)
}

struct WatchDayComplication: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "GainPlateWatchDay", provider: WatchDayProvider()) { entry in
            WatchComplicationView(entry: entry)
                .containerBackground(for: .widget) { Color.clear }
        }
        .configurationDisplayName(WW("complication.name"))
        .description(WW("complication.description"))
        .supportedFamilies([.accessoryCircular, .accessoryRectangular, .accessoryInline, .accessoryCorner])
    }
}

struct WatchComplicationView: View {
    @Environment(\.widgetFamily) private var family
    let entry: WatchDayEntry

    var body: some View {
        if let day = entry.day, !day.complicationShowsNumbers {
            // Zahlenarm, Schutzfall (auch `calm`, GP-0166) oder Sperrbildschirm ohne Zahlen (GP-0163): ohne Zahlen, nur der
            // Weg zum Eintragen.
            switch family {
            case .accessoryInline: Text(WW("prot4.complication.neutral"))
            case .accessoryRectangular:
                VStack(alignment: .leading, spacing: 1) {
                    Label("GainPlate", systemImage: "fork.knife").font(.caption2.weight(.semibold))
                    Text(WW("prot4.complication.neutral")).font(.footnote)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            default:
                ZStack {
                    AccessoryWidgetBackground()
                    Image(systemName: "fork.knife")
                }
            }
        } else if let day = entry.day {
            switch family {
            case .accessoryInline:
                Text(WW("complication.inline", WatchFormat.eatenShort(day), day.energyUnit))
            case .accessoryRectangular:
                VStack(alignment: .leading, spacing: 1) {
                    Label("GainPlate", systemImage: "fork.knife").font(.caption2.weight(.semibold))
                    Text(WatchFormat.eaten(day) + " " + day.energyUnit).font(.headline).lineLimit(1).minimumScaleFactor(0.6)
                    Text(WW("complication.protein", WatchFormat.protein(day))).font(.caption2).lineLimit(1)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            case .accessoryCorner:
                Image(systemName: "fork.knife")
                    .font(.title3)
                    .widgetLabel { Text(WatchFormat.eatenShort(day) + " " + day.energyUnit) }
            default:
                circular(day)
            }
        } else {
            switch family {
            case .accessoryInline: Text((Bundle.main.object(forInfoDictionaryKey: "CFBundleDisplayName") as? String) ?? "GainPlate")
            default:
                ZStack {
                    AccessoryWidgetBackground()
                    Image(systemName: "fork.knife")
                }
            }
        }
    }

    @ViewBuilder
    private func circular(_ day: WatchDaySnapshot) -> some View {
        if day.calm || day.kcalTarget <= 0 {
            ZStack {
                AccessoryWidgetBackground()
                VStack(spacing: 0) {
                    Image(systemName: "fork.knife").font(.caption2)
                    Text(WatchFormat.eatenShort(day)).minimumScaleFactor(0.4).lineLimit(1)
                }
                .padding(3)
            }
        } else {
            Gauge(value: min(day.kcal / max(day.kcalTarget, 1), 1)) {
                Image(systemName: "fork.knife")
            } currentValueLabel: {
                Text(day.reached ? "✓" : WatchFormat.remaining(day)).minimumScaleFactor(0.4)
            }
            .gaugeStyle(.accessoryCircularCapacity)
        }
    }
}

/// Übersetzte Texte der Komplikationen (eigene Localizable.strings, DE und EN).
func WW(_ key: String, _ args: CVarArg...) -> String {
    let format = NSLocalizedString(key, comment: "")
    return args.isEmpty ? format : String(format: format, arguments: args)
}
