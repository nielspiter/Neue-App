import WidgetKit
import SwiftUI
import ActivityKit

/// GP-0132 (Inventar Nr. 94): Live-Aktivität „Noch offen heute“ auf dem Sperrbildschirm und in der Dynamic Island.
/// Zeigt nur die gerundeten Werte, die die App selbst setzt (`KcalActivityAttributes`); kein Netz, keine Namen, keine
/// Fotos. Ein Tipp öffnet „Heute“. Die App startet sie nie im Schutzfall und nie in der zahlenarmen Ansicht.
struct KcalLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: KcalActivityAttributes.self) { context in
            KcalLiveLockView(state: context.state)
                .padding()
                .widgetURL(GainWidget.Link.today)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    Label(W("live.left"), systemImage: "fork.knife")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    Text(W("live.kcal", "\(context.state.remaining)"))
                        .font(.headline)
                        .monospacedDigit()
                }
                DynamicIslandExpandedRegion(.bottom) {
                    KcalLiveBar(state: context.state)
                }
            } compactLeading: {
                Image(systemName: "fork.knife")
                    .accessibilityHidden(true)
            } compactTrailing: {
                Text("\(context.state.remaining)")
                    .monospacedDigit()
                    .accessibilityLabel(W("live.a11y", "\(context.state.remaining)"))
            } minimal: {
                Text("\(context.state.remaining)")
                    .font(.caption2)
                    .monospacedDigit()
                    .accessibilityLabel(W("live.a11y", "\(context.state.remaining)"))
            }
            .widgetURL(GainWidget.Link.today)
        }
    }
}

/// Sperrbildschirm: groß „noch offen“, darunter gegessen von Ziel als Balken und Eiweiß.
private struct KcalLiveLockView: View {
    let state: KcalActivityAttributes.ContentState

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .firstTextBaseline) {
                Text(W("live.kcal", "\(state.remaining)"))
                    .font(.title2.weight(.bold))
                    .monospacedDigit()
                Text(W("live.left"))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Spacer(minLength: 0)
                Image(systemName: "fork.knife")
                    .foregroundStyle(.secondary)
                    .accessibilityHidden(true)
            }
            .accessibilityElement(children: .combine)
            KcalLiveBar(state: state)
        }
    }
}

/// Balken „gegessen von Ziel“ mit Zeile darunter.
private struct KcalLiveBar: View {
    let state: KcalActivityAttributes.ContentState

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            ProgressView(value: Double(min(state.eaten, state.target)), total: Double(max(state.target, 1)))
                .accessibilityHidden(true)
            Text(W("live.eaten", "\(state.eaten)", "\(state.target)", "\(state.protein)"))
                .font(.caption)
                .foregroundStyle(.secondary)
                .monospacedDigit()
        }
    }
}
