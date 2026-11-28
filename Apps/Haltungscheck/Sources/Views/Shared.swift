import SwiftUI
import PhotoCore

extension AngleStatus {
    var color: Color {
        switch self {
        case .ok: return .green
        case .watch: return .orange
        case .fix: return .red
        }
    }
}

/// Foto mit erkanntem Skelett und Winkel-Beschriftungen an den Gelenken.
struct PoseOverlayImage: View {
    @Environment(\.theme) private var theme
    let image: UIImage
    let pose: BodyPose?
    let results: [AngleResult]

    var body: some View {
        Image(uiImage: image)
            .resizable()
            .scaledToFit()
            .overlay {
                GeometryReader { geo in
                    if let pose {
                        let size = geo.size
                        Path { path in
                            for (a, b) in pose.bones {
                                path.move(to: CGPoint(x: a.x * size.width, y: a.y * size.height))
                                path.addLine(to: CGPoint(x: b.x * size.width, y: b.y * size.height))
                            }
                        }
                        .stroke(theme.accent, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                        .shadow(color: .black.opacity(0.4), radius: 2)
                        ForEach(results) { result in
                            if let anchor = pose.anchor(for: result.joint) {
                                label(result)
                                    .position(x: anchor.x * size.width + 34, y: anchor.y * size.height - 18)
                            }
                        }
                        ForEach(Array([pose.shoulder, pose.elbow, pose.wrist, pose.hip, pose.knee, pose.ankle].compactMap { $0 }.enumerated()), id: \.offset) { _, point in
                            Circle()
                                .fill(.white)
                                .overlay(Circle().stroke(theme.accent, lineWidth: 3))
                                .frame(width: 12, height: 12)
                                .position(x: point.x * size.width, y: point.y * size.height)
                        }
                    }
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(T("result.photo.a11y"))
    }

    private func label(_ result: AngleResult) -> some View {
        HStack(spacing: 3) {
            if let status = result.status {
                Image(systemName: status.symbol).foregroundStyle(.white, status.color)
            }
            Text("\(Int(result.degrees))°")
        }
        .font(.caption.weight(.bold).monospacedDigit())
        .foregroundStyle(.white)
        .padding(.horizontal, 7)
        .padding(.vertical, 4)
        .background(.black.opacity(0.62), in: Capsule())
    }
}

/// Ein Winkel mit Zielbereich auf einer Skala von 0 bis 180 Grad.
struct AngleRow: View {
    @Environment(\.theme) private var theme
    let result: AngleResult

    private let maxValue: Double = 190

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(result.joint.title).font(theme.font(.subheadline, weight: .semibold))
                    Text(result.measured ? T("angle.measured") : T("angle.estimated"))
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(result.measured ? theme.accent : .secondary)
                }
                Spacer()
                Text("\(Int(result.degrees))°").font(theme.heading(.title3).monospacedDigit())
                if let status = result.status {
                    Image(systemName: status.symbol).foregroundStyle(status.color).font(.title3)
                }
            }
            if let check = result.check {
                GeometryReader { geo in
                    let width = geo.size.width
                    ZStack(alignment: .leading) {
                        Capsule().fill(Color.secondary.opacity(0.15))
                        Capsule()
                            .fill(Color.green.opacity(0.35))
                            .frame(width: max((position(check.target.upperBound) - position(check.target.lowerBound)) * width, 8))
                            .offset(x: position(check.target.lowerBound) * width)
                        Circle()
                            .fill(result.status?.color ?? theme.accent)
                            .overlay(Circle().stroke(.white, lineWidth: 2))
                            .frame(width: 16, height: 16)
                            .offset(x: position(result.degrees) * width - 8)
                    }
                }
                .frame(height: 16)
                Text(T("angle.target", Int(check.target.lowerBound), Int(min(check.target.upperBound, 180))))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            if !result.comment.isEmpty {
                Text(result.comment).font(theme.font(.footnote)).foregroundStyle(.secondary)
            }
        }
        .accessibilityElement(children: .combine)
    }

    private func position(_ value: Double) -> Double {
        min(max(value / maxValue, 0), 1)
    }
}

/// Ein Technik-Fehler mit Grund, Merksatz und Übung zum Korrigieren.
struct FaultCard: View {
    @Environment(\.theme) private var theme
    let fault: TechniqueFault
    var index: Int?
    var drilledToday = false
    var onDrill: (() -> Void)?

