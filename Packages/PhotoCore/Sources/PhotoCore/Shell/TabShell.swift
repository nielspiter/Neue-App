import SwiftUI

public struct ShellTab: Identifiable {
    public let id: String
    public let title: String
    public let systemImage: String
    public let content: AnyView

    public init<Content: View>(id: String, title: String, systemImage: String, @ViewBuilder content: () -> Content) {
        self.id = id
        self.title = title
        self.systemImage = systemImage
        self.content = AnyView(content())
    }
}

/// Menüleiste unten mit den Bereichen der App und dem Kamera-Knopf.
/// Das Aussehen kommt aus `theme.layout.shell` (Leiste mit Mittelknopf, schwebende Pille oder klassisch).
public struct TabShell: View {
    @Environment(\.theme) private var theme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let tabs: [ShellTab]
    let scanLabel: String
    let onScan: () -> Void
    let hidesScanButtonOn: Set<String>
    let hidesDockScan: Bool
    let scanTitle: String?
    let labelsAllTabs: Bool
    let reservesBarInStacks: Bool
    @Binding var selection: String

    /// `tabs`: zwei bis vier Einträge. Bei der Leiste mit Mittelknopf am besten vier (zwei links, zwei rechts).
    /// `hidesScanButtonOn`: Kennungen der Bereiche, in denen der schwebende Kamera-Knopf fehlt, weil der Bereich
    /// selbst schon groß zur Kamera führt (sonst doppelte Knöpfe). Wirkt bei der schwebenden und der klassischen
    /// Leiste; der Mittelknopf der Leiste `.dock` gehört zur Leiste und bleibt.
    /// `hidesDockScan`: `true` = auch bei `.dock` ist der Mittelknopf in diesen Bereichen unsichtbar (sein Platz bleibt frei,
    /// damit die Reiter nicht springen). Standard: `false`, wie bisher.
    /// `scanTitle`: kurzes Wort unter dem Mittelknopf der Leiste `.dock` (z. B. „Erfassen"). `nil` = nur das Symbol.
    /// `labelsAllTabs`: Die schwebende Pille zeigt unter jedem Zeichen ein kurzes Wort, nicht nur beim aktiven Reiter
    /// (Zeichen allein sind nicht für alle verständlich). Die anderen Leisten beschriften ohnehin alle Reiter.
    /// `reservesBarInStacks`: Der Platz der Leiste gilt auch in einem `NavigationStack` des Bereichs und auf dessen Unterseiten,
    /// feste Knöpfe dort (`safeAreaInset`) stehen dann über der Leiste statt dahinter. Standard: `false`, denn viele Apps halten
    /// diesen Platz am Ende ihrer Seiten selbst frei und hätten ihn sonst doppelt. Beim Einschalten den eigenen Abstand entfernen.
    public init(tabs: [ShellTab], selection: Binding<String>, scanLabel: String, scanTitle: String? = nil, hidesScanButtonOn: Set<String> = [], hidesDockScan: Bool = false, labelsAllTabs: Bool = false, reservesBarInStacks: Bool = false, onScan: @escaping () -> Void) {
        self.scanTitle = scanTitle
        self.labelsAllTabs = labelsAllTabs
        self.reservesBarInStacks = reservesBarInStacks
        self.hidesScanButtonOn = hidesScanButtonOn
        self.hidesDockScan = hidesDockScan
        self.tabs = tabs
        self._selection = selection
        self.scanLabel = scanLabel
        self.onScan = onScan
    }

    @State private var barHeight: CGFloat = 72
    /// So weit reicht die weiche Ausblendung der schwebenden Leiste nach oben; am Listenende bleibt dieser Platz frei.
    private static let floatingFade: CGFloat = 20
    @State private var pageState = ShellPageState()

