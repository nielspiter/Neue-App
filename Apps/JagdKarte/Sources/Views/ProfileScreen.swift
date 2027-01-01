import SwiftUI
import SwiftData
import StoreKit
import PhotoCore
import UniformTypeIdentifiers

/// Profil „Ich“: je Revier ein Sitz mit seinem Ergebnissatz und darunter sein Windkranz, der zeigt, bei welchem Wind es dort Erfolg gab; Tippen zeigt den nächsten Sitz.
/// Darunter drei Einstellungen.
/// Eigene Seite statt `CoreSettingsView`, damit die Reviere vorne stehen.
struct ProfileScreen: View {
    /// Unterseiten.
    enum Page: String, Hashable { case look, share, data, about, help }

    @Environment(\.modelContext) private var context
    @Environment(CoreServices.self) private var core
    @Environment(MapFocus.self) private var focus
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query(sort: \Revier.created) private var reviere: [Revier]
    @Query private var facilities: [Facility]
    @Query private var harvests: [Harvest]
    @AppStorage("map.revier") private var revierRaw = ""
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    @State private var path: [Page] = []
    @State private var manage = false
    @State private var renaming: Revier?
    @State private var deleting: Revier?
    @State private var newName = ""

    private var big: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    PageHead(title: T("tab.me")) { EmptyView() }.padding(.horizontal, 20)
                    grounds.padding(.top, 4)
                    VStack(alignment: .leading, spacing: 0) {
                        premiumRow
                        JKLine()
                        row(.look, T("me.lookLanguage"))
                        if RevierShare.isEnabled { row(.share, T("share.title")) }
                        row(.data, T("me.data"))
                        row(.help, T("me.help"))
                        if LookVariant.isTestBuild { lookSwitch }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 16)
                }
                .padding(.bottom, TabStrip.reserve)
            }
            .jkCoversStatusBar()
            .background(AppRecipe.page.ignoresSafeArea())
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: Page.self) { page in
                switch page {
                case .look: LookView()
                case .share: ShareView()
                case .data: DataView()
                case .about: AboutView()
                case .help: HelpView()
                }
            }
            .onAppear {
                if ScreenshotSupport.open == "about", path.isEmpty { path = [.about] }
                if ScreenshotSupport.open == "data", path.isEmpty { path = [.data] }
            }
        }
        .tint(AppRecipe.ink)
        .manageSubscriptionsSheet(isPresented: $manage)
        .alert(T("me.rename"), isPresented: Binding(get: { renaming != nil }, set: { if !$0 { renaming = nil } }), presenting: renaming) { revier in
            TextField(T("draw.name.placeholder"), text: $newName)
            Button(T("common.save")) {
                let n = newName.trimmingCharacters(in: .whitespaces)
                if !n.isEmpty { revier.name = n }
                if !context.saveOrRestore() { focus.reportNotSaved() }
            }
            Button(T("common.cancel"), role: .cancel) {}
        }
        .confirmationDialog(T("form.delete.named", deleting?.name ?? ""), isPresented: Binding(get: { deleting != nil }, set: { if !$0 { deleting = nil } }),
                            titleVisibility: .visible, presenting: deleting) { revier in
            Button(T("common.delete"), role: .destructive) {
                // Erst wenn die Frage zu ist: Sie nennt den Namen des Reviers.
                context.deleteAfterDismiss(revier, focus: focus)
            }
            Button(T("common.cancel"), role: .cancel) {}
        } message: { _ in
            Text(T("me.revier.delete.note"))
        }
    }

    // MARK: Reviere

    @ViewBuilder private var grounds: some View {
        if reviere.isEmpty {
            Text(T("me.noReviere")).jk(16).foregroundStyle(AppRecipe.muted)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 20)
        } else if reviere.count == 1 || big {
            VStack(alignment: .leading, spacing: 28) { ForEach(reviere) { ground($0) } }.padding(.horizontal, 20)
        } else {
            // Mehrere Reviere: waagerecht blättern, das nächste schaut am Rand hervor.
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(alignment: .top, spacing: 24) {
                    ForEach(reviere) { ground($0).containerRelativeFrame(.horizontal) { width, _ in width - 20 }.id($0.id) }
                }
                .scrollTargetLayout()
            }
            .contentMargins(.horizontal, 20, for: .scrollContent)
            .scrollTargetBehavior(.viewAligned)
            .scrollClipDisabled()
        }
    }

    /// Dieselbe Regel wie auf Karte und Ansitz: Ein Sitz ohne Revier zählt mit, statt samt Erfolgen zu fehlen.
    static func seats(of revier: Revier, in facilities: [Facility], known: [Revier]) -> [Facility] {
        facilities.filter { $0.kind.isSeat && $0.belongs(to: revier, known: known) }
    }

    private func ground(_ r: Revier) -> some View {
        let seats = Self.seats(of: r, in: facilities, known: reviere)
        let ids = Set(seats.map(\.id))
        let here = harvests.filter { entry in entry.facilityID.map { ids.contains($0) } ?? false }
        let entries = here.map { (seat: $0.facilityID, wind: $0.wind, date: $0.date) }
        let wins: [[WindWin]] = seats.map { Tally.wins(entries, at: $0.id) }
        return VStack(alignment: .leading, spacing: 0) {
            // Zwei Stufen: Groß steht nur der Sitz über seinem Kranz, Revier, Größe und Ergebnissatz sind leise.
            nameMenu(r, isQuiet: !seats.isEmpty)
            Text(r.summary(facilities, known: reviere)).jk(seats.isEmpty ? 15 : 17).foregroundStyle(AppRecipe.muted)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.bottom, 8)
            if seats.isEmpty {
                Button { openLog(r) } label: {
                    RevierCutout(boundary: r.boundary)
                        .aspectRatio(326.0 / 322.0, contentMode: .fit)
                        .frame(maxWidth: 326)
                        .frame(maxWidth: .infinity)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(T("tab.log") + ", " + r.name)
                MapCredit().padding(.top, 8)
                emptyWins.padding(.top, 12)
            } else {
                SeatWins(seats: seats.map { SeatMark($0) }, wins: wins, days: seats.map { Tally.winDays(entries, at: $0.id) },
                         isBold: LookVariant.shown(lookRaw) == .bold) { openLog(r) }
                    // Eigene Gruppe: oben das Revier, hier der Sitz.
                    .padding(.top, 16)
                if wins.allSatisfy(\.isEmpty) { emptyWins.padding(.top, 12) }
            }
            let withoutWind = here.filter { $0.wind == nil }.count
            if withoutWind > 0 {
                Text(T("me.wins.noWind", withoutWind)).jk(13).foregroundStyle(AppRecipe.muted).fixedSize(horizontal: false, vertical: true).padding(.top, 6)
            }
        }
    }

    /// Ohne Erfolg mit Wind steht ehrlich da, dass noch nichts zu sehen ist.
    private var emptyWins: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(T("me.wins.title")).jk(17, .semibold).foregroundStyle(AppRecipe.ink)
            Text(T("me.wins.empty")).jk(15).foregroundStyle(AppRecipe.caption)
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func openLog(_ r: Revier) {
        focus.logPart = .harvests
        open(r, "log")
    }

    private func nameMenu(_ r: Revier, isQuiet: Bool) -> some View {
        Menu {
            Button { newName = r.name; renaming = r } label: { Label(T("me.rename"), systemImage: "pencil") }
            Button(role: .destructive) { deleting = r } label: { Label(T("me.revier.delete"), systemImage: "trash") }
        } label: {
            HStack(spacing: 6) {
                Text(r.name).jk(isQuiet ? 17 : 20, isQuiet ? .regular : .semibold).lineLimit(2).minimumScaleFactor(0.7).multilineTextAlignment(.leading)
                Image(systemName: "chevron.down").jk(12, .semibold).foregroundStyle(AppRecipe.muted)
            }
            .foregroundStyle(isQuiet ? AppRecipe.muted : AppRecipe.ink)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
    }

    private func open(_ r: Revier, _ tab: String) {
        revierRaw = r.id.uuidString
        focus.tab = tab
    }

    // MARK: Zeilen

    /// Gratis: was noch frei ist und die Marke. Mit Premium: Stand und Verwaltung bei Apple.
    private var premiumRow: some View {
        let active = core.purchases.hasAccess
        let layout = big ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8)) : AnyLayout(HStackLayout(spacing: 12))
        return Button { if active { manage = true } else { focus.showsPremium = true } } label: {
            layout {
                VStack(alignment: .leading, spacing: 1) {
                    Text(T(active ? "me.premium.active" : "entry.revier.more")).jk(16, .semibold).foregroundStyle(AppRecipe.ink)
                    Text(active ? T("me.manage") : T("me.free", min(facilities.filter { $0.sharedAt == nil }.count, AppRecipe.freeFacilities), AppRecipe.freeFacilities))
                        .jk(13).foregroundStyle(AppRecipe.muted)
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                if !big { Spacer(minLength: 0) }
                if active { Image(systemName: "chevron.right").jk(13, .semibold).foregroundStyle(AppRecipe.muted).accessibilityHidden(true) } else { PremiumTag() }
            }
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: 66, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
    }

    /// Nur in Testversionen: zwischen der bisherigen und der neuen Gestaltung wechseln.
    private var lookSwitch: some View {
        VStack(spacing: 0) {
            JKLine()
            Menu {
                Picker(T("look.test"), selection: $lookRaw) {
                    ForEach(LookVariant.allCases) { Text($0.title).tag($0.rawValue) }
                }
            } label: { JKRow(title: T("look.test"), value: LookVariant.shown(lookRaw).title, symbol: "chevron.up.chevron.down") }
        }
    }

    @ViewBuilder private func row(_ page: Page, _ title: String) -> some View {
        NavigationLink(value: page) { JKRow(title: title) }.buttonStyle(.plain)
        if page != .help { JKLine() }
    }
}

