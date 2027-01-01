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

/// Dringlichkeit in einer Zeile mit Punkt, darunter Begründung und, falls nötig, ein Satz zur Entwicklung.
struct UrgencyLine: View {
    let level: Urgency
    /// Groß auf dem Befund, normal auf der Seite der Stelle.
    var large = false
    /// Ganze Aussage aus Befund und Dringlichkeit; ohne sie nur die Dringlichkeit.
    var statement: String? = nil
    var reason: String? = nil
    var trendNote: String? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .firstTextBaseline, spacing: 9) {
                UrgencyDot(level: level)
                Text(statement ?? level.line)
                    .font(large ? Style.heading(22, relativeTo: .title2) : Style.heading(17)).foregroundStyle(level.tint)
                    .fixedSize(horizontal: false, vertical: true)
            }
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

/// Punkt vor der Dringlichkeit.
struct UrgencyDot: View {
    let level: Urgency

    var body: some View {
        Circle().fill(level.tint).frame(width: 10, height: 10)
            .alignmentGuide(.firstTextBaseline) { $0[.bottom] + 2 }
            .accessibilityHidden(true)
    }
}

/// Der nächste Schritt in einer Fläche: rot, wenn Fachleute nötig sind oder niemand selbst Hand anlegen soll, sonst blassblau.
struct NextStepBox: View {
    let decision: RemovalDecision
    /// Nur auf dem neuen Start: wie dringend es ist, in derselben Fläche darüber.
    var lead: [Lead] = []

    struct Lead: Equatable {
        let text: String
        let tint: Color
    }

    var body: some View {
        let text = decision.text
        VStack(alignment: .leading, spacing: 2) {
            ForEach(lead, id: \.text) { line in
                Text(line.text).font(Style.heading(17)).foregroundStyle(line.tint)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.bottom, line == lead.last ? 6 : 0)
            }
            Text(text.title).font(Style.heading(17)).fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            Text(text.body).font(Style.text(17)).fixedSize(horizontal: false, vertical: true)
        }
        .foregroundStyle(Style.ink)
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(decision.step.isWarning ? Style.warnArea : Style.soft, in: RoundedRectangle(cornerRadius: Style.corner, style: .continuous))
        .accessibilityElement(children: .combine)
    }
}

extension Rules.NextStep {
    var isWarning: Bool {
        switch self {
        case .professional, .askHousehold, .notSelf, .unratedPhoto: return true
        case .professionalDone, .watchCrack, .watch, .selfRemoval: return false
        }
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

/// Abschnitt: feine Linie, Überschrift, Inhalt. Keine Karte.
struct ReportCard<Content: View>: View {
    let title: String
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Hairline()
            Text(title).font(Style.heading(17)).foregroundStyle(Style.ink)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.top, 4)
                .accessibilityAddTraits(.isHeader)
            content()
        }
        .padding(.top, 4)
    }
}

/// Nummerierte Schritte: graue Ziffer, Text daneben.
struct NumberedList: View {
    let items: [String]

