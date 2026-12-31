import SwiftUI
import SwiftData
import PhotoCore

/// Hauptbereich: eigene Leiste Wache · [＋ Preis] · Gekauft · Ich (SOLL.md 3). Eigene Leiste, weil das Plus
/// hier das Hinzufügen (Foto, Link, Hand) öffnet und nicht den Foto-Ablauf des Kerns.
struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.modelContext) private var context
    @Environment(\.scenePhase) private var phase
    @Query private var watches: [Watch]
    @State private var nav = AppNav()
    /// Gerade kam eine Seite aus der Suche bei anderen Shops zu ihrer Wache.
    @State private var fund: Fund?
    @Environment(\.rand) private var rand
    @Environment(\.accessibilityReduceMotion) private var ruhig
    @AppStorage(Prefs.appearanceKey) private var appearance = 0

    private var zeigtFund: Binding<Bool> { Binding(get: { fund != nil }, set: { if !$0 { fund = nil } }) }
    private var activeCount: Int { watches.filter { !$0.archived && !$0.isPurchased }.count }

    var body: some View {
        ZStack(alignment: .bottom) {
            Group {
                switch nav.tab {
                case .watch: WatchListView()
                case .bought: BoughtView()
                case .me: ProfileView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            VStack(spacing: 0) {
                if let angebot = nav.rueck {
                    RueckZeile(angebot: angebot, zurueck: { nimmZurueck(angebot) }, schliesse: { nav.rueck = nil })
                        .hoehe($nav.rueckHoch).id(angebot.id)
                        .transition(ruhig ? .opacity : .move(edge: .bottom).combined(with: .opacity))
                }
                bar
            }
            .animation(.easeOut(duration: 0.2), value: nav.rueck?.id)
        }
        // Eingabefenster schieben die Leiste nicht hoch.
        .ignoresSafeArea(.keyboard, edges: .bottom)
        .opacity((ShotDemo.openAdd && !nav.addRuhig) || !nav.fotoBereit ? 0 : 1)
        .background(Palette.paper)
        .preferredColorScheme(appearance == 1 ? .light : appearance == 2 ? .dark : nil)
        .sheet(isPresented: $nav.showAdd) { AddWatchView() }
        .environment(nav)
        .modifier(NachDemHandgriff(nav: nav))
        .reviewPrompt(core: core, isBusy: nav.showAdd)
        .alert(T("search.added.title"), isPresented: zeigtFund, presenting: fund) { f in
            Button(role: .cancel) {} label: { Text(verbatim: "OK") }
            Button(T("search.added.own")) { Task { await trenne(f) } }
        } message: { f in
            Text(T("search.added.text", f.name))
        }
        .onAppear {
            ShotDemo.seedIfNeeded(context)
            if let t = ShotDemo.tab { nav.tab = t }
            if ShotDemo.openAdd {
                // Erst wenn die Seite steht: Ein Blatt, das schon beim Erscheinen aufgehen soll, verschluckt iOS manchmal.
                // Dann noch einmal versuchen; bis dahin bleibt die Seite leer, damit kein Foto ohne das Blatt entsteht.
                Task { @MainActor in
                    try? await Task.sleep(for: .milliseconds(700))
                    for _ in 0..<8 where !nav.addSeen {
                        nav.showAdd = true
                        // Auf langsamen Macs braucht das Blatt länger.
                        try? await Task.sleep(for: .milliseconds(4000))
                        guard !nav.addSeen else { break }
                        nav.showAdd = false
                        try? await Task.sleep(for: .milliseconds(300))
                    }
                }
            }
            refresh()
        }
        .onChange(of: phase) { _, now in if now == .active { refresh() } }
        .onChange(of: core.purchases.hasAccess) { _, on in
            UserDefaults.standard.set(on, forKey: Prefs.backgroundKey)
            if on { Task { await takeShared() } }
        }
    }

    /// Flache Leiste: Haarlinie oben, Beschriftung immer sichtbar, Plus 48 × 48 pt mit Radius 14. 84 über dem Bildrand, klein 62.
    private var bar: some View {
        HStack(spacing: 0) {
            tab(.watch, "tab.watch", badge: PriceRules.treffer(watches))
            Button(action: openAdd) {
                Image(systemName: "plus")
                    .font(.system(size: 22, weight: .medium))
                    .foregroundStyle(Palette.onAccent)
                    .frame(width: 48, height: 48)
                    .background(Palette.accent, in: RoundedRectangle(cornerRadius: Palette.radius, style: .continuous))
            }
            .buttonStyle(.plain)
            .frame(maxWidth: .infinity)
            .accessibilityLabel(T("add.title"))
            .accessibilityIdentifier("addButton")
            tab(.bought, "tab.bought", badge: 0)
            tab(.me, "tab.me", badge: 0)
        }
        .padding(.horizontal, 6)
        .padding(.top, 8)
        .frame(height: rand.leiste, alignment: .top)
        .background(Palette.paper.ignoresSafeArea(edges: .bottom))
        .overlay(alignment: .top) { Rectangle().fill(Palette.hair).frame(height: 1) }
    }

    private func tab(_ t: AppNav.Tab, _ key: String, badge: Int) -> some View {
        let on = nav.tab == t
        return Button {
            if !on { Haptics.tick() }
            nav.tab = t
        } label: {
            VStack(spacing: 3) {
                TabGlyph(tab: t)
                    .stroke(style: StrokeStyle(lineWidth: on ? 2.2 : 1.75, lineCap: .round, lineJoin: .round))
                    .frame(width: 24, height: 24)
                    .overlay(alignment: .topTrailing) {
                        if badge > 0 {
                            // Feste Größe: Wächst der Zähler mit, verdeckt er Symbol und Wort.
                            Text(badge > 9 ? "9+" : "\(badge)").font(.custom("Onest-SemiBold", fixedSize: 11)).foregroundStyle(Palette.onAccent)
                                .padding(.horizontal, badge > 9 ? 4 : 0).frame(minWidth: 18).frame(height: 18)
                                .background(Palette.accent, in: Capsule()).offset(x: 9, y: -7)
                        }
                    }
                // Feste Größe wie in Apples Leisten; langes Drücken zeigt den Reiter groß.
                Text(T(key)).font(.custom("Onest-Medium", fixedSize: 11)).lineLimit(1)
                Capsule().fill(on ? Palette.accent : Color.clear).frame(width: 18, height: 3)
            }
            .foregroundStyle(on ? Palette.ink : Palette.muted)
            .frame(maxWidth: .infinity, minHeight: 52)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T(key))
        .accessibilityValue(badge > 0 ? "\(badge)" : "")
        .accessibilityShowsLargeContentViewer { Text(T(key)) }
        .accessibilityAddTraits(on ? .isSelected : [])
    }

    private func nimmZurueck(_ angebot: Entfernen.Angebot) {
        guard angebot.zurueck() else { return }
        Haptics.tick()
        nav.rueck = nil
        Task { await WatchService.replanDeadlines(context) }
    }

    private func openAdd() {
        guard PriceRules.canAdd(activeCount: activeCount, hasAccess: core.purchases.hasAccess) else {
            Kasse.shared.offen = true
            return
        }
        nav.addByPhoto = false
        nav.showAdd = true
    }

    private func refresh() {
        UserDefaults.standard.set(core.purchases.hasAccess, forKey: Prefs.backgroundKey)
        // Bildschirmfotos zeigen Beispiele, dahinter steht kein Shop.
        guard !ShotDemo.isShot else { return }
        let list = watches
        Task {
            await takeShared()
            await WatchService.refreshAll(list) { try? context.save() }
            try? context.save()
            await WatchService.replanDeadlines(context)
        }
    }

    /// Links, die aus Safari oder einer Shop-App geteilt wurden: Nach „Bei anderen Shops suchen“ kommen sie als weitere Shops zu dieser Wache,
    /// sonst werden sie eigene Wachen. Ohne freien Gratis-Platz warten sie, und die Bezahlseite erscheint einmal.
    private func takeShared() async {
        let new = ShareInbox.shared.drain()
        let waiting = Warteliste.links()
        guard !new.isEmpty || !waiting.isEmpty else { return }
        // Der Briefkasten ist schon leer: erst merken, dann laden.
        Warteliste.merke(new)
        if !new.isEmpty { nav.tab = .watch }
        if !new.isEmpty, let neuer = await Nachbarsuche.nimm(new, context: context) {
            if !neuer.links.isEmpty { fund = neuer }
            // Nicht gesichert: Die Links bleiben auf der Liste, der nächste Start versucht es noch einmal.
            if !Sicherung.shared.gescheitert { Warteliste.erledigt(new) }
            await alsEigeneWachen(waiting, neu: [])
        } else {
            await alsEigeneWachen(waiting + new, neu: new)
        }
        if !new.isEmpty { _ = await Reminders.requestPermission() }
    }

    /// `neu`: gerade erst geteilt. Nur für sie geht die Bezahlseite auf, wenn kein Platz frei ist.
    private func alsEigeneWachen(_ links: [String], neu: [String]) async {
        Warteliste.merke(links)
        let left = await WatchService.adoptShared(links, context: context, hasAccess: core.purchases.hasAccess)
        Warteliste.erledigt(links, ohnePlatz: left)
        // Ließ es sich nicht sichern, sagt es schon das Fenster; Plus hilft dann nicht.
        if !Sicherung.shared.gescheitert, left.contains(where: { neu.contains($0) }) { Kasse.shared.offen = true }
    }

    /// Die geteilte Seite war doch ein anderes Produkt: Die Wache wird wie vorher, der Link bekommt eine eigene. Damit endet auch die Suche.
    private func trenne(_ f: Fund) async {
        Nachbarsuche.vergiss()
        let links = f.trenne()
        context.halteFest()
        await alsEigeneWachen(links, neu: links)
    }
}

/// Sagt, wenn sich etwas nicht sichern ließ, und nimmt „Rückgängig“ weg, sobald jemand woanders weitermacht.
private struct NachDemHandgriff: ViewModifier {
    let nav: AppNav
    @Bindable private var sicherung = Sicherung.shared

    init(nav: AppNav) { self.nav = nav }

    func body(content: Content) -> some View {
        content
            .meldetNichtGesichert($sicherung.gescheitert)
            .onChange(of: nav.tab) { _, _ in nav.rueck = nil }
            .onChange(of: nav.showAdd) { _, offen in if offen { nav.rueck = nil } }
    }
}

/// Über der Leiste: was gerade weg ist und „Rückgängig“. Läuft nicht ab; das Kreuz nimmt sie weg.
private struct RueckZeile: View {
    let angebot: Entfernen.Angebot
    let zurueck: () -> Void
    let schliesse: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let big = typeSize.isAccessibilitySize
        HStack(spacing: 12) {
            FlexRow {
                Text(angebot.text).schrift(.griff).foregroundStyle(Palette.ink).lineLimit(big ? 2 : 1)
                FlexGap()
                Handlung(title: T("action.undo"), stil: .griff, action: zurueck).fixedSize(horizontal: !big, vertical: true)
                    .accessibilityIdentifier("undoRemove")
            }
            Button(action: schliesse) {
                Zeichen(art: .kreuz, size: 16, dick: 2.4).foregroundStyle(Palette.muted).frame(width: 44, height: 44).contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("pay.close"))
            .accessibilityIdentifier("undoClose")
        }
        .padding(.leading, 20).padding(.trailing, 8).padding(.vertical, big ? 8 : 4)
        .frame(minHeight: 52)
        .background(Palette.paper)
        .overlay(alignment: .top) { GaugeRule() }
        .onAppear { UIAccessibility.post(notification: .announcement, argument: angebot.text + ". " + T("action.undo")) }
    }
}

