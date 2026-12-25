import SwiftUI
import Accessibility

/// Suche im WLAN, drei Zustände an derselben Stelle: läuft, gefunden, nichts gefunden.
/// Ohne Fernseher ist sie die Startseite, sonst öffnet „Fernseher hinzufügen“ sie über den Geräten.
struct SearchView: View {
    @Environment(TVStore.self) private var store
    @Environment(AppNav.self) private var nav
    @Environment(Connector.self) private var connector
    let isAdding: Bool
    @Environment(\.dynamicTypeSize) private var textSize

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                if isAdding { CloseButton { leave() }.padding(.leading, -10) }
                Spacer()
                if !isAdding { CloseButton(symbol: "person", label: "tab.me") { nav.open(.me) }.padding(.trailing, -10) }
            }
            .padding(.horizontal, 24).padding(.top, 4)
            ScrollView {
                VStack(spacing: 0) { content(low: Screen.isLow) }
                    .padding(.horizontal, 24).padding(.bottom, SoftBottom.height)
                    .frame(maxWidth: 480).frame(maxWidth: .infinity)
            }
            .scrollBounceBehavior(.basedOnSize)
            .softBottom()
        }
        .pageBackground()
        .onAppear(perform: begin)
        .onChange(of: nav.path) { _, _ in begin() }
        .onChange(of: connector.phase) { _, now in
            announce(now)
            // Treffer beim Hinzufügen stehen in „Geräte“ unter „Gefunden“.
            if isAdding && now == .found { nav.drop(.search) }
            // Die Seite ohne laufende Suche hätte keinen Weg weiter: Wer sie sieht, bei dem wird gesucht.
            if now == .idle { begin() }
        }
    }

    /// Startet von selbst, sobald die Seite wirklich zu sehen ist (nicht hinter dem Foto vom Typenschild).
    private func begin() {
        guard connector.phase == .idle, isAdding ? nav.path.last == .search : nav.path.isEmpty && store.devices.isEmpty else { return }
        connector.search()
    }

    private func leave() {
        connector.stopSearch()
        nav.close(.search)
    }

    private func announce(_ phase: Connector.Phase) {
        guard UIAccessibility.isVoiceOverRunning else { return }
        switch phase {
        case .searching: AccessibilityNotification.Announcement(T("a11y.searching")).post()
        case .found: AccessibilityNotification.Announcement(T("devices.found")).post()
        case .nothing: AccessibilityNotification.Announcement(T("devices.none.title")).post()
        case .idle: break
        }
    }

    @ViewBuilder private func content(low: Bool) -> some View {
        let large = textSize.isAccessibilitySize
        // Unter 700 pt Höhe rückt alles zusammen, damit alle drei Wege ohne Schieben zu sehen sind.
        let tight = Screen.size.height < 700 && !large
        let tv = large ? CGSize(width: 130, height: 80) : (tight ? CGSize(width: 112, height: 70) : (low ? CGSize(width: 162, height: 99) : CGSize(width: 216, height: 132)))
        let below: CGFloat = tight ? 22 : (low ? 28 : 44)
        // In allen drei Zuständen steht der Fernseher an derselben Stelle.
        let above: CGFloat = large ? 4 : (tight ? 8 : (Screen.size.height >= 800 ? 56 : 20))
        switch connector.phase {
        case .idle, .searching:
            SearchingTV(size: tv).padding(.top, above).padding(.bottom, large ? 20 : below)
            headline(T("search.title"), nav.expectedBrand.map { T("devices.on.brand", $0.name) } ?? T("search.sub"), Palette.sub, tight)
            // Kein Knopf, solange gesucht wird: Danach steht hier der Treffer oder „Nochmal suchen“. Abwarten muss es niemand.
            VStack(spacing: 0) { OtherWays(symbols: true, height: tight ? 48 : 56) }.padding(.top, large || tight ? 12 : (low ? 24 : 36))
        case .found:
            picture(tv, still: false, above: above, below: below)
            headline(T("devices.found"), nil, Palette.sub, tight)
            VStack(spacing: 0) {
                FoundList()
                SearchAgainRow(symbol: "arrow.clockwise") { connector.search() }
                // Vielleicht ist es nur der Fernseher von nebenan.
                OtherWays(symbols: true)
            }
            .padding(.top, 24)
        case .nothing:
            picture(tv, still: true, above: above, below: below)
            headline(T("devices.none.title"), T("devices.none"), Palette.ink, tight)
            MainButton(title: T("devices.search.again")) { connector.search() }.padding(.vertical, 24)
            OtherWays(symbols: true)
        }
    }

    private func picture(_ size: CGSize, still: Bool, above: CGFloat, below: CGFloat) -> some View {
        TVDrawing(size: size, line: 3, color: still ? Palette.sub : Palette.ink) { RestMark(height: size.height * 0.455, still: still) }
            .padding(.top, above).padding(.bottom, below)
            .accessibilityHidden(true)
    }

    private func headline(_ title: String, _ sub: String?, _ color: Color, _ tight: Bool) -> some View {
        // Bei normaler Schrift bleibt der Titel in einer Zeile.
        let base = StyleFont.titlePoints(tight ? 26 : 32), room = min(Screen.size.width, 480) - 50
        let points = textSize.isAccessibilitySize ? base : Fit.size([title], in: room, base)
        return VStack(spacing: 8) {
            Text(title).font(.system(size: points, weight: .semibold)).foregroundStyle(Palette.ink).accessibilityAddTraits(.isHeader)
            if let sub { Text(sub).font(StyleFont.text(17, .medium)).foregroundStyle(color) }
        }
        .multilineTextAlignment(.center)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity)
    }
}

