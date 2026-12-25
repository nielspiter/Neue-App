import WidgetKit
import SwiftUI
import ActivityKit

/// Erweiterung für die Sperrbildschirm-Anzeige (Live-Aktivität) und die Dynamic Island. Liest nichts selbst, kein Netz:
/// Sie zeigt nur, was die App während eines Trainings setzt (`WorkoutActivityAttributes`).
@main
struct SetfolioWidgetBundle: WidgetBundle {
    var body: some Widget {
        WorkoutLiveActivity()
    }
}

/// Farben wie in der App: ein Orange als Akzent, sonst Weiß auf Tiefschwarz.
private enum Live {
    static let accent = Color(red: 0xFF / 255, green: 0x95 / 255, blue: 0x62 / 255)
    static let back = Color(red: 0x10 / 255, green: 0x14 / 255, blue: 0x19 / 255)
    static let sub = Color.white.opacity(0.66)

    static func number(_ size: CGFloat) -> Font { .system(size: size, weight: .light).monospacedDigit() }
}

struct WorkoutLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: WorkoutActivityAttributes.self) { context in
            WorkoutLockView(title: context.attributes.title, state: context.state, isOver: context.isStale)
                .padding(.horizontal, 18)
                .padding(.vertical, 14)
                .activityBackgroundTint(Live.back)
                .activitySystemActionForegroundColor(.white)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    Text(LiveText.headline(title: context.attributes.title, state: context.state, isOver: context.isStale))
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(Live.accent)
                        .lineLimit(1)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    WorkoutClock(state: context.state, isOver: context.isStale)
                        .font(Live.number(26))
                        .frame(maxWidth: 96, alignment: .trailing)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    VStack(alignment: .leading, spacing: 8) {
                        RestProgress(state: context.state, isOver: context.isStale)
                        if !context.state.next.isEmpty {
                            Text(context.state.next)
                                .font(.footnote)
                                .foregroundStyle(Live.sub)
                                .lineLimit(1)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                }
            } compactLeading: {
                MiniBar()
            } compactTrailing: {
                WorkoutClock(state: context.state, isOver: context.isStale)
                    .font(.system(size: 14, weight: .medium).monospacedDigit())
                    .foregroundStyle(Live.accent)
                    .frame(maxWidth: 48)
            } minimal: {
                MiniBar()
            }
            .keylineTint(Live.accent)
        }
    }
}

private enum LiveText {
    /// Während der Pause „Pause“, danach „Pause vorbei“, sonst der Name des Trainings.
    static func headline(title: String, state: WorkoutActivityAttributes.ContentState, isOver: Bool) -> String {
        guard state.restEnd != nil else { return title }
        return isOver || !state.isResting(at: Date()) ? state.overTitle : state.restTitle
    }
}

/// Zeichen der App: eine Hantel mit zwei Scheiben, dieselbe Form wie in der Menüleiste.
private struct MiniBar: View {
    var body: some View {
        Canvas { context, _ in
            var bar = Path()
            bar.move(to: CGPoint(x: 3, y: 11))
            bar.addLine(to: CGPoint(x: 31, y: 11))
            var plates = Path()
            for x in [CGFloat(10), 24] {
                plates.move(to: CGPoint(x: x, y: 4))
                plates.addLine(to: CGPoint(x: x, y: 18))
            }
            context.stroke(bar, with: .color(.white), style: StrokeStyle(lineWidth: 2.6, lineCap: .round))
            context.stroke(plates, with: .color(.white), style: StrokeStyle(lineWidth: 4.6, lineCap: .round))
        }
        .frame(width: 34, height: 22)
        .accessibilityHidden(true)
    }
}

/// Uhr: In der Pause zählt sie herunter, sonst läuft die Trainingszeit. Beides läuft ohne Zutun der App weiter.
private struct WorkoutClock: View {
    let state: WorkoutActivityAttributes.ContentState
    let isOver: Bool

    var body: some View {
        if let start = state.restStart, let end = state.restEnd, start < end, !isOver {
            Text(timerInterval: start...end, countsDown: true)
                .multilineTextAlignment(.trailing)
        } else if state.restEnd != nil {
            Text(verbatim: "0:00")
        } else {
            Text(timerInterval: state.workoutStart...Date.distantFuture, countsDown: false)
                .multilineTextAlignment(.trailing)
        }
    }
}

/// Balken der Pause; er füllt sich von links nach rechts und läuft von selbst weiter.
private struct RestProgress: View {
    let state: WorkoutActivityAttributes.ContentState
    let isOver: Bool

    var body: some View {
        if let start = state.restStart, let end = state.restEnd, start < end, !isOver {
            ProgressView(timerInterval: start...end, countsDown: false) {
                EmptyView()
            } currentValueLabel: {
                EmptyView()
            }
            .progressViewStyle(.linear)
            .tint(Live.accent)
        } else if state.restEnd != nil {
            ProgressView(value: 1)
                .progressViewStyle(.linear)
                .tint(Live.accent)
        }
    }
}

/// Sperrbildschirm: oben, was gerade läuft, darunter groß die Uhr, der Balken der Pause und der nächste Satz.
private struct WorkoutLockView: View {
    let title: String
    let state: WorkoutActivityAttributes.ContentState
    let isOver: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .center, spacing: 12) {
                MiniBar()
                VStack(alignment: .leading, spacing: 2) {
                    Text(LiveText.headline(title: title, state: state, isOver: isOver))
                        .font(.headline)
                        .foregroundStyle(state.restEnd == nil ? Color.white : Live.accent)
                        .lineLimit(1)
                    if !state.next.isEmpty {
                        Text(state.next)
                            .font(.subheadline)
                            .foregroundStyle(Live.sub)
                            .lineLimit(1)
                    }
                }
                Spacer(minLength: 12)
                WorkoutClock(state: state, isOver: isOver)
                    .font(Live.number(40))
                    .foregroundStyle(.white)
                    .frame(maxWidth: 150, alignment: .trailing)
            }
            RestProgress(state: state, isOver: isOver)
        }
    }
}
