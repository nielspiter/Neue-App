import SwiftUI
import PhotoCore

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
    /// Deckt die Kopfleiste (oder nur den Streifen unter der Uhr) ab, damit gescrollter Text dort nicht durchscheint.
    func statusBarShield(_ color: Color) -> some View {
        overlay(alignment: .top) { Color.clear.frame(height: 1).background(color, ignoresSafeAreaEdges: .top) }
    }
}

/// Wer gerade handeln muss, als kurzer Satz. Läuft eine Frist, sagt das die Kehre (`DeadlineLane`).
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
        Text(yours ? T("turn.a11y.you") : T("turn.a11y.party", party))
            .font(Typo.text(17, .semibold, .headline)).foregroundStyle(Palette.ink)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityIdentifier("turnLine")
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

/// Ein Grund als Zeile: Haken für Erfülltes, Strich für Vorbehalte. Im Ergebnis die Kurzform, in „Rechenweg“ der ganze Satz.
struct ReasonRow: View {
    let key: String
    var short = false

    var body: some View {
        let met = ReasonKind.of(key) == .met
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            Image(systemName: met ? "checkmark" : "minus")
                .font(Typo.text(15, .semibold, .subheadline))
                .foregroundStyle(met ? Palette.accent : Palette.subtle)
                .frame(minWidth: 18)
                .accessibilityHidden(true)
            Text(T(short ? key + ".short" : key)).font(Typo.text(short ? 16 : 17, .regular, .callout))
                .foregroundStyle(met || !short ? Palette.ink : Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .padding(.vertical, short ? 5 : 12)
        .accessibilityElement(children: .combine)
    }
}

/// Nummerierter Schritt: die Zahl in Akzentfarbe, daneben, was zu tun ist.
struct StepRow: View {
    let number: Int
    let text: String

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Text(String(number)).font(Typo.text(17, .semibold)).monospacedDigit().foregroundStyle(Palette.accent)
                .frame(minWidth: 14, alignment: .leading)
            Text(text).font(Typo.text(17)).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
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
            .padding(.horizontal, 20).padding(.vertical, 8)
            .font(Typo.text(17, .semibold, .headline))
            .foregroundStyle(Palette.onAccent)
            .frame(maxWidth: .infinity, minHeight: 54)
            .background(Palette.accent, in: Capsule())
        }
        .buttonStyle(.plain)
    }
}

/// Runder Knopf oben links in jedem Blatt: überall dasselbe Zeichen, dieselbe Größe.
struct CloseButton: View {
    var id = "close"
    let action: () -> Void

    var body: some View {
        Button(action: action) { Image(systemName: "xmark") }
            .accessibilityLabel(T("common.close"))
            .accessibilityIdentifier(id)
    }
}

/// Auswahlpunkt vor einer Zeile (Vorfall, Tarif).
struct RadioMark: View {
    let isOn: Bool

    var body: some View {
        Circle().strokeBorder(isOn ? Palette.accent : Palette.muted, lineWidth: isOn ? 7 : 1.5)
            .frame(width: 22, height: 22)
            .accessibilityHidden(true)
    }
}

/// Schalter der App: endet genau an der Trennlinie (der Schalter von iOS ragt darüber hinaus). Vorgelesen wird er wie jeder andere.
struct LineSwitchStyle: ToggleStyle {
    func makeBody(configuration: Configuration) -> some View {
        Button {
            Haptics.tick()
            withAnimation(.snappy(duration: 0.2)) { configuration.isOn.toggle() }
        } label: {
            HStack(spacing: 14) {
                configuration.label.multilineTextAlignment(.leading)
                Spacer(minLength: 0)
                Capsule().fill(configuration.isOn ? Palette.accent : Palette.bandOpen)
                    .frame(width: 51, height: 31)
                    .overlay(alignment: configuration.isOn ? .trailing : .leading) {
                        Circle().fill(configuration.isOn ? Palette.onAccent : Color.white).frame(width: 27, height: 27).padding(2)
                    }
            }
            .padding(.vertical, 8)
            .frame(minHeight: 50)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityRepresentation {
            Toggle(isOn: configuration.$isOn) { configuration.label }.toggleStyle(.switch)
        }
    }
}

/// Textlink in Akzentfarbe.
struct TextLink: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title).font(Typo.text(17, .semibold, .headline)).foregroundStyle(Palette.accent)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