/// Ein Sitz: Name, ein Satz zum Ergebnis, darunter sein Windkranz: grüner Bogen = guter Wind, schwarze Zahl = Tage mit Erfolg bei Wind aus dieser Richtung,
/// in der Mitte alle Tage mit Erfolg.
/// Tippen auf den Kranz oder die Pfeile zeigt den nächsten Sitz, Tippen auf den Satz die Strecke.
struct SeatWins: View {
    let seats: [SeatMark]
    /// In der Reihenfolge von `seats`.
    let wins: [[WindWin]]
    /// Tage mit Erfolg je Sitz, in derselben Reihenfolge.
    let days: [Int]
    /// Neue Gestaltung: Name und Ergebnissatz bilden zusammen die Überschrift, darunter der Sitz als Modell (`SeatModelView`), dann die Pfeile.
    var isBold = false
    let onLog: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize
    /// `nil` = noch nicht geblättert: der Sitz mit den meisten Erfolgstagen.
    @State private var picked: Int?

    /// Mitte des Bogens; mit seiner Breite misst der Kranz 228 Punkte.
    private let ring: CGFloat = 108
    private var big: Bool { typeSize.isAccessibilitySize }
    private var index: Int { picked.map { min($0, seats.count - 1) } ?? Self.first(wins) }

