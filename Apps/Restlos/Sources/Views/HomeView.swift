import SwiftUI
import SwiftData
import PhotoCore

/// Welches gemerkte Rezept die Startseite empfiehlt (getestet). Lauf 5, J11: mit den heutigen Angaben neu geprüft, in
/// der Sprache des Rezepts. Passt eines nicht mehr zu Ernährung oder Allergien, wird es übersprungen; übrig bleibt
/// höchstens ein Hinweis wie „Allergie-Prüfung eingeschränkt“, der dann auf der Zeile steht.
enum HomeRecommendation {
    static func pick(_ recipes: [SavedRecipe], urgent: [String], diet: String?, allergies: [String]) -> SavedRecipe? {
        var fitting: [SavedRecipe] = []
        for recipe in recipes where recipe.cookedAt == nil {
            guard let idea = recipe.idea else { continue }
            if !RecipeSafety.isSafe(idea, diet: diet, allergies: allergies, language: recipe.recipeLanguage) { continue }
            fitting.append(recipe)
        }
        return fitting.max { a, b in
            // Lauf 6 (Q8): Abgleich in der Sprache des Rezepts.
            let ra = a.idea.map { Pantry.rescueCount($0, urgent: urgent, language: a.recipeLanguage) } ?? 0
            let rb = b.idea.map { Pantry.rescueCount($0, urgent: urgent, language: b.recipeLanguage) } ?? 0
            return ra != rb ? ra < rb : a.savedAt < b.savedAt
        }
    }

    /// Hinweis auf der Zeile der Empfehlung (z. B. „Allergie-Prüfung eingeschränkt“), sonst `nil`.
    static func note(_ recipe: SavedRecipe, diet: String?, allergies: [String]) -> String? {
        // Lauf 13 (AC1): ein Satz, auch wenn Allergie- und Ernährungs-Prüfung beide eingeschränkt sind.
        recipe.note(diet: diet, allergies: allergies)
    }
}

/// Lauf 14 (N7): Überschrift des Starts in einer Zeile. Zuerst kurz mit Namen („Heute: Reis, Spinat“, höchstens zwei,
/// sonst „+2“); passt das nicht in eine Zeile, die Zahl („Heute weg: 2 Sachen“, 8 Sprachen kurz). Erst bei sehr großer
/// Schrift darf die Zahl umbrechen (nie abgeschnitten). Wer was ist, zeigt das Fach direkt darunter. Getestet.
enum HomeHeadline {
    /// Symbol im Knopf „Daraus etwas kochen“: Pfanne statt Kamera (die Kamera blieb mehrdeutig: Foto oder Kochen?).
    static let cookSymbol: String = "frying.pan"
    /// Lauf 15 (P8): Symbol der Kapsel „4 gerettet“ oben rechts, dasselbe wie im Reiter „Gerettet“.
    /// Lauf 17 (S8): der Rettungsring (`KitchenSymbols.saved`) statt des Blatts („vegan“ im Fragebogen).
    static let savedSymbol: String = KitchenSymbols.saved
    /// Lauf 20 „Zeitleiste“: runder Kamera-Knopf oben rechts auf dem Start (46 pt, E.md), statt Knopf unten.
    static let cameraSymbol: String = "camera"
    /// Lauf 24 (AI1): 44 statt 46 pt, so hoch wie die Tippfläche des Profils daneben in derselben Zeile.
    static let cameraSize: CGFloat = 44
    /// Lauf 24 (AI1): Abstand zwischen Datum, Kamera und Profil in der Kopfzeile.
    static let headerGap: CGFloat = 8

    /// Lauf 25 (AJ12): runde Kamera oben nur mit Vorrat; leer steht unten der große Foto-Knopf (ein Kamera-Knopf je
    /// Zustand). Getestet.
    static func showsHeaderCamera(isEmpty: Bool) -> Bool { !isEmpty }
    /// Höchstens so viele Namen in der kurzen Überschrift.
    static let nameLimit: Int = 2

    /// „Reis, Spinat“, „Reis, Spinat +1“.
    static func names(_ names: [String]) -> String {
        let shown: String = names.prefix(nameLimit).joined(separator: ", ")
        return names.count > nameLimit ? shown + " +\(names.count - nameLimit)" : shown
    }

    /// Erst die Fassung mit Namen, dann die mit der Zahl (gleiche Bedeutung, kürzer).
    static func options(_ open: [PantryItem], now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> (named: String, short: String) {
        let items: [PantryItem] = open.filter(\.isOpen)
        if items.isEmpty { return (T("home.title.empty"), T("home.headline.empty")) }
        let today: [String] = Pantry.todayNames(items, now: now, calendar: calendar)
        let expired: [String] = Pantry.expiredNames(items, now: now, calendar: calendar)
        if !today.isEmpty && !expired.isEmpty {
            return (T("home.title.todayExpired", names(today), names(expired)), count("today", today.count + expired.count))
        }
        if !today.isEmpty { return (T("home.title.today", names(today)), count("today", today.count)) }
        if !expired.isEmpty { return (T("home.title.expired", names(expired)), count("expired", expired.count)) }
        let soon: [String] = Pantry.urgentNames(items, now: now, calendar: calendar)
        if !soon.isEmpty { return (T("home.title.soon", names(soon)), count("soon", soon.count)) }
        return (T("home.title.fine"), T("home.title.fine"))
    }

    /// „Heute weg: 1 Sache“, „Heute weg: 2 Sachen“ (Schlüssel einzeln ausgeschrieben, damit `check_strings.py` sie prüft).
    static func count(_ kind: String, _ n: Int) -> String {
        switch kind {
        case "expired": return n == 1 ? T("home.headline.expired.one") : T("home.headline.expired.n", n)
        case "soon": return n == 1 ? T("home.headline.soon.one") : T("home.headline.soon.n", n)
        default: return n == 1 ? T("home.headline.today.one") : T("home.headline.today.n", n)
        }
    }
}

/// Lauf 15 (P10): Gratis-Fotos als ganzer Satz („Noch 3 Fotos gratis“, „Noch 1 Foto gratis“, „Gratis-Fotos aufgebraucht“)
/// statt „3 gratis“. Leer direkt unter dem Foto-Knopf, mit Vorrat in eigener Zeile unter „Etwas hinzufügen“. Nur ohne Abo
/// und nur, wenn die App überhaupt Gratis-Fotos anbietet (ehrliche Bezahlseite). Getestet.
enum HomeFree {
    static func text(_ left: Int) -> String {
        if left <= 0 { return T("home.free.none") }
        return left == 1 ? T("home.free.one") : T("home.free", left)
    }