/// Zwei gleich gewichtete Antworten nebeneinander („Geld ist da“ / „Abgelehnt“), bei großer Schrift untereinander.
struct AnswerPair: View {
    struct Choice {
        let title: String
        let id: String
        let action: () -> Void
    }

    let choices: [Choice]
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let big = typeSize.isAccessibilitySize
        let layout = big ? AnyLayout(VStackLayout(spacing: 10)) : AnyLayout(HStackLayout(spacing: 10))
        layout {
            ForEach(choices.indices, id: \.self) { i in
                Button(action: choices[i].action) {
                    Text(choices[i].title).font(Typo.text(17, .semibold, .headline)).foregroundStyle(Palette.accent)
                        .multilineTextAlignment(.center).lineLimit(3).minimumScaleFactor(0.8)
                        .padding(.horizontal, 12).padding(.vertical, 8)
                        .frame(maxWidth: .infinity, minHeight: big ? 64 : 52, maxHeight: .infinity)
                        .background(Palette.tint, in: Capsule())
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier(choices[i].id)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
    }
}

/// Überschrift eines Abschnitts, überall gleich.
struct SectionTitle: View {
    let text: String
    @Environment(\.dynamicTypeSize) private var typeSize

    init(_ text: String) { self.text = text }

    var body: some View {
        Text(text).font(typeSize.isAccessibilitySize ? Typo.question : Typo.text(15, .semibold, .subheadline)).foregroundStyle(Palette.ink)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Zeile einer Akte: kleine Kehre in fester Spalte, Name, Stand, rechts Betrag oder Resttage und der Pfeil.
/// Bei Bedienungshilfe-Schriftgrößen steht alles untereinander.
struct LaneRow: View {
    let look: MiniLane.Look
    let title: String
    let subtitle: String
    var value = ""
    /// Resttage in Akzentfarbe und halbfett.
    var isUrgent = false
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        Group {
            if typeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: 6) {
                    texts
                    if !value.isEmpty { valueText }
                    HStack { MiniLane(look: look); Spacer(minLength: 0); Chevron() }
                }
            } else {
                HStack(spacing: 16) {
                    MiniLane(look: look)
                    texts
                    HStack(spacing: 10) {
                        if !value.isEmpty { valueText.lineLimit(1).fixedSize() }
                        Chevron()
                    }
                }
            }
        }
        .padding(.vertical, 14)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private var texts: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title).font(Typo.text(17, .medium, .body)).foregroundStyle(Palette.ink)
            Text(subtitle).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.muted)
        }
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var valueText: some View {
        Text(value).font(Typo.text(16, isUrgent ? .semibold : .regular, .body)).monospacedDigit()
            .foregroundStyle(isUrgent ? Palette.accent : Palette.ink)
    }
}

/// Der Pfeil jeder Zeile, die etwas öffnet.
struct Chevron: View {
    var body: some View {
        Image(systemName: "chevron.right").font(Typo.fixed(14, .semibold, max: 22)).foregroundStyle(Palette.subtle)
            .accessibilityHidden(true)
    }
}

/// Zeilen eines Blocks mit feinen Linien dazwischen, keine nach der letzten.
struct RowStack<Item, Row: View>: View {
    let items: [Item]
    @ViewBuilder let row: (Item) -> Row

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(items.enumerated()), id: \.offset) { i, item in
                if i > 0 { Hairline() }
                row(item)
            }
        }
    }
}

struct Hairline: View {
    var body: some View { Rectangle().fill(Palette.line).frame(height: 1).accessibilityHidden(true) }
}

/// Seitentitel, überall gleich.
struct ScreenHeader: View {
    let title: String

    var body: some View {
        Text(title).font(Typo.title).foregroundStyle(Palette.ink)
            .lineLimit(1).minimumScaleFactor(0.7)
            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            .accessibilityAddTraits(.isHeader)
    }
}

extension View {
    /// Sichtbares Eingabefeld, bündig mit dem Seitenrand.
    func fieldBox(isOn: Bool = false) -> some View {
        let shape = RoundedRectangle(cornerRadius: 12, style: .continuous)
        return background(Palette.card, in: shape)
            .overlay(shape.strokeBorder(isOn ? Palette.accent : Palette.bandOpen, lineWidth: isOn ? 2 : 1))
            .contentShape(Rectangle())
    }

