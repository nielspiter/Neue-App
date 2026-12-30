import SwiftUI
import PhotoCore

// Gemeinsame Bausteine aller Seiten: Hauptknopf, Zweitknopf, große Zahl mit Einheit, Seitentitel, Unterseite.

/// Der eine dunkle Hauptknopf einer Seite: Kapsel, 52 hoch, damit er nicht schwerer wirkt als die Zahl darüber.
struct MainButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Brand.font(.headline, weight: .medium))
            // Gesperrt: graue Fläche mit dunkler Schrift, damit das Wort lesbar bleibt.
            .foregroundStyle(isEnabled ? Brand.onInk : Brand.muted)
            .multilineTextAlignment(.center)
            .padding(.vertical, 6)
            .padding(.horizontal, 16)
            .frame(maxWidth: .infinity, minHeight: 52)
            .background(isEnabled ? Brand.ink : Brand.surface2, in: RoundedRectangle(cornerRadius: 36, style: .continuous))
            .contentShape(Rectangle())
            .opacity(configuration.isPressed ? 0.82 : 1)
            .scaleEffect(configuration.isPressed && !reduceMotion ? 0.985 : 1)
            .sensoryFeedback(.impact(weight: .light), trigger: configuration.isPressed) { _, isPressed in isPressed }
    }
}

/// Einträge kommen, gehen und klappen auf mit einer kurzen Bewegung; mit „Bewegung reduzieren“ ohne.
@MainActor
enum ListMotion {
    static func run(_ change: () -> Void) {
        let animation: Animation? = UIAccessibility.isReduceMotionEnabled ? nil : Animation.easeInOut(duration: 0.2)
        withAnimation(animation) { change() }
    }
}

/// Nebenhandlung als helle Kapsel, 44 hoch, so breit wie ihr Wort: auf den ersten Blick ein Knopf, aber leiser als der dunkle.
struct SoftButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled
    /// Füllt die Breite, wenn mehrere gleich breit nebeneinander stehen.
    var isWide = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Brand.font(.body, weight: .medium))
            .foregroundStyle(isEnabled ? Brand.ink : Brand.muted)
            .multilineTextAlignment(.center)
            .padding(.vertical, 6)
            .padding(.horizontal, 18)
            .frame(maxWidth: isWide ? .infinity : nil, minHeight: 44)
            .background(Brand.surface2, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
            .contentShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            .opacity(configuration.isPressed ? 0.7 : 1)
    }
}

/// Große dünne Zahl mit kleiner Einheit daneben („70 kg“). Wächst mit der Schriftgröße bis `cap`, danach nicht weiter,
/// damit sie in eine Zeile passt.
struct NumberUnit: View {
    let value: String
    var unit: String = ""
    let size: CGFloat
    var cap: CGFloat = 128
    var color: Color = Brand.ink
    /// Uhr: gleich breite Ziffern, damit nichts springt. Sonst risse die schmale 1 Lücken („110“).
    var isClock = false
    /// Uhr allein in der Mitte: Vor einer schmalen 1 steht mehr leerer Platz als vor den anderen Ziffern; das gleicht sie aus.
    var isCentered = false

    /// Verschiebung im Verhältnis zur Schriftgröße, aus den Maßen von Outfit Light (die 1 beginnt bei 0,186 statt 0,056).
    static func shift(_ clock: String) -> CGFloat { clock.first == "1" ? -0.06 : 0 }

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @ScaledMetric(relativeTo: .largeTitle) private var grown: CGFloat = 100

    private var points: CGFloat { min(size * grown / 100, cap) }

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: points * 0.07) {
            if isClock, let last = value.last {
                // Die letzte Ziffer rückt an die vorige heran (eine schmale 1 risse sonst ein Loch: „0:5 1“), der Platz bleibt gleich breit.
                clock(value).hidden().overlay(alignment: .leading) {
                    (Text(String(value.dropLast())).font(Brand.bigFixed(points).monospacedDigit()) + Text(String(last)).font(Brand.bigFixed(points)))
                        .kerning(-0.03 * points)
                        .foregroundStyle(color)
                        .contentTransition(.numericText())
                }
            } else {
                clock(value)
            }
            if !unit.isEmpty {
                Text(unit)
                    .font(Brand.bigFixed(max(points * 0.36, 13)))
                    // Orange heißt „mehr als letztes Mal“; dann gehört die Einheit dazu.
                    .foregroundStyle(color == Brand.accent ? color : Brand.muted)
            }
        }
        .lineLimit(1)
        .minimumScaleFactor(0.45)
        // Eine geänderte Zahl läuft zum neuen Wert, samt Einheit daneben. Uhren ticken ohne Bewegung.
        .animation(isClock || reduceMotion ? nil : Animation.easeOut(duration: 0.2), value: value)
        .offset(x: isCentered ? Self.shift(value) * points : 0)
        .accessibilityElement(children: .combine)
    }

    private func clock(_ value: String) -> some View {
        Text(value)
            .font(isClock ? Brand.bigFixed(points).monospacedDigit() : Brand.bigFixed(points))
            .kerning(-0.03 * points)
            .foregroundStyle(color)
            .contentTransition(.numericText())
    }
}

