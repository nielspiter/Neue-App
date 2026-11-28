import SwiftUI
import PhotoCore

/// Kopf von oben: drei Zonen, je dichter, desto kräftiger gefärbt. Nicht sichtbare Zonen gestrichelt.
struct ScalpMap: View {
    @Environment(\.theme) private var theme
    let density: (HairZone) -> Double?
    var highlight: HairZone?

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width, h = geo.size.height
            ZStack {
                // Nase als kleine Spitze vorne: zeigt, wo "vorn" ist.
                Triangle()
                    .fill(Color.secondary.opacity(0.25))
                    .frame(width: w * 0.12, height: h * 0.06)
                    .position(x: w / 2, y: h * 0.015)
                ZStack {
                    zoneFill(.hairline).frame(height: h * 0.3).frame(maxHeight: .infinity, alignment: .top)
                    zoneFill(.top).frame(height: h * 0.38).offset(y: -h * 0.04)
                    zoneFill(.crown).frame(height: h * 0.32).frame(maxHeight: .infinity, alignment: .bottom)
                }
                .frame(width: w * 0.78, height: h * 0.94)
                .mask(Ellipse().frame(width: w * 0.78, height: h * 0.94))
                .overlay {
                    Ellipse().stroke(theme.accent.opacity(0.55), lineWidth: 2)
                        .frame(width: w * 0.78, height: h * 0.94)
                }
                .position(x: w / 2, y: h * 0.53)
                // Wirbel als Spirale
                Image(systemName: "tornado")
                    .font(.system(size: w * 0.09, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.8))
                    .position(x: w / 2, y: h * 0.84)
                    .accessibilityHidden(true)
                ForEach(HairZone.allCases) { zone in
                    label(zone).position(x: w / 2, y: labelY(zone, h: h))
                }
            }
        }
        .aspectRatio(0.8, contentMode: .fit)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(HairZone.allCases.map { zone in
            "\(zone.title): \(density(zone).map { $0.formatted(.number.precision(.fractionLength(0...1))) } ?? T("zone.notVisible"))"
        }.joined(separator: ", "))
    }

    private func labelY(_ zone: HairZone, h: CGFloat) -> CGFloat {
        switch zone {
        case .hairline: return h * 0.2
        case .top: return h * 0.5
        case .crown: return h * 0.73
        }
    }

    @ViewBuilder
    private func zoneFill(_ zone: HairZone) -> some View {
        if let value = density(zone) {
            Rectangle()
                .fill(theme.gradient)
                .opacity(0.25 + 0.75 * min(value, 10) / 10)
                .overlay {
                    if highlight == zone {
                        Rectangle().stroke(.white, lineWidth: 3)
                    }
                }
        } else {
            Rectangle()
                .fill(Color.secondary.opacity(0.08))
                .overlay(Rectangle().stroke(style: StrokeStyle(lineWidth: 1, dash: [4, 4])).foregroundStyle(Color.secondary.opacity(0.4)))
        }
    }

    private func label(_ zone: HairZone) -> some View {
        VStack(spacing: 0) {
            Text(density(zone).map { $0.formatted(.number.precision(.fractionLength(0...1))) } ?? "–")
                .font(.system(.title3, design: theme.fontDesign).weight(.bold))
                .monospacedDigit()
            Text(zone.title).font(.caption2.weight(.semibold))
        }
        .foregroundStyle(density(zone) == nil ? AnyShapeStyle(Color.secondary) : AnyShapeStyle(Color.white))
        .shadow(color: .black.opacity(density(zone) == nil ? 0 : 0.25), radius: 2)
    }
}

private struct Triangle: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.midX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        p.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        p.closeSubpath()
        return p
    }
}

/// Stufen-Leiste (Norwood 1–7 oder Ludwig I–III) mit der geschätzten Spanne.
struct StageScale: View {
    @Environment(\.theme) private var theme
    let scale: HairScale
    let low: Int
    let high: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                ForEach(1...max(scale.maxStage, 1), id: \.self) { stage in
                    let active = stage >= low && stage <= max(high, low)
                    Text(scale.label(stage))
                        .font(.system(.subheadline, design: theme.fontDesign).weight(active ? .bold : .regular))
                        .frame(maxWidth: .infinity, minHeight: 38)
                        .foregroundStyle(active ? theme.onAccent : .secondary)
                        .background(
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .fill(active ? AnyShapeStyle(theme.gradient) : AnyShapeStyle(Color.secondary.opacity(0.12)))
                        )
                }
            }
            HStack {
                Text(T("stage.less"))
                Spacer()
                Text(T("stage.more"))
            }
            .font(.caption2)
            .foregroundStyle(.secondary)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("stage.a11y", scale.title, low == high ? scale.label(low) : "\(scale.label(low))–\(scale.label(high))"))
    }
}