    /// Die eine Feldform beim Eintippen: Beschriftung klein oben, Wert darunter, runder Rahmen.
    func editorField(isOn: Bool = false, alignment: Alignment = .leading) -> some View {
        font(Typo.text(17)).foregroundStyle(Palette.ink)
            .padding(.horizontal, 14).padding(.vertical, 10)
            .frame(maxWidth: .infinity, minHeight: 64, maxHeight: .infinity, alignment: alignment)
            .fieldBox(isOn: isOn)
    }

    /// Formular in den Farben der App, mit einem Hauptknopf darunter.
    func formSheet<Footer: View>(@ViewBuilder _ footer: () -> Footer) -> some View {
        scrollContentBackground(.hidden).background(Palette.card).fixedFooter(color: Palette.card, footer)
    }

    /// Der große Satz: enge Laufweite, etwas Luft zwischen den Zeilen.
    func sentenceStyle() -> some View {
        tracking(-0.7).lineSpacing(1.5).foregroundStyle(Palette.ink)
            .fixedSize(horizontal: false, vertical: true)
    }

    /// Fester Fuß über der Leiste oder dem Bildschirmrand, deckend: Kein Satz steht halb ausgeblendet da. Bei
    /// Bedienungshilfe-Schriftgrößen stehen die Knöpfe stattdessen im Inhalt (`shown: false`) und rollen mit.
    func fixedFooter<Footer: View>(shown: Bool = true, color: Color = Palette.paper, @ViewBuilder _ footer: () -> Footer) -> some View {
        modifier(FixedFooter(shown: shown, color: color, footer: footer()))
    }
}

private struct FixedFooter<Footer: View>: ViewModifier {
    let shown: Bool
    let color: Color
    let footer: Footer
    @State private var hidesContent = false

    func body(content: Content) -> some View {
        content
            .modifier(HiddenBelow(isHidden: $hidesContent))
            .safeAreaInset(edge: .bottom, spacing: 0) {
                if shown {
                    footer
                        .padding(.horizontal, 20).padding(.top, 12).padding(.bottom, 14)
                        .frame(maxWidth: .infinity)
                        .background(color)
                        .overlay(alignment: .top) { if hidesContent { Hairline() } }
                }
            }
    }
}

/// Meldet, ob unter dem Fuß noch Inhalt liegt: Nur dann trägt er eine Linie. Vor iOS 18 ist das nicht messbar, dort steht sie immer.
private struct HiddenBelow: ViewModifier {
    @Binding var isHidden: Bool

    func body(content: Content) -> some View {
        if #available(iOS 18.0, *) {
            content.onScrollGeometryChange(for: Bool.self) { geo in
                // 24 = der leere Rand am Ende jeder Seite.
                geo.visibleRect.maxY < geo.contentSize.height - 25
            } action: { _, new in
                isHidden = new
            }
        } else {
            content.onAppear { isHidden = true }
        }
    }
}

/// Einfache Zeile, die etwas öffnet: Bezeichnung, Wert, Pfeil; mindestens 50 hoch. Bei großer Schrift untereinander.
struct LinkRow: View {
    let title: String
    var value = ""
    var isStrong = false
    /// Ohne Pfeil, wenn die Zeile nur etwas nennt oder gleich etwas tut.
    var opens = true
    var color: Color = Palette.ink
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        Group {
            if typeSize.isAccessibilitySize {
                HStack(spacing: 10) {
                    VStack(alignment: .leading, spacing: 2) {
                        titleText
                        if !value.isEmpty { valueText }
                    }
                    .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                    if opens { Chevron() }
                }
            } else {
                HStack(spacing: 10) {
                    ViewThatFits(in: .horizontal) {
                        HStack(alignment: .firstTextBaseline, spacing: 12) {
                            titleText.lineLimit(1)
                            Spacer(minLength: 0)
                            valueText.lineLimit(1)
                        }
                        VStack(alignment: .leading, spacing: 2) { titleText; valueText }
                            .fixedSize(horizontal: false, vertical: true)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    if opens { Chevron() }
                }
            }
        }
        .multilineTextAlignment(.leading)
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, minHeight: 50, alignment: .leading)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private var titleText: Text { Text(title).font(Typo.text(16)).foregroundColor(color) }
    private var valueText: Text {
        Text(value).font(Typo.text(16, isStrong ? .semibold : .regular)).foregroundColor(isStrong ? Palette.ink : Palette.muted)
    }
}
