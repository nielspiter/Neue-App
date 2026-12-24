import SwiftUI
import PhotoCore

extension Urgency {
    var tint: Color {
        switch self {
        case .observe: return Style.mute
        case .actSoon: return Style.warn
        case .actNow: return Style.bad
        }
    }
}

/// Kleine Überschrift: normal geschrieben, grau (Projektstandard Design).
struct ReportLabel: View {
    let text: String
    var tint: Color?

    var body: some View {
        SmallHeading(text: text, tint: tint ?? Style.mute)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Dringlichkeit in einer Zeile, darunter Begründung und, falls nötig, ein Satz zur Entwicklung.
struct UrgencyLine: View {
    let level: Urgency
    var reason: String? = nil
    var trendNote: String? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(level.line)
                .font(Style.heading(17)).foregroundStyle(level.tint)
                .fixedSize(horizontal: false, vertical: true)
            let more = [reason, trendNote].compactMap { $0 }.joined(separator: " ")
            if !more.isEmpty {
                Text(more)
                    .font(Style.text(15, relativeTo: .subheadline)).foregroundStyle(Style.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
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
            AdaptiveRow {
                Text(AreaText.label(areaCm2, measured: measured))
                    .font(theme.heading(.title2))
                    .monospacedDigit()
                    .fixedSize(horizontal: false, vertical: true)
                Text(measured ? T("area.source.self") : T("area.source.photo")).font(theme.font(.caption)).foregroundStyle(Style.mute)
                Spacer(minLength: 0)
            }
            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.secondary.opacity(0.14))
                    Capsule()
                        .fill(areaCm2 >= Rules.proAreaCm2 ? Style.bad : Style.ink)
                        .frame(width: max(8, proxy.size.width * AreaText.shareOfLimit(areaCm2)))
                }
            }
            .frame(height: 8)
            AdaptiveRow {
                Text(measured ? AreaText.comparison(areaCm2) : T("area.noScale")).font(theme.font(.footnote)).foregroundStyle(Style.mute)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                Text(T("area.limit")).font(theme.font(.caption)).foregroundStyle(Style.mute)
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
                    AdaptiveRow(spacing: 4) {
                        Label(item.cause.title, systemImage: item.cause.symbol)
                            .font(theme.font(.subheadline, weight: index == 0 ? .bold : .regular))
                            .fixedSize(horizontal: false, vertical: true)
                        Spacer(minLength: 0)
                        Text(item.level.title).font(theme.font(.subheadline, weight: .semibold))
                            .foregroundStyle(item.level == .unlikely ? Style.mute : Style.ink)
                    }
                    GeometryReader { proxy in
                        ZStack(alignment: .leading) {
                            Rectangle().fill(Color.secondary.opacity(0.12))
                            Rectangle()
                                .fill(index == 0 ? Style.ink : Style.mute.opacity(0.6))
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

/// Abschnitt als weiße Karte mit kleiner grauer Überschrift.
struct ReportCard<Content: View>: View {
    let title: String
    var tint: Color?
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            ReportLabel(text: title, tint: tint)
            content()
        }
        .softCard()
    }
}

/// Nummerierte Schritte: Ziffer in Himmelblau, Text daneben, feine Linie dazwischen.
struct NumberedList: View {
    let items: [String]

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(items.enumerated()), id: \.offset) { index, item in
                VStack(alignment: .leading, spacing: 0) {
                    HStack(alignment: .firstTextBaseline, spacing: 10) {
                        Text("\(index + 1)")
                            .font(.system(.title3, design: .rounded, weight: .medium))
                            .foregroundStyle(Style.accentText)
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
                        .foregroundStyle(tint ?? Style.ink)
                        .frame(width: 14)
                    Text(item).font(theme.font(.subheadline)).fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }
}

/// Vorschaubild einer Stelle mit dem selbst gezogenen Umriss.
struct SpotThumb: View {
    let check: SpotCheck?
    let kind: FindingKind
    var size: CGFloat = 72

    var body: some View {
        KringelPhoto(image: check?.photo.flatMap(UIImage.init(data:)), outline: check?.outline, kind: kind, lineWidth: 2)
            .frame(width: size, height: size)
            .clipShape(RoundedRectangle(cornerRadius: Style.smallCorner, style: .continuous))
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
        case .unclear: return T("trend.word.unclear")
        case .notComparable: return T("trend.word.notComparable")
        }
    }

    /// Nur „wirkt größer“ hat eine Warnfarbe; alles andere ist grau, weil es keine Entwarnung ist.
    var tint: Color { self == .growing ? Style.warn : Style.mute }
}

extension Growth.Basis {
    /// Worauf das Urteil beruht.
    var note: String {
        switch self {
        case .measured: return T("compare.basis.measured")
        case .outlines: return T("compare.basis.outlines")
        case .estimate: return T("compare.basis.estimate")
        case .none: return T("compare.basis.none")
        }
    }
}

/// Zeile einer Stelle: Foto 72 pt, Name halbfett, Raum darunter, rechts ein Wort zur Entwicklung. Dringlichkeit steht nur im Befund.
struct SpotRow: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let spot: Spot
    var last = false

    private var name: String { spot.label.isEmpty ? spot.kind.suspectedTitle : spot.label }

    var body: some View {
        Group {
            if typeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: 6) { title; word }
                    .frame(maxWidth: .infinity, alignment: .leading)
            } else {
                HStack(alignment: .center, spacing: 14) {
                    SpotThumb(check: spot.latest, kind: spot.kind)
                    title.frame(maxWidth: .infinity, alignment: .leading)
                    word.multilineTextAlignment(.trailing).frame(maxWidth: 104, alignment: .trailing)
                }
            }
        }
        .padding(.vertical, 12)
        .overlay(alignment: .bottom) { if !last { Hairline() } }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private var title: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(name)
                .font(Style.heading(17)).foregroundStyle(Style.ink)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
            Text(spot.room.title)
                .font(Style.text(14, relativeTo: .footnote)).foregroundStyle(Style.mute)
                .lineLimit(1)
        }
    }

    private var word: some View {
        Text(spot.isResolved ? T("spot.resolved") : spot.trend.word)
            .font(Style.text(14, relativeTo: .footnote, bold: true))
            .foregroundStyle(spot.isResolved ? Style.mute : spot.trend.tint)
            .fixedSize(horizontal: false, vertical: true)
    }
}