    public var body: some View {
        ZStack(alignment: .bottom) {
            TabView(selection: $selection) {
                ForEach(tabs) { tab in
                    tab.content
                        // Platz für die Menüleiste in jedem Bereich, damit das Ende jeder Liste erreichbar bleibt.
                        .modifier(BarRoom(height: barHeight + (theme.layout.shell == .floating ? Self.floatingFade : 0), reachesStacks: reservesBarInStacks))
                        .tag(tab.id)
                        .toolbar(.hidden, for: .tabBar)
                }
            }
            Group {
                switch theme.layout.shell {
                case .dock: dockBar
                case .floating: floatingBar
                case .classic: classicBar
                case .quiet: quietBar
                }
            }
            .background {
                GeometryReader { proxy in
                    Color.clear.preference(key: BarHeightKey.self, value: proxy.size.height)
                }
            }
        }
        .environment(pageState)
        .animation(reduceMotion ? Motion.selectAnimation : .spring(response: 0.3), value: pageState.hiders)
        .onPreferenceChange(BarHeightKey.self) { barHeight = $0 }
        .ignoresSafeArea(.keyboard, edges: .bottom)
    }

    private func select(_ tab: ShellTab) {
        if selection != tab.id { Haptics.tick() }
        selection = tab.id
    }

    private var showsScanButton: Bool { !hidesScanButtonOn.contains(selection) && pageState.hiders == 0 }

    private var dockScanHidden: Bool { hidesDockScan && hidesScanButtonOn.contains(selection) }

    private func scan() {
        Haptics.tap()
        onScan()
    }

    // MARK: Leiste mit großem Mittelknopf

