import SwiftUI
import UIKit
import PhotoCore

/// Bausteine der Fassung „Maßband“: viel Weiß, Listen ohne Karten mit feinen Linien, eine große leichte Zahl je Seite.
typealias Palette = AppRecipe.Palette

/// Die große, leichte Zahl einer Seite (höchstens eine je Seite).
struct BigAmount: View {
    let text: String
    @ScaledMetric(relativeTo: .largeTitle) private var scale: CGFloat = 1
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        Text(text)
            .font(.appFixed(typeSize.isAccessibilitySize ? 72 : 62 * min(max(scale, 1), 1.15), .light))
            .tracking(-1.6)
            .monospacedDigit()
            .foregroundStyle(Palette.ink)
            .rollsNumber(text)
            .lineLimit(1)
            .minimumScaleFactor(0.5)
            .padding(.leading, -3)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Bewegung nur, wenn „Bewegung reduzieren“ aus ist; sonst steht das Ergebnis gleich da.
@MainActor
func withMotion(_ animation: Animation = .snappy(duration: 0.25), _ change: () -> Void) {
    withAnimation(UIAccessibility.isReduceMotionEnabled ? nil : animation, change)
}

/// Eine Zahl, die der Nutzer gerade ändert, läuft zum neuen Wert; beim ersten Anzeigen steht sie gleich da.
private struct RollingNumber: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let text: String

    func body(content: Content) -> some View {
        content
            .contentTransition(reduceMotion ? .identity : .numericText())
            .animation(reduceMotion ? nil : .snappy(duration: 0.25), value: text)
    }
}

extension View {
    func rollsNumber(_ text: String) -> some View { modifier(RollingNumber(text: text)) }

    /// Grund der Formulare in Blättern: derselbe helle Ton wie auf den Unterseiten statt des Graus von iOS.
    func formGround() -> some View {
        scrollContentBackground(.hidden).background(Palette.soft.ignoresSafeArea())
    }
}

/// Nach dem Löschen eines Eintrags: was weg ist und der Weg zurück.
struct UndoBar: View {
    /// So lange bleibt der Weg zurück stehen, mit VoiceOver länger, weil das Vorlesen dauert.
    @MainActor static var seconds: UInt64 { UIAccessibility.isVoiceOverRunning ? 20 : 6 }

    let title: String
    let action: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Text(T("undo.removed", title))
                .font(.app(.subheadline))
                .foregroundStyle(Palette.ink)
                .lineLimit(2)
            Spacer(minLength: 0)
            Button(T("undo.action")) {
                Haptics.tap()
                action()
            }
            .buttonStyle(OutlinePillStyle())
        }
        .padding(.leading, 18)
        .padding([.vertical, .trailing], 6)
        // Außen 28 = innen 22 plus 6 Abstand.
        .background(Palette.soft, in: RoundedRectangle(cornerRadius: 28))
    }
}

/// Angefangene Eingaben gehen nie still verloren: Mit Eingaben lässt sich das Blatt nicht wegwischen, und „Abbrechen“ oder das Kreuz
/// fragen einmal nach (`asking`). Ohne Eingaben schließt es sofort.
private struct InputGuard: ViewModifier {
    let hasInput: Bool
    @Binding var asking: Bool
    let title: String
    let message: String
    let discard: () -> Void

    func body(content: Content) -> some View {
        content
            .interactiveDismissDisabled(hasInput)
            .alert(title, isPresented: $asking) {
                Button(T("discard.confirm"), role: .destructive, action: discard)
                Button(T("discard.keep"), role: .cancel) {}
            } message: {
                Text(message)
            }
    }
}

extension View {
    /// Für Blätter, deren Eingaben erst mit „Speichern“ oder „Fertig“ gelten.
    func guardsInput(_ hasInput: Bool, asking: Binding<Bool>, discard: @escaping () -> Void) -> some View {
        modifier(InputGuard(hasInput: hasInput, asking: asking, title: T("discard.title"), message: T("discard.message"), discard: discard))
    }
}

