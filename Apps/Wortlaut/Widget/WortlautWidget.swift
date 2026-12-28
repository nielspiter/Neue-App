import ActivityKit
import AppIntents
import SwiftUI
import WidgetKit

/// Erweiterung von Fonotinta: die Live-Anzeige der Aufnahme und ein Widget „Aufnehmen“. Liest keine Daten der App, kein Netz.
@main
struct WortlautWidgetBundle: WidgetBundle {
    var body: some Widget {
        RecordWidget()
        RecordingLiveActivity()
    }
}

/// Text der Erweiterung in der Sprache des iPhones (Widget/<sprache>.lproj).
func W(_ key: String) -> String { NSLocalizedString(key, comment: "") }

/// Dieselben Farben wie in der App (`AppRecipe.Palette`).
enum WidgetInk {
    static func dynamic(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(uiColor: UIColor { traits in
            let hex = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255,
                           blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
        })
    }
    static let paper = dynamic(0xFAFAFB, 0x0B0B0F)
    static let ink = dynamic(0x111827, 0xF3F4F6)
    static let muted = dynamic(0x5B6270, 0xA1A6B0)
    static let recording = dynamic(0xD92D20, 0xFF6B5E)
}

// MARK: Widget „Aufnehmen“

struct RecordEntry: TimelineEntry { let date: Date }

struct RecordProvider: TimelineProvider {
    func placeholder(in context: Context) -> RecordEntry { RecordEntry(date: .now) }
    func getSnapshot(in context: Context, completion: @escaping (RecordEntry) -> Void) { completion(RecordEntry(date: .now)) }
    func getTimeline(in context: Context, completion: @escaping (Timeline<RecordEntry>) -> Void) {
        completion(Timeline(entries: [RecordEntry(date: .now)], policy: .never))
    }
}

/// Ein Tipp öffnet die App auf dem Weg zur Aufnahme. Gratis-Grenze und Einverständnis prüft die App wie beim Knopf „Aufnehmen“.
struct RecordWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "wortlaut.record", provider: RecordProvider()) { _ in
            RecordWidgetView()
                .widgetURL(RecordLink.url)
                .containerBackground(WidgetInk.paper, for: .widget)
        }
        .configurationDisplayName(W("widget.record.name"))
        .description(W("widget.record.description"))
        .supportedFamilies([.systemSmall, .accessoryCircular])
    }
}

private struct RecordWidgetView: View {
    @Environment(\.widgetFamily) private var family

    var body: some View {
        if family == .accessoryCircular {
            ZStack {
                AccessoryWidgetBackground()
                Image(systemName: "mic.fill").font(.title2)
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(W("widget.record.title"))
        } else {
            VStack(alignment: .leading, spacing: 0) {
                Image(systemName: "mic.fill").font(.title2).foregroundStyle(WidgetInk.paper)
                    .frame(width: 52, height: 52)
                    .background(WidgetInk.ink, in: Circle())
                    .accessibilityHidden(true)
                Spacer(minLength: 8)
                Text(W("widget.record.title")).font(.headline).foregroundStyle(WidgetInk.ink)
                    .lineLimit(1).minimumScaleFactor(0.7)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        }
    }
}

// MARK: Live-Anzeige

struct RecordingLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: RecordingAttributes.self) { context in
            LockScreenView(labels: context.attributes.labels, state: context.state, isLost: Self.isLost(context))
                .padding(16)
                .activityBackgroundTint(WidgetInk.paper)
                .activitySystemActionForegroundColor(WidgetInk.ink)
        } dynamicIsland: { context in
            let labels = context.attributes.labels
            let isLost = Self.isLost(context)
            return DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    StatusLine(labels: labels, state: context.state, isLost: isLost, color: .white)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    if !isLost {
                        RecordingClock(state: context.state).font(.title3).multilineTextAlignment(.trailing).frame(maxWidth: 90, alignment: .trailing)
                    }
                }
                DynamicIslandExpandedRegion(.bottom) {
                    if !isLost { StopButton(title: labels.stop, fill: .white, text: .black) }
                }
            } compactLeading: {
                StatusMark(state: context.state, isLost: isLost, color: .white)
            } compactTrailing: {
                if !isLost { RecordingClock(state: context.state).font(.caption).multilineTextAlignment(.trailing).frame(maxWidth: 52) }
            } minimal: {
                StatusMark(state: context.state, isLost: isLost, color: .white)
            }
        }
    }

    /// Die App hat sich zu lange nicht gemeldet (beendet, abgestürzt): Dann behauptet die Anzeige nicht mehr, dass aufgenommen wird.
    private static func isLost(_ context: ActivityViewContext<RecordingAttributes>) -> Bool {
        context.isStale && context.state.status == .running
    }
}

