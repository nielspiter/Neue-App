import SwiftUI

/// Markenzeichen „Fristband“ (Lauf 5 D1): ein Stück je Fristtag (30 bei Frist 1, 14 bei Frist 2), 6 pt hoch, 2 pt Abstand,
/// Radius 3. Verstrichene Tage dunkel, offene hell; „heute“ als weißer Kreis (12 pt, 2 pt Ring) genau an der Grenze.
/// Darunter links der Tag des Briefs, rechts das Fristende. Verhältnisgleich: 26 von 30 Tagen = 26 von 30 Stücken.
struct Fristband: View {
    let total: Int
    let elapsed: Int
    let start: Date
    let end: Date

    /// Tage der laufenden Frist und davon verstrichene (heute mitgezählt bis gestern). Ohne laufende Frist: nil.
    static func days(_ c: CaseFile, now: Date = .now) -> (total: Int, elapsed: Int)? {
        guard let end = c.activeDeadline else { return nil }
        let total = c.stage == .waitingSecond ? Deadlines.secondDays : Deadlines.firstDays
        let left = Deadlines.daysLeft(until: end, now: now)
        return (total, min(max(total - left, 0), total))
    }

    /// Lage von „heute“ (0 = Brief, 1 = Fristende): genau der verstrichene Anteil.
    static func fraction(total: Int, elapsed: Int) -> Double { total > 0 ? Double(min(max(elapsed, 0), total)) / Double(total) : 0 }

    init(total: Int, elapsed: Int, start: Date, end: Date) {
        self.total = max(total, 1)
        self.elapsed = min(max(elapsed, 0), max(total, 1))
        self.start = start
        self.end = end
    }

    /// Für eine Akte mit laufender Frist.
    init?(file: CaseFile, now: Date = .now) {
        guard let d = Self.days(file, now: now), let end = file.activeDeadline,
              let start = (file.stage == .waitingSecond ? file.remindedAt : file.sentAt) else { return nil }
        self.init(total: d.total, elapsed: d.elapsed, start: start, end: end)
    }

    var body: some View {
        let x = Self.fraction(total: total, elapsed: elapsed)
        VStack(alignment: .leading, spacing: 6) {
            GeometryReader { geo in
                let w = geo.size.width
                let gap: CGFloat = 2
                let segment = max((w - gap * CGFloat(total - 1)) / CGFloat(total), 1)
                let cx = min(max(CGFloat(x) * w, 6), w - 6)
                ZStack(alignment: .topLeading) {
                    Text(T("band.today")).font(Typo.text(12, .medium, .caption)).foregroundStyle(Palette.subtle)
                        .fixedSize()
                        .position(x: min(max(cx, 20), w - 20), y: 7)
                    HStack(spacing: gap) {
                        ForEach(0..<total, id: \.self) { i in
                            RoundedRectangle(cornerRadius: 3, style: .continuous)
                                .fill(i < elapsed ? Palette.bandDone : Palette.bandOpen)
                                .frame(width: segment, height: 6)
                        }
                    }
                    .position(x: w / 2, y: 27)
                    Circle().fill(Color.white)
                        .overlay(Circle().stroke(Palette.accent, lineWidth: 2))
                        .frame(width: 12, height: 12)
                        .position(x: cx, y: 27)
                }
            }
            .frame(height: 34)
            HStack {
                Text(T("band.sent", day(start))).font(Typo.text(13, .regular, .footnote)).foregroundStyle(Palette.subtle)
                Spacer(minLength: 8)
                Text(T("band.deadline", day(end))).font(Typo.text(13, .regular, .footnote)).foregroundStyle(Palette.subtle)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("band.a11y", elapsed, total, end.shortDay))
        .accessibilityIdentifier("fristband")
    }

    private func day(_ d: Date) -> String {
        d.formatted(.dateTime.day().month(.abbreviated).locale(AppLang.locale))
    }
}

/// Kleines Fristband (72 × 4 pt) rechts in offenen Akten-Zeilen.
struct MiniFristband: View {
    let fraction: Double

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(Palette.bandOpen)
                Capsule().fill(Palette.bandDone).frame(width: geo.size.width * CGFloat(min(max(fraction, 0), 1)))
            }
        }
        .frame(width: 72, height: 4)
        .accessibilityHidden(true)
    }
}

