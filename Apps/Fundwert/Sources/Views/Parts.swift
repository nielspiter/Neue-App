import SwiftUI
import PhotoCore

/// Vorschaubild eines Fundstücks; ohne Foto das Symbol der Kategorie auf ruhigem Grund.
struct FindThumb: View {
    let data: Data?
    var symbol: String = "shippingbox"
    var size: CGFloat = 64

    var body: some View {
        Group {
            if let data, let image = UIImage(data: data) {
                Image(uiImage: image).resizable().scaledToFill()
            } else {
                ZStack {
                    Inv.card
                    Image(systemName: symbol)
                        .font(.system(size: size * 0.36))
                        .foregroundStyle(Inv.blue)
                }
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .accessibilityHidden(true)
    }
}

/// Zeitleiste von 1600 bis heute mit markierter Datierung.
struct EraBar: View {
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
                    Capsule().fill(Inv.tint).frame(height: 6)
                    Capsule().fill(Inv.stamp)
                        .frame(width: max(10, to - from), height: 10)
                        .offset(x: min(from, width - 10))
                }
                .frame(height: 14)
            }
            .frame(height: 14)
            HStack {
                Text(verbatim: "1600"); Spacer(); Text(verbatim: "1800"); Spacer(); Text(T("era.today"))
            }
            .font(InvFont.text(13, relativeTo: .footnote))
            .foregroundStyle(Inv.blue)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(period.label)
    }

    private func position(_ year: Double, _ width: CGFloat) -> CGFloat {
        CGFloat((min(max(year, start), end) - start) / (end - start)) * width
    }
}

extension Valuation.PriceCall {
    /// Farbe des Statuspunkts (nie als Fläche).
    var color: Color {
        switch self {
        case .worth: return Inv.good
        case .worthIfGenuine, .unclear: return Inv.warn
        case .leave: return Inv.bad
        }
    }
}

/// Flohmarkt-Urteil (D6): eine Zeile „Lohnt sich bis …“, darunter verlangt und bieten, Status nur als Punkt.
struct FleaVerdict: View {
    let analysis: AntiqueAnalysis
    let asking: Double
    let call: Valuation.PriceCall
    var checkedValue: Double = 0

    private var currency: String { analysis.value.normalized.currency }

    private var second: String {
        let asked = T("flea.asked", Money.format(asking, currency: currency))
        guard call != .unclear else { return asked }
        let value = checkedValue > 0
            ? PriceEstimate(low: checkedValue, typical: checkedValue, high: checkedValue, currency: currency) : analysis.value
        return asked + " · " + T("flea.offer.short", Money.format(Valuation.offer(asking: asking, value: value), currency: currency))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(Valuation.fleaHeadline(for: analysis, asking: asking, call: call, checkedValue: checkedValue))
                .font(InvFont.head(34, relativeTo: .largeTitle)).foregroundStyle(Inv.ink)
                .lineLimit(2).minimumScaleFactor(0.7).fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            Text(second).font(InvFont.text(20, relativeTo: .title3)).foregroundStyle(Inv.ink)
                .fixedSize(horizontal: false, vertical: true)
            StatusPunkt(text: T("flea.status.\(call.rawValue)"), color: call.color)
        }
        .accessibilityElement(children: .combine)
    }
}

/// Stand eines Stücks in Worten ("Merkmale geprüft", "Mappe fertig" …).
extension Valuation {
    static func stageText(_ find: Find) -> String {
        if let decision = find.decision { return decision.title }
        switch stage(of: find) {
        case .estimated: return T("stage.estimated")
        case .checked: return T("stage.checked")
        case .documented: return T("stage.documented")
        case .appraised: return T("stage.appraised")
        case .decided: return T("stage.decided")
        }
    }

    /// Betrag und kleine Angabe dazu für Listen. Unklare Werte sehen nie sicher aus (Messlatte Nr. 37).
    static func rowValue(_ find: Find) -> (amount: String, note: String, unclear: Bool) {
        guard let analysis = find.analysis else { return ("", T("row.unclear"), true) }
        let currency = analysis.value.normalized.currency
        if find.appraisedValue > 0 { return (Money.format(find.appraisedValue, currency: currency), T("row.appraised"), false) }
        if find.checkedValue > 0 { return (Money.format(find.checkedValue, currency: currency), T("row.checked"), false) }
        if isUndetermined(analysis) { return ("", T("row.undetermined"), true) }
        if isValueUnclear(analysis) { return (Money.range(analysis.value), T("row.unclear"), true) }
        return (Money.range(analysis.value), T("row.estimate"), false)
    }
}