/// Die Säulen stehen an den Seiten, die Scheibe wandert ruhig dazwischen, solange gesucht wird.
private struct SearchingTV: View {
    @Environment(\.accessibilityReduceMotion) private var still
    let size: CGSize

    var body: some View {
        let k = size.height / 132
        TVDrawing(size: size, line: 4, color: Palette.blue) {
            HStack(spacing: 0) {
                Pillar(side: .left).fill(Palette.markChannel).frame(width: 28.8 * k, height: 72 * k)
                Spacer(minLength: 0)
                Pillar(side: .right).fill(Palette.markTone).frame(width: 28.8 * k, height: 72 * k)
            }
            .frame(width: 156 * k)
            .overlay { disc(k) }
        }
        .accessibilityHidden(true)
    }

    @ViewBuilder private func disc(_ k: CGFloat) -> some View {
        let shape = Circle().fill(Palette.blue).frame(width: 46 * k, height: 46 * k)
        if ShotArgs.isActive {
            shape.offset(x: 16 * k)
        } else if still {
            shape.phaseAnimator([0.4, 1.0]) { view, v in view.opacity(v) } animation: { _ in .easeInOut(duration: 1.6) }
        } else {
            shape.phaseAnimator([-24.0, 24.0]) { view, x in view.offset(x: x * k) } animation: { _ in .easeInOut(duration: 1.6) }
        }
    }
}

/// Treffer der Suche. Nur der erste Knopf ist gefüllt: höchstens ein nächster Schritt.
struct FoundList: View {
    @Environment(Connector.self) private var connector
    @Environment(\.dynamicTypeSize) private var size

    var body: some View {
        ForEach(Array(connector.found.enumerated()), id: \.element.id) { i, tv in
            let row = size.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 12)) : AnyLayout(HStackLayout(spacing: 12))
            row {
                VStack(alignment: .leading, spacing: 4) {
                    Text(tv.name.isEmpty ? tv.brand.name : tv.name).font(StyleFont.text(22, .semibold)).foregroundStyle(Palette.ink)
                    Text(tv.model.isEmpty ? tv.host : tv.model).font(StyleFont.text(15)).foregroundStyle(Palette.sub)
                }
                .accessibilityElement(children: .combine)
                if !size.isAccessibilitySize { Spacer(minLength: 0) }
                if i == 0 {
                    MainButton(title: T("devices.connect"), height: 54) { connector.add(tv) }
                        .frame(width: size.isAccessibilitySize ? nil : 148)
                } else {
                    TextButton(title: T("devices.connect")) { connector.add(tv) }
                        .frame(width: size.isAccessibilitySize ? nil : 148)
                }
            }
            .padding(.vertical, 14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .overlay(alignment: .bottom) { Rectangle().fill(Palette.line).frame(height: 1) }
        }
    }
}

/// Unter den Treffern, eine einzige Zeile: Solange noch gesucht wird, steht das da; danach an derselben Stelle „Nochmal suchen“.
struct SearchAgainRow: View {
    @Environment(Connector.self) private var connector
    var symbol: String?
    let action: () -> Void

    var body: some View {
        let looking = connector.keepsLooking
        // Beide liegen immer übereinander: So bleibt die Zeile gleich hoch, auch wenn ein Satz bei großer Schrift umbricht.
        ZStack(alignment: .leading) {
            RowButton(symbol: symbol, title: T("devices.search.again"), height: 58, line: false, action: action)
                .opacity(looking ? 0 : 1).disabled(looking).accessibilityHidden(looking)
            HStack(spacing: 14) {
                ProgressView().frame(width: 26).accessibilityHidden(true)
                Text(T("devices.on.sub")).font(StyleFont.text(17, .medium)).foregroundStyle(Palette.sub)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.vertical, 8).frame(minHeight: 58)
            .opacity(looking ? 1 : 0).allowsHitTesting(false).accessibilityHidden(!looking)
        }
        .overlay(alignment: .bottom) { Rectangle().fill(Palette.line).frame(height: 1) }
    }
}

/// Andere Wege zum Fernseher: Typenschild, Adresse, Beispiel.
struct OtherWays: View {
    @Environment(TVStore.self) private var store
    @Environment(AppNav.self) private var nav
    @Environment(Connector.self) private var connector
    var symbols = false
    var height: CGFloat = 56

    var body: some View {
        RowButton(symbol: symbols ? "camera" : nil, title: T("devices.label"), height: height) { nav.open(.label) }
        RowButton(symbol: symbols ? "keyboard" : nil, title: T("devices.manual"), height: height) { connector.openAddress() }
        if !store.devices.contains(where: { $0.brand == .demo }) {
            RowButton(symbol: symbols ? "tv" : nil, title: T("devices.demo"), height: height, line: false) { connector.addDemo() }
        }
    }
}
