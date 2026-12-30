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
            GeometryReader { geo in
                ScrollView {
                    VStack(spacing: 0) {
                        state
                        // Die anderen Wege stehen unten beim Daumen, in allen Zuständen an derselben Stelle.
                        Spacer(minLength: textSize.isAccessibilitySize ? 24 : 12)
                        OtherWays(symbols: true)
                    }
                    .padding(.horizontal, 24).padding(.bottom, SoftBottom.height)
                    .frame(maxWidth: 480, minHeight: geo.size.height).frame(maxWidth: .infinity)
                }
                .scrollBounceBehavior(.basedOnSize)
            }
            .softBottom()
            UndoRow().padding(.horizontal, 24)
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
        case .nothing: AccessibilityNotification.Announcement(connector.isBlocked ? T(store.access.key(or: "devices.none")) : ended + (connector.hintsAccess ? ". " + T("search.hint") : "")).post()
        case .idle: break
        }
    }

    /// Wie die Suche ohne Treffer ausging: von selbst zu Ende oder abgebrochen.
    private var ended: String {
        T(connector.wasStopped ? "search.stopped" : (connector.isBlocked && store.access.verdict == .denied ? "search.access" : "devices.none.title"))
    }

    @ViewBuilder private var state: some View {
        // In allen drei Zuständen steht der Fernseher an derselben Stelle.
        let look = SearchMetrics(height: Screen.size.height, large: textSize.isAccessibilitySize)
        switch connector.phase {
        case .idle, .searching:
            SearchingTV(size: look.tv).padding(.top, look.above).padding(.bottom, look.below)
            headline(T("search.title"), nav.expectedBrand.map { T("devices.on.brand", $0.name) } ?? T("search.sub"), 20, look)
            SearchClock().padding(.top, look.large ? 14 : 18)
        case .found:
            picture(look, still: false)
            headline(T("devices.found"), nil, 17, look)
            VStack(spacing: 0) {
                FoundList()
                SearchAgainRow(symbol: "arrow.clockwise") { connector.search() }
            }
            .padding(.top, look.tight ? 14 : 24)
        case .nothing: nothing
        }
    }

    /// Nichts gefunden. Fehlt die Erlaubnis sicher, führt der Hauptknopf in die Einstellungen; ist sie nur nicht bewiesen, steht der Weg
    /// dorthin unter „Nochmal suchen“.
    @ViewBuilder private var nothing: some View {
        let large = textSize.isAccessibilitySize, blocked = connector.isBlocked, hints = connector.hintsAccess
        let look = SearchMetrics(height: Screen.size.height, large: large, hints: hints), narrow = large && Screen.isNarrow
        // Größte Schrift: Knöpfe und Titel einzeilig, damit der Weg in die Einstellungen ganz im Bild steht.
        let most: CGFloat? = large ? Self.buttonPoints(narrow: Screen.isNarrow) : nil
        // Auf 320 pt und bei größter Schrift geht der Text dem Bild vor.
        if (large && (blocked || hints)) || (hints && Screen.isNarrow) { Color.clear.frame(height: 4) } else { picture(look, still: true) }
        if large && (blocked || hints) {
            headline(ended, nil, 17, look, oneLine: true)
            how(blocked ? (store.access.verdict == .denied ? "search.access.how" : "search.hint") : "devices.none").padding(.top, narrow ? 8 : 12)
        } else { headline(ended, T(blocked ? store.access.key(or: "devices.none") : "devices.none"), 17, look, oneLine: true) }
        if blocked {
            SettingsButton(most: most) { connector.mayTap() }.padding(.top, look.tight || narrow ? 16 : 24)
            TextButton(title: T("devices.search.again"), most: most, action: again).padding(.top, large ? 12 : 0).padding(.bottom, 8)
        } else {
            MainButton(title: T("devices.search.again"), most: most, action: again).padding(.top, look.tight || narrow ? 16 : 24).padding(.bottom, 8)
        }
        if hints {
            if large { how("search.hint").padding(.top, narrow ? 8 : 16) } else {
                Text(T("search.hint")).font(StyleFont.text(15, .medium)).foregroundStyle(Palette.ink)
                    .multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true).padding(.top, 8)
            }
            SettingsButton(quiet: true, most: most) { connector.leavesForSettings() }.padding(.top, large ? 8 : 0)
        }
    }

    private func how(_ key: String) -> some View {
        Text(T(key)).font(.system(size: Self.howPoints(narrow: Screen.isNarrow), weight: .medium)).foregroundStyle(Palette.ink)
            .multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true)
    }

    /// Größte Schrift: So steht die ganze Anleitung samt Knopf auch auf 320 × 568 ohne Rollen da.
    static func howPoints(narrow: Bool) -> CGFloat { narrow ? 24 : 32 }

    /// Knöpfe ohne Treffer und bei größter Schrift, höchstens.
    static func buttonPoints(narrow: Bool) -> CGFloat { narrow ? 24 : 37 }
    /// Titel ohne Treffer bei größter Schrift, immer in einer Zeile.
    static func titlePoints(_ title: String, _ base: CGFloat, screen: CGFloat) -> CGFloat {
        Fit.size([title], in: min(screen, 480) - 50, min(base, screen < 360 ? 30 : 40), least: 0.6)
    }

    private func again() { if connector.mayTap() { connector.search() } }

    private func picture(_ look: SearchMetrics, still: Bool) -> some View {
        TVDrawing(size: look.tv, line: 3, color: still ? Palette.sub : Palette.ink) { RestMark(height: look.tv.height * 0.455, still: still) }
            .padding(.top, look.above).padding(.bottom, look.below)
            .accessibilityHidden(true)
    }

    /// `subPoints`: Größe des Satzes darunter; bei sehr großer Schrift ist er immer gleich groß.
    private func headline(_ title: String, _ sub: String?, _ subPoints: CGFloat, _ look: SearchMetrics, oneLine: Bool = false) -> some View {
        // Bei normaler Schrift bleibt der Titel in einer Zeile.
        let base = StyleFont.titlePoints(look.tight ? 26 : 32), room = min(Screen.size.width, 480) - 50
        let points = look.large ? (oneLine ? Self.titlePoints(title, base, screen: Screen.size.width) : min(base, 40)) : Fit.size([title], in: room, base)
        return VStack(spacing: 8) {
            Text(title).font(.system(size: points, weight: .semibold)).foregroundStyle(Palette.ink).accessibilityAddTraits(.isHeader)
            if let sub { Text(sub).font(StyleFont.text(look.large ? 17 : subPoints, .medium)).foregroundStyle(Palette.ink) }
        }
        .multilineTextAlignment(.center)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity)
    }
}