/// Zwei Teile nebeneinander (links Text, rechts Betrag); bei sehr großer Schrift untereinander, damit kein Wort und
/// keine Zahl mitten umbricht.
struct SideBySide<Leading: View, Trailing: View>: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    var alignment: VerticalAlignment = .center
    @ViewBuilder let leading: () -> Leading
    @ViewBuilder let trailing: () -> Trailing

    var body: some View {
        if typeSize.isAccessibilitySize {
            VStack(alignment: .leading, spacing: 4) {
                leading()
                trailing()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        } else {
            HStack(alignment: alignment, spacing: 14) {
                leading()
                Spacer(minLength: 0)
                trailing()
            }
        }
    }
}

/// Trennlinie zwischen Zeilen.
struct Hairline: View {
    var body: some View { Rectangle().fill(Palette.line).frame(height: 1).accessibilityHidden(true) }
}

/// Pfeil am Ende einer Zeile, die etwas öffnet.
struct RowArrow: View {
    var symbol = "chevron.right"

    var body: some View {
        Image(systemName: symbol)
            .font(.app(.footnote, .semibold))
            .foregroundStyle(Palette.muted)
            .accessibilityHidden(true)
    }
}

/// Überschrift einer Gruppe: Titel links, leiser Hinweis rechts.
struct GroupTitle: View {
    let title: String
    var trailing: String = ""
    var alert = false
    /// Neben einer Summe lieber etwas kleiner als in zwei Zeilen.
    var isOneLine = false

    var body: some View {
        SideBySide(alignment: .firstTextBaseline) {
            Text(title)
                .font(.app(.title3, .semibold))
                .lineLimit(isOneLine ? 1 : nil)
                .minimumScaleFactor(isOneLine ? 0.75 : 1)
                .foregroundStyle(alert ? Palette.alert : Palette.ink)
        } trailing: {
            if !trailing.isEmpty {
                Text(trailing)
                    .font(.app(.subheadline))
                    .monospacedDigit()
                    .foregroundStyle(Palette.muted)
            }
        }
        .padding(.top, 20)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }
}

/// Eine Zeile einer Liste ohne Karte: Titel und Unterzeile links, Betrag (und Zusatz) rechts auf der Höhe des Titels,
/// Linie darunter. Mindestens 64 pt hoch.
struct LedgerRow<Trailing: View>: View {
    let title: String
    var subtitle: String = ""
    var subtitleColor: Color = Palette.muted
    var amount: String = ""
    var amountColor: Color = Palette.ink
    var showsDivider = true
    @ViewBuilder var trailing: () -> Trailing
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        VStack(spacing: 0) {
            if typeSize.isAccessibilitySize { stacked } else { sideBySide }
            if showsDivider { Hairline() }
        }
        .contentShape(Rectangle())
    }

    private var sideBySide: some View {
        // Ohne Betrag steht rechts ein Knopf oder Pfeil: der sitzt in der Mitte der Zeile.
        HStack(alignment: amount.isEmpty ? .center : .firstTextBaseline, spacing: 14) {
            VStack(alignment: .leading, spacing: 1) {
                titleText.lineLimit(2)
                if !subtitle.isEmpty { fittedSubtitle }
            }
            Spacer(minLength: 0)
            VStack(alignment: .trailing, spacing: 1) {
                if !amount.isEmpty { amountText.lineLimit(1) }
                trailing()
            }
        }
        .multilineTextAlignment(.leading)
        .padding(.vertical, 11)
        .frame(minHeight: 63, alignment: subtitle.isEmpty ? .center : .top)
    }

    private var stacked: some View {
        VStack(alignment: .leading, spacing: 2) {
            titleText
            if !amount.isEmpty { amountText.lineLimit(1).minimumScaleFactor(0.6) }
            if !subtitle.isEmpty {
                Text(subtitle.stackedParts).font(.app(.subheadline)).monospacedDigit().foregroundStyle(subtitleColor)
            }
            trailing()
        }
        .multilineTextAlignment(.leading)
        .padding(.vertical, 16)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Passt „Arbeit · Zustand“ nicht in eine Zeile, steht jeder Teil in seiner eigenen, statt dass der Punkt am Ende hängt.
    @ViewBuilder
    private var fittedSubtitle: some View {
        if subtitle.contains(" · ") {
            ViewThatFits(in: .horizontal) {
                subtitleText.lineLimit(1)
                Text(subtitle.stackedParts).font(.app(.subheadline)).monospacedDigit().foregroundStyle(subtitleColor).lineLimit(3)
            }
        } else {
            subtitleText.lineLimit(2)
        }
    }

    private var titleText: some View { Text(title).font(.app(.body, .medium)).foregroundStyle(Palette.ink) }
    private var subtitleText: some View { Text(subtitle).font(.app(.subheadline)).monospacedDigit().foregroundStyle(subtitleColor) }
    private var amountText: some View { Text(amount).font(.app(.body, .medium)).monospacedDigit().foregroundStyle(amountColor) }
}