    /// Der Sitz mit den meisten Erfolgstagen, bei Gleichstand der erste.
    static func first(_ wins: [[WindWin]]) -> Int {
        let days = wins.map { $0.reduce(0) { $0 + $1.days } }
        return days.firstIndex(of: days.max() ?? 0) ?? 0
    }

    /// Der Sitz `step` weiter; nach dem letzten kommt wieder der erste.
    static func next(_ index: Int, by step: Int, of count: Int) -> Int { count > 0 ? ((index + step) % count + count) % count : 0 }

    /// Das Ergebnis in einem Satz. „Am häufigsten“ nur, wenn ein Wind wirklich vorn liegt; sonst alle Winde, bei denen es Erfolg gab.
    static func sentence(_ wins: [WindWin]) -> String {
        guard let top = wins.first else { return SeatText.capital(T("me.wins.none")) }
        if wins.count > 1, wins[1].days < top.days { return T("me.wins.most", top.wind.longTitle) }
        return T("me.wins.at", andList(wins.map(\.wind.longTitle)))
    }

    var body: some View {
        if seats.indices.contains(index), wins.count == seats.count, days.count == seats.count {
            let seat = seats[index], won = wins[index]
            if isBold {
                bold(seat, won, days[index])
            } else {
                VStack(spacing: 0) {
                    classicName(seat.name)
                    if wins.contains(where: { !$0.isEmpty }) {
                        Button(action: onLog) {
                            Text(Self.sentence(won)).jk(17)
                                .foregroundStyle(AppRecipe.muted)
                                .multilineTextAlignment(.center)
                                .fixedSize(horizontal: false, vertical: true)
                                .frame(maxWidth: .infinity, minHeight: 44)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityHint(T("tab.log"))
                    }
                    ringButton(seat, won) { ringFace(seat, won, days[index]) }.padding(.top, 8)
                    legend
                }
            }
        }
    }

    // MARK: Neue Gestaltung

    /// „Eichenkanzel:“ und darunter der Satz: Beides ist eine Überschrift, damit klar ist, für welchen Sitz er gilt.
    static func heading(_ name: String, _ wins: [WindWin], hasAny: Bool) -> String {
        hasAny ? T("me.wins.head", name) + "\n" + sentence(wins) : name
    }

    private func bold(_ seat: SeatMark, _ won: [WindWin], _ total: Int) -> some View {
        let hasAny = wins.contains { !$0.isEmpty }
        return VStack(alignment: .leading, spacing: 0) {
            Button(action: onLog) {
                Text(Self.heading(seat.name, won, hasAny: hasAny)).jk(26, .semibold)
                    .foregroundStyle(AppRecipe.ink)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityHint(T("tab.log"))
            ringButton(seat, won) { SeatModelView(good: seat.goodWinds, won: won) }.padding(.top, 10)
            HStack(spacing: 0) {
                arrow("chevron.left", -1)
                Text(total > 0 ? SeatModelView.total(total) : SeatText.capital(T("me.wins.none")))
                    .jk(17, .semibold).foregroundStyle(AppRecipe.ink)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, minHeight: 48)
                arrow("chevron.right", 1)
            }
            .accessibilityHidden(true)
            // Die Schrift im Bild hat feste Größe: In sehr großer Schrift steht dasselbe noch einmal als Text.
            if big, !won.isEmpty {
                VStack(alignment: .leading, spacing: 4) {
                    ForEach(won, id: \.wind) { Text($0.wind.longTitle + ": " + SeatModelView.days($0.days)).jk(17).foregroundStyle(AppRecipe.ink) }
                }
                .fixedSize(horizontal: false, vertical: true)
                .padding(.vertical, 8)
                .accessibilityHidden(true)
            }
            if seat.goodWinds.isEmpty {
                Text(T("seat.noWinds")).jk(15).foregroundStyle(AppRecipe.caption)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity)
                    .padding(.bottom, 6)
            }
            legend
        }
    }