    static func shows(hasAccess: Bool, offered: Int) -> Bool {
        !hasAccess && offered > 0
    }

    /// Lauf 19 (X15): Der Start zeigt keinen Zähler mehr. Vorher stand er leer unter dem Foto-Knopf, gefüllt nur unten
    /// in der Fußzeile (in Ruhelage unsichtbar): zweimal anders. Jetzt einheitlich dort, wo das Foto entsteht (Kamera des
    /// Kerns, „Noch 3 gratis“) und im Profil („Gratis-Fotos übrig“, eigener Wortlaut `kern.settings.freeLeft`).
    /// Weggelassen: Zähler unter dem Knopf und in der Fußzeile.
    static let showsOnStart: Bool = false
}

/// Lauf 21 (Aufräumen): `HomeLayout` (Nachrechnung des alten Kühlschranks mit Fächern und der Zeile „Gemerkt“, Lauf 18/19)
/// ist weg; der Start hat seit Lauf 20 weder Fächer noch Knopf unten. Die drei Abstände stehen direkt in `HomeView`.

/// Lauf 15 (P11): Leerer Start mit eigener Vorschau statt derselben Zeichnung und Karte wie auf der Plan-Seite: zwei
/// Fächer im Kleinen („Heute“ mit zwei roten Karten, „Hat Zeit“ mit zwei Kapseln), oben rechts klar „Beispiel“, darunter
/// „Mach ein Foto, wir sortieren ein.“. Zeigt, was nach dem Foto passiert, ohne etwas zu behaupten.
/// Lauf 17 (S5, S11): Eier mit denselben Tagen wie auf allen anderen Beispiel-Bildern (aus `DemoData`, vorher fest 12
/// neben 13); Heute-Kacheln „geschätzt“ wie im Kühlschrank; der Satz „Mach ein Foto, wir sortieren ein.“ ist weg (er
/// wiederholte Überschrift und Plan-Seite).
/// Lauf 18 (V5): Namen wie im Beispiel-Kühlschrank („Reis vom Vortag“, nicht „Reis“) und in derselben Reihenfolge wie
/// dort (Reis vom Vortag, Spinat); die Tage („noch ca. 13 Tage“) in einer Zeile, eher etwas kleiner als umbrochen;
/// Kacheln einer Reihe gleich hoch. Getestet gegen `DemoData` (`testLauf18DesignOneSourceForAllScenes`).
/// Lauf 21 (AC1, AC5): Die Vorschau ist eine kleine Zeitleiste mit denselben Bausteinen wie der Start (`TimelineRow`,
/// `TimelineDayLabel`, `TimelineItemRow`): „Heute · geschätzt“ und „Später · ca. 11.1.“ statt „Heute“/„Hat Zeit“, Namen
/// zweizeilig statt verkleinert. Weggelassen: Joghurt (die Vorschau bleibt so hoch wie in Lauf 20), eigene Kacheln,
/// Spalten-Umschaltung und Schriftverkleinerung.
struct EmptyStartPreview: View {
    struct Sample {
        let art: FoodArt
        let name: String
        let days: Int
    }

    static let todaySamples: [FoodArt] = [.rice, .greens]
    static let laterSamples: [FoodArt] = [.egg]
    /// Eier wie im Beispiel-Vorrat (`DemoData`, 13).
    static let laterDays: [Int] = [DemoData.analysis().flatMap { DemoData.daysLeft("Eier", in: $0) } ?? 13]
    /// Lauf 19 (X14): gestrichelter Rand statt weißer Karte mit Schatten: klar ein Beispiel, kein echter Vorrat.
    static let dash: [CGFloat] = [6, 5]

    /// Namen der Beispiele in der Sprache des iPhones (`home.preview.items`): die ersten für heute, der letzte für später.
    static var names: [String] {
        T("home.preview.items").split(separator: "|").map { String($0) }
    }

    /// Lauf 21: Beispiele mit Tagen, in derselben Reihenfolge wie im Beispiel-Vorrat (Reis vom Vortag, Spinat, Eier).
    static var samples: [Sample] {
        let all: [String] = names
        var out: [Sample] = []
        for (index, art) in todaySamples.enumerated() where index < all.count {
            out.append(Sample(art: art, name: all[index], days: 0))
        }
        for (index, art) in laterSamples.enumerated() {
            let position: Int = all.count - laterSamples.count + index
            guard position >= todaySamples.count, position < all.count, index < laterDays.count else { continue }
            out.append(Sample(art: art, name: all[position], days: laterDays[index]))
        }
        return out
    }

    var body: some View {
        let days: [TimelineDay<Sample>] = TimelineDays.days(Self.samples, name: { $0.name }, daysLeft: { $0.days })
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(T("home.preview.title"))
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Kitchen.ink)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 8)
                Text(T("home.preview.badge"))
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Kitchen.secondary)
                    .padding(.horizontal, 8)
                    .frame(minHeight: 22)
                    .background(Kitchen.neutralFill, in: Capsule())
            }
            // Lauf 21 (AC1): dieselbe Zeitleiste wie auf dem Start, nur zwei Tage.
            VStack(alignment: .leading, spacing: 0) {
                ForEach(Array(days.enumerated()), id: \.element.id) { index, day in
                    TimelineRow(kind: day.kind, isFirst: index == 0, isLast: index == days.count - 1) {
                        TimelineDayLabel(title: day.title, sub: day.sub, kind: day.kind)
                    } content: {
                        TimelineCard {
                            ForEach(Array(day.items.enumerated()), id: \.offset) { position, sample in
                                if position > 0 { TimelineSeparator() }
                                // Lauf 23 (AF2): ohne „noch ca. 13 Tage“; das Datum steht schon unter „Später“.
                                TimelineItemRow(name: sample.name, note: nil) {
                                    picture(sample.art)
                                }
                            }
                        }
                    }
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        // Lauf 19 (X14): gestrichelt statt Karte (wie „Neue Rezepte“): ein Beispiel, kein echter Inhalt.
        .background {
            RoundedRectangle(cornerRadius: Kitchen.cardRadius, style: .continuous)
                .strokeBorder(Kitchen.secondary.opacity(0.45), style: StrokeStyle(lineWidth: 1.5, dash: Self.dash))
        }
        .accessibilityElement(children: .combine)
    }

    /// Warmes Bild aus dem Katalog im Bildfeld der Zeitleiste (36 pt, Radius 11), in jeder Sprache dasselbe.
    private func picture(_ art: FoodArt) -> some View {
        Image(art.warmAssetName)
            .resizable()
            .scaledToFit()
            .frame(width: TimelineLayout.pictureArt, height: TimelineLayout.pictureArt)
            .frame(width: TimelineLayout.picture, height: TimelineLayout.picture)
            .background(Kitchen.pictureGround,
                        in: RoundedRectangle(cornerRadius: TimelineLayout.pictureRadius, style: .continuous))
            .accessibilityHidden(true)
    }
}