extension LedgerRow where Trailing == EmptyView {
    init(title: String, subtitle: String = "", subtitleColor: Color = Palette.muted, amount: String = "",
         amountColor: Color = Palette.ink, showsDivider: Bool = true) {
        self.init(title: title, subtitle: subtitle, subtitleColor: subtitleColor, amount: amount,
                  amountColor: amountColor, showsDivider: showsDivider) { EmptyView() }
    }
}

/// Knopf in einer Zeile: 44 pt hohe Kapsel mit feinem Rand (z. B. „Erinnern“).
struct OutlinePillStyle: ButtonStyle {
    /// Weniger Rand, wenn zwei Kapseln nebeneinander passen sollen.
    var inset: CGFloat = 18

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.app(.subheadline, .semibold))
            .foregroundStyle(Palette.ink)
            .multilineTextAlignment(.center)
            .padding(.horizontal, inset)
            .padding(.vertical, 6)
            .frame(minHeight: 44)
            .overlay(Capsule().strokeBorder(Palette.tick, lineWidth: 1.2))
            .contentShape(Capsule())
            .opacity(configuration.isPressed ? 0.6 : 1)
    }
}

/// Dieselbe Kapsel in Schwarz für die eine Zeile, die zuerst dran ist.
struct SolidPillStyle: ButtonStyle {
    var inset: CGFloat = 18

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.app(.subheadline, .semibold))
            .foregroundStyle(Palette.onButton)
            .multilineTextAlignment(.center)
            .padding(.horizontal, inset)
            .padding(.vertical, 6)
            .frame(minHeight: 44)
            .background(Palette.button, in: Capsule())
            .contentShape(Capsule())
            .opacity(configuration.isPressed ? 0.8 : 1)
    }
}

/// Der Hauptknopf: schwarze Kapsel, 56 pt hoch, über die ganze Breite; Maße und Schrift wie „Weiter“ im Fragebogen.
struct InkPillStyle: ButtonStyle {
    var minHeight: CGFloat = 56
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.app(.headline, .semibold))
            .lineLimit(2)
            .minimumScaleFactor(0.75)
            .multilineTextAlignment(.center)
            // Gesperrt: graue Fläche mit gut lesbarer Schrift statt eines halb durchsichtigen Knopfes.
            .foregroundStyle(isEnabled ? Palette.onButton : Palette.muted)
            .padding(.horizontal, 18)
            .padding(.vertical, 6)
            .frame(maxWidth: .infinity, minHeight: minHeight)
            .background(isEnabled ? Palette.button : Palette.line, in: Capsule())
            .opacity(configuration.isPressed ? 0.8 : 1)
            .scaleEffect(configuration.isPressed && !reduceMotion ? 0.98 : 1)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

/// Zweiter Weg unter dem Hauptknopf: nur Text, 48 pt hoch.
struct QuietButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.app(.subheadline, .semibold))
            .foregroundStyle(Palette.ink)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity, minHeight: 48)
            .contentShape(Rectangle())
            .opacity(configuration.isPressed ? 0.6 : 1)
    }
}

