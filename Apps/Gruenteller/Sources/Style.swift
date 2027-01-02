import SwiftUI
import PhotoCore

/// Farben der App. Grün heißt nur „erledigt“ (der Haken in Listen); alles andere ist Tinte und Porzellan.
enum Gruen {
    static let page = pair(0xFFFFFF, 0x0E0F13)
    static let ink = pair(0x14161B, 0xF3F4F7)
    static let onInk = pair(0xFFFFFF, 0x14161B)
    static let mute = pair(0x616672, 0xA2A7B3)
    static let line = pair(0xE8EAEE, 0x262932)
    static let soft = pair(0xF3F4F7, 0x1B1D24)
    static let quiet = pair(0xA6ABB6, 0x646A78)
    /// Haken in Listen, sonst nichts.
    static let green = pair(0x74B72B, 0x7FC833)
    static let onGreen = pair(0x14161B, 0x14161B)
    /// Eingeschalteter Schalter; im Dunkeln grau, damit der weiße Knopf sichtbar bleibt.
    static let switchOn = pair(0x14161B, 0x8A91A0)
    /// Neutrale Füllung eines Felds ohne Foto: im Hellen dunkler, im Dunkeln heller als ein leeres Feld. So bleibt kein heller Fleck.
    static let tray = pair(0xC9D0DC, 0x5A6170)
    /// Felder ohne Foto am Teller der neuen Gestaltung: deutlich anders als die leere Mulde.
    static let leaf = pair(0xBFE08F, 0x4C6B2A)
    /// Porzellan: Rand, Spiegel, Umriss, leeres Feld.
    static let rimLight = pair(0xFFFFFF, 0x33363F)
    static let rimShade = pair(0xEDEFF3, 0x22242B)
    static let wellLight = pair(0xFBFBFC, 0x1F2128)
    static let wellShade = pair(0xEDEFF3, 0x292C34)
    static let outline = pair(0xE1E4EA, 0x444853)
    static let hole = pair(0xDDE2EA, 0x343945)

    /// Unterseiten mit Eingaben: zarter Grund, Zeilen auf Porzellan (wie die Zeilen des Kerns in den Einstellungen).
    static let ground = pair(0xF3F4F7, 0x0E0F13)
    static let row = pair(0xFFFFFF, 0x1B1D24)

    static func shade(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? Color.black.opacity(0.6) : Color(hex: 0x1C2230, opacity: 0.17)
    }

    static let margin: CGFloat = 20
    /// Luft am Seitenende über einem festen Knopf: mindestens so hoch wie dessen Auslauf.
    static let tail: CGFloat = 56

    private static func pair(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(uiColor: UIColor { traits in
            UIColor(Color(hex: traits.userInterfaceStyle == .dark ? dark : light))
        })
    }
}

/// Große Überschrift jeder Seite.
struct PageTitle: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let text: String

    init(_ text: String) { self.text = text }

    var body: some View {
        Text(text)
            .font(.largeTitle.weight(.semibold))
            .tracking(typeSize.isAccessibilitySize ? -1.5 : -0.8)
            .foregroundStyle(Gruen.ink)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Zwischenüberschrift.
struct PartTitle: View {
    let text: String
    init(_ text: String) { self.text = text }

    var body: some View {
        Text(text)
            .font(.title3.weight(.semibold))
            .foregroundStyle(Gruen.ink)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Feine Trennlinie.
struct Rule: View {
    var body: some View { Gruen.line.frame(height: 1).accessibilityHidden(true) }
}

/// Großer Knopf: Tinte (eine Hauptaktion je Seite) oder zarte Fläche.
struct PlateButtonStyle: ButtonStyle {
    var soft = false
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.body.weight(.semibold))
            .multilineTextAlignment(.center)
            .foregroundStyle(soft ? Gruen.ink : Gruen.onInk)
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: 54)
            .background(soft ? Gruen.soft : Gruen.ink, in: Capsule())
            .opacity(configuration.isPressed ? 0.7 : isEnabled ? 1 : 0.45)
            .contentShape(Capsule())
    }
}

/// Kopf jeder Seite, die man wieder schließt: große Überschrift links, runder Knopf rechts, Ränder wie auf den Hauptseiten.
struct ClosingHeader: View {
    let title: String
    var onGround = false
    let onClose: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            PageTitle(title)
            Button(action: onClose) { RoundSymbol(systemImage: "xmark", onGround: onGround) }
                .buttonStyle(.plain)
                .accessibilityLabel(T("common.close"))
        }
        // Lange Wörter wie „Einstellungen“ passen auch bei größter Schrift ungeteilt neben den Knopf.
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }
}