    // MARK: Bisherige Gestaltung

    /// Name, Satz, Kranz und Legende stehen auf einer Achse, die Pfeile zu beiden Seiten.
    private func classicName(_ name: String) -> some View {
        HStack(spacing: 0) {
            arrow("chevron.left", -1)
            Text(name).jk(24, .semibold).foregroundStyle(AppRecipe.ink)
                .lineLimit(big ? 2 : 1).minimumScaleFactor(0.6).multilineTextAlignment(.center)
                .frame(maxWidth: .infinity, minHeight: 44)
            arrow("chevron.right", 1)
        }
        .accessibilityHidden(true)
    }

    private func ringFace(_ seat: SeatMark, _ won: [WindWin], _ total: Int) -> some View {
        ZStack {
            // Ohne Kartenstück: Es sagte hier nichts, und Apples Flussnamen brachen darin ab („dder“).
            Circle()
                .fill(RadialGradient(colors: [AppRecipe.page, AppRecipe.soft], center: .topLeading, startRadius: 0, endRadius: 2 * ring))
                .frame(width: 2 * ring - 24, height: 2 * ring - 24)
                .shadow(color: Color.black.opacity(0.12), radius: 14, y: 8)
            if total > 0 {
                VStack(spacing: 0) {
                    Text("\(total)").jk(44, .semibold).monospacedDigit().foregroundStyle(AppRecipe.ink)
                    Text(T("me.wins.days")).jk(13).foregroundStyle(AppRecipe.muted).multilineTextAlignment(.center)
                }
                .lineLimit(2)
                .minimumScaleFactor(0.5)
                .frame(width: 2 * ring - 56, height: 2 * ring - 56)
            } else {
                SeatPin(fit: .unknown, radius: 30)
            }
            WindRing(good: seat.goodWinds, wind: nil, radius: ring, width: 12, labelSize: 15)
            ForEach(won, id: \.wind) { win in
                let p = WindArt.place(CGPoint(x: 1, y: 0), from: .zero, length: ring, bearing: win.wind.degrees)
                Text("\(win.days)").font(.system(size: win.days > 9 ? 13 : 16, weight: .bold)).monospacedDigit().foregroundStyle(AppRecipe.onInk)
                    .frame(width: 27, height: 27)
                    .background(AppRecipe.ink, in: Circle())
                    .overlay(Circle().stroke(AppRecipe.page, lineWidth: 2))
                    .offset(x: p.x, y: p.y)
            }
        }
    }

