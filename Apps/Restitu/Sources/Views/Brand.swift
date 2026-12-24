import SwiftUI

/// Der heutige Tag (0 Uhr). RootView setzt ihn neu um Mitternacht und bei der Rückkehr in die App; alle Bildschirme, die ihn
/// lesen, zeichnen sich dann neu („noch 4 Tage“ bleibt nicht über Nacht stehen).
private struct TodayKey: EnvironmentKey {
    static var defaultValue: Date { .now }
}

extension EnvironmentValues {
    var today: Date {
        get { self[TodayKey.self] }
        set { self[TodayKey.self] = newValue }
    }
}

extension View {
    /// Deckt den Streifen unter der Uhr ab, damit gescrollter Text dort nicht durchläuft.
    func statusBarShield(_ color: Color) -> some View {
        overlay(alignment: .top) { Color.clear.frame(height: 1).background(color, ignoresSafeAreaEdges: .top) }
    }
}

/// „Am Zug“ (Restitu-D1): links „Sie“, rechts die Gegenseite, der Punkt liegt bei dem, der gerade handeln muss.
struct TurnLine: View {
    let party: String
    /// true = Sie sind am Zug.
    let yours: Bool

    /// Läuft die Frist noch, ist die Gegenseite am Zug; danach (und im Entwurf) Sie.
    static func isYours(_ c: CaseFile, now: Date = .now) -> Bool {
        switch c.stage {
        case .waitingFirst, .waitingSecond: return CaseFlow.isOverdue(c, now: now)
        case .conciliation, .registered: return false
        case .draft, .rejected, .paid: return true
        }
    }

    var body: some View {
        HStack(spacing: 10) {
            name(T("turn.you"), on: yours)
            ZStack(alignment: yours ? .leading : .trailing) {
                Capsule().fill(Palette.bandOpen).frame(height: 2)
                Circle().fill(Palette.accent).frame(width: 18, height: 18)
            }
            .frame(minWidth: 60)
            name(party, on: !yours)
        }
        .animation(.easeInOut(duration: 0.4), value: yours)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(yours ? T("turn.a11y.you") : T("turn.a11y.party", party))
        .accessibilityIdentifier("turnLine")
    }

    private func name(_ text: String, on: Bool) -> some View {
        Text(text).font(Typo.text(15, on ? .semibold : .regular, .subheadline))
            .foregroundStyle(on ? Palette.accent : Palette.muted)
            .lineLimit(2).minimumScaleFactor(0.8)
    }
}

/// Bezeichnung und Wert: nebeneinander, bei langen Wörtern oder großer Schrift untereinander.
struct PairRow: View {
    let label: String
    let value: String

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                labelText.lineLimit(1)
                Spacer(minLength: 0)
                valueText.lineLimit(1)
            }
            VStack(alignment: .leading, spacing: 2) {
                labelText.fixedSize(horizontal: false, vertical: true)
                valueText.fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var labelText: Text { Text(label).font(Typo.text(15, .regular, .subheadline)).foregroundColor(Palette.muted) }
    private var valueText: Text { Text(value).font(Typo.text(16, .medium, .body)).foregroundColor(Palette.ink) }
}

/// Markenzeichen „Fristband“ (Lauf 5 D1): ein Stück je Fristtag (30 bei Frist 1, 14 bei Frist 2), 6 pt hoch, 2 pt Abstand,
/// Radius 3. Verstrichene Tage dunkel, offene hell; „heute“ als weißer Kreis (12 pt, 2 pt Ring) genau an der Grenze.
/// Darunter links der Tag des Briefs, rechts das Fristende. Verhältnisgleich: 26 von 30 Tagen = 26 von 30 Stücken.
struct Fristband: View {
    let total: Int
    let elapsed: Int
    let start: Date
    let end: Date
    /// Frist 2: Start ist die Erinnerung, nicht der Brief.
    var isReminder = false
    /// Frist schon abgelaufen (nicht nur letzter Tag).
    var overdue = false

    /// Tage der laufenden Frist und davon verstrichene (heute mitgezählt bis gestern). Ohne laufende Frist: nil.
    static func days(_ c: CaseFile, now: Date = .now) -> (total: Int, elapsed: Int)? {
        guard let end = c.activeDeadline else { return nil }
        let total = c.stage == .waitingSecond ? Deadlines.secondDays : Deadlines.firstDays
        let left = Deadlines.daysLeft(until: end, now: now)
        return (total, min(max(total - left, 0), total))
    }