/// Dichte einer Zone (1 bis 10) als Punkte-Reihe, optional mit Veränderung.
struct ZoneDots: View {
    @Environment(\.theme) private var theme
    let zone: HairZone
    let value: Double?
    var previous: Double?
    var comment: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 10) {
                Image(systemName: zone.symbol)
                    .foregroundStyle(theme.accent)
                    .frame(width: 24)
                Text(zone.title).font(theme.font(.subheadline, weight: .semibold))
                Spacer()
                if let value, let previous {
                    TrendBadge(change: value - previous)
                }
                Text(value.map { $0.formatted(.number.precision(.fractionLength(0...1))) + "/10" } ?? T("zone.notVisible"))
                    .font(.subheadline.monospacedDigit())
                    .foregroundStyle(.secondary)
            }
            HStack(spacing: 4) {
                ForEach(1...10, id: \.self) { dot in
                    Circle()
                        .fill(Double(dot) <= (value ?? 0).rounded() ? AnyShapeStyle(theme.gradient) : AnyShapeStyle(Color.secondary.opacity(0.15)))
                        .frame(height: 12)
                }
            }
            .accessibilityHidden(true)
            if let comment, !comment.isEmpty {
                Text(comment).font(theme.font(.caption)).foregroundStyle(.secondary)
            }
        }
        .accessibilityElement(children: .combine)
    }
}

/// Pfeil mit Veränderung; unter einem Punkt gilt es als gleich geblieben (Licht und Winkel).
struct TrendBadge: View {
    @Environment(\.theme) private var theme
    let change: Double

    var body: some View {
        let trend = HairMath.trend(change)
        let (icon, text): (String, String) = {
            switch trend {
            case .up: return ("arrow.up.right", "+" + change.formatted(.number.precision(.fractionLength(0...1))))
            case .down: return ("arrow.down.right", change.formatted(.number.precision(.fractionLength(0...1))))
            case .stable: return ("equal", T("trend.stable"))
            }
        }()
        Label(text, systemImage: icon)
            .font(.caption.weight(.bold))
            .foregroundStyle(trend == .up ? theme.accent : trend == .down ? theme.accentSecondary : .secondary)
            .labelStyle(.titleAndIcon)
    }
}

/// Hinweis auf Hautarzt (plötzlicher oder fleckiger Ausfall, Rötung).
struct DoctorCard: View {
    @Environment(\.theme) private var theme
    let text: String

    var body: some View {
        Card {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: "stethoscope")
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(.white)
                    .frame(width: 40, height: 40)
                    .background(Color.orange, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                VStack(alignment: .leading, spacing: 4) {
                    Text(T("doctor.title")).font(theme.heading(.headline))
                    Text(text).font(theme.font(.subheadline))
                    Text(T("doctor.foot")).font(theme.font(.caption)).foregroundStyle(.secondary)
                }
            }
        }
        .accessibilityElement(children: .combine)
    }
}

/// Foto einer Zone (Hochformat) oder Platzhalter.
struct ZonePhoto: View {
    @Environment(\.theme) private var theme
    let data: Data?
    var cornerRadius: CGFloat = 18

    var body: some View {
        Group {
            if let data, let image = UIImage(data: data) {
                Image(uiImage: image).resizable().scaledToFill()
            } else {
                ZStack {
                    theme.accent.opacity(0.1)
                    Image(systemName: "camera.aperture").font(.title2).foregroundStyle(theme.accent.opacity(0.6))
                }
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
        .accessibilityHidden(true)
    }
}

/// Pflegeschritt mit Wochen-Punkten und Abhak-Knopf.
struct CareRow: View {
    @Environment(\.theme) private var theme
    let item: CareItem
    let doneThisWeek: Int
    let doneToday: Bool
    let onToggle: () -> Void

    var body: some View {
        HStack(alignment: .center, spacing: 14) {
            Button(action: onToggle) {
                Image(systemName: doneToday ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 30, weight: .regular))
                    .foregroundStyle(doneToday ? AnyShapeStyle(theme.gradient) : AnyShapeStyle(Color.secondary.opacity(0.5)))
                    .contentTransition(.symbolEffect(.replace))
            }
            .buttonStyle(.plain)
            .accessibilityLabel(doneToday ? T("care.undo.a11y", item.title) : T("care.do.a11y", item.title))

            VStack(alignment: .leading, spacing: 4) {
                Text(item.title)
                    .font(theme.font(.subheadline, weight: .semibold))
                    .strikethrough(doneToday && item.isDaily, color: .secondary)
                Text(item.detail).font(theme.font(.caption)).foregroundStyle(.secondary).lineLimit(2)
                HStack(spacing: 4) {
                    ForEach(0..<min(item.timesPerWeek, 7), id: \.self) { index in
                        Capsule()
                            .fill(index < doneThisWeek ? AnyShapeStyle(theme.accent) : AnyShapeStyle(Color.secondary.opacity(0.18)))
                            .frame(width: 14, height: 5)
                    }
                    Text(item.isDaily ? T("care.daily") : T("care.perWeek", item.timesPerWeek))
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .padding(.leading, 4)
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(T("care.week.a11y", min(doneThisWeek, item.timesPerWeek), item.timesPerWeek))
            }
            Spacer(minLength: 0)
            if item.fromCheck {
                Image(systemName: "sparkles").font(.caption).foregroundStyle(theme.accentSecondary)
                    .accessibilityLabel(T("care.fromCheck"))
            }
        }
        .padding(.vertical, 4)
    }
}

extension Date {
    var shortDay: String { formatted(.dateTime.day().month(.abbreviated)) }
    var longDay: String { formatted(.dateTime.weekday(.wide).day().month(.wide)) }
}

extension Double {
    var compact: String { formatted(.number.precision(.fractionLength(0...1))) }
}
