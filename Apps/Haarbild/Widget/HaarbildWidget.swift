import WidgetKit
import SwiftUI
import PhotoCoreShared

/// Startbildschirm- und Sperrbildschirm-Widget: nächster Haar-Check und Routine von heute.
/// Liest nur die kleine Ablage der App-Gruppe; kein Netz, keine Fotos, keine Einschätzung.
@main
struct HaarbildWidgetBundle: WidgetBundle {
    var body: some Widget { NextCheckWidget() }
}

struct NextCheckWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: HairWidget.kind, provider: NextCheckProvider()) { entry in
            NextCheckView(entry: entry)
                .containerBackground(for: .widget) { Color(.systemBackground) }
        }
        .configurationDisplayName(W("widget.name"))
        .description(W("widget.description"))
        .supportedFamilies([.systemSmall, .accessoryRectangular, .accessoryInline])
    }
}

struct NextCheckEntry: TimelineEntry {
    let date: Date
    /// `nil`: Die App wurde noch nicht eingerichtet.
    let values: HairWidgetValues?
}

struct NextCheckProvider: TimelineProvider {
    func placeholder(in context: Context) -> NextCheckEntry {
        NextCheckEntry(date: .now, values: .sample)
    }

    func getSnapshot(in context: Context, completion: @escaping (NextCheckEntry) -> Void) {
        let stored = HairWidgetValues.read(from: HairWidget.store)
        completion(NextCheckEntry(date: .now, values: context.isPreview ? (stored ?? .sample) : stored))
    }

    /// Ein Eintrag je Mitternacht der nächsten Woche: Tage bis zum Check zählen herunter, Abgehaktes beginnt bei null.
    func getTimeline(in context: Context, completion: @escaping (Timeline<NextCheckEntry>) -> Void) {
        let now = Date()
        let calendar = Calendar.current
        let values = HairWidgetValues.read(from: HairWidget.store, now: now, calendar: calendar)
        var entries = [NextCheckEntry(date: now, values: values)]
        if var later = values {
            later.routineDone = 0
            for day in 1...7 {
                if let midnight = calendar.date(byAdding: .day, value: day, to: calendar.startOfDay(for: now)) {
                    entries.append(NextCheckEntry(date: midnight, values: later))
                }
            }
        }
        completion(Timeline(entries: entries, policy: .atEnd))
    }
}

extension HairWidgetValues {
    static let sample = HairWidgetValues(nextCheck: Calendar.current.date(byAdding: .day, value: 12, to: .now) ?? .now,
                                         routineDone: 1, routineTotal: 4)
}

struct NextCheckView: View {
    @Environment(\.widgetFamily) private var family
    let entry: NextCheckEntry

    /// Signalton der App, nur wenn heute ein Check dran ist.
    private static let signal = Color(red: 0, green: 0xA3 / 255, blue: 0xE0 / 255)

    private var brand: some View {
        HStack(spacing: 6) {
            HairMark().stroke(.primary, style: StrokeStyle(lineWidth: 1.3, lineCap: .round)).frame(width: 13, height: 11)
            Text("Haarbild").font(.caption.weight(.semibold))
        }
        .accessibilityElement(children: .combine)
    }

    var body: some View {
        if let values = entry.values {
            switch family {
            case .accessoryInline: Text(checkText(values))
            case .accessoryRectangular: rectangular(values)
            default: small(values)
            }
        } else {
            switch family {
            case .accessoryInline: Text(W("widget.setup.short"))
            default:
                VStack(alignment: .leading, spacing: 4) {
                    brand
                    Text(W("widget.setup")).font(.footnote)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }

    private func checkText(_ v: HairWidgetValues) -> String {
        let days = v.daysLeft(now: entry.date)
        if days <= 0 { return W("widget.due") }
        return days == 1 ? W("widget.inOneDay") : W("widget.inDays", days)
    }

    private func routineText(_ v: HairWidgetValues) -> String {
        W("widget.routine", min(v.routineDone, v.routineTotal), v.routineTotal)
    }

    private func small(_ v: HairWidgetValues) -> some View {
        let days = v.daysLeft(now: entry.date)
        return VStack(alignment: .leading, spacing: 4) {
            brand
            Spacer(minLength: 0)
            if days <= 0 {
                HairMark().stroke(Self.signal, style: StrokeStyle(lineWidth: 3, lineCap: .round)).frame(width: 34, height: 30)
                    .accessibilityHidden(true)
                Text(W("widget.due")).font(.headline).minimumScaleFactor(0.7).lineLimit(2)
            } else {
                Text("\(days)")
                    .font(.system(size: 50, weight: .light))
                    .monospacedDigit()
                    .minimumScaleFactor(0.6)
                    .lineLimit(1)
                Text(days == 1 ? W("widget.day") : W("widget.days")).font(.caption).foregroundStyle(.secondary)
                    .lineLimit(2).minimumScaleFactor(0.7)
            }
            Spacer(minLength: 0)
            if v.routineTotal > 0 {
                Text(routineText(v)).font(.caption2.weight(.medium)).lineLimit(1)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    }

    private func rectangular(_ v: HairWidgetValues) -> some View {
        VStack(alignment: .leading, spacing: 1) {
            brand
            Text(checkText(v)).font(.headline).lineLimit(1).minimumScaleFactor(0.7)
            if v.routineTotal > 0 {
                Text(routineText(v)).font(.caption2).lineLimit(1)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Übersetzte Texte des Widgets, in der Sprache, die in der App gewählt ist (sonst wie das iPhone).
func W(_ key: String, _ args: CVarArg...) -> String {
    var bundle = Bundle.main
    if let code = HairWidget.store.string(HairWidget.Key.language), !code.isEmpty,
       let path = Bundle.main.path(forResource: code, ofType: "lproj"), let chosen = Bundle(path: path) {
        bundle = chosen
    }
    let format = bundle.localizedString(forKey: key, value: nil, table: nil)
    return args.isEmpty ? format : String(format: format, arguments: args)
}