    /// Lage von „heute“ (0 = Brief, 1 = Fristende): genau der verstrichene Anteil.
    static func fraction(total: Int, elapsed: Int) -> Double { total > 0 ? Double(min(max(elapsed, 0), total)) / Double(total) : 0 }

    init(total: Int, elapsed: Int, start: Date, end: Date, isReminder: Bool = false, overdue: Bool = false) {
        self.total = max(total, 1)
        self.elapsed = min(max(elapsed, 0), max(total, 1))
        self.start = start
        self.end = end
        self.isReminder = isReminder
        self.overdue = overdue
    }

    /// Für eine Akte mit laufender Frist.
    init?(file: CaseFile, now: Date = .now) {
        guard let d = Self.days(file, now: now), let end = file.activeDeadline,
              let start = (file.stage == .waitingSecond ? file.remindedAt : file.sentAt) else { return nil }
        self.init(total: d.total, elapsed: d.elapsed, start: start, end: end, isReminder: file.stage == .waitingSecond,
                  overdue: Deadlines.daysLeft(until: end, now: now) < 0)
    }

    /// Vorlesetext: am ersten Tag „Brief heute gesendet …“, nach Fristende „Frist seit … abgelaufen“, sonst „Tag x von y“.
    static func a11y(total: Int, elapsed: Int, end: Date, isReminder: Bool, overdue: Bool) -> String {
        if overdue { return T("band.a11y.overdue", end.shortDay) }
        if elapsed == 0 { return T(isReminder ? "band.a11y.today.reminder" : "band.a11y.today", end.shortDay) }
        return T("band.a11y", elapsed, total, end.shortDay)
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
                    Text(T("band.today")).font(Typo.fixed(12, .medium, max: 14)).foregroundStyle(Palette.subtle)
                        .fixedSize()
                        .position(x: min(max(cx, 26), w - 26), y: 7)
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
            ViewThatFits(in: .horizontal) {
                HStack {
                    startLabel.lineLimit(1)
                    Spacer(minLength: 8)
                    endLabel.lineLimit(1)
                }
                VStack(alignment: .leading, spacing: 2) { startLabel; endLabel }
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Self.a11y(total: total, elapsed: elapsed, end: end, isReminder: isReminder, overdue: overdue))
        .accessibilityIdentifier("fristband")
    }

    private var startLabel: Text {
        Text(T(isReminder ? "band.reminder" : "band.sent", day(start))).font(Typo.text(13, .regular, .footnote)).foregroundColor(Palette.subtle)
    }
    private var endLabel: Text {
        Text(T("band.deadline", day(end))).font(Typo.text(13, .regular, .footnote)).foregroundColor(Palette.subtle)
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

    /// Monatsname in der Sprache der App (nicht der des iPhones).
    static func monthName(_ index: Int) -> String {
        var cal = Calendar(identifier: .gregorian)
        cal.locale = AppLang.locale
        return cal.shortStandaloneMonthSymbols[index]
    }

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
                    Text(Self.monthName(m)).font(Typo.fixed(12, max: 15))
                        .foregroundStyle(Palette.muted).offset(x: CGFloat(m) * step, y: h + 3)
                }
            }
        }
        .frame(height: 120)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("files.chart.a11y", (values.last ?? 0).money()))
    }
}

/// Ein Grund als Zeile: Haken (16 pt, Akzent) für Erfülltes, neutrales Zeichen (16 pt, grau) für Einschränkungen.
struct ReasonRow: View {
    let key: String
    var divider = false

    var body: some View {
        let met = ReasonKind.of(key) == .met
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            Image(systemName: met ? "checkmark" : "minus.circle")
                .font(.system(size: 16, weight: met ? .semibold : .regular))
                .foregroundStyle(met ? Palette.accent : Palette.subtle)
                .accessibilityHidden(true)
            Text(T(key)).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .padding(.vertical, 10)
        .overlay(alignment: .top) { if divider { Rectangle().fill(Palette.line).frame(height: 1) } }
        .accessibilityElement(children: .combine)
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
                Text(title).multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, 20).padding(.vertical, 10)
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
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, minHeight: 44)
                .contentShape(Rectangle())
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
    @Environment(\.today) private var today

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title).font(Typo.head(32)).foregroundStyle(Palette.ink).accessibilityAddTraits(.isHeader)
                .lineLimit(1).minimumScaleFactor(0.6)
            Spacer(minLength: 8)
            Text(today.formatted(.dateTime.weekday(.abbreviated).day().month(.abbreviated).locale(AppLang.locale)))
                .font(Typo.fixed(14, max: 18)).foregroundStyle(Palette.muted)
                .lineLimit(1)
        }
        .padding(.top, 8)
    }
}