/// Lauf 17 (S11): Schnell eintragen auf dem leeren Start. Vorher lag unter der Vorschau eine große leere Fläche; jetzt
/// sechs häufige Dinge zum Antippen: Ein Tipp legt es mit geschätzter Haltbarkeit in den Kühlschrank (danach änderbar).
/// Namen in 8 Sprachen (`home.quick.items`), Tage hier in derselben Reihenfolge. Getestet.
enum QuickAdd {
    /// Milch, Käse, Brot, Tomaten, Äpfel, Zwiebeln.
    static let days: [Int] = [5, 10, 4, 5, 14, 21]
    /// Lauf 24 (AI14): auf dem leeren Start nur die ersten vier Kapseln, dazu „Etwas hinzufügen“ (vorher sechs in drei
    /// Reihen). Der Rest bleibt über „Etwas hinzufügen“ erreichbar.
    static let shown: Int = 4

    static var names: [String] {
        T("home.quick.items").split(separator: "|").map { String($0) }
    }

    static func entries() -> [(name: String, days: Int)] {
        zip(names, days).map { (name: $0.0, days: $0.1) }
    }

    /// Neues Ding im Vorrat: Gruppe geraten, Haltbarkeit ab heute.
    static func item(name: String, days: Int, now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> PantryItem {
        let useBy: Date = calendar.date(byAdding: .day, value: days, to: now) ?? now
        return PantryItem(name: name, amount: "", category: Pantry.guessCategory(name), useBy: useBy, estValue: 0, addedAt: now)
    }
}

/// Lauf 23 (AF13): Maße des leeren Starts. Bildchen der Kapseln 20 pt in einem runden Feld 28 pt (alle gleich), Foto-Knopf
/// 12 pt über der Menüleiste (vorher 4, `Kitchen.dockGap`: Knopf und Leiste klebten aneinander).
enum EmptyStartLayout {
    static let chipArt: CGFloat = 20
    static let chipPicture: CGFloat = 28
    static let buttonGap: CGFloat = 12
    /// Oberer Rand der Seite.
    static let topGap: CGFloat = 8

