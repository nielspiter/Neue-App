import SwiftUI

/// Markenzeichen „Fristfaden“: feine Linie mit Knoten Geschickt → Frist 1 → Frist 2 → Schlichtung und einem „heute“-Punkt.
struct DeadlineThread: View {
    let file: CaseFile
    var compact = false
    var now: Date = .now

    private struct Knot { let label: String; let date: Date?; let done: Bool }

    private var knots: [Knot] {
        let s = file.stage
        let first = file.sentAt.map { Deadlines.firstDeadline(sent: $0) }
        let second = file.remindedAt.map { Deadlines.secondDeadline(reminded: $0) }
        return [
            Knot(label: T("thread.sent"), date: file.sentAt, done: file.sentAt != nil),
            Knot(label: T("thread.first"), date: first, done: [.waitingSecond, .conciliation, .paid, .rejected].contains(s)),
            Knot(label: T("thread.second"), date: second, done: [.conciliation, .paid, .rejected].contains(s)),
            Knot(label: T("thread.conciliation"), date: file.conciliationAt, done: s == .paid)
        ]
    }

    var body: some View {
        let list = knots
        let current = list.firstIndex { !$0.done } ?? list.count
        VStack(alignment: .leading, spacing: 8) {
            GeometryReader { geo in
                let w = geo.size.width, step = w / CGFloat(list.count - 1)
                ZStack(alignment: .leading) {
                    Rectangle().fill(Palette.line).frame(height: 1.5)
                    Rectangle().fill(Palette.accent).frame(width: min(w, step * CGFloat(max(current - 1, 0)) + (current > 0 && current < list.count ? step / 2 : 0)), height: 1.5)
                    ForEach(Array(list.enumerated()), id: \.offset) { i, k in
                        Circle()
                            .fill(k.done ? Palette.accent : Palette.paper)
                            .overlay(Circle().stroke(i == current ? Palette.accent : (k.done ? Palette.accent : Palette.line), lineWidth: 1.5))
                            .frame(width: i == current ? 12 : 9, height: i == current ? 12 : 9)
                            .position(x: CGFloat(i) * step, y: 6)
                    }
                }
                .frame(height: 12)
            }
            .frame(height: 12)
            .padding(.horizontal, 6)
            if !compact {
                HStack(alignment: .top, spacing: 0) {
                    ForEach(Array(list.enumerated()), id: \.offset) { i, k in
                        VStack(alignment: i == 0 ? .leading : i == list.count - 1 ? .trailing : .center, spacing: 2) {
                            Text(k.label).font(Typo.text(12, i == current ? .semibold : .regular, .caption))
                                .foregroundStyle(i == current ? Palette.accent : Palette.muted)
                            Text(k.date?.formatted(.dateTime.day().month(.abbreviated).locale(AppLang.locale)) ?? " ")
                                .font(Typo.text(12, .regular, .caption)).foregroundStyle(Palette.muted)
                        }
                        .frame(maxWidth: .infinity, alignment: i == 0 ? .leading : i == list.count - 1 ? .trailing : .center)
                    }
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(list.enumerated().map { "\($0.element.label)\($0.element.done ? " ✓" : "")" }.joined(separator: ", "))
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