    var body: some View {
        Card {
            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .top, spacing: 10) {
                    if let index {
                        Text("\(index)")
                            .font(.subheadline.weight(.heavy))
                            .foregroundStyle(theme.onAccent)
                            .frame(width: 28, height: 28)
                            .background(theme.accent, in: Circle())
                    }
                    VStack(alignment: .leading, spacing: 3) {
                        Text(fault.title).font(theme.heading(.headline))
                        if !fault.why.isEmpty {
                            Text(fault.why).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                        }
                    }
                    Spacer(minLength: 0)
                    SeverityTag(severity: fault.severity)
                }
                if !fault.cue.isEmpty {
                    HStack(alignment: .top, spacing: 8) {
                        Image(systemName: "quote.opening").foregroundStyle(theme.accent)
                        Text(fault.cue).font(theme.font(.subheadline, weight: .semibold))
                    }
                    .padding(10)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(theme.accent.opacity(0.1), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
                if !fault.drill.isEmpty {
                    Label {
                        Text(fault.drill).font(theme.font(.footnote))
                    } icon: {
                        Image(systemName: "figure.cooldown").foregroundStyle(theme.accentSecondary)
                    }
                }
                if let onDrill {
                    Button {
                        Haptics.success()
                        onDrill()
                    } label: {
                        Label(drilledToday ? T("faults.drilled") : T("faults.drill"),
                              systemImage: drilledToday ? "checkmark.circle.fill" : "plus.circle")
                    }
                    .buttonStyle(.secondary)
                    .disabled(drilledToday)
                }
            }
        }
    }
}

struct SeverityTag: View {
    let severity: String

    var body: some View {
        Text(title)
            .font(.caption2.weight(.bold))
            .foregroundStyle(color)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(color.opacity(0.14), in: Capsule())
    }

    private var title: String {
        switch severity {
        case "high": return T("severity.high")
        case "medium": return T("severity.medium")
        default: return T("severity.low")
        }
    }

    private var color: Color {
        switch severity {
        case "high": return .red
        case "medium": return .orange
        default: return .blue
        }
    }
}

/// Kleiner Punkte-Ring (0 bis 100).
struct ScoreRing: View {
    @Environment(\.theme) private var theme
    let score: Int
    var size: CGFloat = 54

    var body: some View {
        ZStack {
            ProgressRing(progress: Double(score) / 100, lineWidth: size / 9)
            Text("\(score)").font(.system(size: size * 0.32, weight: .bold, design: theme.fontDesign).monospacedDigit())
        }
        .frame(width: size, height: size)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("score.a11y", score))
    }
}

/// Deutlicher Hinweis bei Schmerzen: abbrechen und abklären lassen.
struct PainCard: View {
    @Environment(\.theme) private var theme
    let text: String

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: "hand.raised.fill")
                .font(.title2)
                .foregroundStyle(.red)
            VStack(alignment: .leading, spacing: 4) {
                Text(T("pain.title")).font(theme.heading(.headline))
                Text(text).font(theme.font(.subheadline))
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.red.opacity(0.1), in: RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous))
        .accessibilityElement(children: .combine)
    }
}

/// Kurze Anleitung, wie das Handy aufgestellt wird: seitlich, auf Hüfthöhe, ganzer Körper im Bild.
struct SetupGuide: View {
    @Environment(\.theme) private var theme
    let exercise: Exercise?

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 14) {
                Image(systemName: "iphone")
                    .font(.system(size: 30, weight: .semibold))
                    .foregroundStyle(theme.accent)
                Image(systemName: "arrow.right")
                    .foregroundStyle(.secondary)
                Text(T("setup.distance")).font(.caption.weight(.semibold)).foregroundStyle(.secondary)
                Image(systemName: "arrow.left")
                    .foregroundStyle(.secondary)
                Image(systemName: exercise?.symbol ?? "figure.strengthtraining.functional")
                    .font(.system(size: 34, weight: .semibold))
                    .foregroundStyle(theme.accentSecondary)
            }
            .frame(maxWidth: .infinity)
            step("1.circle.fill", T("setup.1"))
            step("2.circle.fill", T("setup.2"))
            step("3.circle.fill", exercise?.checkpoint ?? T("setup.3"))
        }
    }

    private func step(_ icon: String, _ text: String) -> some View {
        Label {
            Text(text).font(theme.font(.subheadline))
        } icon: {
            Image(systemName: icon).foregroundStyle(theme.accent)
        }
    }
}
