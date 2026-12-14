import SwiftUI
import PhotoCore

extension Urgency {
    var tint: Color {
        switch self {
        case .observe: return Style.ok
        case .actSoon: return Style.warn
        case .actNow: return Style.bad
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

/// Kleine Überschrift in Schreibmaschinenschrift (Grundstil Kreidekreis), wie die Beschriftung auf einem Protokollblatt.
struct ReportLabel: View {
    let text: String
    var tint: Color?

    var body: some View {
        MonoLabel(text: text, tint: tint ?? Style.mute)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Dringlichkeit als Stempel mit Stufen-Treppe, darunter Begründung und, falls nötig, ein Satz zur Entwicklung.
struct UrgencyLine: View {
    let level: Urgency
    let reason: String
    var trendNote: String? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            UrgencyMark(level: level, large: true)
            Text([reason, trendNote].compactMap { $0 }.joined(separator: " "))
                .font(Style.text(15, relativeTo: .subheadline)).foregroundStyle(Style.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}

/// Stufe als kleiner Stempel.
struct UrgencyPill: View {
    let level: Urgency

    var body: some View {
        Stamp(text: level.title, tint: level.tint)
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
                Text(AreaText.label(areaCm2, measured: measured))
                    .font(theme.heading(.title2))
                    .monospacedDigit()
                    .minimumScaleFactor(0.7)
                    .lineLimit(1)
                Text(measured ? T("area.source.self") : T("area.source.photo")).font(theme.font(.caption)).foregroundStyle(.secondary)
                Spacer()
            }
            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.secondary.opacity(0.14))
                    Capsule()
                        .fill(areaCm2 >= Rules.proAreaCm2 ? Style.bad : Style.accent)
                        .frame(width: max(8, proxy.size.width * AreaText.shareOfLimit(areaCm2)))
                }
            }
            .frame(height: 8)
            HStack {
                Text(measured ? AreaText.comparison(areaCm2) : T("area.noScale")).font(theme.font(.footnote)).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer()
                Text(T("area.limit")).font(theme.font(.caption2)).foregroundStyle(.secondary)
            }
            if !measured && AreaText.mayExceedLimit(areaCm2) {
                Label(T("area.nearLimit"), systemImage: "exclamationmark.triangle")
                    .font(theme.font(.footnote)).foregroundStyle(Style.warn)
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
                                .fill(index == 0 ? Style.accent : Style.mute.opacity(0.6))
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

/// Abschnitt mit Gutachten-Überschrift: Haarlinie statt Karte (Grundstil Kreidekreis).
struct ReportCard<Content: View>: View {
    let title: String
    var tint: Color?
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Hairline()
            ReportLabel(text: title, tint: tint)
            content()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Nummerierte Schritte: große violette Ziffer, Text daneben, Haarlinie dazwischen.
struct NumberedList: View {
    let items: [String]

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(items.enumerated()), id: \.offset) { index, item in
                VStack(alignment: .leading, spacing: 0) {
                    HStack(alignment: .firstTextBaseline, spacing: 10) {
                        Text("\(index + 1)")
                            .font(Style.display(24, relativeTo: .title3))
                            .foregroundStyle(Style.accent)
                            .frame(minWidth: 24, alignment: .leading)
                            .accessibilityHidden(true)
                        Text(item).font(Style.text(16)).foregroundStyle(Style.ink)
                            .fixedSize(horizontal: false, vertical: true)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .layoutPriority(1)
                    }
                    .padding(.vertical, 8)
                    .accessibilityElement(children: .combine)
                    if index < items.count - 1 { Hairline() }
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
                        .foregroundStyle(tint ?? Style.accent)
                        .frame(width: 14)
                    Text(item).font(theme.font(.subheadline)).fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }
}

/// Vorschaubild einer Stelle mit Kreidekreis.
struct SpotThumb: View {
    let photo: Data?
    let kind: FindingKind
    var size: CGFloat = 56

    var body: some View {
        ChalkPhoto(photo: photo, kind: kind, width: size, height: size)
    }
}

extension Growth.Trend {
    /// Entwicklung in Worten, ohne Zentimeter: „wirkt größer“, „unverändert“, „wirkt kleiner“.
    var word: String {
        switch self {
        case .unknown: return T("trend.word.unknown")
        case .growing: return T("trend.word.growing")
        case .stable: return T("trend.word.stable")
        case .shrinking: return T("trend.word.shrinking")
        case .gone: return T("trend.word.gone")
        case .notComparable: return T("trend.word.notComparable")
        }
    }
}

/// Entwicklung in Worten (wirkt größer, unverändert, wirkt kleiner).
struct TrendTag: View {
    let trend: Growth.Trend

    var tint: Color {
        switch trend {
        case .growing: return Style.bad
        case .stable: return Style.warn
        // Kleiner heißt nicht erledigt: nur „Verschwunden“ ist grün, sonst stünde Grün neben „Bald handeln“.
        case .gone: return Style.ok
        case .shrinking, .unknown, .notComparable: return Style.mute
        }
    }

    var body: some View {
        Text(trend.word)
            .font(Style.text(14, relativeTo: .subheadline, bold: true))
            .foregroundStyle(tint)
    }
}

/// Raum groß, die Stelle klein darunter (bis zu zwei Zeilen statt abgeschnitten).
struct SpotTitle: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let spot: Spot

    var body: some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(spot.room.title)
                .font(Style.heading(17)).foregroundStyle(Style.ink).lineLimit(1)
            Text(spot.label.isEmpty ? spot.kind.suspectedTitle : spot.label)
                .font(Style.text(13, relativeTo: .footnote)).foregroundStyle(Style.mute)
                .lineLimit(typeSize.isAccessibilitySize ? nil : 2).fixedSize(horizontal: false, vertical: true)
        }
    }
}

/// Zeile der Wandliste (Grundstil Kreidekreis): Foto mit Kreidekreis, Raum und Stelle, Stempel mit Stufen-Treppe;
/// rechts die Entwicklung in Worten und seit wann die Stelle beobachtet wird. Keine Zentimeter.
struct SpotRow: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let spot: Spot

    private var level: Urgency? {
        guard !spot.isResolved, let analysis = spot.latestAnalysis else { return nil }
        return Rules.urgency(analysis, sensitive: AppRecipe.isSensitive)
    }

    private var since: String {
        T("spot.since", spot.createdAt.formatted(.dateTime.day().month(.abbreviated).locale(AppLanguage.locale)))
    }

    @ViewBuilder private var status: some View {
        VStack(alignment: typeSize.isAccessibilitySize ? .leading : .trailing, spacing: 2) {
            if spot.isResolved {
                Text(T("spot.resolved")).font(Style.text(14, relativeTo: .subheadline, bold: true)).foregroundStyle(Style.ok)
            } else {
                Text(spot.trend.word)
                    .font(Style.text(14, relativeTo: .subheadline, bold: true))
                    .foregroundStyle(level?.tint ?? Style.mute)
                    .multilineTextAlignment(typeSize.isAccessibilitySize ? .leading : .trailing)
            }
            Text(since).font(Style.text(13, relativeTo: .footnote)).foregroundStyle(Style.mute)
            if spot.isCheckDue {
                Text(T("spot.due")).font(Style.label(11, relativeTo: .caption2)).foregroundStyle(Style.accent)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    var body: some View {
        HStack(alignment: .center, spacing: 14) {
            if !typeSize.isAccessibilitySize {
                SpotThumb(photo: spot.latest?.photo, kind: spot.kind, size: 64)
            }
            VStack(alignment: .leading, spacing: 6) {
                SpotTitle(spot: spot)
                if let level { UrgencyMark(level: level) }
                if typeSize.isAccessibilitySize { status }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            if !typeSize.isAccessibilitySize {
                status.frame(maxWidth: 110, alignment: .trailing)
            }
        }
        .padding(.vertical, 13)
        .overlay(alignment: .bottom) { Hairline() }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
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
