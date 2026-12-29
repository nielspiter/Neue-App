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
    /// Höchstens so viele Namen in der kurzen Überschrift.
    static let nameLimit: Int = 2

    /// „Reis, Spinat“, „Reis, Spinat +1“.
    static func names(_ names: [String]) -> String {
        let shown: String = names.prefix(nameLimit).joined(separator: ", ")
        return names.count > nameLimit ? shown + " +\(names.count - nameLimit)" : shown
    }

    /// Erst die Fassung mit Namen, dann die mit der Zahl (gleiche Bedeutung, kürzer).
    static func options(_ open: [PantryItem], now: Date = .now, calendar: Calendar = .current) -> (named: String, short: String) {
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

/// Lauf 18 (V1): Ränder des Starts nachgemessen statt geschätzt. Bild „3-start“ aus Lauf 17 (414 × 900 px für
/// 414 × 896 pt, also ≈ 1 px je pt): Dock-Linie bei y = 743 (Knopf ab 759, Linie 16 pt darüber), Unterkante der Kapsel
/// „Hat Zeit“ 693, Karte „Gemerkt“ ab 712 (84 pt hoch, endete bei ≈ 796: halb unter dem Dock). Der Knopf steht per
/// `safeAreaInset`, der Inhalt endet beim Scrollen von selbst darüber; in Ruhelage muss das letzte sichtbare Element
/// vollständig über der Linie enden und das nächste ganz darunter beginnen. Gespart: Untertitel eine statt zwei Zeilen
/// (22 pt, `home.sub.cook` kurz, getestet), Abstände 18 → 14 (Kopf → Kühlschrank 4 pt, zwei Fächer-Lücken 8 pt), Karte
/// „Gemerkt“ als Zeile 56 statt 84 pt. Ergebnis: Kapsel 659, Zeile 673–729 (14 pt über der Linie), „Etwas hinzufügen“
/// ab 753 (ganz unter dem Dock). Getestet (`testLauf18DesignStartEndsWithWholeElement`).
enum HomeLayout {
    static let spacing: CGFloat = 14
    /// Abstand der Fächer im Kühlschrank (`FridgeView.shelfSpacing`).
    static let shelfSpacing: CGFloat = 14
    static let savedThumbnail: CGFloat = 40
    static let savedRowPadding: CGFloat = 8
    static var savedRowHeight: CGFloat { savedThumbnail + 2 * savedRowPadding }
    static let footerGap: CGFloat = 10
    /// Messwerte aus dem Bild von Lauf 17 (pt).
    static let measuredDockLine: CGFloat = 743
    static let measuredLaterBottom: CGFloat = 693
    static let measuredSpacing: CGFloat = 18
    static let subtitleLineSaved: CGFloat = 22
    /// Unterkante „Hat Zeit“ nach Lauf 18.
    static var laterBottom: CGFloat {
        measuredLaterBottom - subtitleLineSaved - (measuredSpacing - spacing) - 2 * (measuredSpacing - shelfSpacing)
    }
    static var savedRowBottom: CGFloat { laterBottom + spacing + savedRowHeight }
    static var footerTop: CGFloat { savedRowBottom + spacing + footerGap }

    /// Leerer Start („3c-start-leer“, Lauf 17): Dock-Linie 721 (Knopf ab 737), letzte Reihe „Schnell eintragen“ endet
    /// bei 703. Lauf 18: Abstände −4 −4, Vorschau-Kacheln höchstens +17 („Reis vom Vortag“ zwei Zeilen; die Eier-Kachel
    /// wird mit einzeiligen Tagen 10 pt flacher, hier nicht abgezogen), Untertitel „Schnell eintragen“ eine Zeile −18.
    /// „Etwas hinzufügen“ steht mit `emptyFooterGap` ganz unter dem Dock.
    /// Lauf 19 (X15): 16 statt 44 pt. Der Gratis-Zähler unter dem Foto-Knopf ist weg (22 pt, gemessen in „3c-start-leer“
    /// von Lauf 18: Knopf 737–788, Zähler 795–807; im gefüllten Start beginnt der Knopf bei 759), die Dock-Linie rückt von
    /// 721 auf 743. „Etwas hinzufügen“ steht jetzt ganz über der Linie statt darunter (`emptyFooterBottomMax`).
    static let emptyFooterGap: CGFloat = 16
    static let measuredEmptyDockLine: CGFloat = 721
    /// Lauf 19 (X15): Messwerte aus „3c-start-leer“ von Lauf 18 (414 × 900 px ≈ pt): letzte Reihe „Schnell eintragen“
    /// endet bei 677, Zählerzeile 22 pt; „Etwas hinzufügen“ ist eine Zeile (≈ 20 pt).
    static let measuredL18EmptyQuickBottom: CGFloat = 677
    static let freeLineSaved: CGFloat = 22
    static let footerLine: CGFloat = 20
    static var emptyDockLine: CGFloat { measuredEmptyDockLine + freeLineSaved }
    /// Ungünstigster Fall: Vorschau so hoch wie in Lauf 18 (einzeilige Namen sparen eher noch etwas).
    static var emptyFooterBottomMax: CGFloat { measuredL18EmptyQuickBottom + spacing + emptyFooterGap + footerLine }
    static let measuredEmptyQuickBottom: CGFloat = 703
    static let previewGrowthMax: CGFloat = 17
    static let quickSubLineSaved: CGFloat = 18
    /// Unterkante „Schnell eintragen“ im ungünstigsten Fall (größtes Wachstum) und im günstigsten (kein Wachstum, Eier flacher).
    static var emptyQuickBottomMax: CGFloat {
        measuredEmptyQuickBottom - 2 * (measuredSpacing - spacing) + previewGrowthMax - quickSubLineSaved
    }
    static var emptyQuickBottomMin: CGFloat {
        measuredEmptyQuickBottom - 2 * (measuredSpacing - spacing) - 10 - quickSubLineSaved
    }
    static var emptyFooterTopMin: CGFloat { emptyQuickBottomMin + spacing + emptyFooterGap }
}

/// Lauf 15 (P11): Leerer Start mit eigener Vorschau statt derselben Zeichnung und Karte wie auf der Plan-Seite: zwei
/// Fächer im Kleinen („Heute“ mit zwei roten Karten, „Hat Zeit“ mit zwei Kapseln), oben rechts klar „Beispiel“, darunter
/// „Mach ein Foto, wir sortieren ein.“. Zeigt, was nach dem Foto passiert, ohne etwas zu behaupten.
/// Lauf 17 (S5, S11): Eier mit denselben Tagen wie auf allen anderen Beispiel-Bildern (aus `DemoData`, vorher fest 12
/// neben 13); Heute-Kacheln „geschätzt“ wie im Kühlschrank; der Satz „Mach ein Foto, wir sortieren ein.“ ist weg (er
/// wiederholte Überschrift und Plan-Seite).
/// Lauf 18 (V5): Namen wie im Beispiel-Kühlschrank („Reis vom Vortag“, nicht „Reis“) und in derselben Reihenfolge wie
/// dort (Reis vom Vortag, Spinat); die Tage („noch ca. 13 Tage“) in einer Zeile, eher etwas kleiner als umbrochen;
/// Kacheln einer Reihe gleich hoch. Getestet gegen `DemoData` (`testLauf18DesignOneSourceForAllScenes`).
struct EmptyStartPreview: View {
    static let todaySamples: [FoodArt] = [.rice, .greens]
    static let laterSamples: [FoodArt] = [.yogurt, .egg]
    /// Joghurt 6 Tage; Eier wie im Beispiel-Vorrat (`DemoData`, 13).
    static let laterDays: [Int] = [6, DemoData.analysis().flatMap { DemoData.daysLeft("Eier", in: $0) } ?? 13]
    /// Lauf 16 (F6): Name je Kachel bis zwei Zeilen (vorher eine, abgeschnitten).
    /// Lauf 19 (X14): zwei Zeilen nur noch, wenn die Kacheln untereinander stehen (`oneColumn`); nebeneinander eine Zeile,
    /// eher etwas kleiner („Reis vom / Vortag“ brach um, die Kachel wirkte wie ein echter Vorrat).
    static let textLines: Int = 2
    static let rowTextLines: Int = 1
    static let nameMinScale: CGFloat = 0.7
    /// Lauf 18 (V5): Hinweis („geschätzt“, „noch ca. 13 Tage“) in einer Zeile; vorher brach „noch ca. 13 / Tage“ um.
    static let noteLines: Int = 1
    static let noteMinScale: CGFloat = 0.75
    /// Lauf 19 (X14): gestrichelter Rand statt weißer Karte mit Schatten: klar ein Beispiel, kein echter Vorrat.
    static let dash: [CGFloat] = [6, 5]

    /// Lauf 16 (F6): Bei sehr großer Schrift eine Kachel je Reihe statt zwei nebeneinander. Lauf 19 (X14): schon ab der
    /// ersten Stufe über der Standardgröße, weil die Namen nebeneinander nur eine Zeile haben.
    static func oneColumn(_ size: DynamicTypeSize) -> Bool { size > .large }

    static func nameLines(_ size: DynamicTypeSize) -> Int { oneColumn(size) ? textLines : rowTextLines }

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private var row: AnyLayout {
        Self.oneColumn(dynamicTypeSize) ? AnyLayout(VStackLayout(spacing: 8)) : AnyLayout(HStackLayout(spacing: 8))
    }

    /// Namen der Beispiele in der Sprache des iPhones, in der Reihenfolge heute, heute, später, später.
    static var names: [String] {
        T("home.preview.items").split(separator: "|").map { String($0) }
    }

    static func name(_ index: Int) -> String {
        let all: [String] = names
        return index < all.count ? all[index] : ""
    }

    var body: some View {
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
            shelfTitle(T("fridge.shelf.today"), isToday: true)
            // Lauf 18 (V6): wie die Heute-Karte im Kühlschrank „bis heute · geschätzt“ (nicht „geschätzt“ allein).
            row {
                ForEach(0..<Self.todaySamples.count, id: \.self) { index in
                    tile(Self.todaySamples[index], name: Self.name(index), note: T("fridge.today.estimatedDay"), isToday: true)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            shelfTitle(T("fridge.shelf.later"), isToday: false)
                .padding(.top, 2)
            row {
                ForEach(0..<Self.laterSamples.count, id: \.self) { index in
                    tile(Self.laterSamples[index], name: Self.name(index + Self.todaySamples.count),
                         note: T("days.n", Self.laterDays[index]), isToday: false)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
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

    private func shelfTitle(_ title: String, isToday: Bool) -> some View {
        HStack(spacing: 6) {
            if isToday {
                Circle().fill(Kitchen.today).frame(width: 7, height: 7)
            }
            Text(title)
                .font(.footnote.weight(.semibold))
                .foregroundStyle(isToday ? Kitchen.today : Kitchen.secondary)
        }
    }

    private func tile(_ art: FoodArt, name: String, note: String, isToday: Bool) -> some View {
        HStack(spacing: 8) {
            Image(art.warmAssetName)
                .resizable()
                .scaledToFit()
                .frame(width: 30, height: 30)
                .frame(width: 40, height: 40)
                .background(isToday ? Kitchen.todayGround : Kitchen.pictureGround,
                            in: RoundedRectangle(cornerRadius: isToday ? 12 : 20, style: .continuous))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 1) {
                // Lauf 16 (F6): bis zwei Zeilen statt „À finir aujou…“ (fr, pl, nl bei großer Schrift).
                // Lauf 19 (X14): nebeneinander eine Zeile (eher kleiner), untereinander bis zwei.
                Text(name)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Kitchen.ink)
                    .lineLimit(Self.nameLines(dynamicTypeSize))
                    .minimumScaleFactor(Self.nameMinScale)
                    .fixedSize(horizontal: false, vertical: true)
                // Lauf 17 (S9): wie im Kühlschrank grau („geschätzt“, „noch ca. 6 Tage“); Rot trägt die Marke „● Heute“.
                // Lauf 18 (V5): eine Zeile („noch ca. 13 Tage“), eher kleiner als umbrochen.
                Text(note)
                    .font(.caption)
                    .foregroundStyle(Kitchen.secondary)
                    .lineLimit(Self.noteLines)
                    .minimumScaleFactor(Self.noteMinScale)
            }
            Spacer(minLength: 0)
        }
        .padding(6)
        // Lauf 18 (V5): Kacheln einer Reihe gleich hoch (die Reihe misst sich an der höchsten, `fixedSize` oben).
        // Lauf 19 (X14): Kacheln weiß auf dem Creme-Grund (die gestrichelte Hülle hat keine eigene Fläche mehr).
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .background(Kitchen.surface, in: RoundedRectangle(cornerRadius: isToday ? 14 : 26, style: .continuous))
    }
}

/// Lauf 17 (S11): Schnell eintragen auf dem leeren Start. Vorher lag unter der Vorschau eine große leere Fläche; jetzt
/// sechs häufige Dinge zum Antippen: Ein Tipp legt es mit geschätzter Haltbarkeit in den Kühlschrank (danach änderbar).
/// Namen in 8 Sprachen (`home.quick.items`), Tage hier in derselben Reihenfolge. Getestet.
enum QuickAdd {
    /// Milch, Käse, Brot, Tomaten, Äpfel, Zwiebeln.
    static let days: [Int] = [5, 10, 4, 5, 14, 21]

    static var names: [String] {
        T("home.quick.items").split(separator: "|").map { String($0) }
    }

    static func entries() -> [(name: String, days: Int)] {
        zip(names, days).map { (name: $0.0, days: $0.1) }
    }

    /// Neues Ding im Vorrat: Gruppe geraten, Haltbarkeit ab heute.
    static func item(name: String, days: Int, now: Date = .now, calendar: Calendar = .current) -> PantryItem {
        let useBy: Date = calendar.date(byAdding: .day, value: days, to: now) ?? now
        return PantryItem(name: name, amount: "", category: Pantry.guessCategory(name), useBy: useBy, estValue: 0, addedAt: now)
    }
}

struct EmptyQuickAdd: View {
    let onAdd: (String, Int) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            VStack(alignment: .leading, spacing: 2) {
                Text(T("home.quick.title"))
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Kitchen.ink)
                    .accessibilityAddTraits(.isHeader)
                Text(T("home.quick.sub"))
                    .font(.footnote)
                    .foregroundStyle(Kitchen.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            FlowLayout(spacing: 8) {
                ForEach(Array(QuickAdd.entries().enumerated()), id: \.offset) { _, entry in
                    Button {
                        onAdd(entry.name, entry.days)
                    } label: {
                        HStack(spacing: 6) {
                            FoodPicture(name: entry.name, size: 22)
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

/// Start und Vorrat in einem, Lauf 5 „Küchentisch“: Datum als Oberzeile, rechts der grüne Hinweis „23 gerettet“ mit
/// Glas und das Profil (D28: in der Titelzeile statt schwebend), Titel in New York („Heute: Spinat und Reis“), darunter
/// der Kühlschrank in drei Fächern und der Knopf „Daraus etwas kochen“ schwebend über der Menüleiste.
struct HomeView: View {
    @Environment(\.theme) private var theme
    @Environment(CoreServices.self) private var core
    @Environment(\.modelContext) private var context
    /// Lauf 16 (F3): Abgehaktes zählt fürs Abzeichen „25 Lebensmittel gerettet“, also gleich neu prüfen.
    @Environment(BadgeStore.self) private var badges
    @Query(filter: #Predicate<PantryItem> { $0.usedAt == nil && $0.discardedAt == nil }, sort: \PantryItem.useBy)
    private var items: [PantryItem]
    /// Alles im Vorrat, auch Verbrauchtes: für „23 gerettet“ in diesem Monat (wie auf „Gerettet“).
    @Query private var allPantry: [PantryItem]
    @Query(sort: \SavedRecipe.savedAt, order: .reverse) private var recipes: [SavedRecipe]
    let onScan: () -> Void
    var onOpenProfile: () -> Void = {}
    var onOpenProgress: () -> Void = {}

    @State private var selected: PantryItem?
    @State private var editing: PantryItem?
    @State private var showAdd = false
    @State private var didShotEdit = false
    /// Nach Mitternacht neu zeichnen: „heute“ und die Böden hängen vom Datum ab.
    @State private var day = Calendar.current.startOfDay(for: .now)
    @Environment(\.scenePhase) private var scenePhase

    private var soonNames: [String] { Pantry.urgentNames(items) }
    /// Gemerktes, noch nicht gekochtes Rezept, das am meisten bald Fälliges nutzt und noch zu den Angaben passt.
    private var openRecipe: SavedRecipe? {
        let profile = RecipeSafety.profile()
        return HomeRecommendation.pick(recipes, urgent: soonNames, diet: profile.diet, allergies: profile.allergies)
    }

    private var savedThisMonth: Int { RescueGoal.monthItems(allPantry).count }

    var body: some View {
        NavigationStack {
            ScrollView {
                // Lauf 10 (K2): 18 statt 22 pt zwischen den Fächern, damit mehr vom Kühlschrank über dem Knopf steht.
                // Lauf 18 (V1): 14 pt (`HomeLayout.spacing`), nachgerechnet im Bild: siehe `HomeLayout`.
                VStack(alignment: .leading, spacing: HomeLayout.spacing) {
                    header
                    if items.isEmpty {
                        // Lauf 15 (P11): eigenständiger leerer Start. Vorher dieselbe Kühlschrank-Zeichnung und dieselbe
                        // Karte „So geht es weiter“ wie direkt davor auf der Plan-Seite. Jetzt eine kleine Vorschau, wie die
                        // Fächer nach dem Foto aussehen (deutlich als „Beispiel“ gekennzeichnet), darunter „Etwas hinzufügen“.
                        EmptyStartPreview()
                        // Lauf 17 (S11): die Fläche darunter für „Schnell eintragen“ statt Leere.
                        EmptyQuickAdd(onAdd: quickAdd)
                        // Lauf 18 (V1): „Etwas hinzufügen“ in Ruhelage ganz unter dem Dock (nicht halb an der Linie).
                        footer.padding(.top, HomeLayout.emptyFooterGap)
                    } else {
                        FridgeView(items: items,
                                   onSelect: { selected = $0 },
                                   onUsed: { mark($0, used: true) },
                                   onWasted: { mark($0, used: false) },
                                   onExtend: extend,
                                   info: HomeInfo.text)
                    }
                    if let openRecipe {
                        NavigationLink { RecipeDetailView(saved: openRecipe) } label: { savedRow(openRecipe) }
                            .buttonStyle(.plain)
                    }
                    // Lauf 18 (V1): „Etwas hinzufügen“ mit Luft darüber, damit es in Ruhelage ganz unter dem Dock liegt
                    // (nicht halb an der Linie); die Karte „Gemerkt“ endet darüber vollständig.
                    if !items.isEmpty { footer.padding(.top, HomeLayout.footerGap) }
                }
                .padding(.horizontal, Kitchen.edge)
                .padding(.top, 8)
                // Lauf 7 (E4): Inhalt endet mit Abstand über der schwebenden Haupttaste. Lauf 12 (M3): Die Leiste rückt
                // das Scroll-Ende über die safeArea von iOS hoch, der Knopf mit Verlauf über `safeAreaInset` (unten am
                // ScrollView); hier nur noch die Luft dazu. Die 80 pt aus Lauf 11 zählten Leiste und Knopf doppelt und
                // wirkten ohnehin nur ganz unten, nicht im ungescrollten Bild.
                .padding(.bottom, Kitchen.endPadding)
                .id(day)
            }
            .background(Kitchen.background.ignoresSafeArea())
            .safeAreaInset(edge: .bottom, spacing: 0) { scanButton }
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
            .confirmationDialog(selected?.name ?? "", isPresented: Binding(get: { selected != nil }, set: { if !$0 { selected = nil } }),
                                titleVisibility: .visible, presenting: selected) { item in
                Button(T("pantry.used")) { mark(item, used: true) }
                Button(T("pantry.extend")) { extend(item) }
                Button(T("pantry.edit")) { editing = item }
                Button(T("pantry.wasted"), role: .destructive) { mark(item, used: false) }
                Button(T("common.cancel"), role: .cancel) {}
            } message: { item in
                Text(T("fridge.item.message", item.amount.isEmpty ? item.name : "\(item.name) · \(item.amount)"))
            }
            .sheet(isPresented: $showAdd) { AddPantryItemSheet() }
            .sheet(item: $editing) { item in EditPantryItemSheet(item: item) }
            // Nur für das Bildschirmfoto „4-vorrat-bearbeiten“ (`-shotEdit YES`): Blatt zum Ändern öffnen, sobald Daten da sind.
            .onChange(of: items.count, initial: true) { _, count in
                guard UserDefaults.standard.bool(forKey: "shotEdit"), !didShotEdit, count > 0 else { return }
                didShotEdit = true
                editing = items.first
            }
            .onChange(of: scenePhase) { _, phase in
                if phase == .active { day = Calendar.current.startOfDay(for: .now) }
            }
        }
    }

    /// Oberzeile Datum, rechts „23 gerettet“ (grün, kleines Glas) und Profil; Titel New York; ein Satz darunter.
    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            KitchenHeader(overline: day.formatted(.dateTime.weekday(.wide).day().month(.wide)), title: title) {
                HStack(spacing: 8) {
                    if savedThisMonth > 0 {
                        Button(action: onOpenProgress) {
                            HStack(spacing: 5) {
                                // Lauf 15 (P8): Blatt wie im Reiter „Gerettet“ und auf „Rettet 3“ (das Glas las sich wie
                                // Akku oder Flasche); so ist die Kapsel erkennbar der Weg zu „Gerettet“.
                                Image(systemName: HomeHeadline.savedSymbol)
                                    .font(.caption2.weight(.bold))
                                    .accessibilityHidden(true)
                                Text(T("home.saved.chip", savedThisMonth))
                                    .font(.footnote.weight(.semibold))
                                    .lineLimit(1)
                            }
                            .foregroundStyle(Kitchen.savedText)
                            .padding(.horizontal, 10)
                            .frame(minHeight: 26)
                            .background(Kitchen.savedFill, in: Capsule())
                        }
                        .buttonStyle(.plain)
                    }
                    Button(action: onOpenProfile) {
                        Image(systemName: "person.crop.circle")
                            .font(.system(size: 22, weight: .regular))
                            .foregroundStyle(Kitchen.ink)
                            .frame(width: 44, height: 44)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(T("tab.profile"))
                }
                .padding(.vertical, -10)
            }
            .oneLine(short: headline.short)
            Text(subtitle)
                .font(.subheadline)
                .foregroundStyle(Kitchen.secondary)
                .fixedSize(horizontal: false, vertical: true)
            SampleDataNote()
        }
    }

    /// Hauptknopf 56 pt, 20 pt Rand, schwebt über der Menüleiste; der Inhalt läuft weich darunter aus.
    private var scanButton: some View {
        VStack(spacing: 6) {
            Button(action: onScan) {
                // Lauf 14 (N7): „Daraus etwas kochen“ mit Pfanne (`HomeHeadline.cookSymbol`); leer bleibt die Kamera (Foto).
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
        .padding(.bottom, Kitchen.dockGap)
        .background { KitchenButtonDock() }
    }

    /// „Heute: Spinat“, „Abgelaufen: Reis“ oder beides. Lauf 14 (N7): kurz in einer Zeile (`HomeHeadline`, getestet);
    /// `Pantry.homeTitle` bleibt für Mitteilungen und Tests der Bedeutung.
    private var headline: (named: String, short: String) { HomeHeadline.options(items) }
    private var title: String { headline.named }

    /// D6: Der Titel nennt die Namen schon; der Untertitel wiederholt sie nicht (`Pantry.homeSubtitle`, getestet).
    private var subtitle: String { Pantry.homeSubtitle(items) }

    @ViewBuilder
    private var footer: some View {
        VStack(alignment: .leading, spacing: 14) {
            Button { showAdd = true } label: { Label(T("pantry.add"), systemImage: "plus") }
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Kitchen.ink)
            // Lauf 19 (X15): kein Gratis-Zähler mehr in der Fußzeile (`HomeFree.showsOnStart`).
            // Lauf 7 (E4): Hinweis zu den Tagen und „Mindestens haltbar“ steht hinter dem ⓘ am Fach „Hat Zeit“
            // (`HomeInfo`), nicht mehr als Text, der unter der Menüleiste verschwand. Lauf 10 (K11): „Beispieldaten“
            // steht oben unter dem Titel.
        }
    }

    /// Lauf 18 (V1): kompakte Zeile (Bild 40, Oberzeile „GEMERKT“, Titel einzeilig, Minuten rechts) statt der 84 pt hohen
    /// Karte, die in Ruhelage halb unter dem Dock stand. Höhe `HomeLayout.savedRowHeight`; die Zutaten stehen auf der
    /// Rezeptseite.
    private func savedRow(_ recipe: SavedRecipe) -> some View {
        HStack(alignment: .center, spacing: 12) {
            DishThumbnail(title: recipe.title, photo: recipe.photo, size: HomeLayout.savedThumbnail)
            VStack(alignment: .leading, spacing: 1) {
                Text(T("home.saved").uppercased())
                    .font(.caption2.weight(.semibold)).tracking(0.9).foregroundStyle(Kitchen.secondary)
                Text(recipe.title).font(.headline).foregroundStyle(Kitchen.ink).lineLimit(1).minimumScaleFactor(0.85)
                let profile = RecipeSafety.profile()
                if let note = HomeRecommendation.note(recipe, diet: profile.diet, allergies: profile.allergies) {
                    KitchenNotice(text: note).padding(.top, 4)
                }
            }
            Spacer(minLength: 0)
            if let idea = recipe.idea {
                Text(T("recipe.minutes", idea.minutes))
                    .font(.footnote).foregroundStyle(Kitchen.secondary).lineLimit(1)
                    .fixedSize()
            }
            Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(Kitchen.secondary)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, HomeLayout.savedRowPadding)
        .kitchenCard()
        .accessibilityElement(children: .combine)
    }

    private func mark(_ item: PantryItem, used: Bool) {
        withAnimation(.easeInOut(duration: 0.25)) {
            if used { item.usedAt = .now; Haptics.success() } else { item.discardedAt = .now; Haptics.tap() }
            try? context.save()
        }
        if used { Achievements.evaluate(context: context, badges: badges) }
        Task { await PantryReminder.refresh(context: context) }
    }

    /// Lauf 17 (S11): „Schnell eintragen“ auf dem leeren Start.
    private func quickAdd(_ name: String, _ days: Int) {
        withAnimation(.easeInOut(duration: 0.25)) {
            context.insert(QuickAdd.item(name: name, days: days))
            try? context.save()
        }
        Haptics.success()
        Task { await PantryReminder.refresh(context: context) }
    }

    private func extend(_ item: PantryItem) {
        item.useBy = Calendar.current.date(byAdding: .day, value: 2, to: max(item.useBy, .now)) ?? item.useBy
        try? context.save()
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
    static func meta(minutes: Int, uses: [String]) -> String {
        T("recipe.meta.uses", minutes, NameList.joined(uses, limit: 3))
    }

    static func pillSymbol(_ kind: KitchenPill.Kind) -> String? {
        switch kind {
        case .saved: return KitchenSymbols.saved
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
                    .font(Kitchen.serifCard)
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

struct RecipeCard: View {
    let recipe: SavedRecipe
    var rescues: Int = 0
    /// Passt nicht mehr zu Ernährung oder Allergien (neu geprüft, `RecipeSafety.warnings`).
    var warning: String? = nil
    /// Lauf 7 (E12): Wie viel ein gekochtes Rezept gerettet hat (seine Zutaten aus dem Vorrat), sonst 0.
    var rescued: Int = 0
    /// Lauf 19 (X6): bald Fälliges aus dem Kühlschrank, damit die geretteten Zutaten zuerst genannt werden.
    var urgent: [String] = []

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
            out.append((T("recipe.missingChip", NameList.joined(missing, limit: 2)), .missing))
        }
        return out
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
                              total: needs?.total ?? 0),
            notices: notices,
            cooked: cooked
        )
    }

    /// Lauf 16 (F7): dieselbe Rechnung wie die Rezeptseite (Grundvorrat abgezogen, Sprache des Rezepts).
    private var needs: RecipeNeeds.Count? {
        recipe.idea.map { RecipeNeeds.count($0, staples: Staples.load(), language: recipe.recipeLanguage) }
    }
}