/// Schalter in Schwarz (dunkel: hell mit schwarzem Knopf).
struct InkSwitchStyle: ToggleStyle {
    func makeBody(configuration: Configuration) -> some View {
        Button {
            Haptics.tick()
            withMotion(.snappy(duration: 0.2)) { configuration.isOn.toggle() }
        } label: {
            HStack(spacing: 14) {
                configuration.label.multilineTextAlignment(.leading)
                Spacer(minLength: 0)
                Capsule()
                    .fill(configuration.isOn ? Palette.button : Palette.tick)
                    .frame(width: 51, height: 31)
                    .overlay(alignment: configuration.isOn ? .trailing : .leading) {
                        Circle().fill(configuration.isOn ? Palette.onButton : Color.white).frame(width: 27, height: 27).padding(2)
                    }
            }
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityRepresentation {
            Toggle(isOn: configuration.$isOn) { configuration.label }.toggleStyle(.switch)
        }
    }
}

extension View {
    /// Rollt der Inhalt unter die Uhr, deckt die Seitenfarbe ihn dort ab.
    /// `isSoft`: weich auslaufend, damit keine Zeile hart an der Uhr abbricht. Rollt eine farbige Fläche darunter, endet sie besser hart.
    /// `isOn`: aus, solange ein randloses Foto hinter der Uhr stehen soll.
    func coversStatusBar(isSoft: Bool = true, isOn: Bool = true) -> some View {
        overlay(alignment: .top) {
            LinearGradient(colors: [Palette.canvas, Palette.canvas.opacity(0)], startPoint: .top, endPoint: .bottom)
                .frame(height: 12)
                .opacity(isSoft ? 1 : 0)
                .background(alignment: .top) { Color.clear.frame(height: 1).background(Palette.canvas, ignoresSafeAreaEdges: .top) }
                .opacity(isOn ? 1 : 0)
                .allowsHitTesting(false)
        }
    }
}

extension View {
    /// Rollt der Inhalt bis an den unteren Rand, deckt die Seitenfarbe ihn unter dem Home-Balken ab, damit dort keine halbe Zeile steht.
    func coversHomeBar(_ isOn: Bool = true) -> some View {
        overlay(alignment: .bottom) {
            Color.clear
                .frame(height: 1)
                .background(isOn ? Palette.canvas : Color.clear, ignoresSafeAreaEdges: .bottom)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
        }
    }
}

/// Runder Knopf im Kopf einer Seite: 44 pt, hellgrau, überall gleich.
struct RoundIcon: View {
    let symbol: String
    /// Auf einem Foto weiß mit dunklem Zeichen, sonst hellgrau.
    var ground: Color = Palette.soft
    var ink: Color = Palette.ink

    var body: some View {
        Image(systemName: symbol)
            .font(.system(size: 17, weight: .semibold))
            .foregroundStyle(ink)
            .frame(width: 44, height: 44)
            .background(ground, in: Circle())
            .contentShape(Circle())
    }
}

/// Die Leiste oben auf jeder Seite ohne Menü: Titel in der Mitte, links und rechts höchstens je ein runder Knopf, auf
/// derselben Höhe wie auf den Hauptseiten. Deckend, damit gerollter Text nicht durchscheint.
struct HeaderBar<Leading: View, Trailing: View>: View {
    let title: String
    /// Zweite, leise Zeile, z. B. für wen das Aufmaß ist; bei sehr großer Schrift fehlt der Platz dafür.
    var subtitle = ""
    @ViewBuilder let leading: () -> Leading
    @ViewBuilder let trailing: () -> Trailing
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        ZStack {
            VStack(spacing: 0) {
                Text(title)
                    .font(.app(.headline))
                    .foregroundStyle(Palette.ink)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                    .accessibilityAddTraits(.isHeader)
                    .accessibilityHidden(title.isEmpty)
                if !subtitle.isEmpty, typeSize <= .xxxLarge {
                    Text(subtitle)
                        .font(.app(.footnote))
                        .foregroundStyle(Palette.muted)
                        .dynamicTypeSize(...DynamicTypeSize.xLarge)
                }
            }
            .lineLimit(1)
            .minimumScaleFactor(0.6)
            .padding(.horizontal, 52)
            HStack {
                leading()
                Spacer()
                trailing()
            }
        }
        .frame(height: 60)
        .padding(.horizontal, 20)
        .background(Palette.canvas, ignoresSafeAreaEdges: .top)
    }
}

/// Runder Knopf im Kopf mit seiner Aufgabe.
struct HeaderButton: View {
    let symbol: String
    let label: String
    let action: () -> Void

    var body: some View {
        Button {
            Haptics.tap()
            action()
        } label: { RoundIcon(symbol: symbol) }
            .buttonStyle(.plain)
            .accessibilityLabel(label)
    }
}

/// Kopf einer Seite, die sich über alles legt (Aufmaß, Vorschläge aus dem Foto, Bezahlseite, Erinnerung): rechts immer das
/// Kreuz, links höchstens ein weiterer Knopf.
struct SheetHeader<Leading: View>: View {
    let title: String
    var subtitle = ""
    let onClose: () -> Void
    @ViewBuilder let leading: () -> Leading

