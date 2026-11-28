import SwiftUI
import PhotoCore

/// Neutrale Skala von 5 bis 40 % mit der geschätzten Spanne. Bewusst ohne "Ideal"-Zonen.
struct BodyFatScale: View {
    @Environment(\.theme) private var theme
    let range: BodyFatRange
    private let minValue: Double = 5
    private let maxValue: Double = 40

    var body: some View {
        VStack(spacing: 6) {
            GeometryReader { geo in
                let width = geo.size.width
                let start = position(range.low) * width
                let end = position(range.high) * width
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.secondary.opacity(0.15))
                    Capsule()
                        .fill(theme.gradient)
                        .frame(width: max(end - start, 14))
                        .offset(x: start)
                }
            }
            .frame(height: 14)
            HStack {
                Text("\(Int(minValue)) %")
                Spacer()
                Text(T("bf.scale.caption"))
                Spacer()
                Text("\(Int(maxValue)) %")
            }
            .font(.caption2)
            .foregroundStyle(.secondary)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("bf.a11y", range.text))
    }

    private func position(_ value: Double) -> Double {
        min(max((value - minValue) / (maxValue - minValue), 0), 1)
    }
}

/// Balken je Muskelgruppe (1 bis 10), optional mit früherem Wert zum Vergleich.
struct RegionBar: View {
    @Environment(\.theme) private var theme
    let region: String
    let score: Double
    var previous: Double?
    var comment: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 10) {
                Image(systemName: BodyRegion.symbol(for: region))
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(theme.accent)
                    .frame(width: 26)
                Text(BodyRegion.title(for: region)).font(theme.font(.subheadline, weight: .semibold))
                Spacer()
                if let previous, score - previous != 0 {
                    let delta = score - previous
                    Text((delta > 0 ? "+" : "") + delta.formatted(.number.precision(.fractionLength(0...1))))
                        .font(.caption.weight(.bold).monospacedDigit())
                        .foregroundStyle(delta > 0 ? theme.accent : .secondary)
                }
                Text(score.formatted(.number.precision(.fractionLength(0...1))) + "/10")
                    .font(.subheadline.monospacedDigit())
                    .foregroundStyle(.secondary)
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.secondary.opacity(0.14))
                    if let previous {
                        Capsule().fill(Color.secondary.opacity(0.35))
                            .frame(width: geo.size.width * min(previous / 10, 1))
                    }
                    Capsule().fill(theme.gradient)
                        .frame(width: geo.size.width * min(score / 10, 1))
                        .opacity(previous == nil ? 1 : 0.9)
                }
            }
            .frame(height: 8)
            if let comment, !comment.isEmpty {
                Text(comment).font(theme.font(.caption)).foregroundStyle(.secondary)
            }
        }
        .accessibilityElement(children: .combine)
    }
}

/// Trainings-Schwerpunkt mit Übungen.
struct FocusCard: View {
    @Environment(\.theme) private var theme
    let focus: FocusArea
    var index: Int

    var body: some View {
        Card {
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 12) {
                    Text("\(index)")
                        .font(theme.heading(.headline))
                        .foregroundStyle(theme.onAccent)
                        .frame(width: 34, height: 34)
                        .background(theme.gradient, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                    VStack(alignment: .leading, spacing: 2) {
                        Text(BodyRegion.title(for: focus.region)).font(theme.heading(.headline))
                        if !focus.why.isEmpty {
                            Text(focus.why).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                        }
                    }
                }
                if !focus.exercises.isEmpty {
                    FlowLayout(spacing: 8) {
                        ForEach(focus.exercises, id: \.self) { exercise in
                            Chip(exercise, systemImage: "figure.strengthtraining.functional")
                        }
                    }
                }
            }
        }
    }
}

/// Behutsamer Hinweis: kein weiteres Definieren, ärztliche Begleitung und Hilfe-Adressen.
struct CareCard: View {
    @Environment(\.theme) private var theme
    let text: String
    @State private var showHelp = false

    var body: some View {
        Card {
            VStack(alignment: .leading, spacing: 10) {
                Label(T("care.title"), systemImage: "heart.fill")
                    .font(theme.heading(.headline))
                    .foregroundStyle(theme.accent)
                Text(text).font(theme.font(.subheadline))
                Button(T("care.help")) { showHelp = true }
                    .buttonStyle(.secondary)
            }
        }
        .sheet(isPresented: $showHelp) {
            NavigationStack {
                HelpResourcesView()
                    .toolbar {
                        ToolbarItem(placement: .confirmationAction) {
                            Button(T("common.done")) { showHelp = false }
                        }
                    }
            }
        }
    }
}

/// Foto eines Check-ins im Hochformat.
struct CheckInPhoto: View {
    @Environment(\.theme) private var theme
    let data: Data?
    var cornerRadius: CGFloat = 16

    var body: some View {
        Group {
            if let data, let image = UIImage(data: data) {
                Image(uiImage: image).resizable().scaledToFill()
            } else {
                ZStack {
                    theme.accent.opacity(0.12)
                    Image(systemName: "figure.stand").font(.title).foregroundStyle(theme.accent)
                }
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
        .accessibilityHidden(true)
    }
}

extension Date {
    var shortDay: String { formatted(.dateTime.day().month(.abbreviated)) }
}