    private var dockBar: some View {
        let half = tabs.count / 2
        return HStack(alignment: .center, spacing: 0) {
            ForEach(tabs.prefix(half)) { stackedTab($0) }
            Button(action: scan) {
                if let scanTitle {
                    // Mit Wort: etwas kleinerer Knopf, das Wort steht auf der Höhe der anderen Beschriftungen.
                    VStack(spacing: 3) {
                        Image(systemName: theme.scanSymbol)
                            .font(.system(size: 21, weight: .bold))
                            .foregroundStyle(theme.onAccent)
                            .frame(width: 54, height: 54)
                            .background(theme.actionFill, in: Circle())
                            .accentGlow(theme, opacity: 0.35, radius: 10, y: 4)
                        TabTitle(scanTitle)
                            .font(theme.font(.caption2, weight: .semibold))
                            .foregroundStyle(theme.accent)
                            .lineLimit(2)
                            .multilineTextAlignment(.center)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .offset(y: -12)
                } else {
                Image(systemName: theme.scanSymbol)
                    .font(.system(size: 24, weight: .bold))
                    .foregroundStyle(theme.onAccent)
                    .frame(width: 64, height: 64)
                    .background(theme.actionFill, in: Circle())
                    .accentGlow(theme, opacity: 0.4, radius: 12, y: 5)
                    .offset(y: -14)
                }
            }
            .buttonStyle(ScaleButtonStyle())
            .frame(maxWidth: .infinity)
            .accessibilityLabel(scanLabel)
            .opacity(dockScanHidden ? 0 : 1)
            .disabled(dockScanHidden)
            .accessibilityHidden(dockScanHidden)
            ForEach(tabs.suffix(from: half)) { stackedTab($0) }
        }
        .padding(.horizontal, 8)
        .padding(.top, 8)
        .background {
            Rectangle()
                .fill(Self.barBackground)
                .ignoresSafeArea(edges: .bottom)
                .overlay(alignment: .top) { Divider() }
        }
    }

    // MARK: Ruhige Leiste (strenge Gestaltung)

    /// Ziele gleich groß, aktiv durch gefülltes Symbol und dunkle Schrift. Die Kamera ist eine vollflächige Taste
    /// in der Mitte: klar eine Aktion, kein fünfter Ort. Kein Leuchten, kein Überstand, kein Federn.
    private var quietBar: some View {
        let half = tabs.count / 2
        return HStack(alignment: .center, spacing: 0) {
            ForEach(tabs.prefix(half)) { quietTab($0) }
            Button(action: onScan) {
                Image(systemName: theme.scanSymbol)
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(theme.onAccent)
                    .frame(width: 56, height: PremiumMetrics.tapTarget)
                    .background(theme.accent, in: RoundedRectangle(cornerRadius: PremiumMetrics.buttonRadius, style: .continuous))
                    .frame(maxWidth: .infinity, minHeight: 48)
                    .contentShape(Rectangle())
            }
            .buttonStyle(QuietPressStyle())
            .accessibilityLabel(scanLabel)
            ForEach(tabs.suffix(from: half)) { quietTab($0) }
        }
        .padding(.horizontal, 8)
        .padding(.top, 6)
        // iPad: Die Reiter bleiben in der Mitte beisammen, der Hintergrund reicht weiter über die ganze Breite.
        .readableWidth(ReadableLayout.bar)
        .background {
            Rectangle()
                .fill(Self.barBackground)
                .ignoresSafeArea(edges: .bottom)
                .overlay(alignment: .top) { Divider() }
        }
    }

    private func quietTab(_ tab: ShellTab) -> some View {
        let isSelected = selection == tab.id
        return Button {
            // Kein haptisches Signal beim Reiterwechsel (Leitfaden: Haptik nur mit Bedeutung).
            selection = tab.id
        } label: {
            VStack(spacing: 3) {
                Image(systemName: tab.systemImage)
                    .font(.system(size: 20, weight: .regular))
                    .frame(height: TabTitle.symbolHeight)
                    .symbolVariant(isSelected ? .fill : .none)
                TabTitle(tab.title, alongside: tabs.map(\.title))
                    .font(theme.font(.caption2, weight: isSelected ? .semibold : .regular))
                    .lineLimit(2)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .foregroundStyle(isSelected ? Color.primary : Color.readableSecondary)
            .frame(maxWidth: .infinity, minHeight: 48)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(tab.title)
        .accessibilityShowsLargeContentViewer { Label(tab.title, systemImage: tab.systemImage) }
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private func stackedTab(_ tab: ShellTab) -> some View {
        let isSelected = selection == tab.id
        return Button {
            select(tab)
        } label: {
            VStack(spacing: 4) {
                Image(systemName: tab.systemImage)
                    .font(.system(size: 20, weight: isSelected ? .semibold : .regular))
                    .frame(height: TabTitle.symbolHeight)
                    .symbolVariant(isSelected ? .fill : .none)
                TabTitle(tab.title, alongside: tabs.map(\.title))
                    .font(.system(.caption2, design: theme.fontDesign, weight: .medium))
                    .lineLimit(2)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .foregroundStyle(isSelected ? theme.accent : Color.readableSecondary)
            .frame(maxWidth: .infinity, minHeight: 48)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(tab.title)
        .accessibilityShowsLargeContentViewer { Label(tab.title, systemImage: tab.systemImage) }
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    /// Reiterwechsel: bei „Bewegung reduzieren" nur kurz überblenden, streng ohne Nachfedern.
    private var switchAnimation: Animation {
        if reduceMotion || theme.system == .premium { return Motion.selectAnimation }
        return .spring(response: 0.35, dampingFraction: 0.8)
    }

    // MARK: Schwebende Pille

    private var floatingBar: some View {
        HStack(spacing: 12) {
            HStack(spacing: 4) {
                ForEach(tabs) { tab in
                    let isSelected = selection == tab.id
                    Button {
                        withAnimation(switchAnimation) { select(tab) }
                    } label: {
                        if labelsAllTabs {
                            VStack(spacing: 2) {
                                Image(systemName: tab.systemImage)
                                    .font(.system(size: 17, weight: .semibold))
                                    .frame(height: TabTitle.symbolHeight)
                                    .symbolVariant(isSelected ? .fill : .none)
                                TabTitle(tab.title, alongside: tabs.map(\.title))
                                    .font(.system(.caption2, design: theme.fontDesign, weight: isSelected ? .semibold : .medium))
                                    .lineLimit(2)
                                    .multilineTextAlignment(.center)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            .foregroundStyle(isSelected ? theme.accent : Color.readableSecondary)
                            .padding(.horizontal, 6)
                            .frame(maxWidth: .infinity, minHeight: 46)
                            .background(isSelected ? theme.accent.opacity(0.14) : Color.clear, in: Capsule())
                            .contentShape(Capsule())
                        } else {
                        HStack(spacing: 6) {
                            Image(systemName: tab.systemImage)
                                .font(.system(size: 18, weight: .semibold))
                                .symbolVariant(isSelected ? .fill : .none)
                            if isSelected {
                                TabTitle(tab.title)
                                    .font(.system(.footnote, design: theme.fontDesign, weight: .semibold))
                                    .lineLimit(1)
                                    .fixedSize()
                            }
                        }
                        .foregroundStyle(isSelected ? theme.accent : Color.readableSecondary)
                        .padding(.horizontal, isSelected ? 14 : 10)
                        .frame(minWidth: 44, minHeight: 44)
                        .background(isSelected ? theme.accent.opacity(0.14) : Color.clear, in: Capsule())
                        .contentShape(Capsule())
                        }
                    }
                    .buttonStyle(.plain)
                    .frame(maxWidth: isSelected && !labelsAllTabs ? nil : .infinity)
                    .accessibilityLabel(tab.title)
                    .accessibilityShowsLargeContentViewer { Label(tab.title, systemImage: tab.systemImage) }
                    .accessibilityAddTraits(isSelected ? .isSelected : [])
                }
            }
            .padding(6)
            .frame(maxWidth: .infinity)
            .background(.regularMaterial, in: Capsule())
            .overlay { Capsule().strokeBorder(Color.readableSecondary.opacity(0.15), lineWidth: 1) }
            .shadow(color: .black.opacity(0.12), radius: 14, y: 6)

            if showsScanButton {
            Button(action: scan) {
                Image(systemName: theme.scanSymbol)
                    .font(.system(size: 21, weight: .bold))
                    .foregroundStyle(theme.onAccent)
                    .frame(width: 56, height: 56)
                    .background(theme.actionFill, in: Circle())
                    .accentGlow(theme, opacity: 0.4, radius: 10, y: 5)
            }
            .buttonStyle(ScaleButtonStyle())
            .accessibilityLabel(scanLabel)
            .transition(.scale.combined(with: .opacity))
            }
        }
        .padding(.horizontal, 16)
        // Mit Wörtern unter den Zeichen ist die Pille höher: mehr Luft darüber, damit Inhalt nicht an ihr klebt.
        .padding(.top, labelsAllTabs ? 22 : 14)
        .padding(.bottom, 6)
        // Unter der Leiste liegt eine ruhige Fläche: Inhalt läuft nicht halb verdeckt hinter Knopf oder Pille weiter,
        // sondern endet sauber darüber (oben ein kurzer weicher Übergang).
        .background {
            VStack(spacing: 0) {
                LinearGradient(
                    colors: [Color.screenBackground.opacity(0), Color.screenBackground.opacity(0.85), Color.screenBackground],
                    startPoint: .top, endPoint: .bottom
                )
                .frame(height: 44)
                Color.screenBackground
            }
            // Die Ausblendung beginnt schon über der Leiste: Inhalt dahinter läuft weich aus,
            // statt wie von der Pille abgeschnitten zu wirken.
            .padding(.top, -Self.floatingFade)
            .ignoresSafeArea(edges: .bottom)
            .allowsHitTesting(false)
        }
    }

    // MARK: Klassische Leiste, Kamera-Knopf mit Beschriftung darüber

    private var classicBar: some View {
        VStack(alignment: .trailing, spacing: 0) {
            if showsScanButton {
            Button(action: scan) {
                HStack(spacing: 8) {
                    Image(systemName: theme.scanSymbol).font(.system(size: 17, weight: .bold))
                    Text(scanLabel)
                        .font(.system(.subheadline, design: theme.fontDesign, weight: .semibold))
                        .lineLimit(1)
                }
                .foregroundStyle(theme.onAccent)
                .padding(.horizontal, 18)
                .frame(height: 50)
                .background(theme.actionFill, in: theme.actionShape)
                .accentGlow(theme, opacity: 0.35, radius: 10, y: 5)
            }
            .buttonStyle(ScaleButtonStyle())
            .padding(.trailing, 16)
            .padding(.top, 10)
            .frame(maxWidth: .infinity, alignment: .trailing)
            .padding(.bottom, 10)
            // Unter der Leiste liegt eine ruhige Fläche: Inhalt läuft nicht halb verdeckt hinter Knopf oder Pille weiter,
            // sondern endet sauber darüber (oben ein kurzer weicher Übergang).
            .background {
                VStack(spacing: 0) {
                        LinearGradient(
                            colors: [Color.screenBackground.opacity(0), Color.screenBackground],
                            startPoint: .top, endPoint: .bottom
                        )
                        .frame(height: 18)
                        Color.screenBackground
                }
                                .allowsHitTesting(false)
            }
            }

            HStack(spacing: 0) {
                ForEach(tabs) { tab in
                    let isSelected = selection == tab.id
                    Button {
                        select(tab)
                    } label: {
                        VStack(spacing: 5) {
                            Capsule()
                                .fill(isSelected ? theme.accent : Color.clear)
                                .frame(width: 26, height: 3)
                            Image(systemName: tab.systemImage)
                                .font(.system(size: 20, weight: isSelected ? .semibold : .regular))
                                .frame(height: TabTitle.symbolHeight)
                            TabTitle(tab.title, alongside: tabs.map(\.title))
                                .font(.system(.caption2, design: theme.fontDesign, weight: isSelected ? .semibold : .medium))
                                .lineLimit(2)
                                .multilineTextAlignment(.center)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .foregroundStyle(isSelected ? Color.primary : Color.readableSecondary)
                        .frame(maxWidth: .infinity, minHeight: 50)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(tab.title)
                    .accessibilityShowsLargeContentViewer { Label(tab.title, systemImage: tab.systemImage) }
                    .accessibilityAddTraits(isSelected ? .isSelected : [])
                }
            }
            .padding(.horizontal, 8)
            .background {
                Rectangle()
                    .fill(Self.barBackground)
                    .ignoresSafeArea(edges: .bottom)
                    .overlay(alignment: .top) { Divider() }
            }
        }
    }
}

/// Platz der Menüleiste am unteren Rand eines Bereichs. `safeAreaInset` endet am `NavigationStack`, `BarSpace` nicht.
private struct BarRoom: ViewModifier {
    let height: CGFloat
    let reachesStacks: Bool

    func body(content: Content) -> some View {
        if reachesStacks {
            content.background { BarSpace(height: height) }
        } else {
            content.safeAreaInset(edge: .bottom, spacing: 0) { Color.clear.frame(height: height).allowsHitTesting(false) }
        }
    }
}

/// Vergrößert den sicheren Bereich des umgebenden Reiters unten um die Höhe der Menüleiste. Über UIKit, damit der Platz auch
/// in einem `NavigationStack` und auf dessen Unterseiten ankommt, genau einmal.
private struct BarSpace: UIViewControllerRepresentable {
    let height: CGFloat

    func makeUIViewController(context: Context) -> Holder { Holder() }

    func updateUIViewController(_ holder: Holder, context: Context) { holder.height = height }

    final class Holder: UIViewController {
        var height: CGFloat = 0 { didSet { apply() } }

        override func loadView() {
            view = UIView()
            view.isUserInteractionEnabled = false
            view.backgroundColor = .clear
        }

        override func didMove(toParent parent: UIViewController?) {
            super.didMove(toParent: parent)
            apply()
        }

        private func apply() {
            guard let parent, parent.additionalSafeAreaInsets.bottom != height else { return }
            parent.additionalSafeAreaInsets.bottom = height
        }
    }
}

struct ScaleButtonStyle: ButtonStyle {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed && !reduceMotion ? 0.92 : 1)
            .opacity(configuration.isPressed && reduceMotion ? 0.8 : 1)
            .animation(reduceMotion ? nil : .spring(response: 0.25, dampingFraction: 0.6), value: configuration.isPressed)
    }
}

/// Druckzustand ohne Federn: sofort sichtbar, kurzes Ausklingen.
struct QuietPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .opacity(configuration.isPressed ? 0.75 : 1)
            .animation(configuration.isPressed ? nil : Motion.releaseAnimation, value: configuration.isPressed)
    }
}

private struct BarHeightKey: PreferenceKey {
    static var defaultValue: CGFloat = 72
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) { value = max(value, nextValue()) }
}

/// Merkt sich, wie viele sichtbare Seiten gerade den schwebenden Kamera-Knopf ausblenden wollen.
@Observable
final class ShellPageState {
    var hiders = 0
}

private struct HidesShellScanButton: ViewModifier {
    @Environment(ShellPageState.self) private var state: ShellPageState?
    let hidden: Bool
    @State private var counted = false

    func body(content: Content) -> some View {
        content
            .onAppear { update(hidden) }
            .onDisappear { update(false) }
            .onChange(of: hidden) { _, value in update(value) }
    }

    private func update(_ wanted: Bool) {
        guard let state, wanted != counted else { return }
        counted = wanted
        state.hiders = max(0, state.hiders + (wanted ? 1 : -1))
    }
}

public extension View {
    /// Blendet auf dieser Seite den schwebenden Kamera-Knopf der Menüleiste aus, solange die Seite sichtbar ist
    /// (z. B. Unterseite mit eigenem Foto-Knopf). Wirkt bei `.floating` und `.classic`; ohne `TabShell` passiert nichts.
    func hidesShellScanButton(_ hidden: Bool = true) -> some View {
        modifier(HidesShellScanButton(hidden: hidden))
    }
}

/// Beschriftung eines Reiters. Bis zur größten normalen Textgröße wächst sie mit und bricht notfalls in zwei Zeilen um
/// (nichts wird verkleinert oder abgeschnitten). Bei den Bedienungshilfe-Größen steht nur das Symbol in der Leiste;
/// langes Drücken zeigt den Reiter groß (wie bei Apples Menüleiste), VoiceOver liest den Namen.
struct TabTitle: View {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    let text: String
    /// Beschriftungen aller Reiter der Leiste (leer = keine Abstimmung).
    let all: [String]

    /// Feste Höhe der Zeichen über den Wörtern: SF-Symbole sind verschieden hoch, die Wörter stehen trotzdem auf einer Linie.
    static let symbolHeight: CGFloat = 25

    /// `alongside`: Bricht eines dieser Wörter in zwei Zeilen um, halten alle Reiter so viel Platz frei. So beginnen
    /// auch kurze und lange Wörter (z. B. Französisch, Polnisch) auf derselben Höhe.
    init(_ text: String, alongside all: [String] = []) {
        self.text = text
        self.all = all
    }

    var body: some View {
        if TabTitle.isShown(at: dynamicTypeSize) {
            ZStack(alignment: .top) {
                ForEach(all.indices, id: \.self) { index in
                    Text(all[index]).fontWeight(.semibold).hidden()
                }
                Text(text)
            }
        }
    }

    static func isShown(at size: DynamicTypeSize) -> Bool { !size.isAccessibilitySize }
}

/// Fläche hinter der Menüleiste: undurchsichtig, damit Reiter-Schrift nie über Inhalt liegt (Kontrast immer gleich).
extension TabShell {
    static var barBackground: Color { Color(uiColor: .systemBackground) }
}
