import ActivityKit
import SwiftUI
import WidgetKit

@main
struct AvinotaWidgets: WidgetBundle {
    var body: some Widget { FlightLiveWidget() }
}

/// Die Startbahn auf Sperrbildschirm und Dynamic Island: Abflugzeit, Gate, Restzeit und die Bahn, die sich bis zum Abflug füllt.
struct FlightLiveWidget: Widget {
    /// Helles Grün der App, auf dunklem Grund gut lesbar.
    private static let green = Color(red: 0x8E / 255, green: 0xDB / 255, blue: 0x6B / 255)

    var body: some WidgetConfiguration {
        ActivityConfiguration(for: FlightActivityAttributes.self) { context in
            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .firstTextBaseline) {
                    Text(context.state.clock).font(.system(size: 34, weight: .light)).monospacedDigit()
                    Spacer(minLength: 8)
                    Text(context.state.gate).font(.headline)
                }
                Self.runway(context.state)
                HStack(alignment: .firstTextBaseline) {
                    Text(context.attributes.number + " · " + context.state.route).font(.subheadline)
                    Spacer(minLength: 8)
                    Self.rest(context.state).font(.subheadline.weight(.semibold)).frame(maxWidth: 90, alignment: .trailing)
                }
            }
            .lineLimit(1).minimumScaleFactor(0.7)
            .foregroundStyle(.white)
            .padding(16)
            .activityBackgroundTint(Color(red: 0x0B / 255, green: 0x0E / 255, blue: 0x14 / 255))
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    Text(context.state.clock).font(.title2.weight(.light)).monospacedDigit()
                }
                DynamicIslandExpandedRegion(.trailing) {
                    Text(context.state.gate).font(.headline)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    VStack(alignment: .leading, spacing: 6) {
                        Self.runway(context.state)
                        HStack {
                            Text(context.state.route).font(.subheadline)
                            Spacer(minLength: 8)
                            Self.rest(context.state).font(.subheadline.weight(.semibold)).frame(maxWidth: 90, alignment: .trailing)
                        }
                    }
                }
            } compactLeading: {
                Image(systemName: "airplane").foregroundStyle(Self.green)
            } compactTrailing: {
                Text(context.state.clock).monospacedDigit().foregroundStyle(Self.green)
            } minimal: {
                Image(systemName: "airplane").foregroundStyle(Self.green)
            }
        }
    }

    private static func runway(_ s: FlightActivityAttributes.ContentState) -> some View {
        HStack(spacing: 8) {
            Image(systemName: "airplane").font(.system(size: 16))
            ProgressView(timerInterval: s.from...s.departure, countsDown: false) { EmptyView() } currentValueLabel: { EmptyView() }
                .tint(green)
            HStack(spacing: 3) {
                Capsule().fill(green).frame(width: 3, height: 16)
                Capsule().fill(green).frame(width: 3, height: 16)
            }
        }
        .accessibilityHidden(true)
    }

    private static func rest(_ s: FlightActivityAttributes.ContentState) -> some View {
        Text(timerInterval: s.from...s.departure, countsDown: true).monospacedDigit().multilineTextAlignment(.trailing)
    }
}
