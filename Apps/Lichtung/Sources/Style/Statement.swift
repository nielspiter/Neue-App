import SwiftUI
import PhotoCore

// Die Formensprache von FotoSaldo (dritter Durchgang, 22.12.2026): Jede Seite ist ein Auszug. Oben die weiße Fläche mit Titel, Posten und
// Summe, dann die Abrisskante, darunter der eine Knopf. Was über der Kante steht, ist Auskunft; was darunter steht, ist Handlung.
// Zeichen und ihre Bedeutung: gepunktete Linie = gehört zu diesem Betrag, gestrichelte = neuer Abschnitt, doppelte = fertige Summe.

/// Eine Seite als Auszug. Titelhöhe, Seitenrand und Knopfplatz sind damit auf allen Seiten gleich.
struct StatementPage<Content: View>: View {
    let title: String
    /// Rechts neben dem Titel (Stand, Teilen, Schließen).
    var trailing: AnyView? = nil
    /// Das rechts ist Text, kein Knopf: Bei Bedienhilfen-Schrift rückt es unter den Titel, sonst bräche der Titel mitten im Wort um.
    var trailingIsText = false
    /// Zurück-Pfeil, wenn die Seite aus einer anderen geöffnet wurde. Blätter und Vollbild-Seiten haben ein eigenes Schließen.
    var allowsBack = true
    /// Unter der Abrisskante, in einer Zeile: Summe und Knopf (`SumFoot`) oder der eine Knopf.
    var foot: AnyView? = nil
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    PageTitle(title: title, trailing: trailing, trailingIsText: trailingIsText, allowsBack: allowsBack)
                    content()
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, LStyle.gutter)
                .padding(.top, LStyle.titleTop)
                // Mehr als die Ausblendung hoch ist: Die letzte Zeile steht am Ende ganz frei.
                .padding(.bottom, 36)
            }
            .background(LStyle.card.ignoresSafeArea(edges: .top))
            // Beide Enden der Liste laufen weich aus, statt mitten in einer Zeile hart zu enden.
            .overlay(alignment: .bottom) { PaperFade(edge: .bottom).frame(height: 28) }
            .overlay(alignment: .top) { PaperFade(edge: .top).frame(height: 14) }
            // Beim Rollen steht nie Text hinter Uhr und Kamera, auch auf Seiten ohne Menüleiste (Begrüßung, Fotozugriff).
            .overlay(alignment: .top) { Color.clear.frame(height: 1).background(LStyle.card, ignoresSafeAreaEdges: .top) }
            TearEdge()
            StatementFoot(foot: foot)
        }
        .background(LStyle.bg.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
    }
}

/// Weicher Übergang vom Inhalt zum Papier, oben unter der Statusleiste und unten über der Abrisskante.
private struct PaperFade: View {
    let edge: VerticalEdge

    var body: some View {
        LinearGradient(colors: [LStyle.card.opacity(0), LStyle.card],
                       startPoint: edge == .bottom ? .top : .bottom, endPoint: edge == .bottom ? .bottom : .top)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}

/// Fläche unter der Abrisskante, überall gleich hoch: 72 Punkt.
struct StatementFoot: View {
    let foot: AnyView?

    var body: some View {
        if let foot {
            foot
                .padding(.horizontal, LStyle.gutter)
                .padding(.vertical, 10)
        } else {
            Color.clear.frame(height: 10)
        }
    }
}

/// Summe links, Knopf rechts, eine Zeile. Nur wenn beides bei großer Schrift nicht nebeneinander passt, steht der Knopf darunter.
struct SumFoot<Action: View>: View {
    let value: String
    let title: String
    @ViewBuilder let action: () -> Action

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 12) {
                sum
                Spacer(minLength: 4)
                action()
            }
            VStack(alignment: .leading, spacing: 8) {
                sum
                action()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        // Die feste Fußzeile darf höchstens ein Viertel der Seite nehmen; die Zeilen darüber wachsen voll mit.
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }

    private var sum: some View {
        VStack(alignment: .leading, spacing: 4) {
            Underlined(text: value, size: 22)
            Text(title).textRole(.note).foregroundStyle(LStyle.mute).lineLimit(1).fixedSize()
        }
        .accessibilityElement(children: .combine)
    }
}

/// Betrag mit doppelter Linie: eine fertige Summe.
struct Underlined: View {
    let text: String
    let size: CGFloat