    /// Kranz oder Modell: Tippen zeigt den nächsten Sitz, vorgelesen werden die Winde mit Erfolg.
    private func ringButton<Face: View>(_ seat: SeatMark, _ won: [WindWin], @ViewBuilder face: () -> Face) -> some View {
        Button { step(1) } label: {
            face()
                .frame(maxWidth: .infinity)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .allowsHitTesting(seats.count > 1)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("me.wins.title") + ": " + seat.name)
        .accessibilityValue(spoken(seat, won))
        .accessibilityAdjustableAction { step($0 == .increment ? 1 : -1) }
    }

    /// In der neuen Gestaltung auch, welche Winde als gut eingetragen sind: Dort zeigt sie sonst nur die Farbe.
    private func spoken(_ seat: SeatMark, _ won: [WindWin]) -> String {
        let days = won.isEmpty ? T("me.wins.none") : won.map { "\($0.wind.longTitle) \($0.days)" }.joined(separator: ", ")
        guard isBold, !seat.goodWinds.isEmpty else { return days }
        return days + ". " + T("seat.goodWith", andList(seat.goodWinds.map(\.longTitle)))
    }

    @ViewBuilder private func arrow(_ symbol: String, _ by: Int) -> some View {
        if seats.count > 1 {
            Button { step(by) } label: {
                Image(systemName: symbol).font(.system(size: 18, weight: .semibold)).foregroundStyle(AppRecipe.ink)
                    .frame(width: 48, height: 48).contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
    }

    private func step(_ by: Int) {
        Haptics.tick()
        picked = Self.next(index, by: by, of: seats.count)
    }

    /// Nebeneinander, in langen Sprachen und großer Schrift untereinander.
    private var legend: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 18) { legendItems }.fixedSize()
            VStack(alignment: .leading, spacing: 4) { legendItems }
        }
        // Mittig wie der Kranz darüber.
        .frame(maxWidth: .infinity)
        .padding(.top, 2)
        .accessibilityHidden(true)
    }

    @ViewBuilder private var legendItems: some View {
        item(T("seat.goodWind")) { Rectangle().fill(AppRecipe.flagGood).frame(width: 18, height: 5) }
        // Die schwarzen Punkte mit Zahl gibt es nur, wo schon ein Erfolg mit Wind steht.
        if wins.contains(where: { !$0.isEmpty }) {
            item(T("me.wins.key")) { Circle().fill(AppRecipe.ink).frame(width: 13, height: 13).frame(width: 18) }
        }
    }

    private func item<Mark: View>(_ text: String, @ViewBuilder mark: () -> Mark) -> some View {
        HStack(spacing: 7) {
            mark()
            Text(text).jk(15).foregroundStyle(AppRecipe.caption)
        }
    }
}

/// Auswahlzeile mit Haken.
private struct ChoiceRow: View {
    let title: String
    let isOn: Bool
    let action: () -> Void