    /// Höhe von Kopf und Vorschau auf niedrigen iPhones (SE): genau bis zur Oberkante des Foto-Knopfs. So steht „Schnell
    /// eintragen“ ganz darunter statt angeschnitten. Sonst `nil`: alles passt wie es ist. Getestet.
    static func firstScreen(_ height: CGFloat) -> CGFloat? {
        guard BoldFridgeMath.isShort(height) else { return nil }
        let dock: CGFloat = KitchenButtonDock.gap + Kitchen.homeButtonHeight + buttonGap
        return height - dock - topGap
    }
}

struct EmptyQuickAdd: View {
    let onAdd: (String, Int) -> Void
    /// Lauf 22 (AD13): letzte Kapsel „Etwas hinzufügen“ (öffnet das Blatt zum Eintragen).
    var onOther: () -> Void = {}

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            // Lauf 24 (AI14): ohne Unterzeile „Ein Tipp trägt es mit geschätzter Haltbarkeit ein.“ (die Zeitleiste sagt
            // nach dem Eintragen „geschätzt“) und mit vier statt sechs Kapseln (`QuickAdd.shown`).
            Text(T("home.quick.title"))
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Kitchen.ink)
                .accessibilityAddTraits(.isHeader)
            FlowLayout(spacing: 8) {
                ForEach(Array(QuickAdd.entries().prefix(QuickAdd.shown).enumerated()), id: \.offset) { _, entry in
                    Button {
                        onAdd(entry.name, entry.days)
                    } label: {
                        HStack(spacing: 6) {
                            // Lauf 23 (AF13): jedes Bildchen gleich groß in einem runden Feld (Flasche und Käse wirkten
                            // vorher verschieden groß, weil jede Zeichnung ihr eigenes Seitenverhältnis hat).
                            FoodPicture(name: entry.name, size: EmptyStartLayout.chipArt)
                                .frame(width: EmptyStartLayout.chipPicture, height: EmptyStartLayout.chipPicture)
                                .background(Kitchen.pictureGround, in: Circle())
                            Text(entry.name)
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(Kitchen.ink)
                                .lineLimit(1)
                            Image(systemName: "plus")
                                .font(.caption.weight(.bold))
                                .foregroundStyle(Kitchen.secondary)
                        }
                        .padding(.leading, 8)
                        .padding(.trailing, 12)
                        .frame(minHeight: 44)
                        .background {
                            Capsule().fill(Kitchen.surface).shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
                        }
                        .contentShape(Capsule())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(T("home.quick.add", entry.name))
                }
                // Lauf 22 (AD13): Nebenaktion als Kapsel in derselben Reihe (vorher eigene Zeile über dem Foto-Knopf).
                Button(action: onOther) {
                    HStack(spacing: 6) {
                        Image(systemName: "plus")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(Kitchen.ink)
                        Text(T("pantry.add"))
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(Kitchen.ink)
                            .lineLimit(1)
                    }
                    .padding(.horizontal, 12)
                    .frame(minHeight: 44)
                    .background {
                        Capsule().strokeBorder(Kitchen.timeline, lineWidth: 1)
                    }
                    .contentShape(Capsule())
                }
                .buttonStyle(.plain)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Lauf 7 (E4): Text hinter dem ⓘ am Fach „Hat Zeit“: Schätzung, Tippen, „Mindestens haltbar“ oder „zu verbrauchen“.
enum HomeInfo {
    static var text: String {
        [T("pantry.hint"), T("pantry.dates.title"), T("pantry.dates.body")].joined(separator: "\n\n")
    }
}

/// Start und Vorrat in einem. Lauf 20 „Zeitleiste“ (Richtung E): Datum als Oberzeile, Titel „Was wann weg muss“ (ohne
/// Zahl), rechts der runde Kamera-Knopf 46 pt; darunter der Vorrat als Zeitleiste (`PantryTimeline`): je Tag eine Karte,
/// das passende Rezept als Streifen am Tag. Kein schwebender Knopf über dem Inhalt, kein „gerettet“-Zähler, keine
/// „Gemerkt“-Zeile (das Rezept hängt am Tag). Das Profil steht oben rechts auf „Gerettet“. Der leere Start bleibt wie in
/// Lauf 19 (Vorschau, Schnell eintragen, Foto-Knopf unten), nur in den neuen Farben.
/// Lauf 23 (AF8): Das Profil ist auch hier erreichbar (kleines Symbol rechts in der Datumszeile, wie auf „Gerettet“).
struct HomeView: View {
    @Environment(\.theme) private var theme
    @Environment(CoreServices.self) private var core
    @Environment(\.modelContext) private var context
    /// Lauf 16 (F3): Abgehaktes zählt fürs Abzeichen „25 Lebensmittel gerettet“, also gleich neu prüfen.
    @Environment(BadgeStore.self) private var badges
    @Query(filter: #Predicate<PantryItem> { $0.usedAt == nil && $0.discardedAt == nil }, sort: \PantryItem.useBy)
    private var items: [PantryItem]
    @Query(sort: \SavedRecipe.savedAt, order: .reverse) private var recipes: [SavedRecipe]
    let onScan: () -> Void
    /// Lauf 23 (AF8): Profil auch vom Start (kleines Symbol rechts in der Datumszeile, wie auf „Gerettet“).
    var onOpenProfile: () -> Void = {}

    init(onScan: @escaping () -> Void, onOpenProfile: @escaping () -> Void = {}) {
        self.onScan = onScan
        self.onOpenProfile = onOpenProfile
    }

    /// Neue Gestaltung (`BoldFridge`), nur in Testversionen wählbar.
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    /// Sichtbare Fläche der Seite, danach richtet sich die Größe der Böden.
    @State private var viewport: CGSize = .zero
    @State private var showsAll = false

    private var isBold: Bool { LookVariant.shown(lookRaw) == .bold }
    /// Größte Schrift oder sehr viel Vorrat: die bisherige Liste.
    private var showsShelves: Bool {
        isBold && BoldFridgeMath.showsShelves(count: shelfItems.count, isAccessibilitySize: dynamicTypeSize.isAccessibilitySize)
    }
    /// iPhone SE mit Böden: engerer Kopf, Datum und Titel stehen neben den Knöpfen.
    private var isShortShelves: Bool { showsShelves && BoldFridgeMath.isShort(viewport.height) }
    private var titleFont: Font {
        if isShortShelves { return .title2.weight(.bold) }
        return isBold ? Font.title.weight(.bold) : Kitchen.titleLarge
    }
    private var shelfItems: [PantryItem] { BoldFridgeShot.items(items) }

    @State private var editing: PantryItem?
    @State private var showAdd = false
    @State private var didShotEdit = false
    /// Nach Mitternacht neu zeichnen: „heute“ und die Tage hängen vom Datum ab.
    @State private var day = TextLanguage.calendar.startOfDay(for: .now)
    @Environment(\.scenePhase) private var scenePhase

    /// Lauf 20: Rezepte für die Streifen der Zeitleiste: offen, passend zu Ernährung und Allergien (mit den heutigen
    /// Angaben, in der Sprache des Rezepts), meiste Rettung zuerst (`SavedRecipeOrder`, wie unter „Rezepte“).
    private var timelineRecipes: [SavedRecipe] {
        let profile = RecipeSafety.profile()
        // Lauf 22 (AD1): dieselbe Zählung wie Streifen, Rezeptliste und Rezeptseite.
        let open: [PantryItem] = items
        let ordered: [SavedRecipe] = SavedRecipeOrder.ordered(recipes) { recipe in
            Pantry.rescueCount(recipe, pantry: open)
        }
        return ordered.filter { recipe in
            guard recipe.cookedAt == nil, let idea = recipe.idea else { return false }
            return RecipeSafety.isSafe(idea, diet: profile.diet, allergies: profile.allergies, language: recipe.recipeLanguage)
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                // Lauf 18 (V1): 14 pt. Lauf 21: Zahl direkt hier (`HomeLayout` entfällt).
                VStack(alignment: .leading, spacing: isShortShelves ? BoldFridgeMath.shortPageGap : 14) {
                    // Leer auf dem kleinen iPhone: Kopf und Vorschau füllen das erste Bild bis zum Foto-Knopf, „Schnell
                    // eintragen“ beginnt darunter (vorher standen „Milch“ und „Käse“ halb hinter dem Knopf).
                    VStack(alignment: .leading, spacing: 14) {
                        header
                        // Lauf 15 (P11): eigenständiger leerer Start. Vorher dieselbe Kühlschrank-Zeichnung und dieselbe
                        // Karte „So geht es weiter“ wie direkt davor auf der Plan-Seite. Jetzt eine kleine Vorschau, wie die
                        // Fächer nach dem Foto aussehen (deutlich als „Beispiel“ gekennzeichnet), darunter „Etwas hinzufügen“.
                        if items.isEmpty {
                            if isBold && !dynamicTypeSize.isAccessibilitySize {
                                BoldStartPreview(viewport: viewport)
                            } else {
                                EmptyStartPreview()
                            }
                        }
                    }
                    .frame(minHeight: items.isEmpty ? EmptyStartLayout.firstScreen(viewport.height) : nil, alignment: .topLeading)
                    if items.isEmpty {
                        // Lauf 17 (S11): die Fläche darunter für „Schnell eintragen“ statt Leere.
                        // Lauf 22 (AD13): „Etwas hinzufügen“ ist die letzte Kapsel von „Schnell eintragen“ (`onOther`)
                        // statt eigener Zeile über dem Knopf: zwei Ebenen (Kapseln, Foto-Knopf) statt drei.
                        EmptyQuickAdd(onAdd: quickAdd, onOther: { showAdd = true })
                    } else if showsShelves {
                        BoldFridge(items: shelfItems,
                                   recipes: timelineRecipes,
                                   viewport: viewport,
                                   onAll: { showsAll = true },
                                   onMove: move,
                                   onUsed: { mark($0, used: true) },
                                   onWasted: { mark($0, used: false) },
                                   onEdit: { editing = $0 })
                        shelfFooter
                    } else {
                        // Lauf 20 (Bau-Hinweise 1–4): Zeitleiste statt drei Fächer; Tippen öffnet das Menü mit
                        // Heute/Morgen/+2 Tage/Später, verbraucht, bearbeiten, weggeworfen.
                        PantryTimeline(items: items,
                                       recipes: timelineRecipes,
                                       onMove: move,
                                       onUsed: { mark($0, used: true) },
                                       onWasted: { mark($0, used: false) },
                                       onEdit: { editing = $0 })
                            .padding(.top, 8)
                        TimelineFootnote(text: T("timeline.hint"), info: HomeInfo.text)
                        footer.padding(.top, 10)
                    }
                }
                .padding(.horizontal, Kitchen.edge)
                .padding(.top, EmptyStartLayout.topGap)
                // Lauf 12 (M3): Die Leiste rückt das Scroll-Ende über die safeArea von iOS hoch; hier nur die Luft dazu.
                .padding(.bottom, Kitchen.endPadding)
                .id(day)
            }
            .background(Kitchen.background.ignoresSafeArea())
            // Lauf 20: Der Foto-Knopf unten bleibt nur auf dem leeren Start; mit Vorrat steht die Kamera oben rechts.
            .safeAreaInset(edge: .bottom, spacing: 0) {
                if items.isEmpty { scanButton }
            }
            .undoBar()
            .background {
                GeometryReader { geo in
                    Color.clear.onChange(of: geo.size, initial: true) { _, size in viewport = size }
                }
            }
            .navigationDestination(isPresented: $showsAll) {
                BoldPantryPage(recipes: timelineRecipes, onMove: move, onMark: { mark($0, used: $1) })
            }
            // Lauf 15 (P16): Hinter „Bearbeiten“ und „Hinzufügen“ deutlich abgedunkelt (iOS dimmt bei halber Höhe kaum),
            // damit sich das Blatt klar abhebt.
            .overlay {
                if editing != nil || showAdd {
                    Color.black.opacity(Kitchen.sheetDim)
                        .ignoresSafeArea()
                        .allowsHitTesting(false)
                        .transition(.opacity)
                        .accessibilityHidden(true)
                }
            }
            .animation(.easeInOut(duration: 0.25), value: editing != nil || showAdd)
            .toolbar(.hidden, for: .navigationBar)
            // Lauf 20 (Bau-Hinweis 4): Die Auswahl „verbraucht, weggeworfen, …“ ist jetzt das Menü an jeder Sache
            // (`PantryTimeline`), mit „Tag ändern“; der Dialog von unten entfällt.
            .sheet(isPresented: $showAdd) { AddPantryItemSheet() }
            // Lauf 24 (AI13): „Verbraucht“ und „Weggeworfen“ auch im Blatt, mit derselben Logik wie im Menü (`mark`).
            .sheet(item: $editing) { item in
                EditPantryItemSheet(item: item,
                                    onUsed: { mark($0, used: true) },
                                    onWasted: { mark($0, used: false) })
            }
            // Nur für das Bildschirmfoto „4-vorrat-bearbeiten“ (`-shotEdit YES`): Blatt zum Ändern öffnen, sobald Daten da sind.
            .onChange(of: items.count, initial: true) { _, count in
                guard UserDefaults.standard.bool(forKey: "shotEdit"), !didShotEdit, count > 0 else { return }
                didShotEdit = true
                editing = items.first
            }
            // Nur für das Bildschirmfoto „3d-rueckgaengig“ (`-shotUndo YES`): Zeile „Rückgängig“ mit dem Ring „gerettet“.
            .onChange(of: items.count, initial: true) { _, count in
                guard UserDefaults.standard.bool(forKey: "shotUndo"), !didShotEdit, count > 0 else { return }
                didShotEdit = true
                if let first = items.first { mark(first, used: true) }
            }
            .onChange(of: scenePhase) { _, phase in
                if phase == .active { day = TextLanguage.calendar.startOfDay(for: .now) }
            }
        }
    }

    /// Lauf 20 „Zeitleiste“: Oberzeile „Dienstag, 29. Dezember“ (15 mittel, Text 2), Titel „Was wann weg muss“ (28 fett
    /// gerundet, ohne Zahl), rechts der runde Kamera-Knopf 46 pt. Leer bleibt der Titel „Zeig uns deinen Kühlschrank“
    /// mit dem Satz darunter (Lauf 19).
    /// Lauf 23 (AF8): rechts in der Datumszeile das Profil-Symbol (dieselbe Stelle wie auf „Gerettet“, `ProfileButton`);
    /// die Kamera steht weiter rechts neben dem Titel.
    /// Lauf 24 (AI1): Kamera und Profil nebeneinander in der Datumszeile, in jedem Zustand des Starts gleich (auch leer).
    /// Vorher Profil oben, Kamera eine Zeile tiefer neben dem Titel (wirkte gestapelt), leer ohne Kamera. Der Titel hat
    /// jetzt die volle Breite.
    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            VStack(alignment: .leading, spacing: 4) {
                HStack(alignment: .center, spacing: HomeHeadline.headerGap) {
                    // Kleines iPhone mit Böden: Datum und Titel neben den Knöpfen, das spart eine ganze Zeile.
                    if isShortShelves {
                        ShortHeadline(date: dateText.font(.footnote.weight(.medium)), title: titleText)
                    } else {
                        dateText.font(.subheadline.weight(.medium))
                    }
                    Spacer(minLength: 8)
                    // Lauf 25 (AJ12): leer nur EIN Kamera-Knopf (der große „Kühlschrank fotografieren“ unten); vorher
                    // standen oben rechts und unten zwei Kameras gleichzeitig. Mit Vorrat bleibt die runde Kamera oben.
                    if HomeHeadline.showsHeaderCamera(isEmpty: items.isEmpty) { cameraButton }
                    ProfileButton(action: onOpenProfile)
                }
                if !isShortShelves {
                    titleText
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)
                        // Mit Böden rückt der Titel unter das Datum: Die Zeile darüber ist wegen der Knöpfe 44 hoch.
                        .padding(.top, showsShelves ? -12 : 0)
                }
                // Mit Böden stehen „geschätzt“ und „Beispieldaten“ in einer Zeile.
                if showsShelves { BoldFridgeHint(hasNote: SampleDataNote.isShown).padding(.top, -2) }
            }
            if items.isEmpty {
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundStyle(Kitchen.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if !showsShelves { SampleDataNote() }
        }
    }

    private var dateText: some View {
        Text(day.formatted(.appDateTime.weekday(.wide).day().month(.wide).locale(TextLanguage.dates)))
            .foregroundStyle(Kitchen.secondary)
    }

    private var titleText: some View {
        Text(title)
            .font(titleFont)
            .foregroundStyle(Kitchen.ink)
            .accessibilityAddTraits(.isHeader)
    }

    /// Lauf 20: Kamera rund 46 pt oben rechts (Fläche Tinte, Symbol weiß; dunkel umgekehrt), kein schwebender Knopf.
    private var cameraButton: some View {
        Button(action: onScan) {
            Image(systemName: HomeHeadline.cameraSymbol)
                .font(.system(size: 19, weight: .semibold))
                .foregroundStyle(Kitchen.buttonText)
                .frame(width: HomeHeadline.cameraSize, height: HomeHeadline.cameraSize)
                .background(Kitchen.buttonFill, in: Circle())
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("scan.title"))
        .accessibilityHint(T("home.cook.hint"))
    }

    /// Foto-Knopf unten auf dem leeren Start (Lauf 19), angedockt über der Menüleiste.
    private var scanButton: some View {
        VStack(spacing: 6) {
            Button(action: onScan) {
                // Lauf 14 (N7): „Daraus etwas kochen“ mit Pfanne (`HomeHeadline.cookSymbol`); leer bleibt die Kamera (Foto).
                // Lauf 20: Der Knopf steht nur noch leer da (mit Vorrat: Kamera oben rechts).
                Label(items.isEmpty ? T("scan.title") : T("home.cook"), systemImage: items.isEmpty ? "camera" : HomeHeadline.cookSymbol)
            }
            // Lauf 12 (M3): eine Stufe flacher (50 pt) und im Creme-Dock über der Leiste statt zweiter schwerer Balken.
            .buttonStyle(KitchenPrimaryButtonStyle(compact: true))
            .accessibilityHint(T("home.cook.hint"))
            // Lauf 19 (X15): kein Gratis-Zähler mehr unter dem Knopf (`HomeFree.showsOnStart`).
        }
        .padding(.horizontal, Kitchen.edge)
        // Lauf 8 (G6): Grund deckend hinter dem Knopf und hinter der Menüleiste. Lauf 17 (S3, S4): Dock mit feiner Linie
        // 16 pt über dem Knopf statt Verlauf (`KitchenButtonDock`): nichts steht halb durchsichtig darunter.
        .padding(.top, KitchenButtonDock.gap)
        // Lauf 10 (K2): an die Menüleiste angedockt (4 pt) statt als zweite schwebende Ebene 12 pt darüber.
        // Lauf 23 (AF13): 12 pt Luft (`EmptyStartLayout.buttonGap`); mit 4 pt klebten Knopf und schwebende Leiste
        // im Bild „3c-start-leer“ aneinander (Knopf 759–810, Leiste ab ≈ 815).
        .padding(.bottom, EmptyStartLayout.buttonGap)
        .background { KitchenButtonDock() }
    }

    /// „Heute: Spinat“, „Abgelaufen: Reis“ oder beides. Lauf 14 (N7): kurz in einer Zeile (`HomeHeadline`, getestet);
    /// `Pantry.homeTitle` bleibt für Mitteilungen und Tests der Bedeutung.
    private var headline: (named: String, short: String) { HomeHeadline.options(items) }
    /// Lauf 20: mit Vorrat „Was wann weg muss“ (ohne Zahl, AA2/P8); leer wie bisher (`HomeHeadline`).
    private var title: String { items.isEmpty ? headline.named : T("timeline.title") }

    /// D6: Der Titel nennt die Namen schon; der Untertitel wiederholt sie nicht (`Pantry.homeSubtitle`, getestet).
    private var subtitle: String { Pantry.homeSubtitle(items) }

    /// Dieselbe Fußzeile unter den Regalböden der neuen Gestaltung.
    private var shelfFooter: some View {
        footer
            .padding(.top, BoldFridgeMath.footerGap)
    }

    @ViewBuilder
    private var footer: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .center, spacing: 8) {
                Button { showAdd = true } label: { Label(T("pantry.add"), systemImage: "plus") }
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Kitchen.ink)
                    .buttonStyle(KitchenTextButtonStyle())
                    .layoutPriority(1)
            }
            // Lauf 19 (X15): kein Gratis-Zähler mehr in der Fußzeile (`HomeFree.showsOnStart`).
            // Lauf 7 (E4): Hinweis zu den Tagen und „Mindestens haltbar“ steht hinter dem ⓘ am Fach „Hat Zeit“
            // (`HomeInfo`), nicht mehr als Text, der unter der Menüleiste verschwand. Lauf 10 (K11): „Beispieldaten“
            // steht oben unter dem Titel.
        }
    }

    // Lauf 20: Die Zeile „Gemerkt“ (`savedRow`) ist weg: Das passende Rezept hängt als Streifen am Tag der Zeitleiste
    // (`TimelineRecipes`), nur wo es mindestens zwei Sachen dieses Tages verbraucht.

    /// Lauf 20 (Bau-Hinweis 4): Tag ändern aus dem Menü (Heute, Morgen, +2 Tage, Später).
    private func move(_ item: PantryItem, _ target: TimelineMove) {
        withAnimation(.easeInOut(duration: 0.25)) {
            item.useBy = target.useBy()
        }
        guard context.keep() else { return }
        Haptics.tap()
        Task { await PantryReminder.refresh(context: context) }
    }

    private func mark(_ item: PantryItem, used: Bool) {
        let context: ModelContext = self.context
        // Der Ring in der Zeile „Rückgängig“ zählt wie „Gerettet“: dieser Monat gegen das Monatsziel.
        let all: [PantryItem] = (try? context.fetch(FetchDescriptor<PantryItem>())) ?? []
        let before: Int = RescueGoal.monthItems(all).count
        withAnimation(.easeInOut(duration: 0.25)) {
            if used { item.usedAt = .now } else { item.discardedAt = .now }
        }
        guard context.keep() else { return }
        if used { Haptics.success() } else { Haptics.tap() }
        let rescue: RescueStep? = used
            ? RescueStep(before: before, added: 1, goal: RescueGoal.monthlyGoal(weekly: Achievements.weeklyGoal)) : nil
        let what: String = used ? T("undo.used", item.name) : T("undo.wasted", item.name)
        // Statt Nachfrage: zurück an genau denselben Tag der Zeitleiste (das Datum bleibt unberührt).
        UndoCenter.shared.propose(what, rescue: rescue) {
            withAnimation(.easeInOut(duration: 0.25)) {
                item.usedAt = nil
                item.discardedAt = nil
            }
            guard context.keep() else { return false }
            Task { await PantryReminder.refresh(context: context) }
            return true
        }
        if used { Achievements.evaluate(context: context, badges: badges) }
        Task { await PantryReminder.refresh(context: context) }
    }

    /// Lauf 17 (S11): „Schnell eintragen“ auf dem leeren Start.
    private func quickAdd(_ name: String, _ days: Int) {
        withAnimation(.easeInOut(duration: 0.25)) {
            context.insert(QuickAdd.item(name: name, days: days))
        }
        guard context.keep() else { return }
        Haptics.success()
        Task { await PantryReminder.refresh(context: context) }
    }
}

