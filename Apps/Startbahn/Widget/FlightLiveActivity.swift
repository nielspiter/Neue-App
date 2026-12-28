import WidgetKit
import SwiftUI
import ActivityKit

@main
struct AvinotaWidgetBundle: WidgetBundle {
    var body: some Widget { FlightLiveActivity() }
}

/// Sperrbildschirm und Dynamic Island. Unter jeder Zeit steht, dass sie eingetragen ist, nie sieht sie aus wie live abgerufen.
struct FlightLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: FlightActivityAttributes.self) { context in
            FlightLockView(state: context.state, isStale: context.isStale)
                .padding(16)
                .activityBackgroundTint(LiveColor.paper)
                .activitySystemActionForegroundColor(LiveColor.ink)
        } dynamicIsland: { context in
            let state = context.state, isStale = context.isStale
            let lines = state.lines(isStale: isStale), footer = state.footer(isStale: isStale)
            return DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(state.number).font(.headline)
                        Text(state.route).font(.caption).foregroundStyle(.secondary)
                    }
                }
                DynamicIslandExpandedRegion(.trailing) {
                    VStack(alignment: .trailing, spacing: 2) {
                        if let until = lines[0].until {
                            Countdown(state: state, to: until).font(.headline).frame(maxWidth: 90, alignment: .trailing)
                        }
                        Text(state.departureText).font(.caption).foregroundStyle(.secondary)
                    }
                }
                DynamicIslandExpandedRegion(.bottom) {
                    VStack(alignment: .leading, spacing: 2) {
                        ForEach(lines.dropFirst(), id: \.self) { line in
                            HStack(spacing: 6) {
                                Text(line.text)
                                if let until = line.until { Countdown(state: state, to: until) }
                            }
                            .font(.subheadline)
                        }
                        Text(footer).font(.caption2).foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            } compactLeading: {
                Image(systemName: "airplane").accessibilityLabel(state.number)
            } compactTrailing: {
                if let until = lines[0].until {
                    Countdown(state: state, to: until).frame(maxWidth: 58).accessibilityLabel(state.departureText + ", " + footer)
                }
            } minimal: {
                Image(systemName: "airplane").accessibilityLabel(state.departureText + ", " + footer)
            }
        }
    }
}

/// Zählt auf dem iPhone selbst herunter. Nach dem Abflug gibt es ihn nicht mehr (`ContentState.lines`).
private struct Countdown: View {
    let state: FlightActivityAttributes.ContentState
    let to: Date

    var body: some View {
        Text(timerInterval: min(state.start, to)...to, countsDown: true)
            .monospacedDigit()
            .multilineTextAlignment(.trailing)
            .lineLimit(1)
            .minimumScaleFactor(0.7)
    }
}

private struct FlightLockView: View {
    let state: FlightActivityAttributes.ContentState
    let isStale: Bool

    var body: some View {
        let lines = state.lines(isStale: isStale)
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                Text(state.number).font(.subheadline.weight(.semibold)).foregroundStyle(LiveColor.ink)
                Text(state.route).font(.subheadline).foregroundStyle(LiveColor.muted)
                Spacer(minLength: 0)
                if !state.gateText.isEmpty { Text(state.gateText).font(.subheadline.weight(.semibold)).foregroundStyle(LiveColor.ink) }
            }
            .lineLimit(1)
            .minimumScaleFactor(0.8)
            line(lines[0], font: .title2.weight(.semibold), color: LiveColor.accent)
            ForEach(lines.dropFirst(), id: \.self) { line($0, font: .body, color: LiveColor.ink) }
            Text(state.footer(isStale: isStale)).font(.caption).foregroundStyle(LiveColor.muted)
        }
    }

    private func line(_ line: FlightActivityAttributes.ContentState.Line, font: Font, color: Color) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Text(line.text).foregroundStyle(LiveColor.ink)
            Spacer(minLength: 0)
            if let until = line.until { Countdown(state: state, to: until).foregroundStyle(color) }
        }
        .font(font)
        .accessibilityElement(children: .combine)
    }
}

/// Dieselben Farben wie in der App (`Palette`).
private enum LiveColor {
    static let accent = dynamic(0x2A7D11, 0x8EDB6B)
    static let ink = dynamic(0x142338, 0xEEF2F8)
    static let muted = dynamic(0x55617A, 0x9AA8BB)
    static let paper = dynamic(0xF8FAFD, 0x0B0E14)

    private static func dynamic(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(UIColor { traits in
            let v = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: CGFloat((v >> 16) & 0xFF) / 255, green: CGFloat((v >> 8) & 0xFF) / 255, blue: CGFloat(v & 0xFF) / 255, alpha: 1)
        })
    }
}
