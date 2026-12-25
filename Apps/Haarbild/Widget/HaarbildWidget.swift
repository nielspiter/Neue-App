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

    private static let accent = Color(red: 0x8E / 255, green: 0x3B / 255, blue: 0x6B / 255)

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
                    Label("Haarbild", systemImage: "camera.aperture").font(.caption.weight(.semibold))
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
            Label("Haarbild", systemImage: "camera.aperture")
                .font(.caption.weight(.semibold))
                .foregroundStyle(Self.accent)
            Spacer(minLength: 0)
            Text(W("widget.next")).font(.caption2).foregroundStyle(.secondary)
            if days <= 0 {
                Text(W("widget.due")).font(.headline).foregroundStyle(Self.accent)
            } else {
                Text("\(days)")
                    .font(.system(size: 34, weight: .semibold, design: .serif))
                    .minimumScaleFactor(0.6)
                    .lineLimit(1)
                Text(days == 1 ? W("widget.day") : W("widget.days")).font(.caption).foregroundStyle(.secondary)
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
            Label("Haarbild", systemImage: "camera.aperture").font(.caption2.weight(.semibold))
            Text(checkText(v)).font(.headline).lineLimit(1).minimumScaleFactor(0.7)
            if v.routineTotal > 0 {
                Text(routineText(v)).font(.caption2).lineLimit(1)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Übersetzte Texte des Widgets (eigene Localizable.strings im Widget, DE und EN).
func W(_ key: String, _ args: CVarArg...) -> String {
    let format = NSLocalizedString(key, comment: "")
    return args.isEmpty ? format : String(format: format, arguments: args)
}