    var body: some View {
        Button { Haptics.tick(); action() } label: {
            HStack(spacing: 12) {
                Text(title).jk(16).foregroundStyle(AppRecipe.ink).fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                if isOn { Image(systemName: "checkmark").jk(16, .semibold).foregroundStyle(AppRecipe.ink) }
            }
            .frame(minHeight: 54)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }
}

/// Unterseite „Aussehen und Sprache“.
private struct LookView: View {
    @AppStorage(DuskMode.storageKey) private var dusk = DuskMode.auto.rawValue
    @AppStorage(LanguageChoice.storageKey) private var code = ""

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                heading("look.title")
                ForEach(DuskMode.allCases) { mode in
                    ChoiceRow(title: mode.title, isOn: dusk == mode.rawValue) { dusk = mode.rawValue }
                    JKLine()
                }
                Text(T("look.footer")).jk(13).foregroundStyle(AppRecipe.muted).fixedSize(horizontal: false, vertical: true).padding(.top, 14)
                heading("me.language").padding(.top, 26)
                ChoiceRow(title: T("me.language.system"), isOn: code.isEmpty) { code = "" }
                ForEach(LanguageChoice.codes, id: \.self) { c in
                    JKLine()
                    ChoiceRow(title: LanguageChoice.ownName(c), isOn: code == c) { code = c }
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, TabStrip.reserve)
        }
        .jkSubpage(T("me.lookLanguage"))
    }

    private func heading(_ key: String) -> some View {
        Text(T(key)).jk(20, .semibold).foregroundStyle(AppRecipe.ink).padding(.top, 10).padding(.bottom, 4).accessibilityAddTraits(.isHeader)
    }
}

/// Unterseite „Hilfe und Datenschutz“.
private struct HelpView: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.openURL) private var openURL
    @State private var message: String?
    @State private var isRestoring = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                NavigationLink(value: ProfileScreen.Page.about) { JKRow(title: T("about.title")) }.buttonStyle(.plain)
                JKLine()
                if let support = core.config.legal.support { link(T("me.support"), support) }
                link(T("me.privacy"), core.config.legal.privacy)
                Button { Task { await restore() } } label: { JKRow(title: T("me.restore")) }.buttonStyle(.plain).disabled(isRestoring)
                JKLine()
                Text(T("plan.privacy")).jk(13).foregroundStyle(AppRecipe.muted).fixedSize(horizontal: false, vertical: true).padding(.top, 14)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, TabStrip.reserve)
        }
        .jkSubpage(T("me.help"))
        .alert(message ?? "", isPresented: Binding(get: { message != nil }, set: { if !$0 { message = nil } })) {
            Button(T("common.close"), role: .cancel) {}
        }
    }

    @ViewBuilder private func link(_ title: String, _ url: URL) -> some View {
        Button { openURL(url) } label: { JKRow(title: title, symbol: "arrow.up.right") }.buttonStyle(.plain).accessibilityAddTraits(.isLink)
        JKLine()
    }

    private func restore() async {
        isRestoring = true
        defer { isRestoring = false }
        message = await core.purchases.restorePurchases().text
    }
}