extension View {
    /// Formulare und Listen: Der Kopf steht fest über den Zeilen und ersetzt die Leiste des Systems.
    func closingHeader(_ title: String, top: CGFloat = 4, onClose: @escaping () -> Void) -> some View {
        contentMargins(.horizontal, Gruen.margin, for: .scrollContent)
            .safeAreaInset(edge: .top, spacing: 0) {
                ClosingHeader(title: title, onGround: true, onClose: onClose)
                    .padding(.horizontal, Gruen.margin)
                    .padding(.top, top)
                    .padding(.bottom, 10)
                    .background(Gruen.ground, ignoresSafeAreaEdges: .top)
            }
            .toolbar(.hidden, for: .navigationBar)
    }
}

/// Ohne die Leiste des Systems schaltet iOS das Zurückwischen vom Rand ab; das holt es zurück.
struct SwipeBack: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> Host { Host() }
    func updateUIViewController(_ controller: Host, context: Context) {}

    final class Host: UIViewController {
        override func viewDidAppear(_ animated: Bool) {
            super.viewDidAppear(animated)
            navigationController?.interactivePopGestureRecognizer?.delegate = Gate.shared
            navigationController?.interactivePopGestureRecognizer?.isEnabled = true
        }
    }

    /// Nur auf Unterseiten und nie mitten in einem Wechsel.
    final class Gate: NSObject, UIGestureRecognizerDelegate {
        static let shared = Gate()

        func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
            guard let stack = gestureRecognizer.view?.next as? UINavigationController else { return false }
            return stack.viewControllers.count > 1 && stack.transitionCoordinator == nil
        }
    }
}

/// Kleiner Knopf in einer Zeile.
struct PillButtonStyle: ButtonStyle {
    var onSoft = false
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(isEnabled ? Gruen.ink : Gruen.mute)
            .padding(.horizontal, 17)
            .padding(.vertical, 6)
            .frame(minHeight: 44)
            .background(onSoft ? Gruen.page : Gruen.soft, in: Capsule())
            .opacity(configuration.isPressed ? 0.6 : 1)
            .contentShape(Capsule())
    }
}

/// Runder Zeichen-Knopf (schließen, teilen), 44 Punkt.
struct RoundSymbol: View {
    let systemImage: String
    /// Auf dem zarten Grund der Eingabeseiten wäre der übliche Kreis unsichtbar.
    var onGround = false

    var body: some View {
        Image(systemName: systemImage)
            .font(.system(size: 17, weight: .semibold))
            .foregroundStyle(Gruen.ink)
            .frame(width: 44, height: 44)
            .background(onGround ? Gruen.row : Gruen.soft, in: Circle())
            .contentShape(Circle())
    }
}

/// Runder Haken in Listen.
struct CheckDot: View {
    let on: Bool

    var body: some View {
        ZStack {
            if on {
                Circle().fill(Gruen.green)
                Image(systemName: "checkmark").font(.system(size: 13, weight: .bold)).foregroundStyle(Gruen.onGreen)
            } else {
                Circle().strokeBorder(Gruen.quiet, lineWidth: 1.8)
            }
        }
        .frame(width: 28, height: 28)
        .accessibilityHidden(true)
    }
}

/// Zeile, die bei sehr großer Schrift untereinander statt nebeneinander steht.
struct FlexRow<Leading: View, Trailing: View>: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    var minHeight: CGFloat = 52
    @ViewBuilder var leading: () -> Leading
    @ViewBuilder var trailing: () -> Trailing

    var body: some View {
        Group {
            if typeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: 8) {
                    leading()
                    trailing()
                }
                .padding(.vertical, 12)
            } else {
                HStack(spacing: 12) {
                    leading()
                    Spacer(minLength: 8)
                    trailing()
                }
                .padding(.vertical, 6)
            }
        }
        .frame(maxWidth: .infinity, minHeight: minHeight, alignment: .leading)
        .contentShape(Rectangle())
    }
}

/// Titel mit kleiner Zeile darunter.
struct RowText: View {
    let title: String
    var detail: String = ""
    var struck = false
    /// Nebenzeile größer und in Tinte (neue Gestaltung).
    var isStrong = false

    var body: some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(title).font(.body.weight(.semibold)).foregroundStyle(struck ? Gruen.mute : Gruen.ink)
            if !detail.isEmpty { Text(detail).font(isStrong ? .subheadline : .footnote).foregroundStyle(isStrong ? Gruen.ink : Gruen.mute) }
        }
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
    }
}

/// Kleiner Hinweistext am Seitenende.
struct SmallPrint: View {
    let text: String
    init(_ text: String) { self.text = text }