/// Lauf 19 (X6): Zutaten eines Rezepts in der Reihenfolge „gerettet zuerst“: was bald weg muss (wie `Pantry.rescueCount`),
/// danach der Rest in der Reihenfolge des Rezepts. So nennen Karte, Ergebnis und Rezeptseite zuerst genau die Zutaten,
/// die „Rettet 3“ zählt (vorher „Reis vom Vortag, Spinat, Eier +1“: Feta zählte, stand aber versteckt). Getestet.
enum RescueOrder {
    static func uses(_ uses: [String], urgent: [String], language: String) -> [String] {
        let saved: [String] = uses.filter { use in urgent.contains { Pantry.usesItem(use, $0, language: language) } }
        return saved + uses.filter { !saved.contains($0) }
    }
}

/// Lauf 19 (X19): eine Rezeptkarte für Ergebnis-Seite und Rezeptliste. Vorher zwei Fassungen: Das Ergebnis zeigte
/// „15 Min. · Einfach · ca. 340–520 kcal“, eigene Zeile „Verwendet: …“ und einen Pfeil, die Liste „15 Min. · verbraucht …“
/// mit anderem Bild. Jetzt überall: Gericht 96 pt, Titel New York 17 (bis zwei Zeilen), „15 Min. · verbraucht …“ mit den
/// geretteten Zutaten zuerst (`RescueOrder`), Kapseln, Hinweise. Weggelassen: Schwierigkeit, kcal (stehen auf der
/// Rezeptseite), „Verwendet:“-Zeile, Pfeil/Lesezeichen.
struct RecipeCardLayout: View {
    let title: String
    var photo: Data? = nil
    let meta: String
    let pills: [(String, KitchenPill.Kind)]
    /// Hinweise als eigene Zeilen (Allergie, Ernährung, abgewählte Zutat): Text und Symbol.
    var notices: [(text: String, symbol: String)] = []
    /// Gekocht: Bild gedämpft mit Häkchen (Lauf 8, G11), Text voll lesbar.
    var cooked: Bool = false