/// Aufbau aller Listenzeilen: Foto, Text, rechts der Wert; bei sehr großer Schrift alles untereinander. Ohne Karte, mit feiner Linie.
struct StueckZeile<Mitte: View, Ende: View>: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let photo: Data?
    var symbol: String = "shippingbox"
    @ViewBuilder let mitte: () -> Mitte
    /// Bekommt die Ausrichtung: rechts in der normalen Zeile, links in der gestapelten.
    @ViewBuilder let ende: (HorizontalAlignment) -> Ende

    var body: some View {
        Group {
            if typeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: 8) {
                    FindThumb(data: photo, symbol: symbol, size: 88)
                    VStack(alignment: .leading, spacing: 4) { mitte() }
                    VStack(alignment: .leading, spacing: 3) { ende(.leading) }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            } else {
                HStack(spacing: 14) {
                    FindThumb(data: photo, symbol: symbol, size: 64)
                    VStack(alignment: .leading, spacing: 4) { mitte() }
                    Spacer(minLength: 8)
                    VStack(alignment: .trailing, spacing: 3) { ende(.trailing) }.layoutPriority(1)
                }
            }
        }
        .padding(.vertical, 12)
        .contentShape(Rectangle())
        .overlay(alignment: .bottom) { Rectangle().fill(Inv.line).frame(height: 1) }
        .accessibilityElement(children: .combine)
    }
}

/// Zeile eines Stücks in Listen: Foto, Name, Zeit, rechts der Wert.
struct FindRow: View {
    let find: Find

    var body: some View {
        let value = Valuation.rowValue(find)
        StueckZeile(photo: find.photo, symbol: find.analysis?.object.categorySymbol ?? "shippingbox") {
            Text(find.title).font(InvFont.text(17, weight: .semibold)).foregroundStyle(Inv.ink)
                .lineLimit(3).multilineTextAlignment(.leading)
            if let period = find.analysis?.period.label, !period.isEmpty {
                Text(period).font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.blue)
                    .lineLimit(2).multilineTextAlignment(.leading)
            }
        } ende: { side in
            if !value.amount.isEmpty {
                Text(value.amount).font(InvFont.text(17)).monospacedDigit()
                    .foregroundStyle(value.unclear ? Inv.blue : Inv.ink)
                    .lineLimit(1)
            }
            Text(value.note).font(InvFont.text(13, relativeTo: .footnote)).foregroundStyle(Inv.blue)
                .multilineTextAlignment(side == .trailing ? .trailing : .leading)
        }
    }
}

/// Überschrift eines Abschnitts.
struct CatalogHeading: View {
    let title: String

    init(_ title: String) { self.title = title }

    var body: some View {
        Text(title)
            .font(InvFont.head(20, relativeTo: .title3))
            .foregroundStyle(Inv.ink)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, 8)
            .accessibilityAddTraits(.isHeader)
    }
}

extension Certainty {
    var color: Color {
        switch self {
        case .high: return Inv.good
        case .medium: return Inv.stamp
        case .low: return Inv.warn
        }
    }
}

/// „Bestimmung: gut erkennbar / wahrscheinlich / unklar“ mit Statuspunkt.
struct CertaintyTag: View {
    let label: String
    let certainty: Certainty
    var isIdentity = false

    var body: some View {
        StatusPunkt(text: "\(label): \(isIdentity ? certainty.identityTitle : certainty.title)", color: certainty.color)
    }
}

/// Woran das Stück erkannt wurde, mit Sicherheitsstufe der Bestimmung.
struct IdentityNote: View {
    let identification: Identification

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            CertaintyTag(label: T("certainty.identity"), certainty: Certainty(identification.confidence), isIdentity: true)
            if !identification.reason.isEmpty {
                Text(T("identity.because", identification.reason))
                    .font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .accessibilityElement(children: .combine)
    }
}

/// Herkunft und Sicherheit des Wertes: KI-Schätzung, Grundlage, Händlerpreis zum Vergleich.
struct ValueEvidence: View {
    let analysis: AntiqueAnalysis

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            CertaintyTag(label: T("certainty.value"), certainty: Certainty(analysis.valueConfidence))
            if let basis = analysis.valueBasis, !basis.isEmpty {
                Text(basis).font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if let dealer = analysis.dealerPrice, dealer.high > 0 {
                let currency = analysis.value.normalized.currency
                KeyValueRow(T("value.dealer"),
                            value: Money.range(PriceEstimate(low: min(dealer.low, dealer.high), typical: (dealer.low + dealer.high) / 2,
                                                             high: max(dealer.low, dealer.high), currency: currency)))
                Text(T("value.dealer.hint")).font(InvFont.text(13, relativeTo: .footnote)).foregroundStyle(Inv.blue)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Text(T("result.value.hint")).font(InvFont.text(13, relativeTo: .footnote)).foregroundStyle(Inv.blue)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

/// „Könnte auch sein“: andere plausible Bestimmungen mit sichtbarem Grund.
struct AlternativesNote: View {
    let alternatives: [Alternative]

    var body: some View {
        if !alternatives.isEmpty {
            VStack(alignment: .leading, spacing: 10) {
                CatalogHeading(T("alt.title"))
                ForEach(alternatives, id: \.self) { alt in
                    VStack(alignment: .leading, spacing: 2) {
                        Text(alt.title).font(InvFont.text(17, weight: .semibold)).foregroundStyle(Inv.ink)
                        if !alt.why.isEmpty {
                            Text(alt.why).font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.blue)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    .accessibilityElement(children: .combine)
                }
            }
        }
    }
}