    var body: some View {
        Text(text)
            .font(.footnote)
            .foregroundStyle(Gruen.mute)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Zeile, die unten nicht ganz auf die Seite passt: Sie bleibt unsichtbar, bis sie ganz da ist, statt halb angeschnitten zu stehen.
/// `limit` = Unterkante der Seite auf dem Bildschirm, `slack` = Luft unter dem Text der Zeile. Ändert nur die Deckkraft, nie die Lage.
struct WholeLine: ViewModifier {
    let limit: CGFloat?
    var slack: CGFloat = 0

    func body(content: Content) -> some View {
        let end = (limit ?? .infinity) + slack
        content.visualEffect { view, area in
            let bottom = area.frame(in: .global).maxY
            // Knapp über 0,01: darunter überspringt VoiceOver die Zeile, darüber sieht man sie als blassen Rest.
            return view.opacity(bottom > end + 1 ? 0.011 : 1)
        }
    }
}

/// Feste Knöpfe am unteren Rand auf ruhiger Fläche; was darunter durchläuft, blendet weich aus.
struct BottomBar<Content: View>: View {
    private static func stops(_ ground: Color) -> [Gradient.Stop] {
        [
            .init(color: ground.opacity(0), location: 0),
            .init(color: ground.opacity(0.45), location: 0.28),
            .init(color: ground.opacity(0.88), location: 0.52),
            .init(color: ground, location: 0.7),
            .init(color: ground, location: 1)
        ]
    }

    @Environment(\.dynamicTypeSize) private var typeSize
    var ground: Color = Gruen.page
    /// Höhe des Auslaufs; Seiten darüber lassen unten mindestens so viel Luft.
    var fade: CGFloat = 40
    @ViewBuilder var content: () -> Content

    var body: some View {
        content()
            .padding(.horizontal, Gruen.margin)
            .padding(.top, 12)
            .padding(.bottom, 16)
            .frame(maxWidth: .infinity)
            .background(ground)
            .overlay(alignment: .top) {
                // Was darunter weiterrollt, läuft weich aus statt mitten in der Zeile zu enden.
                // Das untere Drittel deckt schon ganz: So steht nie eine halbe Zeile über dem Knopf.
                let height: CGFloat = typeSize.isAccessibilitySize ? 56 : fade
                LinearGradient(stops: Self.stops(ground), startPoint: .top, endPoint: .bottom)
                    .frame(height: height)
                    .offset(y: -height)
                    .allowsHitTesting(false)
            }
    }
}

extension View {
    /// Seiten ohne Titelleiste: Was nach oben weiterrollt, verschwindet unter der Uhrzeit, statt dahinter lesbar zu bleiben.
    func coversStatusBar() -> some View {
        safeAreaInset(edge: .top, spacing: 0) {
            Color.clear.frame(height: 0).background(Gruen.page, ignoresSafeAreaEdges: .top).accessibilityHidden(true)
        }
    }
}

// MARK: Seiten auf kleinen iPhones

/// Stapelt Blöcke untereinander. Was im ersten Ausschnitt nicht mehr ganz Platz hat, beginnt erst darunter: Keine Zeile steht halb
/// abgeschnitten über einem festen Knopf. Passt alles, ist es ein gewöhnlicher Stapel.
struct WholeBlocks: Layout {
    /// Höhe des sichtbaren Ausschnitts.
    let viewport: CGFloat

    /// Obere Kanten der Blöcke und die ganze Höhe.
    static func tops(_ heights: [CGFloat], viewport: CGFloat) -> (tops: [CGFloat], total: CGFloat) {
        var tops: [CGFloat] = []
        var y: CGFloat = 0
        for height in heights {
            // Ein Block, der höher ist als der ganze Ausschnitt, ließe sich nirgends ganz zeigen.
            let isCut = y > 0 && y < viewport && y + height > viewport + 0.5
            if isCut && height <= viewport { y = viewport }
            tops.append(y)
            y += height
        }
        return (tops, y)
    }

    private func heights(_ subviews: Subviews, width: CGFloat?) -> [CGFloat] {
        subviews.map { $0.sizeThatFits(ProposedViewSize(width: width, height: nil)).height }
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let ideal: CGFloat = subviews.map { $0.sizeThatFits(.unspecified).width }.max() ?? 0
        let width: CGFloat = proposal.width ?? ideal
        return CGSize(width: width, height: Self.tops(heights(subviews, width: width), viewport: viewport).total)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let tops = Self.tops(heights(subviews, width: bounds.width), viewport: viewport).tops
        for (index, subview) in subviews.enumerated() {
            subview.place(at: CGPoint(x: bounds.minX, y: bounds.minY + tops[index]), anchor: .topLeading,
                          proposal: ProposedViewSize(width: bounds.width, height: nil))
        }
    }
}

/// Rollt nur, wenn nicht alles passt, und zeigt im ersten Ausschnitt nur ganze Blöcke.
struct WholeBlocksScroll<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        GeometryReader { geo in
            ScrollView {
                WholeBlocks(viewport: geo.size.height) { content }
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .scrollBounceBehavior(.basedOnSize)
            .scrollIndicatorsFlash(onAppear: true)
        }
    }
}