/// Seitentitel: 34, kräftig, links.
struct PageTitle: View {
    let text: String

    init(_ text: String) { self.text = text }

    var body: some View {
        Text(text)
            .font(Brand.heading(.largeTitle))
            .kerning(-0.6)
            .foregroundStyle(Brand.ink)
            // Ohne Sprachregel trennt iOS nur an den eigenen Stellen: „Schulter-drücken“, nie „Schulterdrü-cken“.
            .typesettingLanguage(Locale.Language(identifier: "und"))
            .fixedSize(horizontal: false, vertical: true)
            .dynamicTypeSize(...DynamicTypeSize.accessibility3)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Titel eines Reiters: Er steht ohne Leiste oben auf der Seite.
struct TabHead: View {
    let title: String

    init(_ title: String) { self.title = title }

    var body: some View {
        PageTitle(title).padding(.top, 12)
    }
}

/// Abschnitt: 22, kräftig.
struct SectionTitle: View {
    let text: String

    init(_ text: String) { self.text = text }

    var body: some View {
        Text(text)
            .font(Brand.heading(.title2))
            .foregroundStyle(Brand.ink)
            .fixedSize(horizontal: false, vertical: true)
            .dynamicTypeSize(...DynamicTypeSize.accessibility3)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Haarlinie zwischen Zeilen.
struct Hairline: View {
    var body: some View {
        Rectangle().fill(Brand.line).frame(height: 1).accessibilityHidden(true)
    }
}

/// Kleiner Pfeil am Ende einer Zeile.
struct RowArrow: View {
    var body: some View {
        Image(systemName: "chevron.right")
            .font(.system(size: 13, weight: .semibold))
            .foregroundStyle(Brand.steel)
            .accessibilityHidden(true)
    }
}

/// Runder Kopfknopf (Zurück, Schließen, Mehr), 44 groß, auf derselben hellen Fläche wie die übrigen Nebenknöpfe.
struct HeadIcon: View {
    let symbol: String

    init(_ symbol: String) { self.symbol = symbol }

    var body: some View {
        Image(systemName: symbol)
            .font(.system(size: 17, weight: .medium))
            .foregroundStyle(Brand.ink)
            .frame(width: 44, height: 44)
            .background(Brand.surface2, in: Circle())
            .contentShape(Circle())
    }
}

/// Kopf einer Seite ohne Leiste von iOS: runde Knöpfe links und rechts, dazwischen ein kurzes Wort. 52 hoch.
struct PageBar<Leading: View, Trailing: View>: View {
    var title: String = ""
    @ViewBuilder let leading: () -> Leading
    @ViewBuilder let trailing: () -> Trailing

    var body: some View {
        ZStack {
            HStack(spacing: 8) {
                leading()
                Spacer(minLength: 0)
                trailing()
            }
            if !title.isEmpty {
                Text(title)
                    .font(Brand.font(.body, weight: .medium))
                    .foregroundStyle(Brand.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                    // Die Leiste wächst nicht mit, damit das Wort zwischen den Knöpfen Platz hat.
                    .dynamicTypeSize(...DynamicTypeSize.xLarge)
                    .padding(.horizontal, 56)
            }
        }
        .buttonStyle(.plain)
        .frame(minHeight: 52)
        .padding(.horizontal, 20)
    }
}

/// Seite mit festem Fuß: Passt alles, steht der Fuß ohne Linie unter dem Inhalt. Sonst rollt der Inhalt unter ihm durch,
/// und eine Haarlinie zeigt die Kante. Bei sehr großer Schrift bleibt nur der Knopf (`action`) stehen, die Zeile darunter (`note`) rollt mit.
struct FootedPage<Content: View, Action: View, Note: View>: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @ViewBuilder let content: () -> Content
    @ViewBuilder let action: () -> Action
    @ViewBuilder let note: () -> Note

    private var foot: some View {
        VStack(spacing: 12) {
            action()
            note()
        }
        .frame(maxWidth: .infinity)
    }

    var body: some View {
        if typeSize.isAccessibilitySize {
            ScrollView {
                VStack(spacing: 24) {
                    content()
                    note().padding(.horizontal, 20)
                }
                .padding(.bottom, 24)
            }
            .safeAreaInset(edge: .bottom, spacing: 0) { action().thumbPanel() }
        } else {
            ViewThatFits(in: .vertical) {
                VStack(spacing: 0) {
                    content()
                    Spacer(minLength: 12)
                    foot.thumbPanel(hasLine: false)
                }
                ScrollView {
                    content().padding(.bottom, 20)
                }
                .scrollBounceBehavior(.basedOnSize)
                .safeAreaInset(edge: .bottom, spacing: 0) { foot.thumbPanel() }
            }
        }
    }
}

extension View {
    /// Unterseite: nur der Pfeil zurück in der Leiste, der Titel steht groß im Inhalt. Dieselben runden Knöpfe wie im Training.
    func subpage() -> some View { subpage { EmptyView() } }

    func subpage<Trailing: View>(@ViewBuilder trailing: @escaping () -> Trailing) -> some View {
        modifier(SubpageBar(trailing: trailing))
    }

    /// Reiter: keine Leiste, der Titel steht im Inhalt; beim Rollen läuft nichts unter die Uhr.
    /// `hasGuard` aus: Das Motiv reicht bis unter die Uhr, solange die Seite nicht gerollt ist.
    func tabPage(hasGuard: Bool = true) -> some View {
        self
            .screenBackground()
            .toolbar(.hidden, for: .navigationBar)
            .overlay(alignment: .top) {
                if hasGuard { Color.clear.frame(height: 1).background(Brand.page, ignoresSafeAreaEdges: .top) }
            }
    }
}

/// Kopf einer Unterseite: `PageBar` mit Pfeil zurück; eine Haarlinie erscheint, sobald Inhalt darunter rollt.
private struct SubpageBar<Trailing: View>: ViewModifier {
    @Environment(\.dismiss) private var dismiss
    @ViewBuilder let trailing: () -> Trailing

    func body(content: Content) -> some View {
        content
            .safeAreaInset(edge: .top, spacing: 0) {
                PageBar {
                    Button { dismiss() } label: { HeadIcon("chevron.left") }
                        .accessibilityLabel(T("common.back"))
                } trailing: {
                    trailing()
                }
                .background(Brand.page, ignoresSafeAreaEdges: .top)
            }
            .background(SwipeBack())
            .screenBackground()
            .toolbar(.hidden, for: .navigationBar)
    }
}

/// Ohne Systemleiste schaltet iOS das Zurückwischen vom Rand ab. Hier wird es wieder eingeschaltet.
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

/// Leiste am unteren Rand nach dem Löschen: was weg ist und „Rückgängig“.
struct UndoPanel: View {
    let text: String
    let action: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Text(text)
                .font(Brand.font(.body))
                .foregroundStyle(Brand.ink)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
            Button(T("measures.undo"), action: action).buttonStyle(SoftButtonStyle())
        }
        .thumbPanel()
        .transition(.opacity)
        .onAppear { UIAccessibility.post(notification: .announcement, argument: text + ". " + T("measures.undo")) }
    }

    /// So lange bleibt die Leiste stehen; mit VoiceOver länger, weil man sie erst finden muss.
    @MainActor static var seconds: Int { UIAccessibility.isVoiceOverRunning ? 20 : 6 }
}

/// Ein Löschschritt mit dem Stand davor und danach.
struct UndoStep<Value: Equatable>: Equatable {
    let id = UUID()
    let text: String
    let before: Value
    let after: Value

    /// Wurde seitdem etwas anderes geändert, gilt das Angebot nicht mehr; sonst ginge diese Änderung mit verloren.
    func isValid(for current: Value) -> Bool { current == after }
}

/// Bietet den letzten Löschschritt einer Seite einige Sekunden lang zum Zurücknehmen an.
struct UndoOffer<Value: Equatable>: ViewModifier {
    @Binding var step: UndoStep<Value>?
    let current: Value
    let onUndo: (Value) -> Void

    func body(content: Content) -> some View {
        content
            .safeAreaInset(edge: .bottom, spacing: 0) {
                if let step {
                    UndoPanel(text: step.text) {
                        ListMotion.run {
                            onUndo(step.before)
                            self.step = nil
                        }
                    }
                }
            }
            .onChange(of: current) { _, now in
                if let step, !step.isValid(for: now) { self.step = nil }
            }
            .task(id: step?.id) {
                guard step != nil else { return }
                try? await Task.sleep(for: .seconds(UndoPanel.seconds))
                guard !Task.isCancelled else { return }
                ListMotion.run { step = nil }
            }
    }
}
