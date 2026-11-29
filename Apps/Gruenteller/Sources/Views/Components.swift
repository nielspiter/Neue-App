import SwiftUI
import PhotoCore

/// "Nährstoff-Blüte": sechs Blätter um das Foto, jedes so lang wie der Anteil am Tagesziel.
struct NutrientFlower: View {
    /// Anteil je Nährstoff (1 = Tagesziel), wird bei 1 gekappt.
    let ratios: [Nutrient: Double]
    var image: UIImage?
    var size: CGFloat = 260

    @State private var grown = false

    var body: some View {
        let inner = size * 0.27
        ZStack {
            ForEach(Array(Nutrient.allCases.enumerated()), id: \.element) { index, nutrient in
                let ratio = min(max(ratios[nutrient] ?? 0, 0), 1)
                PetalShape(index: index, count: Nutrient.allCases.count, innerRadius: inner, fraction: 1)
                    .fill(nutrient.tint.opacity(0.12))
                PetalShape(index: index, count: Nutrient.allCases.count, innerRadius: inner, fraction: grown ? max(ratio, 0.04) : 0.04)
                    .fill(nutrient.tint.gradient)
            }
            Group {
                if let image {
                    Image(uiImage: image).resizable().scaledToFill()
                } else {
                    Image(systemName: "leaf.fill").font(.system(size: inner * 0.7)).foregroundStyle(.white)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(Color.green.gradient)
                }
            }
            .frame(width: inner * 2 - 8, height: inner * 2 - 8)
            .clipShape(Circle())
            .overlay(Circle().stroke(.background, lineWidth: 4))
            ForEach(Array(Nutrient.allCases.enumerated()), id: \.element) { index, nutrient in
                let angle = PetalShape.midAngle(index: index, count: Nutrient.allCases.count)
                Image(systemName: nutrient.systemImage)
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 24, height: 24)
                    .background(nutrient.tint, in: Circle())
                    .offset(x: cos(angle.radians) * (size / 2 + 2), y: sin(angle.radians) * (size / 2 + 2))
            }
        }
        .frame(width: size + 28, height: size + 28)
        .onAppear { withAnimation(.spring(response: 0.9, dampingFraction: 0.75).delay(0.15)) { grown = true } }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Nutrient.allCases.map { "\($0.title): \(T("level.\(NutrientInsight.level(for: ratios[$0] ?? 0).rawValue)"))" }.joined(separator: ", "))
    }
}

/// Ein Blatt der Blüte (Ringsegment).
struct PetalShape: Shape {
    let index: Int
    let count: Int
    let innerRadius: CGFloat
    var fraction: CGFloat

    var animatableData: CGFloat {
        get { fraction }
        set { fraction = newValue }
    }

    static func midAngle(index: Int, count: Int) -> Angle {
        .degrees(-90 + 360 / Double(count) * (Double(index) + 0.5))
    }

    func path(in rect: CGRect) -> Path {
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let outerMax = min(rect.width, rect.height) / 2 - 14
        let outer = innerRadius + (outerMax - innerRadius) * fraction
        let step = 360 / Double(count)
        let gap = 3.0
        let start = Angle.degrees(-90 + step * Double(index) + gap / 2)
        let end = Angle.degrees(-90 + step * Double(index + 1) - gap / 2)
        var path = Path()
        path.addArc(center: center, radius: outer, startAngle: start, endAngle: end, clockwise: false)
        path.addArc(center: center, radius: innerRadius, startAngle: end, endAngle: start, clockwise: true)
        path.closeSubpath()
        return path
    }
}

/// Ampel-Licht eines Nährstoffs für die Wochen-Ansicht.
struct NutrientLight: View {
    @Environment(\.theme) private var theme
    let coverage: Coverage
    /// Tagesziel; wenn gesetzt, steht unter dem Licht, was im Schnitt noch fehlt.
    var target: Double = 0