/// Fläche selbst nachmessen: Breite und Höhe in Zentimetern. Ersetzt die Schätzung aus dem Foto.
struct MeasureSheet: View {
    @Environment(\.theme) private var theme
    @Environment(\.dismiss) private var dismiss
    let onSave: (Double, Double) -> Void

    /// Leer, bis jemand misst: Eine vorgegebene Zahl würde sonst als „selbst gemessen“ gelten.
    @State private var width = ""
    @State private var height = ""
    @FocusState private var focus: Side?

    private enum Side { case width, height }

    /// Zentimeter aus dem Eingabefeld, mit Komma oder Punkt; `nil`, wenn leer oder unmöglich.
    nonisolated static func centimeters(_ text: String) -> Double? {
        let plain = text.trimmingCharacters(in: .whitespaces).replacingOccurrences(of: ",", with: ".")
        guard let value = Double(plain), value.isFinite, value >= 0.5, value <= 1000 else { return nil }
        return value
    }

    private var size: (width: Double, height: Double)? {
        guard let w = Self.centimeters(width), let h = Self.centimeters(height) else { return nil }
        return (w, h)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    field(T("measure.width"), text: $width, side: .width)
                    field(T("measure.height"), text: $height, side: .height)
                    LabeledContent(T("measure.result"), value: size.map { AreaText.value($0.width * $0.height) } ?? "–")
                } footer: {
                    Text(T("measure.footer")).fixedSize(horizontal: false, vertical: true)
                }
            }
            .scrollContentBackground(.hidden)
            .wandBackground()
            .navigationTitle(T("measure.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("measure.save")) {
                        guard let size else { return }
                        onSave(size.width, size.height)
                        dismiss()
                    }
                    .disabled(size == nil)
                }
            }
            .onAppear { focus = .width }
        }
    }

    private func field(_ title: String, text: Binding<String>, side: Side) -> some View {
        LabeledContent(title) {
            TextField(T("measure.placeholder"), text: text)
                .keyboardType(.decimalPad)
                .multilineTextAlignment(.trailing)
                .focused($focus, equals: side)
                .accessibilityLabel(title)
        }
    }
}
