import SwiftUI

/// Markenzeichen „Ball im Feld“ (Restitu-D1): links „Sie“, rechts die Gegenseite; der Punkt (18 pt, Akzent) liegt auf der Seite,
/// die gerade am Zug ist. Darunter 14 Tagesstriche: verstrichene gefüllt, offene hohl. Ist die Frist um, rollt der Punkt zu „Sie“ zurück.
struct BallLine: View {
    let file: CaseFile
    var now: Date = .now
    @State private var ballRight = false

    static let ticks = 14

    private var daysLeft: Int? { file.activeDeadline.map { Deadlines.daysLeft(until: $0, now: now) } }

    /// Die Gegenseite ist am Zug, solange ihre Frist läuft.
    static func theirTurn(daysLeft: Int?) -> Bool { (daysLeft ?? -1) >= 0 }

    /// Offene (hohle) Tagesstriche: so viele, wie Tage übrig sind, höchstens 14.
    static func openTicks(daysLeft: Int?) -> Int { min(max(daysLeft ?? 0, 0), ticks) }

    var body: some View {
        let left = daysLeft
        let theirs = Self.theirTurn(daysLeft: left)
        let open = Self.openTicks(daysLeft: left)
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                Text(T("ball.you")).font(Typo.text(14, theirs ? .regular : .semibold, .footnote))
                    .foregroundStyle(theirs ? Palette.muted : Palette.accent)
                Spacer(minLength: 12)
                Text(file.counterparty).font(Typo.text(14, theirs ? .semibold : .regular, .footnote))
                    .foregroundStyle(theirs ? Palette.accent : Palette.muted)
                    .lineLimit(1)
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Palette.line).frame(height: 2)
                    Circle().fill(Palette.accent).frame(width: 18, height: 18)
                        .offset(x: ballRight ? geo.size.width - 18 : 0)
                }
                .frame(height: 18)
            }
            .frame(height: 18)
            if left != nil {
                HStack(spacing: 4) {
                    ForEach(0..<Self.ticks, id: \.self) { i in
                        let filled = i < Self.ticks - open
                        Capsule()
                            .fill(filled ? Palette.accent : Color.clear)
                            .overlay(Capsule().stroke(Palette.accent, lineWidth: 1.2))
                            .frame(maxWidth: .infinity, minHeight: 10, maxHeight: 10)
                    }
                }
            }
        }
        .onAppear {
            if left != nil, !theirs {
                // Frist um: Der Punkt rollt von der Gegenseite zurück zu „Sie“.
                ballRight = true
                withAnimation(.spring(response: 0.7, dampingFraction: 0.75).delay(0.25)) { ballRight = false }
            } else {
                ballRight = theirs
            }
        }
        .onChange(of: theirs) { _, on in withAnimation(.spring(response: 0.7, dampingFraction: 0.75)) { ballRight = on } }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(theirs ? T("ball.a11y.them", file.counterparty, left ?? 0) : T("ball.a11y.you"))
        .accessibilityIdentifier("ballLine")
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

    init(title: String, subtitle: String, @ViewBuilder leading: () -> Leading) {
        self.title = title
        self.subtitle = subtitle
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