/// Unterseite „Daten sichern und löschen“.
private struct DataView: View {
    @Environment(\.modelContext) private var context
    @Environment(CoreServices.self) private var core
    @Environment(WindStore.self) private var wind
    @Query(sort: \Revier.created) private var reviere: [Revier]
    @Query private var facilities: [Facility]
    @Query private var harvests: [Harvest]
    @Query private var sightings: [Sighting]
    @Environment(SittingLog.self) private var sittings
    @State private var importing = false
    @State private var importNote: String?
    @State private var confirmDelete = false
    @State private var deleteFailed = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                ShareLink(item: BackupFile(text: Backup.json(reviere: reviere, facilities: facilities, harvests: harvests, sightings: sightings, sittings: sittings.all), name: backupName),
                          preview: SharePreview(T("me.backup.name"))) {
                    JKRow(title: T("me.backup"), symbol: "square.and.arrow.up")
                }
                .buttonStyle(.plain)
                JKLine()
                Button { importing = true } label: { JKRow(title: T("me.import"), symbol: "square.and.arrow.down") }.buttonStyle(.plain)
                JKLine()
                Text(importNote ?? T("me.backup.short")).jk(13).foregroundStyle(AppRecipe.muted).fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 10).padding(.bottom, 26)
                JKLine()
                Button(role: .destructive) { confirmDelete = true } label: {
                    Text(T("me.deleteAll")).jk(16).foregroundStyle(AppRecipe.bad)
                        .frame(maxWidth: .infinity, minHeight: 54, alignment: .leading).contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                JKLine()
                if deleteFailed {
                    Text(T("me.deleteAll.failed")).jk(13).foregroundStyle(AppRecipe.bad).fixedSize(horizontal: false, vertical: true).padding(.top, 10)
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, TabStrip.reserve)
        }
        .jkSubpage(T("me.data"))
        .fileImporter(isPresented: $importing, allowedContentTypes: [.json, .plainText, .text], onCompletion: importBackup)
        .confirmationDialog(T("me.deleteAll.q"), isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(T("me.deleteAll"), role: .destructive, action: deleteAll)
            Button(T("common.cancel"), role: .cancel) {}
        } message: {
            Text(T("me.deleteAll.note"))
        }
    }

    /// „VentoMap-2026-12-24.json“
    private var backupName: String {
        let day = Date().formatted(Date.ISO8601FormatStyle(timeZone: .current).year().month().day())
        return "VentoMap-\(day).json"
    }

    private func importBackup(_ result: Result<URL, Error>) {
        let url: URL
        switch result {
        case .success(let picked): url = picked
        case .failure(let error):
            if let text = BorderFile.pickFailure(error) { importNote = text }
            return
        }
        let scoped = url.startAccessingSecurityScopedResource()
        defer { if scoped { url.stopAccessingSecurityScopedResource() } }
        // Eine Datei vom Mitjäger, hier gewählt, wird als solche eingelesen.
        if RevierShare.isEnabled, let data = try? Data(contentsOf: url), RevierShare.isShare(data) {
            importNote = RevierShare.importText(data, into: context).text
            return
        }
        guard let data = try? Data(contentsOf: url) else {
            importNote = T("file.unopened")
            return
        }
        do {
            importNote = try Backup.restore(data, into: context, log: sittings).text
        } catch {
            context.rollback()
            importNote = Backup.failure(error)
        }
    }

    private func deleteAll() {
        do {
            try Wipe.entries(in: context)
        } catch {
            context.rollback()
            deleteFailed = true
            return
        }
        deleteFailed = false
        importNote = nil
        wind.reset()
        sittings.reset()
        Wipe.settings()
        core.resetOnboarding()  // wie frisch geladen: wieder mit der Begrüßung
    }
}

/// „Rechnung und Recht“: woher Licht, Mond, Nachtzeit und Jagdjahr kommen und was die App nicht weiß.
struct AboutView: View {
    /// Absätze in dieser Reihenfolge; je Schlüssel gibt es den Text und mit „.t“ die Überschrift.
    nonisolated static let topics = ["about.scent", "about.light", "about.night", "about.seasons", "about.year", "about.map", "about.offline"]
    /// Amtliche Fassung des Bundesjagdgesetzes.
    private static let law = URL(string: "https://www.gesetze-im-internet.de/bjagdg/")!

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                ForEach(Self.topics, id: \.self) { paragraph($0) }
                Link(T("about.law"), destination: Self.law)
                    .jk(16, .semibold).underline()
                    .foregroundStyle(AppRecipe.ink)
                    .frame(minHeight: 44)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(20)
            .padding(.bottom, TabStrip.reserve)
        }
        .jkSubpage(T("about.title"))
    }

    private func paragraph(_ key: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(T(key + ".t")).jk(20, .semibold).foregroundStyle(AppRecipe.ink).accessibilityAddTraits(.isHeader)
            Text(T(key)).jk(16).lineSpacing(3).foregroundStyle(AppRecipe.ink)
        }
        .fixedSize(horizontal: false, vertical: true)
    }
}
