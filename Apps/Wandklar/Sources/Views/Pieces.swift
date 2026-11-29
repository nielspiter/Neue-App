import SwiftUI
import PhotoCore

extension Urgency {
    var tint: Color {
        switch self {
        case .observe: return .teal
        case .actSoon: return .orange
        case .actNow: return .red
        }
    }

    var symbol: String {
        switch self {
        case .observe: return "eye.fill"
        case .actSoon: return "clock.fill"
        case .actNow: return "exclamationmark.triangle.fill"
        }
    }
}

/// Kleine Überschrift in Großbuchstaben mit Linie, wie in einem Gutachten.
struct ReportLabel: View {
    @Environment(\.theme) private var theme
    let text: String
    var tint: Color?

    var body: some View {
        HStack(spacing: 8) {
            Text(text.uppercased())
                .font(.system(.caption2, design: .default, weight: .bold))
                .tracking(1.4)
                .foregroundStyle(tint ?? theme.accent)
            Rectangle().fill((tint ?? theme.accent).opacity(0.35)).frame(height: 1)
        }
        .accessibilityAddTraits(.isHeader)
    }
}

/// Drei Stufen nebeneinander, die aktuelle ist gefüllt.
struct UrgencyScale: View {
    @Environment(\.theme) private var theme
    let level: Urgency

    var body: some View {
        HStack(spacing: 6) {
            ForEach(Urgency.allCases, id: \.self) { step in
                let active = step == level
                VStack(alignment: .leading, spacing: 4) {
                    Image(systemName: step.symbol).font(.system(size: 13, weight: .bold))
                    Text(step.title)
                        .font(theme.font(.caption, weight: active ? .bold : .regular))
                        .lineLimit(2)
                        .minimumScaleFactor(0.8)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(10)
                .frame(maxWidth: .infinity, minHeight: 62, alignment: .topLeading)
                .foregroundStyle(active ? Color.white : Color.secondary)
                .background(
                    RoundedRectangle(cornerRadius: 6, style: .continuous)
                        .fill(active ? step.tint : Color.secondary.opacity(0.08))
                )
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("a11y.urgency", level.title))
    }
}

/// Fläche mit Leiste bis zur 0,5-m²-Grenze.
struct AreaMeter: View {
    @Environment(\.theme) private var theme
    let areaCm2: Double
    /// Vom Nutzer nachgemessen: genaue Zahl statt Spanne, keine Warnung "könnte größer sein".
    var measured: Bool = false

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline) {
                Text(measured ? AreaText.value(areaCm2) : AreaText.range(areaCm2))
                    .font(theme.heading(.title2))
                    .monospacedDigit()
                    .minimumScaleFactor(0.7)
                    .lineLimit(1)
                Text(measured ? T("area.measured") : T("area.estimate")).font(theme.font(.caption)).foregroundStyle(.secondary)
                Spacer()
            }
            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.secondary.opacity(0.14))
                    Capsule()
                        .fill(areaCm2 >= Rules.proAreaCm2 ? Color.red : theme.accent)
                        .frame(width: max(8, proxy.size.width * AreaText.shareOfLimit(areaCm2)))
                }
            }
            .frame(height: 8)
            HStack {
                Text(AreaText.comparison(areaCm2)).font(theme.font(.footnote)).foregroundStyle(.secondary)
                Spacer()
                Text(T("area.limit")).font(theme.font(.caption2)).foregroundStyle(.secondary)
            }
            if !measured && AreaText.mayExceedLimit(areaCm2) {
                Label(T("area.nearLimit"), systemImage: "exclamationmark.triangle")
                    .font(theme.font(.footnote)).foregroundStyle(.orange)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .accessibilityElement(children: .combine)
    }
}

/// Ursachen als waagrechte Balken in Prozent.
struct CauseBars: View {
    @Environment(\.theme) private var theme
    let ranked: [CauseCheck.Ranked]

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            ForEach(Array(ranked.prefix(4).enumerated()), id: \.offset) { index, item in
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Label(item.cause.title, systemImage: item.cause.symbol)
                            .font(theme.font(.subheadline, weight: index == 0 ? .bold : .regular))
                        Spacer()
                        Text(item.level.title).font(theme.font(.subheadline, weight: .semibold))
                            .foregroundStyle(item.level == .unlikely ? .secondary : .primary)
                    }
                    GeometryReader { proxy in
                        ZStack(alignment: .leading) {
                            Rectangle().fill(Color.secondary.opacity(0.12))
                            Rectangle()
                                .fill(index == 0 ? theme.accent : theme.accentSecondary.opacity(0.7))
                                .frame(width: proxy.size.width * CGFloat(item.level.fraction))
                        }
                    }
                    .frame(height: 6)
                    .clipShape(RoundedRectangle(cornerRadius: 2))
                }
                .accessibilityElement(children: .combine)
            }
        }
    }
}

