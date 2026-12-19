import WidgetKit
import SwiftUI
import ActivityKit

/// Erweiterung für die Sperrbildschirm-Anzeige (Live-Aktivität) und die Dynamic Island. Liest nichts selbst, kein Netz:
/// Sie zeigt nur, was die App während einer Aufzeichnung setzt (`RunActivityAttributes`).
@main
struct LapioWidgetBundle: WidgetBundle {
    var body: some Widget {
        RunLiveActivity()
    }
}

/// Farben wie in der App (Stil „Reflex“): Signal-Limette als Akzent, sonst Weiß auf Tiefschwarz.
private enum Live {
    static let flag = Color(red: 0xC8 / 255, green: 0xF0 / 255, blue: 0x31 / 255)
    static let ok = Color(red: 0x3D / 255, green: 0xD9 / 255, blue: 0xA6 / 255)
    static let back = Color(red: 0x11 / 255, green: 0x13 / 255, blue: 0x18 / 255)
    static let sub = Color.white.opacity(0.62)

    static func num(_ size: CGFloat) -> Font { .system(size: size, weight: .semibold, design: .rounded).monospacedDigit() }
}

struct RunLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: RunActivityAttributes.self) { context in
            RunLockView(attributes: context.attributes, state: context.state)
                .padding(.horizontal, 18)
                .padding(.vertical, 14)
                .activityBackgroundTint(Live.back)
                .activitySystemActionForegroundColor(.white)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    Label {
                        Text(context.attributes.sportTitle)
                    } icon: {
                        Image(systemName: context.attributes.sportSymbol)
                    }
                    .font(.caption.weight(.medium))
                    .foregroundStyle(Live.flag)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    HStack(alignment: .firstTextBaseline, spacing: 3) {
                        Text(context.state.distance).font(Live.num(20))
                        Text(context.state.unit).font(.caption).foregroundStyle(Live.sub)
                    }
                }
                DynamicIslandExpandedRegion(.bottom) {
                    HStack(alignment: .firstTextBaseline) {
                        RunClock(state: context.state).font(Live.num(30))
                        Spacer(minLength: 8)
                        if let gap = context.state.gap {
                            VStack(alignment: .trailing, spacing: 0) {
                                Text(gap).font(Live.num(20)).foregroundStyle(context.state.gapAhead ? Live.ok : .white)
                                if let label = context.state.gapLabel {
                                    Text(label).font(.caption2).foregroundStyle(Live.sub)
                                }
                            }
                        } else if let status = context.state.status {
                            Text(status).font(.caption.weight(.medium)).foregroundStyle(Live.sub)
                        }
                    }
                }
            } compactLeading: {
                Image(systemName: context.attributes.sportSymbol)
                    .foregroundStyle(Live.flag)
                    .accessibilityHidden(true)
            } compactTrailing: {
                if let gap = context.state.gap {
                    Text(gap).font(Live.num(14)).foregroundStyle(context.state.gapAhead ? Live.ok : .white)
                } else {
                    RunClock(state: context.state).font(Live.num(14)).frame(maxWidth: 52)
                }
            } minimal: {
                Image(systemName: context.attributes.sportSymbol)
                    .foregroundStyle(Live.flag)
                    .accessibilityHidden(true)
            }
            .keylineTint(Live.flag)
        }
    }
}

/// Uhr: läuft von selbst weiter (ohne Aktualisierung durch die App), in der Pause steht sie.
private struct RunClock: View {
    let state: RunActivityAttributes.ContentState

    var body: some View {
        if let start = state.timerStart {
            Text(timerInterval: start...Date.distantFuture, countsDown: false)
                .multilineTextAlignment(.leading)
        } else {
            Text(state.clock)
        }
    }
}

/// Sperrbildschirm: Sportart und Runde oben, darunter groß Zeit, Strecke und der Abstand zum Bestzeit-Ich.
private struct RunLockView: View {
    let attributes: RunActivityAttributes
    let state: RunActivityAttributes.ContentState

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                Image(systemName: attributes.sportSymbol).foregroundStyle(Live.flag).accessibilityHidden(true)
                Text(state.routeName ?? attributes.sportTitle)
                    .lineLimit(1)
                Spacer(minLength: 6)
                if let status = state.status {
                    Text(status).foregroundStyle(Live.flag)
                }
            }
            .font(.subheadline.weight(.medium))
            .foregroundStyle(.white)

            HStack(alignment: .lastTextBaseline, spacing: 14) {
                RunClock(state: state)
                    .font(Live.num(40))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity, alignment: .leading)
                HStack(alignment: .firstTextBaseline, spacing: 3) {
                    Text(state.distance).font(Live.num(28)).foregroundStyle(.white)
                    Text(state.unit).font(.footnote).foregroundStyle(Live.sub)
                }
                .accessibilityElement(children: .combine)
            }

            if let gap = state.gap {
                HStack(spacing: 6) {
                    Text(gap).font(Live.num(17)).foregroundStyle(state.gapAhead ? Live.ok : Live.flag)
                    if let label = state.gapLabel {
                        Text(label).font(.footnote).foregroundStyle(Live.sub)
                    }
                }
                .accessibilityElement(children: .combine)
            }
        }
    }
}