    var body: some View {
        VStack(alignment: .leading, spacing: 9) {
            ForEach(Array(items.enumerated()), id: \.offset) { index, item in
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text("\(index + 1)")
                        .font(Style.heading(17)).monospacedDigit().foregroundStyle(Style.mute)
                        .frame(minWidth: 14, alignment: .leading)
                        .accessibilityHidden(true)
                    Text(item).font(Style.text(17)).foregroundStyle(Style.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .layoutPriority(1)
                }
                .accessibilityElement(children: .combine)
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

/// Kleiner Ausschnitt einer Stelle: was im Kringel liegt, sonst das Foto, sonst ein Zeichen.
struct SpotThumb: View {
    let check: SpotCheck?
    let kind: FindingKind
    var width: CGFloat = 50
    var height: CGFloat = 72

    var body: some View {
        let image = check?.photo.flatMap(UIImage.init(data:))
        Group {
            if image == nil, check?.outline == nil {
                Image(systemName: kind.symbol).font(.system(size: 24)).foregroundStyle(Style.mute)
            } else {
                KringelCutout(image: image, outline: check?.outline,
                              scale: KringelCutout.scale(for: [check?.outline].compactMap { $0 }, maxWidth: width, maxHeight: height),
                              fallback: width, lineWidth: 2.4)
            }
        }
        .frame(width: width)
        .accessibilityHidden(true)
    }
}

/// Alle Fotos einer Stelle nebeneinander auf einer Linie, im selben Maßstab. Was nicht in die Breite passt, rollt; das neueste ist zu sehen.
struct KringelStrip: View {
    let checks: [SpotCheck]
    var maxHeight: CGFloat = 116
    /// Gewähltes Foto; ohne Wahl ist das neueste fett.
    var selected: UUID? = nil
    let onTap: (SpotCheck) -> Void

    /// Höhe der Datumszeile; darüber liegt die Linie, auf der alle Ausschnitte stehen.
    @ScaledMetric(relativeTo: .subheadline) private var dateHeight: CGFloat = 32

    private var scale: CGFloat { KringelCutout.scale(for: checks.compactMap(\.outline), maxWidth: 176, maxHeight: maxHeight) }

    var body: some View {
        ViewThatFits(in: .horizontal) {
            // Passt es knapp nicht, werden alle Ausschnitte gemeinsam etwas kleiner statt der erste angeschnitten.
            ForEach([1, 0.92, 0.84, 0.76], id: \.self) { share in
                row(share).frame(maxWidth: .infinity, alignment: .leading).overlay(alignment: .bottom) { ground }
            }
            ScrollView(.horizontal, showsIndicators: false) { row(1).overlay(alignment: .bottom) { ground } }
                .defaultScrollAnchor(.trailing)
        }
    }

    private var ground: some View { Hairline().offset(y: -dateHeight).allowsHitTesting(false) }

    private func row(_ share: CGFloat) -> some View {
        HStack(alignment: .bottom, spacing: 14) {
            ForEach(checks) { check in item(check, share) }
        }
    }

    private func item(_ check: SpotCheck, _ share: CGFloat) -> some View {
        let strong = check.id == (selected ?? checks.last?.id)
        return Button { onTap(check) } label: {
            VStack(spacing: 0) {
                KringelCutout(image: check.photo.flatMap(UIImage.init(data:)), outline: check.outline, scale: scale * share)
                    .frame(minWidth: 44, minHeight: 44, alignment: .bottom)
                Text(ComparePhoto.day(check))
                    .font(Style.text(15, relativeTo: .subheadline, bold: strong))
                    .foregroundStyle(strong ? Style.ink : Style.mute)
                    .lineLimit(1).fixedSize()
                    .frame(height: dateHeight)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("a11y.check", check.date.mediumDay, check.areaText + ", " + check.areaSource))
        .accessibilityAddTraits(selected != nil && strong ? .isSelected : [])
    }
}

extension Growth.Comparison {
    /// „Wirkt größer als am 18. Dez.“ Nie ein Wort wie „unbedenklich“: Gleich groß oder kleiner ist keine Entwarnung.
    func sentence(_ date: String) -> String {
        switch trend {
        // Kringel und Schätzungen hängen vom Abstand der Kamera ab: Nur eine Messung steht ohne Vorbehalt da.
        case .growing: return T(basis == .measured ? "spots.trend.growing" : "spots.trend.growing.unsure", date)
        case .returned: return T("spots.trend.returned")
        case .shrinking: return T("spots.trend.shrinking", date)
        case .stable: return T("spots.trend.stable", date)
        case .gone: return T("spots.trend.gone", date)
        case .unclear: return T("spots.trend.unclear", date)
        case .notComparable, .unknown: return T("spots.trend.none")
        }
    }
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

/// Zeile einer Stelle: Ausschnitt, Raum und Name, darunter die Entwicklung in Worten (orange nur, wenn sie größer wirkt).
struct SpotRow: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let spot: Spot
    var last = false

    private var growing: Bool { !spot.isResolved && spot.trend == .growing }
    private var status: String {
        spot.resolvedAt.map { T("spots.resolvedOn", $0.shortDay) } ?? spot.trendLine
    }

    var body: some View {
        HStack(spacing: 14) {
            if !typeSize.isAccessibilitySize { SpotThumb(check: spot.latest, kind: spot.kind) }
            VStack(alignment: .leading, spacing: 2) {
                Text(spot.title).font(Style.heading(17)).foregroundStyle(Style.ink)
                    .fixedSize(horizontal: false, vertical: true)
                Text(status).font(Style.text(15, relativeTo: .subheadline, bold: growing))
                    .foregroundStyle(growing ? Style.warn : Style.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, alignment: .leading)
            Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(Style.mute)
                .accessibilityHidden(true)
        }
        .padding(.vertical, 14)
        .overlay(alignment: .bottom) { if !last { Hairline() } }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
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
            .interactiveDismissDisabled(!(width + height).isEmpty)
            .navigationTitle(T("measure.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { DraftCancel(hasChanges: !(width + height).isEmpty) }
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