/// Karte mit Gutachten-Überschrift.
struct ReportCard<Content: View>: View {
    let title: String
    var tint: Color?
    @ViewBuilder let content: () -> Content

    var body: some View {
        Card {
            VStack(alignment: .leading, spacing: 12) {
                ReportLabel(text: title, tint: tint)
                content()
            }
        }
    }
}

/// Liste mit Nummern in Quadraten.
struct NumberedList: View {
    @Environment(\.theme) private var theme
    let items: [String]

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            ForEach(Array(items.enumerated()), id: \.offset) { index, item in
                HStack(alignment: .top, spacing: 10) {
                    Text("\(index + 1)")
                        .font(.system(.caption, design: .default, weight: .bold))
                        .foregroundStyle(theme.onAccent)
                        .frame(width: 22, height: 22)
                        .background(theme.accent, in: RoundedRectangle(cornerRadius: 4))
                    Text(item).font(theme.font(.subheadline)).fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }
}

/// Liste mit Symbolen.
struct BulletList: View {
    @Environment(\.theme) private var theme
    let items: [String]
    var symbol = "minus"
    var tint: Color?

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ForEach(items, id: \.self) { item in
                HStack(alignment: .firstTextBaseline, spacing: 10) {
                    Image(systemName: symbol)
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(tint ?? theme.accent)
                        .frame(width: 14)
                    Text(item).font(theme.font(.subheadline)).fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }
}

/// Vorschaubild einer Stelle.
struct SpotThumb: View {
    @Environment(\.theme) private var theme
    let photo: Data?
    let kind: FindingKind
    var size: CGFloat = 56

    var body: some View {
        Group {
            if let photo, let image = UIImage(data: photo) {
                Image(uiImage: image).resizable().scaledToFill()
            } else {
                ZStack {
                    theme.accent.opacity(0.12)
                    Image(systemName: kind.symbol).font(.system(size: size * 0.36)).foregroundStyle(theme.accent)
                }
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
        .accessibilityHidden(true)
    }
}

/// Schild mit Entwicklung (wächst, gleich, kleiner).
struct TrendTag: View {
    @Environment(\.theme) private var theme
    let trend: Growth.Trend

    var tint: Color {
        switch trend {
        case .growing: return .red
        case .stable: return .orange
        case .shrinking, .gone: return .green
        case .unknown: return .secondary
        }
    }

    var body: some View {
        Label(trend.title, systemImage: trend.symbol)
            .font(theme.font(.caption, weight: .semibold))
            .foregroundStyle(tint)
    }
}

/// Zeile einer Stelle in Listen.
struct SpotRow: View {
    @Environment(\.theme) private var theme
    let spot: Spot

    var body: some View {
        HStack(spacing: 12) {
            SpotThumb(photo: spot.latest?.photo, kind: spot.kind)
            VStack(alignment: .leading, spacing: 3) {
                Text(spot.title).font(theme.font(.subheadline, weight: .semibold)).lineLimit(1)
                Text(spot.kind.title).font(theme.font(.caption)).foregroundStyle(.secondary)
                HStack(spacing: 10) {
                    if spot.isResolved {
                        Label(T("spot.resolved"), systemImage: "checkmark.seal.fill")
                            .font(theme.font(.caption, weight: .semibold)).foregroundStyle(.green)
                    } else {
                        TrendTag(trend: spot.trend)
                        if spot.isCheckDue {
                            Label(T("spot.due"), systemImage: "camera.badge.clock")
                                .font(theme.font(.caption, weight: .semibold)).foregroundStyle(theme.accentSecondary)
                        }
                    }
                }
            }
            Spacer(minLength: 0)
            Image(systemName: "chevron.right").font(.caption.weight(.bold)).foregroundStyle(.tertiary)
        }
        .padding(12)
        .cardSurface()
        .contentShape(Rectangle())
    }
}

/// Fläche selbst nachmessen: Breite und Höhe in Zentimetern. Ersetzt die Schätzung aus dem Foto.
struct MeasureSheet: View {
    @Environment(\.theme) private var theme
    @Environment(\.dismiss) private var dismiss
    let onSave: (Double, Double) -> Void

    @State private var width = 20
    @State private var height = 20

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Stepper(value: $width, in: 1...500, step: width < 50 ? 1 : 5) {
                        LabeledContent(T("measure.width"), value: "\(width) cm")
                    }
                    Stepper(value: $height, in: 1...500, step: height < 50 ? 1 : 5) {
                        LabeledContent(T("measure.height"), value: "\(height) cm")
                    }
                    LabeledContent(T("measure.result"), value: AreaText.value(Double(width * height)))
                } footer: {
                    Text(T("measure.footer")).fixedSize(horizontal: false, vertical: true)
                }
            }
            .navigationTitle(T("measure.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("measure.save")) {
                        onSave(Double(width), Double(height))
                        dismiss()
                    }
                }
            }
        }
    }
}
