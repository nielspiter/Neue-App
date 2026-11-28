import SwiftUI
import PhotoCore

/// Vorschaubild eines Fundstücks; ohne Foto das Symbol der Kategorie auf Messing-Grund.
struct FindThumb: View {
    @Environment(\.theme) private var theme
    let data: Data?
    var symbol: String = "shippingbox.fill"
    var size: CGFloat = 56

    var body: some View {
        Group {
            if let data, let image = UIImage(data: data) {
                Image(uiImage: image).resizable().scaledToFill()
            } else {
                ZStack {
                    LinearGradient(colors: [AppRecipe.brass.opacity(0.35), theme.accent.opacity(0.25)],
                                   startPoint: .topLeading, endPoint: .bottomTrailing)
                    Image(systemName: symbol)
                        .font(.system(size: size * 0.4, weight: .semibold))
                        .foregroundStyle(theme.accent)
                }
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: max(6, theme.cornerRadius - 4), style: .continuous))
        .accessibilityHidden(true)
    }
}

/// Wertspanne als Hauptangabe ("180–380 €"), darunter der realistische Wert. Bewusst Spanne statt Einzelpreis.
struct ValueRange: View {
    @Environment(\.theme) private var theme
    let estimate: PriceEstimate
    var large = true

    var body: some View {
        let value = estimate.normalized
        VStack(alignment: .leading, spacing: 2) {
            Text(Money.range(value))
                .font(.system(large ? .largeTitle : .headline, design: .serif, weight: .heavy))
                .monospacedDigit()
                .foregroundStyle(theme.accent)
                .minimumScaleFactor(0.6)
                .lineLimit(1)
            if large {
                Text(T("value.typical", Money.format(value.typical, currency: value.currency)))
                    .font(theme.font(.subheadline))
                    .foregroundStyle(.secondary)
            }
        }
        .accessibilityElement(children: .combine)
    }
}

/// Zeitleiste von 1600 bis heute mit markierter Datierung.
struct EraBar: View {
    @Environment(\.theme) private var theme
    let period: Period

    private let start = 1600.0
    private var end: Double { Double(Calendar.current.component(.year, from: .now)) }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            GeometryReader { geo in
                let width = geo.size.width
                let from = position(Double(min(period.yearFrom, period.yearTo)), width)
                let to = position(Double(max(period.yearFrom, period.yearTo)), width)
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.secondary.opacity(0.18)).frame(height: 6)
                    ForEach([1700.0, 1800, 1900, 2000], id: \.self) { year in
                        Rectangle().fill(Color.secondary.opacity(0.35)).frame(width: 1, height: 12)
                            .offset(x: position(year, width))
                    }
                    Capsule().fill(AppRecipe.brass)
                        .frame(width: max(10, to - from), height: 10)
                        .offset(x: min(from, width - 10))
                }
                .frame(height: 14)
            }
            .frame(height: 14)
            HStack {
                Text(verbatim: "1600"); Spacer(); Text(verbatim: "1800"); Spacer(); Text(T("era.today"))
            }
            .font(theme.font(.caption2))
            .foregroundStyle(.secondary)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(period.label)
    }

    private func position(_ year: Double, _ width: CGFloat) -> CGFloat {
        CGFloat((min(max(year, start), end) - start) / (end - start)) * width
    }
}

/// Flohmarkt-Urteil als farbiges Band.
struct VerdictBanner: View {
    @Environment(\.theme) private var theme
    let verdict: Valuation.Verdict
    let asking: Double
    let offer: Double
    let currency: String

    var tint: Color {
        switch verdict {
        case .bargain: return .green
        case .fair: return .teal
        case .pricey: return .orange
        case .tooExpensive: return .red
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                Image(systemName: verdict.symbol).font(.title2)
                VStack(alignment: .leading, spacing: 2) {
                    Text(verdict.title).font(theme.heading(.title3))
                    Text(T("flea.asking", Money.format(asking, currency: currency)))
                        .font(theme.font(.subheadline, weight: .semibold))
                }
            }
            .foregroundStyle(tint)
            Text(verdict.detail).font(theme.font(.subheadline)).fixedSize(horizontal: false, vertical: true)
            if verdict != .bargain {
                Label(T("flea.offer", Money.format(offer, currency: currency)), systemImage: "bubble.left.fill")
                    .font(theme.font(.subheadline, weight: .semibold))
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(tint.opacity(0.12), in: RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous).stroke(tint.opacity(0.5), lineWidth: 1.5))
        .accessibilityElement(children: .combine)
    }
}

/// Kleine Stufen-Anzeige ("Merkmale prüfen", "Mappe fertig" …).
struct StageLabel: View {
    @Environment(\.theme) private var theme
    let find: Find