    var body: some View {
        HeaderBar(title: title, subtitle: subtitle, leading: leading) {
            HeaderButton(symbol: "xmark", label: T("common.close"), action: onClose)
        }
    }
}

extension SheetHeader where Leading == EmptyView {
    init(title: String, subtitle: String = "", onClose: @escaping () -> Void) {
        self.init(title: title, subtitle: subtitle, onClose: onClose) { EmptyView() }
    }
}

/// Unterseite mit demselben Kopf wie die übrigen Seiten statt der Systemleiste; Zurückwischen bleibt.
private struct Subpage<Trailing: View>: ViewModifier {
    @Environment(\.dismiss) private var dismiss
    let title: String
    let trailing: Trailing

    func body(content: Content) -> some View {
        content
            .safeAreaInset(edge: .top, spacing: 0) {
                HeaderBar(title: title) {
                    HeaderButton(symbol: "chevron.left", label: coreText("common.back")) { dismiss() }
                } trailing: { trailing }
            }
            .background { SwipeBack().accessibilityHidden(true) }
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar(.hidden, for: .navigationBar)
    }
}

extension View {
    func subpage(_ title: String) -> some View { modifier(Subpage(title: title, trailing: EmptyView())) }

    func subpage<Trailing: View>(_ title: String, @ViewBuilder trailing: () -> Trailing) -> some View {
        modifier(Subpage(title: title, trailing: trailing()))
    }
}

/// Ohne Systemleiste schaltet iOS das Zurückwischen vom Rand ab; hier wird es wieder eingeschaltet.
private struct SwipeBack: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> Host { Host() }
    func updateUIViewController(_ controller: Host, context: Context) {}

    final class Host: UIViewController {
        override func viewDidAppear(_ animated: Bool) {
            super.viewDidAppear(animated)
            guard let gesture = navigationController?.interactivePopGestureRecognizer else { return }
            gesture.delegate = SwipeBackGate.shared
            gesture.isEnabled = true
        }
    }
}

/// Lässt das Wischen nur zu, wenn es eine Seite zurück gibt: Auf der untersten Seite bliebe die App sonst hängen.
@MainActor
private final class SwipeBackGate: NSObject, UIGestureRecognizerDelegate {
    static let shared = SwipeBackGate()

    func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        guard let navigation = gestureRecognizer.view?.next as? UINavigationController else { return false }
        return navigation.viewControllers.count > 1 && navigation.transitionCoordinator == nil
    }
}

/// Linie über dem festen Fuß, nur solange Inhalt darunter durchrollt. `footerTop` ist die Oberkante des Fußes, das Ende des
/// Inhalts meldet `endsAboveFooter`; beides in Bildschirmpunkten.
struct FooterEdge: Equatable {
    var footerTop: CGFloat = .infinity
    var showsLine = false
}

extension View {
    /// An den rollenden Inhalt (ohne seinen Abstand unten).
    func endsAboveFooter(_ edge: Binding<FooterEdge>) -> some View {
        background {
            GeometryReader { proxy in
                let isCovered = proxy.frame(in: .global).maxY > edge.wrappedValue.footerTop + 1
                Color.clear.onChange(of: isCovered, initial: true) { _, new in
                    if edge.wrappedValue.showsLine != new { edge.wrappedValue.showsLine = new }
                }
            }
        }
    }

    /// An den festen Fuß: deckender Grund, Linie nur bei Bedarf.
    func footerGround(_ edge: Binding<FooterEdge>) -> some View {
        background {
            GeometryReader { proxy in
                Color.clear.onChange(of: proxy.frame(in: .global).minY.rounded(), initial: true) { _, new in
                    if edge.wrappedValue.footerTop != new { edge.wrappedValue.footerTop = new }
                }
            }
        }
        .background {
            Palette.canvas
                .ignoresSafeArea(edges: .bottom)
                .overlay(alignment: .top) { Hairline().opacity(edge.wrappedValue.showsLine ? 1 : 0) }
        }
    }
}