/// Eigene Symbole der Menüleiste im Feld 24: Wache = zwei Stufen über einer Linie, Gekauft = Kassenbon, Ich = Kopf und Schultern.
struct TabGlyph: Shape {
    let tab: AppNav.Tab

    func path(in r: CGRect) -> Path {
        let s = r.width / 24
        func pt(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: r.minX + x * s, y: r.minY + y * s) }
        var p = Path()
        switch tab {
        case .watch:
            p.addLines([pt(3, 4.5), pt(9.5, 4.5), pt(9.5, 10), pt(16, 10), pt(16, 15.5), pt(20, 15.5)])
            p.move(to: pt(3, 20))
            p.addLine(to: pt(21, 20))
        case .bought:
            p.addLines([pt(5.5, 3), pt(18.5, 3), pt(18.5, 20.5), pt(16.33, 18.5), pt(14.16, 20.5), pt(12, 18.5),
                        pt(9.84, 20.5), pt(7.67, 18.5), pt(5.5, 20.5)])
            p.closeSubpath()
            p.move(to: pt(9, 8))
            p.addLine(to: pt(15, 8))
            p.move(to: pt(9, 12))
            p.addLine(to: pt(15, 12))
        case .me:
            p.addEllipse(in: CGRect(x: pt(8.2, 0).x, y: pt(0, 4.5).y, width: 7.6 * s, height: 7.6 * s))
            // Bogen durch (4,8;20), (12;14,4) und (19,2;20).
            p.move(to: pt(4.8, 20))
            p.addArc(center: pt(12, 21.83), radius: 7.43 * s, startAngle: .degrees(194.3), endAngle: .degrees(345.7), clockwise: false)
        }
        return p
    }
}