    var body: some View {
        let stage = Valuation.stage(of: find)
        let (text, icon, tint): (String, String, Color) = {
            if let decision = find.decision { return (decision.title, decision.symbol, .green) }
            switch stage {
            case .estimated: return (T("stage.estimated"), "magnifyingglass", .secondary)
            case .checked: return (T("stage.checked"), "checklist.checked", AppRecipe.brass)
            case .documented: return (T("stage.documented"), "folder.fill", theme.accent)
            case .appraised: return (T("stage.appraised"), "building.columns.fill", .blue)
            case .decided: return (T("stage.decided"), "checkmark.seal.fill", .green)
            }
        }()
        Label(text, systemImage: icon)
            .font(theme.font(.caption, weight: .semibold))
            .foregroundStyle(tint)
    }
}

/// Zeile eines Stücks in Listen.
struct FindRow: View {
    @Environment(\.theme) private var theme
    let find: Find

    var body: some View {
        HStack(spacing: 14) {
            FindThumb(data: find.photo, symbol: find.analysis?.object.categorySymbol ?? "shippingbox.fill", size: 54)
            VStack(alignment: .leading, spacing: 4) {
                Text(find.title).font(theme.font(.headline, weight: .semibold)).lineLimit(2)
                if let period = find.analysis?.period.label, !period.isEmpty {
                    Text(period).font(theme.font(.subheadline)).foregroundStyle(.secondary).lineLimit(1)
                }
                StageLabel(find: find)
            }
            Spacer(minLength: 4)
            VStack(alignment: .trailing, spacing: 2) {
                if find.appraisedValue > 0 {
                    Text(Money.format(find.appraisedValue, currency: currency))
                        .font(theme.font(.subheadline, weight: .bold)).monospacedDigit()
                    Text(T("row.appraised")).font(theme.font(.caption2)).foregroundStyle(.secondary)
                } else if let value = find.analysis?.value {
                    Text(Money.range(value)).font(theme.font(.subheadline, weight: .bold)).monospacedDigit()
                        .foregroundStyle(theme.accent)
                    Text(T("row.estimate")).font(theme.font(.caption2)).foregroundStyle(.secondary)
                }
            }
        }
        .padding(.vertical, 4)
        .accessibilityElement(children: .combine)
    }

    private var currency: String { find.analysis?.value.normalized.currency ?? "EUR" }
}

/// Überschrift im Katalog-Stil: Kapitälchen-Zeile mit feiner Linie.
struct CatalogHeading: View {
    @Environment(\.theme) private var theme
    let title: String

    init(_ title: String) { self.title = title }

    var body: some View {
        HStack(spacing: 10) {
            Text(title.uppercased())
                .font(theme.font(.caption, weight: .bold))
                .tracking(1.6)
                .foregroundStyle(AppRecipe.brass)
            Rectangle().fill(AppRecipe.brass.opacity(0.4)).frame(height: 1)
        }
        .padding(.top, 6)
        .accessibilityAddTraits(.isHeader)
    }
}

extension Certainty {
    var color: Color {
        switch self {
        case .high: return .green
        case .medium: return AppRecipe.brass
        case .low: return .orange
        }
    }
}

/// Kleines Abzeichen „Bestimmung: sicher / wahrscheinlich / unklar“.
struct CertaintyTag: View {
    @Environment(\.theme) private var theme
    let label: String
    let certainty: Certainty

    var body: some View {
        Label("\(label): \(certainty.title)", systemImage: certainty.symbol)
            .font(theme.font(.caption, weight: .bold))
            .foregroundStyle(certainty.color)
            .padding(.horizontal, 10).padding(.vertical, 5)
            .background(certainty.color.opacity(0.12), in: Capsule())
    }
}

/// Woran das Stück erkannt wurde, mit Sicherheitsstufe der Bestimmung.
struct IdentityNote: View {
    @Environment(\.theme) private var theme
    let identification: Identification

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            CertaintyTag(label: T("certainty.identity"), certainty: Certainty(identification.confidence))
            if !identification.reason.isEmpty {
                Text(T("identity.because", identification.reason))
                    .font(theme.font(.subheadline))
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .accessibilityElement(children: .combine)
    }
}

/// Herkunft und Sicherheit des Wertes: KI-Schätzung, Grundlage, Händlerpreis zum Vergleich.
struct ValueEvidence: View {
    @Environment(\.theme) private var theme
    let analysis: AntiqueAnalysis

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                CertaintyTag(label: T("certainty.value"), certainty: Certainty(analysis.valueConfidence))
                Text(T("value.aiEstimate")).font(theme.font(.caption, weight: .semibold)).foregroundStyle(.secondary)
            }
            if let basis = analysis.valueBasis, !basis.isEmpty {
                Text(basis).font(theme.font(.footnote)).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if let dealer = analysis.dealerPrice, dealer.high > 0 {
                let currency = analysis.value.normalized.currency
                VStack(alignment: .leading, spacing: 2) {
                    KeyValueRow(T("value.dealer"),
                                value: "\(Money.format(min(dealer.low, dealer.high), currency: currency))–\(Money.format(max(dealer.low, dealer.high), currency: currency))",
                                systemImage: "storefront")
                    Text(T("value.dealer.hint")).font(theme.font(.caption)).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }
}