    var body: some View {
        VStack(alignment: .trailing, spacing: 1) {
            Text(text).lFont(.mono(size, .semibold)).foregroundStyle(LStyle.fg).lineLimit(1)
            DoubleRule()
        }
        .fixedSize(horizontal: true, vertical: false)
    }
}

/// Titel in gleicher Höhe auf jeder Seite.
struct PageTitle: View {
    let title: String
    var trailing: AnyView? = nil
    var trailingIsText = false
    var allowsBack = true
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.dismiss) private var dismiss
    @Environment(\.isPresented) private var isPresented

    private var showsBack: Bool { allowsBack && isPresented }

    var body: some View {
        if typeSize.isAccessibilitySize {
            // Der Titel bekommt die ganze Breite; Pfeil und Knöpfe stehen darüber, ein Zusatz darunter.
            VStack(alignment: .leading, spacing: 4) {
                if showsBack || (trailing != nil && !trailingIsText) {
                    HStack(spacing: 8) {
                        if showsBack { back }
                        Spacer(minLength: 8)
                        if !trailingIsText, let trailing { trailing }
                    }
                }
                heading.fixedSize(horizontal: false, vertical: true)
                if trailingIsText, let trailing { trailing }
            }
        } else {
            HStack(alignment: .center, spacing: 8) {
                if showsBack { back }
                heading
                Spacer(minLength: 8)
                if let trailing { trailing }
            }
            .frame(minHeight: 44)
        }
    }

    private var heading: some View {
        Text(title).lFont(.head(28)).foregroundStyle(LStyle.fg)
            .minimumScaleFactor(0.8)
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .accessibilityAddTraits(.isHeader)
    }

    private var back: some View {
        Button { dismiss() } label: {
            Image(systemName: "chevron.left").font(.system(size: 20, weight: .semibold)).foregroundStyle(LStyle.fg)
                .frame(width: 22, height: 44, alignment: .leading)
                .contentShape(Rectangle().inset(by: -8))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("nav.back.label"))
        .accessibilityIdentifier("nav.back")
    }
}

/// Kreuz zum Schließen, rechts oben.
struct CloseCross: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "xmark").font(.system(size: 17, weight: .semibold)).foregroundStyle(LStyle.fg)
                .frame(width: 44, height: 44, alignment: .trailing).contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("action.close"))
    }
}

// MARK: Zeichen

/// Das Zeichen von FotoSaldo: ein Auszug mit Abrisskante, einem Posten und der doppelten Linie. Steht im App-Symbol, in der Menüleiste,
/// auf dem geteilten Auszug und auf der Bezahlseite.
struct SlipMark: View {
    var size: CGFloat = 22
    var filled = false

