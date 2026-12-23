import SwiftUI
import PhotoCore

// Design „Schaufenster“, Verkauf: der kurze Augenblick beim Eintragen und die Schritte bis verkauft.

/// Das Foto gleitet hinaus, die Fläche mit dem Erlös bleibt 0,8 Sekunden stehen. Mit „Bewegung reduzieren“ nur überblendet.
/// Bewusst das ganze Foto statt eines freigestellten Umrisses: Der gelingt bei Alltagsfotos nicht sicher.
struct SoldMoment: View {
    let photo: Data?
    let price: String
    var shape: ItemShape = .wearable
    let onEnd: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var gone = false

    static let slide: Double = 0.45
    static let hold: Double = 0.8
    private static let area = SurfaceColor(light: 0xC9BDFF, dark: 0xC9BDFF)

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                SurfaceStyle.current.background.color.ignoresSafeArea()
                ZStack {
                    RoundedRectangle(cornerRadius: 32, style: .continuous).fill(Self.area.color)
                    Text(verbatim: price).font(.system(size: 88, weight: .light)).tracking(-3)
                        .foregroundStyle(Color(red: 0.067, green: 0.071, blue: 0.086))
                        .lineLimit(1).minimumScaleFactor(0.4).padding(24)
                    PhotoCorner(data: photo, label: nil, kind: .hero, height: 380, shape: shape)
                        .offset(x: gone && !reduceMotion ? proxy.size.width : 0)
                        .opacity(gone && reduceMotion ? 0 : 1)
                }
                .frame(height: 380)
                .padding(.horizontal, 12)
            }
        }
        .accessibilityHidden(true)
        .task {
            try? await Task.sleep(for: .milliseconds(250))
            withAnimation(.easeIn(duration: Self.slide)) { gone = true }
            guard !UserDefaults.standard.bool(forKey: "shotSoldMoment") else { return }
            try? await Task.sleep(for: .seconds(Self.slide + Self.hold))
            withAnimation(.easeOut(duration: 0.2)) { onEnd() }
        }
    }
}

/// Schritte bis verkauft: feste runde Punkte (22 pt, Häkchen 12 pt, unabhängig von der Schriftgröße), der aktuelle betont.
struct PlanSteps: View {
    let steps: [RoadmapStep]

    var body: some View {
        let style = SurfaceStyle.current
        VStack(alignment: .leading, spacing: 14) {
            ForEach(steps) { step in
                HStack(alignment: .top, spacing: 12) {
                    ZStack {
                        Circle().fill(step.state == .done ? style.accentTint.color : Color.clear)
                        Circle().strokeBorder(step.state == .current ? style.accentText.color : style.cardBorder.color,
                                              lineWidth: step.state == .done ? 0 : 2)
                        if step.state == .done {
                            Image(systemName: "checkmark").font(.system(size: 12, weight: .bold)).foregroundStyle(style.accentTextOnTint.color)
                        }
                    }
                    .frame(width: 22, height: 22)
                    .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(step.title).font(.body.weight(step.state == .current ? .semibold : .regular))
                            .foregroundStyle(step.state == .upcoming ? style.secondaryText.color : style.primaryText.color)
                        if step.state == .current {
                            Text(step.detail).font(.subheadline).foregroundStyle(style.secondaryText.color)
                        }
                    }
                    .fixedSize(horizontal: false, vertical: true)
                }
                .accessibilityElement(children: .combine)
                .accessibilityValue(step.state == .done ? T("steps.done") : "")
                .accessibilityAddTraits(step.state == .current ? .isSelected : [])
            }
        }
        .padding(.vertical, 8)
    }
}