/// Rollende Seite mit festem, deckendem Fuß. Bei sehr großer Schrift rollt der Fuß am Ende mit, damit
/// der Inhalt Platz hat; mit `keepsFooter` bleibt er auch dann unten stehen, in begrenzter Schriftgröße.
struct FooterPage<Content: View, Footer: View>: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    var showsFooter = true
    var keepsFooter = false
    @ViewBuilder let content: () -> Content
    @ViewBuilder let footer: () -> Footer
    @State private var edge = FooterEdge()

    var body: some View {
        let rollsFooter = typeSize.isAccessibilitySize && !keepsFooter
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                content()
                if rollsFooter, showsFooter { footer().padding(20) }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .endsAboveFooter($edge)
            .padding(.bottom, 24)
        }
        .coversHomeBar(rollsFooter)
        .background(Palette.canvas.ignoresSafeArea())
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if !rollsFooter, showsFooter { fixedFooter.dynamicTypeSize(...(keepsFooter ? DynamicTypeSize.xxxLarge : DynamicTypeSize.accessibility5)) }
        }
    }

    private var fixedFooter: some View {
        footer()
            .padding(.horizontal, 20)
            .padding(.top, 12)
            .padding(.bottom, 8)
            .frame(maxWidth: .infinity)
            .footerGround($edge)
    }
}

/// Links die Summe (32 pt) mit ihrem Namen darunter, rechts der Hauptknopf. Reicht der Platz nicht, steht der Knopf darunter.
struct SumAndButton<Label: View>: View {
    let title: String
    let amount: String
    @ViewBuilder let button: () -> Label

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 16) {
                sum.fixedSize()
                Spacer(minLength: 0)
                button().frame(width: 168)
            }
            VStack(alignment: .leading, spacing: 10) {
                sum
                button()
            }
        }
    }

    private var sum: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(amount)
                .font(.appSize(32, .regular, relativeTo: .title))
                .tracking(-0.6)
                .monospacedDigit()
                .foregroundStyle(Palette.ink)
                .rollsNumber(amount)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
            Text(title).font(.app(.subheadline)).monospacedDigit().foregroundStyle(Palette.muted)
        }
        .accessibilityElement(children: .combine)
    }
}

/// Zustand als Wort (Angebote beim Suchen): abgelehnt Rot, abgerechnet mit Haken.
struct StatusWord: View {
    let doc: BillingDocument
    let isBilled: Bool
    var isExpired = false

    var body: some View {
        let status = DocumentStatus.of(doc)
        HStack(spacing: 6) {
            if isBilled {
                Image(systemName: "checkmark").font(.app(.caption, .semibold)).accessibilityHidden(true)
                Text(T("offer.state.billed"))
            } else {
                Text(isExpired ? T("offer.state.expired") : status.title)
            }
        }
        .font(.app(.subheadline))
        .foregroundStyle(!isBilled && status == .declined ? Palette.alert : Palette.muted)
        .accessibilityElement(children: .combine)
    }
}

extension String {
    /// Datum, Zahl und Einheit bleiben in einer Zeile.
    var unbroken: String { replacingOccurrences(of: " ", with: "\u{00A0}") }

    /// „E-Rechnung“ und „E-Mail“ trennen sich nicht nach dem Bindestrich. Barlow hat keinen geschützten Bindestrich, darum
    /// steht dahinter ein unsichtbares Zeichen, das den Umbruch verbietet.
    var keepsHyphen: String {
        replacingOccurrences(of: #"\b([Ee])-(?=\p{L})"#, with: "$1-\u{2060}", options: .regularExpression)
    }

    /// IBAN zum Ablesen: „DE02 1203 0000 0000 2020 51“.
    var inGroupsOfFour: String {
        let plain = Array(filter { !$0.isWhitespace })
        return stride(from: 0, to: plain.count, by: 4).map { String(plain[$0..<Swift.min($0 + 4, plain.count)]) }.joined(separator: " ")
    }

    /// Barlow kennt die schmalen Leerzeichen nicht (Französisch trennt damit Tausender); eine Ersatzschrift risse dort eine
    /// breite Lücke. Darum das gewöhnliche geschützte Leerzeichen.
    var plainSpaces: String {
        replacingOccurrences(of: "\u{202F}", with: "\u{00A0}").replacingOccurrences(of: "\u{2009}", with: "\u{00A0}")
    }

    /// Bei sehr großer Schrift steht jeder Teil in seiner Zeile, statt dass ein Trennpunkt allein am Rand hängt.
    var stackedParts: String { replacingOccurrences(of: " · ", with: "\n") }
}