    var body: some View {
        let edge = StrokeStyle(lineWidth: size * 0.07, lineJoin: .round)
        let lines = StrokeStyle(lineWidth: size * 0.065, lineCap: .round)
        ZStack {
            if filled {
                SlipShape().fill(LStyle.ac)
                SlipShape().stroke(LStyle.ac, style: edge)
                SlipLines().stroke(LStyle.onFill, style: lines)
            } else {
                SlipShape().stroke(style: edge)
                SlipLines().stroke(style: lines)
            }
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}

private struct SlipShape: Shape {
    func path(in rect: CGRect) -> Path {
        let u = rect.width / 22
        let left = rect.minX + 4 * u, right = rect.minX + 18 * u
        let top = rect.minY + 2.5 * u, bottom = rect.minY + 19 * u
        let step = (right - left) / 6
        return Path { p in
            p.move(to: CGPoint(x: left, y: top))
            p.addLine(to: CGPoint(x: right, y: top))
            p.addLine(to: CGPoint(x: right, y: bottom))
            for i in 1...6 {
                p.addLine(to: CGPoint(x: right - CGFloat(i) * step, y: i % 2 == 1 ? bottom - 2.3 * u : bottom))
            }
            p.closeSubpath()
        }
    }
}

private struct SlipLines: Shape {
    func path(in rect: CGRect) -> Path {
        let u = rect.width / 22
        return Path { p in
            for (y, width) in [(CGFloat(6.6), CGFloat(4)), (10.4, 7.4), (12.8, 7.4)] {
                p.move(to: CGPoint(x: rect.minX + 7.3 * u, y: rect.minY + y * u))
                p.addLine(to: CGPoint(x: rect.minX + (7.3 + width) * u, y: rect.minY + y * u))
            }
        }
    }
}

// MARK: Linien

/// Abrisskante: Ende des Auszugs. Sechs Punkt tiefe Zähne in der Farbe der Fläche darüber.
struct TearEdge: View {
    var body: some View {
        ZStack {
            TeethShape(closed: true).fill(LStyle.card)
                .shadow(color: Color.black.opacity(0.06), radius: 3, x: 0, y: 3)
            TeethShape(closed: false).stroke(LStyle.edge, style: StrokeStyle(lineWidth: 1, lineJoin: .round))
        }
        .frame(height: 6)
        // Einen halben Punkt überlappen, damit zwischen Fläche und Zähnen nie eine Naht zu sehen ist.
        .padding(.top, -0.5)
        .accessibilityHidden(true)
    }
}

struct TeethShape: Shape {
    let closed: Bool

    func path(in rect: CGRect) -> Path {
        let count = max(1, Int((rect.width / 12).rounded()))
        let step = rect.width / CGFloat(count)
        return Path { p in
            p.move(to: CGPoint(x: rect.minX, y: rect.minY))
            for i in 0..<count {
                let left = rect.minX + CGFloat(i) * step
                p.addLine(to: CGPoint(x: left + step / 2, y: rect.maxY))
                p.addLine(to: CGPoint(x: left + step, y: rect.minY))
            }
            if closed { p.closeSubpath() }
        }
    }
}

/// Doppelte Linie: Darüber steht eine fertige Summe.
struct DoubleRule: View {
    var body: some View {
        VStack(spacing: 3) {
            Rectangle().fill(LStyle.fg).frame(height: 1.5)
            Rectangle().fill(LStyle.fg).frame(height: 1.5)
        }
        .accessibilityHidden(true)
    }
}

private struct HLine: Shape {
    func path(in rect: CGRect) -> Path {
        Path { p in
            p.move(to: CGPoint(x: rect.minX, y: rect.midY))
            p.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        }
    }
}

/// Gestrichelte Linie: Hier beginnt ein neuer Abschnitt.
struct DashRule: View {
    var body: some View {
        HLine().stroke(LStyle.edge, style: StrokeStyle(lineWidth: 1, dash: [4, 4])).frame(height: 1).accessibilityHidden(true)
    }
}

/// Gepunktete Linie vom Namen zum Betrag.
struct Leader: View {
    var body: some View {
        HLine().stroke(LStyle.leader, style: StrokeStyle(lineWidth: 1.5, lineCap: .round, dash: [0.1, 5]))
            .frame(minWidth: 12, maxWidth: .infinity)
            .frame(height: 2)
            .accessibilityHidden(true)
    }
}

// MARK: Posten und Summe

/// Ein Posten: Name, gepunktete Linie, Betrag. `mark` = Farbfeld wie im Balken.
struct LedgerRow: View {
    let title: String
    let value: String
    var note: String? = nil
    var mark: Color? = nil
    /// Platz für das Farbfeld frei lassen, damit die Namen untereinander stehen.
    var indented = false
    var opens = false
    /// Fertiger Betrag oder das, worauf es ankommt: Name und Betrag halbfett.
    var strong = false
    var tint: Color = LStyle.fg
    var minHeight: CGFloat = 46
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        HStack(spacing: 12) {
            if mark != nil || indented {
                RoundedRectangle(cornerRadius: 3, style: .continuous).fill(mark ?? Color.clear).frame(width: 10, height: 10).accessibilityHidden(true)
            }
            if typeSize.isAccessibilitySize {
                // Bei Bedienhilfen-Schrift steht der Betrag unter dem Namen, sonst werden lange Namen gekürzt.
                VStack(alignment: .leading, spacing: 2) {
                    names
                    amount
                }
                .padding(.vertical, 8)
                Spacer(minLength: 0)
            } else {
                // Die Punktlinie beginnt immer gleich hinter dem Namen; der Zusatz steht darunter und schiebt sie nicht weg.
                VStack(alignment: .leading, spacing: 2) {
                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        name.layoutPriority(1)
                        Leader()
                        amount.layoutPriority(2)
                    }
                    noteLine
                }
                .padding(.vertical, note == nil ? 0 : 6)
            }
            if opens {
                Image(systemName: "chevron.right").font(.system(size: 13, weight: .semibold)).foregroundStyle(LStyle.chevron).accessibilityHidden(true)
            }
        }
        .frame(minHeight: minHeight)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private var names: some View {
        VStack(alignment: .leading, spacing: 2) {
            name
            noteLine
        }
    }

    private var name: some View {
        Text(title).textRole(strong ? .bodyStrong : .body).foregroundStyle(tint)
            .lineLimit(typeSize.isAccessibilitySize ? 3 : 1).minimumScaleFactor(0.8)
    }

    @ViewBuilder private var noteLine: some View {
        if let note { Text(note).textRole(.note).foregroundStyle(LStyle.mute).fixedSize(horizontal: false, vertical: true) }
    }

    private var amount: some View {
        Text(value).textRole(strong ? .bodyStrong : .body).foregroundStyle(tint == LStyle.fg && !strong ? LStyle.sub : tint)
            .lineLimit(1).minimumScaleFactor(0.7)
    }
}

/// Die Summe unter den Posten, doppelt unterstrichen.
struct TotalRow: View {
    let title: String
    let value: String
    var note: String? = nil
    var size: CGFloat = 28
    var countID: String? = nil
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        // Bei Bedienhilfen-Schrift steht der Betrag unter dem Namen, damit kein Wort mitten umbricht.
        let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8))
            : AnyLayout(HStackLayout(alignment: .center, spacing: 12))
        layout {
            VStack(alignment: .leading, spacing: 2) {
                Text(title).textRole(.bodyStrong).foregroundStyle(LStyle.fg).fixedSize(horizontal: false, vertical: true)
                if let note {
                    Text(note).textRole(.note).foregroundStyle(LStyle.mute).fixedSize(horizontal: false, vertical: true)
                        .accessibilityIdentifier(countID ?? "total.note")
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Underlined(text: value, size: size).dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        }
    }
}