/// Maße der Suchseite: So groß, dass die anderen Wege auch auf dem kleinsten iPhone ohne Schieben zu sehen sind.
struct SearchMetrics: Equatable {
    let large: Bool
    /// Unter 600 pt Höhe (iPhone SE mit „Größerer Text“) rückt alles zusammen.
    let tight: Bool
    let tv: CGSize
    let above: CGFloat
    /// Bis zum Titel; die Beinchen des Fernsehers ragen hinein.
    let below: CGFloat

    /// `hints`: Unter dem Knopf steht noch der Hinweis auf die Erlaubnis; das Bild macht ihm Platz.
    init(height: CGFloat, large: Bool, hints: Bool = false) {
        self.large = large
        tight = height < 600 && !large
        if large {
            tv = CGSize(width: 96, height: 59); above = 4; below = 20
        } else if height < (hints ? 750 : 600) {
            tv = CGSize(width: 112, height: 70); above = 8; below = 24
        } else if height < 800 || hints {
            tv = CGSize(width: 190, height: 116); above = height < 800 ? 14 : 32; below = 38
        } else {
            // Auf hohen Geräten rückt der Fernseher mit zur Mitte, statt darunter eine Lücke zu lassen.
            tv = CGSize(width: 262, height: 160); above = max(20, 48 + (height - 852) / 2); below = 56
        }
    }
}

/// Wie lange noch gesucht wird: Ein Balken füllt sich bis zum Ende, darunter „Abbrechen“.
private struct SearchClock: View {
    @Environment(Connector.self) private var connector
    @Environment(\.dynamicTypeSize) private var size
    private let width: CGFloat = 160

    var body: some View {
        VStack(spacing: size.isAccessibilitySize ? 12 : 4) {
            // Rechnet jede halbe Sekunde aus der Uhrzeit neu, ohne eine laufende Bewegung.
            TimelineView(.periodic(from: .now, by: 0.5)) { now in
                let share = connector.progress(at: now.date)
                Capsule().fill(Palette.line).frame(width: width, height: 5)
                    .overlay(alignment: .leading) { Capsule().fill(Palette.blue).frame(width: max(5, width * share)) }
                    .accessibilityElement()
                    .accessibilityLabel(T("a11y.searching"))
                    .accessibilityValue(Text(verbatim: "\(Int(share * 100)) %"))
            }
            TextButton(title: T("common.cancel")) { if connector.mayTap() { connector.cancelSearch() } }.frame(maxWidth: 240)
        }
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

    var body: some View {
        RowButton(symbol: symbols ? "camera" : nil, title: T("devices.label")) { nav.open(.label) }
        RowButton(symbol: symbols ? "keyboard" : nil, title: T("devices.manual")) { connector.openAddress() }
        if !store.devices.contains(where: { $0.brand == .demo }) {
            RowButton(symbol: symbols ? "tv" : nil, title: T("devices.demo"), line: false) { connector.addDemo() }
        }
    }
}
