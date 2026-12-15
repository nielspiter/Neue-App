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
                    Inv.studio
                    Image(systemName: symbol)
                        .font(.system(size: size * 0.4, weight: .semibold))
                        .foregroundStyle(.secondary)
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
            // Markenzeichen Wertklammer: geschätzte Spanne in offenen Klammern (Abstimmung Claude + Astra).
            // Klein (Listen, Karten) ohne Klammer, damit sie nicht wie Code wirkt (Claude-Prüfer Runde 4).
            if large {
                WertKlammer(text: Money.range(value), size: 44, style: .largeTitle)
            } else {
                Text(Money.range(value)).font(InvFont.wert(19, relativeTo: .headline)).foregroundStyle(Inv.ink)
                    .lineLimit(1).minimumScaleFactor(0.7)
            }
            if large {
                Text(T("value.rangeLabel")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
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
    /// Gemeinsame Aussage aus `Valuation.priceCall` (dieselbe wie in Liste, Statistik, Abzeichen).
    let call: Valuation.PriceCall
    let asking: Double
    let offer: Double
    let currency: String
    /// Bis zu diesem Bereich lohnt sich der Kauf.
    var worthUpTo: PriceEstimate?
    /// Die eine Prüfung, die jetzt am Stand zu tun ist (nur bei „Lohnt sich, wenn echt“).
    var checkNow: String = ""
    var certainty: Certainty = .medium

    var tint: Color { Self.tint(call) }

    static func tint(_ call: Valuation.PriceCall) -> Color {
        switch call {
        case .worth: return .green
        case .worthIfGenuine: return .yellow
        case .leave: return .red
        case .unclear: return .orange
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                Image(systemName: call.symbol).font(.title2).foregroundStyle(tint)
                VStack(alignment: .leading, spacing: 2) {
                    Text(call.title).font(theme.heading(.title3))
                    Text(T("flea.asking", Money.format(asking, currency: currency)))
                        .font(theme.font(.subheadline, weight: .semibold)).foregroundStyle(.secondary)
                }
            }
            Text(call.detail)
                .font(theme.font(.subheadline)).fixedSize(horizontal: false, vertical: true)
            if call == .worthIfGenuine, !checkNow.isEmpty {
                Label(T("verdict.checkNow", checkNow), systemImage: "magnifyingglass")
                    .font(theme.font(.subheadline, weight: .bold))
                    .fixedSize(horizontal: false, vertical: true)
            }
            if call.isGood, let worthUpTo {
                Label(T("flea.worthUpTo", Money.range(worthUpTo)), systemImage: "hand.thumbsup.fill")
                    .font(theme.font(.subheadline, weight: .semibold))
            }
            if call != .unclear {
                CertaintyTag(label: T("certainty.value"), certainty: certainty)
            }
            if call == .leave || call == .worthIfGenuine {
                Label(T("flea.offer", Money.format(offer, currency: currency)), systemImage: "bubble.left.fill")
                    .font(theme.font(.subheadline, weight: .semibold))
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(tint.opacity(0.14), in: RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous).stroke(tint.opacity(0.6), lineWidth: 1.5))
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
                } else if find.checkedValue > 0 {
                    Text(Money.format(find.checkedValue, currency: currency))
                        .font(theme.font(.subheadline, weight: .bold)).monospacedDigit()
                    Text(T("row.checked")).font(theme.font(.caption2)).foregroundStyle(.secondary)
                } else if let analysis = find.analysis, Valuation.isUndetermined(analysis) {
                    Text(T("row.undetermined"))
                        .font(theme.font(.caption, weight: .semibold)).foregroundStyle(.orange)
                } else if let analysis = find.analysis {
                    let unclear = Valuation.isValueUnclear(analysis)
                    Text(Money.range(analysis.value)).font(theme.font(.subheadline, weight: .bold)).monospacedDigit()
                        .foregroundStyle(unclear ? Color.secondary : theme.accent)
                    Text(unclear ? T("row.unclear") : T("row.estimate"))
                        .font(theme.font(.caption2, weight: unclear ? .semibold : .regular))
                        .foregroundStyle(unclear ? Color.orange : .secondary)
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
            // Feldname in Mono wie auf einer Karteikarte, dahinter eine Linie (Grundstil Inventarkarte).
            // Keine Großbuchstaben als Schmuck (Leitfaden, Verbotsliste).
            Text(title)
                .font(InvFont.mono(11, relativeTo: .subheadline))
                .tracking(0.7)
                .foregroundStyle(.secondary)
            Rectangle().fill(Inv.line).frame(height: 1)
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
    var isIdentity = false

    var body: some View {
        Label("\(label): \(isIdentity ? certainty.identityTitle : certainty.title)", systemImage: certainty.symbol)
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
            CertaintyTag(label: T("certainty.identity"), certainty: Certainty(identification.confidence), isIdentity: true)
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
    /// Händlerpreis hier zeigen (im Ergebnis steht er schon in „Drei Märkte“).
    var showsDealer = true

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            CertaintyTag(label: T("certainty.value"), certainty: Certainty(analysis.valueConfidence))
            if let basis = analysis.valueBasis, !basis.isEmpty {
                Text(basis).font(theme.font(.footnote)).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if showsDealer, let dealer = analysis.dealerPrice, dealer.high > 0 {
                let currency = analysis.value.normalized.currency
                VStack(alignment: .leading, spacing: 2) {
                    KeyValueRow(T("value.dealer"),
                                value: "\(Money.format(min(dealer.low, dealer.high), currency: currency))–\(Money.format(max(dealer.low, dealer.high), currency: currency))",
                                systemImage: "storefront")
                    Text(T("value.dealer.hint")).font(theme.font(.caption)).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            if let ladder = analysis.valueByCondition, !ladder.isZero {
                ConditionLadder(ladder: ladder, current: Valuation.conditionStage(analysis.condition),
                                currency: analysis.value.normalized.currency)
            }
        }
    }
}

/// Wert nach Zustand in drei Stufen; die Stufe dieses Stücks ist hervorgehoben.
struct ConditionLadder: View {
    @Environment(\.theme) private var theme
    let ladder: ConditionValues
    let current: String
    let currency: String

    private var rows: [(String, DealerPrice)] {
        [("very_good", ladder.veryGood), ("used", ladder.used), ("damaged", ladder.damaged)]
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(T("ladder.title")).font(theme.font(.subheadline, weight: .semibold))
            ForEach(rows, id: \.0) { key, range in
                let isCurrent = key == current
                HStack {
                    Image(systemName: isCurrent ? "arrowtriangle.right.fill" : "circle")
                        .font(.caption2).foregroundStyle(isCurrent ? theme.accent : .secondary).frame(width: 14)
                    Text(T("ladder.\(key)")).font(theme.font(.subheadline, weight: isCurrent ? .bold : .regular))
                    if isCurrent {
                        Text(T("ladder.this")).font(theme.font(.caption, weight: .semibold)).foregroundStyle(theme.accent)
                    }
                    Spacer()
                    Text(range.high > 0 ? "\(Money.format(range.low, currency: currency))–\(Money.format(range.high, currency: currency))" : "–")
                        .font(theme.font(.subheadline, weight: isCurrent ? .bold : .regular)).monospacedDigit()
                }
                .accessibilityElement(children: .combine)
            }
            Text(T("ladder.hint")).font(theme.font(.caption)).foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(12)
        .background(theme.accent.opacity(0.06), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}

/// „Könnte auch sein“: andere plausible Bestimmungen mit sichtbarem Grund.
struct AlternativesNote: View {
    @Environment(\.theme) private var theme
    let alternatives: [Alternative]

    var body: some View {
        if !alternatives.isEmpty {
            VStack(alignment: .leading, spacing: 6) {
                Label(T("alt.title"), systemImage: "arrow.triangle.swap")
                    .font(theme.font(.subheadline, weight: .semibold))
                ForEach(alternatives, id: \.self) { alt in
                    VStack(alignment: .leading, spacing: 1) {
                        Text(alt.title).font(theme.font(.subheadline))
                        if !alt.why.isEmpty {
                            Text(alt.why).font(theme.font(.footnote)).foregroundStyle(.secondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    .accessibilityElement(children: .combine)
                }
            }
        }
    }
}

/// Genau eine Hauptempfehlung als Kachel im Ergebnis.
struct RecommendationCard: View {
    @Environment(\.theme) private var theme
    let recommendation: Valuation.Recommendation

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: recommendation.symbol)
                .font(.title3.weight(.semibold))
                .foregroundStyle(.white)
                .frame(width: 42, height: 42)
                .background(theme.accent, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
            VStack(alignment: .leading, spacing: 3) {
                Text(T("rec.heading"))
                    .font(theme.font(.subheadline, weight: .semibold)).foregroundStyle(.secondary)
                Text(recommendation.title)
                    .font(theme.heading(.headline))
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppRecipe.brass.opacity(0.12), in: RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous).stroke(AppRecipe.brass.opacity(0.5), lineWidth: 1))
        .accessibilityElement(children: .combine)
    }
}

/// Flohmarkt: wo der verlangte Preis im Verhältnis zur geschätzten Spanne liegt. Zeigt nur die Grenzen, keine Einzelzahl.
struct AskingBar: View {
    @Environment(\.theme) private var theme
    let range: PriceEstimate
    let asking: Double

    var body: some View {
        let value = range.normalized
        // Skala: halbe Spanne Luft links und rechts, damit Preise außerhalb sichtbar bleiben.
        let pad = max((value.high - value.low) / 2, 1)
        let lower = max(0, value.low - pad), upper = value.high + pad
        VStack(alignment: .leading, spacing: 6) {
            GeometryReader { geo in
                let width = geo.size.width
                let x = { (v: Double) in CGFloat((min(max(v, lower), upper) - lower) / (upper - lower)) * width }
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.secondary.opacity(0.15)).frame(height: 8)
                    Capsule().fill(theme.accent.opacity(0.35))
                        .frame(width: max(8, x(value.high) - x(value.low)), height: 8)
                        .offset(x: x(value.low))
                    Circle().fill(AppRecipe.brass)
                        .overlay(Circle().stroke(Color.cardBackground, lineWidth: 3))
                        .frame(width: 20, height: 20)
                        .offset(x: min(max(0, x(asking) - 10), width - 20))
                }
                .frame(height: 20)
            }
            .frame(height: 20)
            HStack {
                Text(Money.format(value.low, currency: value.currency))
                Spacer()
                Label(T("flea.bar.asking"), systemImage: "circle.fill").foregroundStyle(AppRecipe.brass)
                Spacer()
                Text(Money.format(value.high, currency: value.currency))
            }
            .font(theme.font(.caption, weight: .semibold))
            .foregroundStyle(.secondary)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("flea.asking", Money.format(asking, currency: value.currency)))
    }
}