/// Zwischenüberschrift eines Abschnitts mit seiner Teilsumme.
struct SectionHead: View {
    let title: String
    var value: String? = nil

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title).textRole(.bodyStrong).foregroundStyle(LStyle.fg).accessibilityAddTraits(.isHeader)
            Spacer(minLength: 8)
            if let value { Text(value).textRole(.note).foregroundStyle(LStyle.mute) }
        }
    }
}

/// Große Zahl mit doppelter Linie: das Ergebnis der Seite.
struct Saldo: View {
    let number: String
    var circa = false
    var size: CGFloat = 64
    /// Solange noch gezählt wird, fehlt die doppelte Linie: Es ist noch keine fertige Summe.
    var isFinal = true

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                if circa { Text(T("size.circa")).lFont(.display(24)).foregroundStyle(LStyle.sub) }
                Text(number).lFont(.display(size)).foregroundStyle(LStyle.fg).lineLimit(1)
            }
            if isFinal { DoubleRule() }
        }
        .fixedSize(horizontal: true, vertical: false)
        // Die Zahl ist schon groß; sie wächst mit, aber nie über den Rand hinaus.
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
    }
}

/// Der Balken zur großen Zahl: genau ihre Posten, in derselben Reihenfolge und Farbe wie die Zeilen darunter.
struct SaldoBar: View {
    let shares: [Double]

    var body: some View {
        GeometryReader { geo in
            let gaps = CGFloat(max(0, shares.count - 1)) * 2
            // Auch der kleinste Posten bleibt sichtbar; dafür geben die anderen anteilig ab.
            let smallest: CGFloat = 6
            let room = max(0, geo.size.width - gaps - smallest * CGFloat(shares.count))
            HStack(spacing: 2) {
                ForEach(Array(shares.enumerated()), id: \.offset) { i, share in
                    Rectangle().fill(LStyle.step(i)).frame(width: smallest + room * CGFloat(share))
                }
            }
        }
        .frame(height: 10)
        .clipShape(RoundedRectangle(cornerRadius: 3, style: .continuous))
        .accessibilityHidden(true)
    }
}

/// Erste Durchsicht läuft: Der Auszug wird gerade geschrieben. Dieselben Zeilen wie später, noch ohne Beträge.
struct ScanningBlock: View {
    @Environment(LibraryStore.self) private var store

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Saldo(number: "\(Int((store.progress * 100).rounded()))\u{00A0}%", isFinal: false).padding(.top, 14)
            LengthBar(fraction: store.progress, color: LStyle.ac, height: 6).padding(.top, 8)
            Text(T("scan.running")).textRole(.bodyStrong).foregroundStyle(LStyle.fg).padding(.top, 18)
            Text(T("scan.running.detail")).textRole(.note).foregroundStyle(LStyle.mute).padding(.top, 4)
            VStack(spacing: 0) {
                ForEach([AreaKind.series, .duplicates, .oldScreenshots, .expired, .videos], id: \.self) { area in
                    LedgerRow(title: area.title, value: "…", tint: LStyle.mute)
                }
            }
            .padding(.top, 14)
            .accessibilityHidden(true)
        }
    }
}
