import WidgetKit
import SwiftUI
import PhotoCoreShared

/// Startbildschirm- und Sperrbildschirm-Widget: „Noch x kcal bis zum Ziel“.
/// Liest nur die kleine Ablage der App-Gruppe; kein Netz, kein Foto, keine Health-Daten.
@main
struct GainPlateWidgetBundle: WidgetBundle {
    var body: some Widget { RemainingWidget() }
}

struct RemainingWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: GainWidget.kind, provider: RemainingProvider()) { entry in
            RemainingView(entry: entry)
                .containerBackground(for: .widget) { Color(.systemBackground) }
        }
        .configurationDisplayName(W("widget.name"))
        .description(W("widget.description"))
        .supportedFamilies([.systemSmall, .accessoryRectangular, .accessoryInline, .accessoryCircular])
    }
}

struct RemainingEntry: TimelineEntry {
    let date: Date
    /// `nil`: Die App wurde noch nicht eingerichtet (kein Ziel).
    let values: GainWidgetValues?
}

struct RemainingProvider: TimelineProvider {
    func placeholder(in context: Context) -> RemainingEntry {
        RemainingEntry(date: .now, values: .sample)
    }

    func getSnapshot(in context: Context, completion: @escaping (RemainingEntry) -> Void) {
        let stored = GainWidgetValues.read(from: GainWidget.store)
        completion(RemainingEntry(date: .now, values: context.isPreview ? (stored ?? .sample) : stored))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<RemainingEntry>) -> Void) {
        let now = Date()
        let calendar = Calendar.current
        let values = GainWidgetValues.read(from: GainWidget.store, now: now, calendar: calendar)
        var entries = [RemainingEntry(date: now, values: values)]
        // Um Mitternacht beginnt ein neuer Tag: Ziel bleibt, Gegessenes steht wieder bei null.
        let midnight = calendar.startOfDay(for: calendar.date(byAdding: .day, value: 1, to: now) ?? now)
        if let values { entries.append(RemainingEntry(date: midnight, values: values.startingNewDay())) }
        completion(Timeline(entries: entries, policy: .after(midnight)))
    }
}

extension GainWidgetValues {
    static let sample = GainWidgetValues(target: 3100, eaten: 2100, low: 1800, high: 2400, hasEstimates: true,
                                         protein: 110, proteinTarget: 150, proteinLow: 85, proteinHigh: 135)
}

struct RemainingView: View {
    @Environment(\.widgetFamily) private var family
    let entry: RemainingEntry

    private static let accent = Color(red: 1, green: 0.353, blue: 0.122)

    var body: some View {
        if let values = entry.values {
            switch family {
            case .accessoryInline: Text(inlineText(values))
            case .accessoryCircular: circular(values)
            case .accessoryRectangular: rectangular(values)
            default: small(values)
            }
        } else {
            switch family {
            case .accessoryInline: Text(W("widget.setup.short"))
            default:
                VStack(alignment: .leading, spacing: 4) {
                    Label("GainPlate", systemImage: "fork.knife").font(.caption.weight(.semibold))
                    Text(W("widget.setup")).font(.footnote)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }

    private func number(_ value: Double) -> String {
        value.formatted(.number.precision(.fractionLength(0)))
    }

    /// „≈420“ bei Schätzungen, sonst „420“.
    private func remainingNumber(_ v: GainWidgetValues) -> String {
        (v.hasEstimates ? "≈" : "") + number(v.remaining)
    }

    private func inlineText(_ v: GainWidgetValues) -> String {
        v.reached ? W("widget.reached") : W("widget.inline", remainingNumber(v))
    }

    /// Eiweiß mit Spanne, solange Schätzungen drin sind („Eiweiß: noch 15–65 g“), sonst die feste Zahl.
    private func proteinSpanText(_ v: GainWidgetValues) -> String {
        if v.proteinReached { return W("widget.protein.done") }
        guard v.proteinEstimated else { return W("widget.protein", number(v.proteinRemaining)) }
        let span = v.proteinRemainingSpan
        return W("widget.protein.span", number(span.low), number(span.high))
    }

    /// Kurz für die Sperrbildschirm-Zeile: „Eiweiß: noch ca. 40 g“ bei Schätzungen.
    private func proteinShortText(_ v: GainWidgetValues) -> String {
        guard v.proteinEstimated else { return W("widget.protein", number(v.proteinRemaining)) }
        if v.proteinRemaining > 0 { return W("widget.protein.approx", number(v.proteinRemaining)) }
        return proteinSpanText(v)
    }

    private func small(_ v: GainWidgetValues) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Label("GainPlate", systemImage: "fork.knife")
                .font(.caption.weight(.semibold))
                .foregroundStyle(Self.accent)
            Spacer(minLength: 0)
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
                    let span = v.remainingSpan
                    Text(W("widget.span", number(span.low), number(span.high)))
                        .font(.caption2).foregroundStyle(.secondary)
                }
            }
            Spacer(minLength: 0)
            if v.proteinTarget > 0 {
                Text(proteinSpanText(v))
                    .font(.caption2.weight(.medium))
                    .lineLimit(2)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    }

    private func rectangular(_ v: GainWidgetValues) -> some View {
        VStack(alignment: .leading, spacing: 1) {
            Label("GainPlate", systemImage: "fork.knife").font(.caption2.weight(.semibold))
            Text(inlineText(v)).font(.headline).lineLimit(1).minimumScaleFactor(0.7)
            if v.proteinTarget > 0 && !v.reached {
                Text(proteinShortText(v)).font(.caption2).lineLimit(1).minimumScaleFactor(0.8)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func circular(_ v: GainWidgetValues) -> some View {
        Gauge(value: min(v.eaten / max(v.target, 1), 1)) {
            Image(systemName: "fork.knife")
        } currentValueLabel: {
            Text(v.reached ? "✓" : number(v.remaining)).minimumScaleFactor(0.5)
        }
        .gaugeStyle(.accessoryCircularCapacity)
    }
}

/// Übersetzte Texte des Widgets (eigene Datei Localizable.strings im Widget, DE und EN).
func W(_ key: String, _ args: CVarArg...) -> String {
    let format = NSLocalizedString(key, comment: "")
    return args.isEmpty ? format : String(format: format, arguments: args)
}