/// „Treppe übers Jahr“ (Akten V3): zurückgeholtes Geld als Stufenlinie, Monate als feine Teilstriche.
struct Staircase: View {
    let values: [Double]
    var month: Int = Calendar.current.component(.month, from: .now)

    var body: some View {
        let top = max(values.max() ?? 0, 1)
        GeometryReader { geo in
            let w = geo.size.width, h = geo.size.height - 16, step = w / 12
            ZStack(alignment: .topLeading) {
                Path { p in
                    p.move(to: CGPoint(x: 0, y: h))
                    for (i, v) in values.prefix(month).enumerated() {
                        let y = h - CGFloat(v / top) * (h - 4)
                        p.addLine(to: CGPoint(x: CGFloat(i) * step, y: y))
                        p.addLine(to: CGPoint(x: CGFloat(i + 1) * step, y: y))
                    }
                }
                .stroke(Palette.accent, style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
                Rectangle().fill(Palette.line).frame(height: 1).offset(y: h)
                ForEach([0, 3, 6, 9], id: \.self) { m in
                    Text(Calendar.current.shortMonthSymbols[m]).font(Typo.text(12, .regular, .caption))
                        .foregroundStyle(Palette.muted).offset(x: CGFloat(m) * step, y: h + 3)
                }
            }
        }
        .frame(height: 120)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("files.chart.a11y", (values.last ?? 0).money()))
    }
}

/// Breiter Hauptknopf in Pillenform (Auflage 3: ein Hauptknopf + Textlink statt Knopfpaar).
struct MainButton: View {
    let title: String
    var symbol: String?
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if let symbol { Image(systemName: symbol) }
                Text(title)
            }
            .font(Typo.text(17, .semibold, .headline))
            .foregroundStyle(Palette.onAccent)
            .frame(maxWidth: .infinity, minHeight: 54)
            .background(Palette.accent, in: Capsule())
        }
        .buttonStyle(.plain)
    }
}

/// Textlink in Akzentfarbe.
struct TextLink: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title).font(Typo.text(16, .semibold, .callout)).foregroundStyle(Palette.accent)
                .frame(maxWidth: .infinity, minHeight: 44)
        }
        .buttonStyle(.plain)
    }
}

/// Zeile mit feiner Linie darunter (statt Karte oder Symbol-Kästchen).
struct LineRow<Leading: View>: View {
    let leading: Leading
    let title: String
    let subtitle: String
    /// Rechts vor dem Pfeil, z. B. das kleine Fristband.
    var accessory: AnyView?

    init(title: String, subtitle: String, accessory: AnyView? = nil, @ViewBuilder leading: () -> Leading) {
        self.title = title
        self.subtitle = subtitle
        self.accessory = accessory
        self.leading = leading()
    }

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 14) {
            leading.frame(minWidth: 52, alignment: .leading)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(Typo.text(17, .medium, .body)).foregroundStyle(Palette.ink)
                Text(subtitle).font(Typo.text(14, .regular, .subheadline)).foregroundStyle(Palette.muted)
            }
            Spacer(minLength: 0)
            if let accessory { accessory.alignmentGuide(.firstTextBaseline) { $0[VerticalAlignment.center] } }
            Image(systemName: "chevron.right").font(.footnote).foregroundStyle(Palette.muted)
        }
        .padding(.vertical, 12)
        .overlay(alignment: .bottom) { Rectangle().fill(Palette.line).frame(height: 1) }
        .contentShape(Rectangle())
    }
}

/// Kopf eines Reiters: Titel links, Datum klein rechts.
struct ScreenHeader: View {
    let title: String
    var now: Date = .now

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title).font(Typo.head(32)).foregroundStyle(Palette.ink).accessibilityAddTraits(.isHeader)
            Spacer()
            Text(now.formatted(.dateTime.weekday(.abbreviated).day().month(.abbreviated).locale(AppLang.locale)))
                .font(Typo.text(14, .regular, .footnote)).foregroundStyle(Palette.muted)
        }
        .padding(.top, 8)
    }
}