    /// Bild 96 pt, Innenrand 12 pt seitlich und 24 pt oben/unten: Die Karte ist mindestens 144 pt hoch, so hoch wie die
    /// in Lauf 18 nachgemessene Ergebnis-Karte (`ResultLayout.measuredCardHeight`, mit der alten „Verwendet:“-Zeile).
    /// So bleibt die Ruhelage der Ergebnis-Seite gleich: zweite Karte ganz über dem Dock, „Es fehlt noch etwas“ darunter.
    /// Auf dem kleinsten iPhone (375 pt) bleiben 375 − 40 − 24 − 96 − 14 = 201 pt für den Text.
    static let thumbnailSize: CGFloat = 96
    static let thumbnailRadius: CGFloat = 16
    static let horizontalPadding: CGFloat = 12
    static let verticalPadding: CGFloat = 24
    static var minHeight: CGFloat { thumbnailSize + 2 * verticalPadding }
    static let titleLines: Int = 2
    static let metaLines: Int = 2
    static let warningSymbol: String = "exclamationmark.triangle.fill"

    /// „15 Min. · verbraucht Reis vom Vortag, Spinat, Feta +1“ (höchstens drei Namen).
    /// Lauf 25 (AJ4): bis zu vier Namen ausgeschrieben („Reis (gekocht), Spinat, Feta und Eier“, passt in die zwei Zeilen
    /// der Karte); erst ab fünf der Rest als „+1 weitere“ (`names.more`, vorher kryptisch „+1“).
    static let metaNames: Int = 4