    private var missingText: String? {
        guard target > 0, coverage.nutrient.photoEstimable, coverage.light == .yellow || coverage.light == .red else { return nil }
        return T("week.missing", coverage.nutrient.estimate(target - coverage.averagePerDay))
    }

    var body: some View {
        VStack(spacing: 8) {
            ZStack {
                Circle()
                    .fill(coverage.light.color.gradient)
                    .shadow(color: coverage.light == .empty ? .clear : coverage.light.color.opacity(0.45), radius: 10, y: 3)
                Image(systemName: coverage.nutrient.systemImage)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(.white)
            }
            .frame(width: 58, height: 58)
            Text(coverage.nutrient.title)
                .font(theme.font(.caption, weight: .semibold))
                .lineLimit(1)
                .minimumScaleFactor(0.8)
            Text(coverage.light.shortLabel)
                .font(.caption2.weight(.semibold))
                .foregroundStyle(.secondary)
            if let missingText {
                Text(missingText)
                    .font(.caption2.monospacedDigit())
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .minimumScaleFactor(0.8)
            }
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(coverage.nutrient.title): \(coverage.light.label)")
    }
}

/// Schmaler Balken für den Anteil am Tagesziel.
struct ShareBar: View {
    let ratio: Double
    let tint: Color

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(tint.opacity(0.15))
                Capsule().fill(tint.gradient).frame(width: max(geo.size.width * min(ratio, 1), 4))
            }
        }
        .frame(height: 7)
    }
}

/// Vorschaubild eines Tellers.
struct PlateThumb: View {
    @Environment(\.theme) private var theme
    let data: Data?
    var size: CGFloat = 52

    var body: some View {
        Group {
            if let data, let image = UIImage(data: data) {
                Image(uiImage: image).resizable().scaledToFill()
            } else {
                ZStack {
                    theme.accent.opacity(0.14)
                    Image(systemName: "leaf.fill").foregroundStyle(theme.accent)
                }
            }
        }
        .frame(width: size, height: size)
        .clipShape(Circle())
    }
}

/// Zeile eines Tellers mit den sechs Nährstoffen als Punkte.
struct PlateRow: View {
    @Environment(\.theme) private var theme
    @Environment(TargetsStore.self) private var targetsStore
    let plate: Plate

    var body: some View {
        Card(padding: 12) {
            HStack(spacing: 12) {
                PlateThumb(data: plate.photo)
                VStack(alignment: .leading, spacing: 5) {
                    HStack(spacing: 6) {
                        Text(plate.name).font(theme.font(.subheadline, weight: .semibold)).lineLimit(1)
                        if plate.veganStatus != "vegan" {
                            Image(systemName: "exclamationmark.circle.fill").foregroundStyle(.orange)
                                .accessibilityLabel(T("vegan.unsure"))
                        }
                    }
                    if plate.confidence == "low" {
                        Label(T("row.uncertain"), systemImage: "questionmark.circle")
                            .font(.caption2.weight(.semibold))
                            .foregroundStyle(.orange)
                    }
                    HStack(spacing: 5) {
                        ForEach(Nutrient.allCases) { nutrient in
                            let ratio = plate.amounts[nutrient] / max(targetsStore.current.daily[nutrient], 0.0001)
                            Circle()
                                .fill(nutrient.tint.opacity(0.2 + 0.8 * min(ratio * 2.5, 1)))
                                .frame(width: 10, height: 10)
                        }
                        Text(plate.date.formatted(date: .omitted, time: .shortened))
                            .font(.caption2).foregroundStyle(.secondary)
                            .padding(.leading, 4)
                    }
                }
                Spacer(minLength: 4)
                VStack(alignment: .trailing, spacing: 1) {
                    Text(T(plate.confidence == "low" ? "row.protein.approx" : "row.protein",
                           plate.protein.formatted(.number.precision(.fractionLength(0)))))
                        .font(theme.font(.subheadline, weight: .bold)).monospacedDigit()
                    Text(T("nut.protein")).font(.caption2).foregroundStyle(.secondary)
                }
            }
        }
        .accessibilityElement(children: .combine)
    }
}