private struct LockScreenView: View {
    let labels: RecordingAttributes.Labels
    let state: RecordingAttributes.ContentState
    let isLost: Bool

    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                StatusLine(labels: labels, state: state, isLost: isLost, color: WidgetInk.ink)
                if !isLost {
                    RecordingClock(state: state).font(.system(size: 34, weight: .light)).foregroundStyle(WidgetInk.ink)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            if !isLost { StopButton(title: labels.stop, fill: WidgetInk.ink, text: WidgetInk.paper).fixedSize() }
        }
    }
}

private struct StatusLine: View {
    let labels: RecordingAttributes.Labels
    let state: RecordingAttributes.ContentState
    let isLost: Bool
    let color: Color

    var body: some View {
        HStack(spacing: 8) {
            StatusMark(state: state, isLost: isLost, color: color)
            Text(text).font(.headline).foregroundStyle(color).lineLimit(1).minimumScaleFactor(0.7)
        }
        .accessibilityElement(children: .combine)
    }

    private var text: String {
        if isLost { return labels.stale }
        switch state.status {
        case .running: return labels.running
        case .paused: return labels.paused
        case .interrupted: return labels.interrupted
        }
    }
}

/// Rot nur, wenn wirklich aufgenommen wird (wie auf der Aufnahme-Seite).
private struct StatusMark: View {
    let state: RecordingAttributes.ContentState
    let isLost: Bool
    let color: Color

    var body: some View {
        if isLost {
            Image(systemName: "exclamationmark").font(.footnote.weight(.semibold)).foregroundStyle(color).accessibilityHidden(true)
        } else if state.status == .running {
            Circle().fill(WidgetInk.recording).frame(width: 11, height: 11).accessibilityHidden(true)
        } else {
            Image(systemName: "pause.fill").font(.footnote).foregroundStyle(color).accessibilityHidden(true)
        }
    }
}

/// Läuft die Aufnahme, zählt iOS die Uhr selbst weiter; sonst steht sie.
private struct RecordingClock: View {
    let state: RecordingAttributes.ContentState

    var body: some View {
        Group {
            if state.status == .running {
                Text(state.clockStart, style: .timer)
            } else {
                Text(Self.still(state.elapsed))
            }
        }
        .monospacedDigit()
        .lineLimit(1)
        .minimumScaleFactor(0.6)
    }

    private static func still(_ seconds: Double) -> String {
        let whole = max(0, Int(seconds))
        let hours = whole / 3_600, minutes = whole / 60 % 60, rest = whole % 60
        return hours > 0 ? String(format: "%d:%02d:%02d", hours, minutes, rest) : String(format: "%d:%02d", minutes, rest)
    }
}

private struct StopButton: View {
    let title: String
    let fill: Color
    let text: Color

    var body: some View {
        Button(intent: StopRecordingIntent()) {
            HStack(spacing: 8) {
                RoundedRectangle(cornerRadius: 2.5, style: .continuous).fill(text).frame(width: 13, height: 13).accessibilityHidden(true)
                Text(title).font(.headline).foregroundStyle(text).lineLimit(1)
            }
            .padding(.horizontal, 18)
            .frame(minHeight: 44)
            .background(fill, in: Capsule())
        }
        .buttonStyle(.plain)
    }
}