    static func meta(minutes: Int, uses: [String]) -> String {
        T("recipe.meta.uses", minutes, NameList.joined(uses, limit: metaNames))
    }

    /// Lauf 22 (AD10): „Rettet 3“ ohne Symbol. Bei 11 pt las sich das Teller-Zeichen wie „11“ oder eine Münze; der Text
    /// sagt es allein (grüne Kapsel = gerettet).
    static func pillSymbol(_ kind: KitchenPill.Kind) -> String? {
        switch kind {
        case .saved: return nil
        case .missing: return nil
        case .neutral: return "checkmark"
        }
    }

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            DishThumbnail(title: title, photo: photo, size: Self.thumbnailSize)
                .opacity(cooked ? SavedRecipeSections.cookedOpacity : 1)
                .overlay(alignment: .bottomTrailing) {
                    if cooked {
                        Image(systemName: "checkmark")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(Kitchen.buttonText)
                            .frame(width: 24, height: 24)
                            .background(Kitchen.buttonFill, in: Circle())
                            .overlay { Circle().strokeBorder(Kitchen.surface, lineWidth: 2) }
                            .offset(x: 4, y: 4)
                            .accessibilityHidden(true)
                    }
                }
            VStack(alignment: .leading, spacing: 6) {
                Text(title)
                    .font(Kitchen.titleCard)
                    .foregroundStyle(Kitchen.ink)
                    .multilineTextAlignment(.leading)
                    .lineLimit(Self.titleLines)
                    .fixedSize(horizontal: false, vertical: true)
                Text(meta)
                    .font(.footnote)
                    .foregroundStyle(Kitchen.secondary)
                    .lineLimit(Self.metaLines)
                    .fixedSize(horizontal: false, vertical: true)
                if !pills.isEmpty {
                    FlowLayout(spacing: 6) {
                        ForEach(Array(pills.enumerated()), id: \.offset) { _, pill in
                            KitchenPill(text: pill.0, systemImage: Self.pillSymbol(pill.1), kind: pill.1)
                        }
                    }
                    .padding(.top, 2)
                }
                ForEach(Array(notices.enumerated()), id: \.offset) { _, notice in
                    KitchenNotice(text: notice.text, systemImage: notice.symbol)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, Self.horizontalPadding)
        .padding(.vertical, Self.verticalPadding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .kitchenCard()
        .contentShape(RoundedRectangle(cornerRadius: Kitchen.cardRadius, style: .continuous))
        .accessibilityElement(children: .combine)
    }
}

/// Lauf 23 (AF11): Welche fehlenden Zutaten schon auf der Einkaufsliste stehen; derselbe Vergleich wie auf der
/// Rezeptseite (`Pantry.normalized`). Getestet.
enum ShoppingMatch {
    static func listed(_ missing: [String], onList: [String]) -> [String] {
        let keys: Set<String> = Set(onList.map { Pantry.normalized($0) })
        return missing.filter { keys.contains(Pantry.normalized($0)) }
    }
}

struct RecipeCard: View {
    let recipe: SavedRecipe
    var rescues: Int = 0
    /// Passt nicht mehr zu Ernährung oder Allergien (neu geprüft, `RecipeSafety.warnings`).
    var warning: String? = nil
    /// Lauf 7 (E12): Wie viel ein gekochtes Rezept gerettet hat (seine Zutaten aus dem Vorrat), sonst 0.
    var rescued: Int = 0
    /// Lauf 19 (X6): bald Fälliges aus dem Kühlschrank, damit die geretteten Zutaten zuerst genannt werden.
    var urgent: [String] = []
    /// Lauf 23 (AF11): Namen, die schon (nicht abgehakt) auf der Einkaufsliste stehen.
    var onList: [String] = []

    /// Lauf 19 (X19): Maße aus der gemeinsamen Karte (`RecipeCardLayout`, 96 pt), vorher 84 pt.
    static let thumbnailSize: CGFloat = RecipeCardLayout.thumbnailSize
    static let thumbnailRadius: CGFloat = RecipeCardLayout.thumbnailRadius
    /// Lauf 11 (K14-Rest): höchstens zwei Zeilen Titel. Lauf 12 (M4): Die Zeile „15 Min. · verbraucht …“ darf zwei Zeilen
    /// haben (vorher eine mit „…“: „verbraucht Zucchini, Eier un…“); der Titel reserviert keinen Platz mehr für eine
    /// zweite Zeile (das gab 30 pt Lücke bei einzeiligen Titeln). Die Karte ist so hoch wie ihr Inhalt.
    static let titleLines: Int = RecipeCardLayout.titleLines
    static let metaLines: Int = RecipeCardLayout.metaLines
    static let reservesTitleSpace: Bool = false

    /// Kapseln einer Karte: gekocht (neutral), rettet (grün), fehlt (blau) oder alles da (neutral). Getestet.
    static func pills(cooked: Bool, rescues: Int, missing: [String]) -> [(String, KitchenPill.Kind)] {
        pills(cooked: cooked, rescues: rescues, missing: missing, rescued: 0)
    }

    /// Lauf 7 (E12): Auf jeder Karte die grüne Kapsel: offen „Rettet 3“, gekocht „3 gerettet“.
    static func pills(cooked: Bool, rescues: Int, missing: [String], rescued: Int) -> [(String, KitchenPill.Kind)] {
        pills(cooked: cooked, rescues: rescues, missing: missing, rescued: rescued, total: max(missing.count, 1))
    }

    /// Lauf 16 (F7): `missing` ist hier schon ohne Grundvorrat (`RecipeNeeds.count(...).toBuy`, wie auf der Rezeptseite);
    /// `total` = Zutaten des Rezepts. Ohne Zutaten (`total == 0`) kein „Alles da“.
    static func pills(cooked: Bool, rescues: Int, missing: [String], rescued: Int, total: Int) -> [(String, KitchenPill.Kind)] {
        pills(cooked: cooked, rescues: rescues, missing: missing, rescued: rescued, total: total, onList: [])
    }

    /// Lauf 23 (AF11): Was schon auf der Einkaufsliste steht, heißt nicht mehr „Fehlt“: blau „Fehlt: Basilikum“ nur für
    /// den Rest, dazu neutral „Auf der Liste: Nudeln“ (mit Haken). Steht alles auf der Liste, bleibt nur die neutrale Kapsel.
    static func pills(cooked: Bool, rescues: Int, missing: [String], rescued: Int, total: Int,
                      onList: [String]) -> [(String, KitchenPill.Kind)] {
        var out: [(String, KitchenPill.Kind)] = []
        if cooked {
            out.append((T("recipe.cooked"), .neutral))
            if rescued > 0 { out.append((T("recipe.rescuedDone", rescued), .saved)) }
            return out
        }
        if rescues > 0 { out.append((T("recipe.rescuesShort", rescues), .saved)) }
        if missing.isEmpty {
            if total > 0 { out.append((T("recipe.allThere"), .neutral)) }
        } else {
            out.append(missingPill(missing, onList: onList))
        }
        return out
    }

    /// Lauf 25 (AJ3): EINE Kapsel zum Fehlenden, die nie der Einkaufsliste widerspricht. Lauf 24 zeigte bei der
    /// Gemüse-Pasta nur „Fehlt: Basilikum“, die Liste führte aber auch Nudeln „für Gemüse-Pasta“ (die Karte verschwieg
    /// eine fehlende Zutat). Regel: Steht alles Fehlende auf der Liste → neutral „Auf der Liste: Nudeln“. Sonst fehlt
    /// genau eine Zutat → blau „Fehlt: Basilikum“; fehlen mehrere → blau „2 fehlen“ (die Zahl zählt alles Fehlende, auch
    /// das schon Notierte: gekauft ist es noch nicht). Weiter höchstens eine Kapsel, damit sie in einer Zeile bleiben.
    static func missingPill(_ missing: [String], onList: [String]) -> (String, KitchenPill.Kind) {
        let listed: [String] = ShoppingMatch.listed(missing, onList: onList)
        if !missing.isEmpty && listed.count == missing.count {
            return (T("recipe.onListChip", NameList.joined(listed, limit: 2)), .neutral)
        }
        if missing.count == 1, let only = missing.first {
            return (T("recipe.missingChip", only), .missing)
        }
        return (T("recipe.missingCount", missing.count), .missing)
    }

    /// Lauf 19 (X19): dieselbe Karte wie auf der Ergebnis-Seite (`RecipeCardLayout`).
    var body: some View {
        let cooked: Bool = recipe.cookedAt != nil
        let uses: [String] = RescueOrder.uses(recipe.idea?.uses ?? [], urgent: urgent, language: recipe.recipeLanguage)
        let notices: [(text: String, symbol: String)] = warning.map { [(text: $0, symbol: RecipeCardLayout.warningSymbol)] } ?? []
        return RecipeCardLayout(
            title: recipe.title,
            photo: recipe.photo,
            meta: recipe.idea.map { RecipeCardLayout.meta(minutes: $0.minutes, uses: uses) } ?? "",
            pills: Self.pills(cooked: cooked, rescues: rescues, missing: needs?.toBuy ?? [], rescued: rescued,
                              total: needs?.total ?? 0, onList: onList),
            notices: notices,
            cooked: cooked
        )
    }

    /// Lauf 16 (F7): dieselbe Rechnung wie die Rezeptseite (Grundvorrat abgezogen, Sprache des Rezepts).
    private var needs: RecipeNeeds.Count? {
        recipe.idea.map { RecipeNeeds.count($0, staples: Staples.load(), language: recipe.recipeLanguage) }
    }
}
