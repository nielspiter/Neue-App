import PhotoCore
import SwiftUI
import UIKit

/// Ein Gericht auf der neuen Seite „Mahlzeiten“. `detail` ist leer, wo keine Zahlen gezeigt werden (Schutzfall, zahlenarm).
struct Z2BoldDish: Identifiable {
    let id: String
    let name: String
    let detail: String?
    /// Eigenes Foto, klein (zugeklappte Zeile) oder für den Teller; `nil` ohne Foto.
    let picture: (_ isMini: Bool) -> UIImage?
    /// Vorschlag: für heute wieder eintragen. Heute Eingetragenes: den Eintrag öffnen.
    let action: () -> Void
}

/// Eine Gruppe: eine Tageszeit, „Gemerkt“ oder (ohne Titel) die Liste eines Reiters.
struct Z2BoldDishGroup: Identifiable {
    let id: String
    let title: String
    let kind: TodayTimeGroups.Kind?
    /// Frühere Gerichte zum Wiedereintragen, in einer Tageszeit ohne die von heute.
    let dishes: [Z2BoldDish]
    /// Heute zu dieser Tageszeit eingetragen, in der Reihenfolge des Tages.
    var eaten: [Z2BoldDish] = []
    /// Dasselbe in Worten („2 Mahlzeiten, 900 kcal“); ohne kcal im Schutzfall und zahlenarm, `nil` ohne Eintrag.
    var summary: String?
    /// Offen, solange heute nichts anderes gewählt wurde.
    var opensByItself: Bool = false
}

/// Neue Gestaltung „Mahlzeiten“: Jede Tageszeit hat denselben Kopf: Name, darunter mit Haken, was heute eingetragen ist, rechts
/// „Eintragen“ (E14). Zugeklappt zeigt er dazu kleine Fotos des Eingetragenen, nie Vorschläge. Offen (die Tageszeit von jetzt)
/// stehen darunter zuerst die Einträge von heute mit einem Pfeil zum Eintrag, dann unter „Wieder eintragen“ frühere Gerichte mit Plus.
/// Offen und zugeklappt unterscheiden sich nur der Pfeil am Namen und der Inhalt; zwischen zwei Gruppen steht immer eine Linie.
/// Mehrere Zeilen der `List` von `Z2MealsTabView`, darum ohne eigenen Behälter.
struct Z2BoldMeals: View {
    let groups: [Z2BoldDishGroup]
    /// Beim Suchen sind alle Treffer offen, und es wird nichts gemerkt.
    let isSearching: Bool
    let showsPlan: Bool
    let screen: CGSize
    @Binding var scrollTarget: String?
    let onAdd: (TodayTimeGroups.Kind) -> Void
    let onPlan: (SettingsPage) -> Void
    @AppStorage(Z2MealFolds.storageKey) private var folds = ""
    /// Aufgeklappte „Weitere“.
    @State private var expanded: Set<String> = []
    @Environment(\.dynamicTypeSize) private var typeSize
    /// Ein Wechsel zeichnet neu: Nach Mitternacht gilt wieder die Vorgabe.
    @Environment(\.scenePhase) private var scenePhase
    private var style: SurfaceStyle { SurfaceStyle.current }
    private var isLarge: Bool { typeSize.isAccessibilitySize }
    private var slotHeight: CGFloat { Z2BoldMealsLayout.slotHeight(screen) }

    static let planID = "plan"
    static let endID = "end"
    static func rowID(_ id: String) -> String { "meals.row." + id }

    private var today: String { _ = scenePhase; return Z2MealFolds.dayKey(.now) }

    private func isOpen(_ group: Z2BoldDishGroup) -> Bool {
        if isSearching || group.title.isEmpty { return true }
        return Z2MealFolds.isOpen(group.id, raw: folds, day: today, byDefault: group.opensByItself)
    }

    var body: some View {
        // Luft unter dem Umschalter, auf jedem Bildschirm und in jedem Reiter gleich.
        Color.clear
            .frame(height: Z2BoldMealsLayout.topGap)
            .accessibilityHidden(true)
            .modifier(Z2BoldMealsRow())
        ForEach(Array(groups.enumerated()), id: \.element.id) { index, group in
            let hasLine: Bool = Z2BoldMealsLayout.hasLine(index: index, count: groups.count, showsPlan: showsPlan)
            if isOpen(group) {
                openRows(group, hasLine: hasLine)
            } else {
                foldedRow(group, hasLine: hasLine)
            }
        }
        if showsPlan { planRow }
    }

    private func toggle(_ group: Z2BoldDishGroup, open: Bool) {
        Z2Motion.change { folds = Z2MealFolds.setting(group.id, open: open, raw: folds, day: today) }
        guard open else { return }
        // Was unter dem Rand aufklappt, rückt ins Bild: bis zur nächsten Zeile, bei größter Schrift bis zur eigenen.
        let index: Int = groups.firstIndex { $0.id == group.id } ?? 0
        let next: String = index + 1 < groups.count ? groups[index + 1].id : (showsPlan ? Self.planID : Self.endID)
        scrollTarget = Self.rowID(isLarge ? group.id : next)
    }

    /// Oberkante der Menüleiste; 0 (nichts ausblenden), solange kein Fenster da ist.
    @MainActor private var barTop: CGFloat {
        let scenes: [UIWindowScene] = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        let windows: [UIWindow] = scenes.flatMap(\.windows)
        guard let window = windows.first(where: \.isKeyWindow) ?? windows.first else { return 0 }
        return Z2BoldMealsLayout.barTop(screen: window.bounds.height, homeInset: window.safeAreaInsets.bottom)
    }

    // MARK: Zugeklappt

    private func foldedRow(_ group: Z2BoldDishGroup, hasLine: Bool) -> some View {
        slotRow(group, isOpen: false)
            .overlay(alignment: .bottom) { if hasLine { line } }
            .modifier(Z2BoldWholeRow(barTop: barTop))
            .id(Self.rowID(group.id))
            .modifier(Z2BoldMealsRow())
    }

    /// Der Kopf einer Tageszeit klappt sie um. Rechts steht immer „Eintragen“, offen wie zugeklappt an derselben Stelle.
    private func slotRow(_ group: Z2BoldDishGroup, isOpen: Bool) -> some View {
        // Größte Schrift: „Eintragen“ steht darunter, damit der Name ganz bleibt.
        let layout: AnyLayout = isLarge ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0))
            : AnyLayout(HStackLayout(spacing: style.spacing.s))
        return layout {
            if isSearching {
                slotLabel(group, isOpen: isOpen)
                    .accessibilityElement(children: .combine)
                    .accessibilityAddTraits(.isHeader)
            } else {
                Button { toggle(group, open: !isOpen) } label: { slotLabel(group, isOpen: isOpen) }
                    .buttonStyle(.plain)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(Text(verbatim: [group.title, group.summary].compactMap { $0 }.joined(separator: ", ")))
                    .accessibilityValue(T(isOpen ? "gp374.fold.open" : "gp374.fold.closed"))
                    .accessibilityAddTraits([.isButton, .isHeader])
                    .accessibilityAction { toggle(group, open: !isOpen) }
            }
            if let kind = group.kind { addButton(kind) }
        }
    }

    /// Öffnet das Eintragen-Blatt für diese Tageszeit von heute. In der Farbe alles Antippbaren, grau wirkte es abgeschaltet.
    private func addButton(_ kind: TodayTimeGroups.Kind) -> some View {
        Button { onAdd(kind) } label: {
            Text(T("gp355b.meals.add"))
                .font(.subheadline)
                .foregroundColor(style.accentTint.color)
                .fixedSize()
                .frame(minWidth: 44, minHeight: 44, alignment: isLarge ? .leading : .trailing)
                .contentShape(Rectangle())
        }
        .buttonStyle(.borderless)
        .accessibilityLabel(T(Z2MealGroups.addA11yKey, T(kind.titleKey)))
    }

    /// Zugeklappt stehen rechts so viele Fotos des heute Eingetragenen, wie neben die Worte passen.
    private func slotLabel(_ group: Z2BoldDishGroup, isOpen: Bool) -> some View {
        let words = slotWords(group, isOpen: isOpen)
        let photos: [Z2BoldDish] = isOpen || isLarge ? [] : group.eaten
        return Group {
            if photos.isEmpty {
                words
            } else {
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 0) { words; Spacer(minLength: style.spacing.s); minis(photos, limit: 3) }
                    HStack(spacing: 0) { words; Spacer(minLength: style.spacing.s); minis(photos, limit: 2) }
                    HStack(spacing: 0) { words; Spacer(minLength: style.spacing.s); minis(photos, limit: 1) }
                    words
                }
            }
        }
        .frame(maxWidth: .infinity, minHeight: slotHeight, alignment: .leading)
        .contentShape(Rectangle())
    }

    /// „Frühstück“ mit dem Pfeil zum Auf- und Zuklappen, darunter klein „2 Mahlzeiten, 900 kcal“ mit dem Haken der Einträge.
    private func slotWords(_ group: Z2BoldDishGroup, isOpen: Bool) -> some View {
        VStack(alignment: .leading, spacing: 1) {
            HStack(spacing: style.spacing.s) {
                rowTitle(group.title)
                if !isSearching { chevron(isOpen ? "chevron.up" : "chevron.down") }
            }
            if let summary = group.summary {
                HStack(spacing: style.spacing.xs) {
                    check
                    Text(verbatim: summary)
                        .font(.footnote)
                        .foregroundColor(style.secondaryText.color)
                        .lineLimit(isLarge ? nil : 1)
                        .minimumScaleFactor(0.8)
                }
            }
        }
        .multilineTextAlignment(.leading)
    }

    /// Das Zeichen für „heute eingetragen“, nur im Kopf: An der Zeile sah es wie ein Schalter aus.
    private var check: some View {
        Image(systemName: "checkmark")
            .font(.caption.weight(.bold))
            .foregroundColor(style.balanceGood.color)
            .accessibilityHidden(true)
    }

    /// Kleine Fotos des Eingetragenen einer zugeklappten Tageszeit, nebeneinander und mit Abstand zur Trennlinie.
    private func minis(_ dishes: [Z2BoldDish], limit: Int) -> some View {
        let side: CGFloat = Z2BoldMealsLayout.miniSide(screen)
        return HStack(spacing: Z2BoldMealsLayout.miniGap) {
            ForEach(dishes.prefix(limit)) { dish in
                Z2BoldFood(image: dish.picture(true), name: dish.name, side: side)
            }
        }
        .accessibilityHidden(true)
    }

    /// Alle Köpfe der Seite in einer Größe, offen wie zugeklappt.
    private func rowTitle(_ text: String) -> some View {
        Text(verbatim: text)
            .font(.body.weight(.semibold))
            .foregroundColor(style.primaryText.color)
            .fixedSize(horizontal: false, vertical: true)
    }

    private func chevron(_ name: String) -> some View {
        Image(systemName: name)
            .font(.footnote.weight(.semibold))
            .foregroundColor(style.secondaryText.color)
            .accessibilityHidden(true)
    }

    private var line: some View {
        Rectangle().fill(style.cardBorder.color).frame(height: 1).accessibilityHidden(true)
    }

    // MARK: Offen

    @ViewBuilder private func openRows(_ group: Z2BoldDishGroup, hasLine: Bool) -> some View {
        let isExpanded: Bool = expanded.contains(group.id)
        let shown: [Z2BoldDish] = Z2ShortList.shown(group.dishes, expanded: isExpanded)
        if !group.title.isEmpty {
            slotRow(group, isOpen: true).id(Self.rowID(group.id)).modifier(Z2BoldMealsRow())
        }
        // Heute Eingetragenes steht immer ganz da: Die Zeilen ergeben die Summe im Kopf.
        ForEach(group.eaten) { dish in eatenRow(dish).modifier(Z2BoldMealsRow()) }
        if group.kind != nil, !isSearching, !shown.isEmpty { againTitle.modifier(Z2BoldMealsRow()) }
        ForEach(shown) { dish in againRow(dish).modifier(Z2BoldMealsRow()) }
        let more: Int = Z2ShortList.moreCount(total: group.dishes.count, expanded: isExpanded)
        if more > 0 {
            moreButton(more, id: group.id).modifier(Z2BoldMealsRow())
        }
        // Eine leere Tageszeit zeigt aufgeklappt, womit sie beginnt.
        if isBlank(group), let kind = group.kind { startRow(group, kind: kind).modifier(Z2BoldMealsRow()) }
        if hasLine {
            Color.clear
                .frame(height: Z2BoldMealsLayout.afterOpen(screen))
                .overlay(alignment: .bottom) { line }
                .accessibilityHidden(true)
                .modifier(Z2BoldMealsRow())
        }
    }

    private func isBlank(_ group: Z2BoldDishGroup) -> Bool {
        group.kind != nil && group.eaten.isEmpty && group.dishes.isEmpty && !isSearching
    }

    /// Eine leere offene Tageszeit beginnt mit einer Zeile wie ein Gericht: Foto machen oder suchen, im Eintragen-Blatt dieser Mahlzeit.
    private func startRow(_ group: Z2BoldDishGroup, kind: TodayTimeGroups.Kind) -> some View {
        let side: CGFloat = Z2BoldMealsLayout.dishPlate(screen)
        return Button { onAdd(kind) } label: {
            HStack(spacing: style.spacing.m) {
                Image(systemName: "camera")
                    .font(.system(size: side * 0.36, weight: .medium))
                    .foregroundColor(style.accentTint.color)
                    .frame(width: side, height: side)
                    .background(style.card.color, in: Circle())
                    .accessibilityHidden(true)
                Text(T("z2b.meals.start"))
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(style.accentTint.color)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                chevron("chevron.right")
            }
            .frame(minHeight: Z2BoldMealsLayout.dishRowHeight(screen))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: T("z2b.meals.start") + ", " + group.title))
        .accessibilityAddTraits(.isButton)
        .accessibilityAction { onAdd(kind) }
    }

    /// Ohne `lineLimit` (größte Schrift) steht der Name immer ganz da.
    private func words(_ dish: Z2BoldDish, lineLimit: Int? = nil) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Z2WholeWords.text(dish.name)
                .font(.subheadline.weight(.semibold))
                .lineLimit(lineLimit)
            if let detail = dish.detail {
                Text(verbatim: detail).font(.subheadline)
            }
        }
        .foregroundColor(style.primaryText.color)
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .combine)
    }

    private func plus(_ dish: Z2BoldDish) -> some View {
        Button(action: dish.action) {
            Image(systemName: "plus")
                .font(.system(size: Z2BoldMealsLayout.plusDot * 0.45, weight: .semibold))
                .foregroundColor(style.primaryButtonText.color)
                .frame(width: Z2BoldMealsLayout.plusDot, height: Z2BoldMealsLayout.plusDot)
                .background(style.kcalAccent.color, in: Circle())
                .frame(minWidth: 44, minHeight: 44)
                .background(style.background.color, in: Circle())
                .contentShape(Circle())
        }
        .buttonStyle(.borderless)
        .accessibilityLabel(T("gp294.logAgain.a11y", dish.name))
    }

    /// Zwischenzeile über den Vorschlägen: Was darunter steht, ist noch nicht eingetragen.
    private var againTitle: some View {
        Text(T("gp294.logAgain"))
            .font(.footnote.weight(.semibold))
            .foregroundColor(style.secondaryText.color)
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, minHeight: Z2BoldMealsLayout.againHeight(screen), alignment: .leading)
            .accessibilityAddTraits(.isHeader)
    }

    /// Heute eingetragen: Die ganze Zeile öffnet den Eintrag, rechts der Pfeil dorthin statt des Plus.
    private func eatenRow(_ dish: Z2BoldDish) -> some View {
        Button(action: dish.action) {
            dishLine(dish) { chevron("chevron.right").frame(width: 44, height: 44, alignment: .trailing) }
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: [dish.name, dish.detail].compactMap { $0 }.joined(separator: ", ")))
        .accessibilityValue(T("astra1.result.logged"))
        .accessibilityAddTraits(.isButton)
        .accessibilityAction { dish.action() }
    }

    /// Vorschlag: Das Plus trägt das Gericht für heute wieder ein.
    private func againRow(_ dish: Z2BoldDish) -> some View {
        dishLine(dish) { plus(dish) }
    }

    /// Teller, Name mit kcal und rechts das Zeichen, für Einträge und Vorschläge gleich hoch. Bedienungshilfen-Größen: Der Name
    /// bekommt die ganze Breite.
    @ViewBuilder private func dishLine<Mark: View>(_ dish: Z2BoldDish, @ViewBuilder mark: () -> Mark) -> some View {
        if isLarge {
            VStack(alignment: .leading, spacing: style.spacing.s) {
                HStack {
                    Z2BoldDishPlate(image: dish.picture(false), name: dish.name, side: 92)
                    Spacer(minLength: 0)
                    mark()
                }
                words(dish)
            }
            .padding(.vertical, style.spacing.s)
        } else {
            HStack(spacing: style.spacing.m) {
                Z2BoldDishPlate(image: dish.picture(false), name: dish.name, side: Z2BoldMealsLayout.dishPlate(screen))
                words(dish, lineLimit: 2)
                    .frame(maxWidth: .infinity, alignment: .leading)
                mark()
            }
            .frame(minHeight: Z2BoldMealsLayout.dishRowHeight(screen))
        }
    }

    private func moreButton(_ count: Int, id: String) -> some View {
        Button { Z2Motion.change { expanded.formUnion([id]) } } label: {
            Text(T("gp355b.more", count))
                .font(.subheadline.weight(.semibold))
                .foregroundColor(style.primaryText.color)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.borderless)
    }

    // MARK: Planen

    /// Wochenplan, Einkaufsliste und feste Mahlzeiten in einem Menü.
    private var planRow: some View {
        Menu {
            ForEach(Z2MealsTab.planPages, id: \.self) { page in
                Button { onPlan(page) } label: {
                    Label(T(Z2MealsTab.planTitleKey(page)), systemImage: page.symbol)
                }
            }
        } label: {
            // Aufgebaut wie der Kopf einer Tageszeit: Name mit Pfeil, darunter klein der Inhalt.
            VStack(alignment: .leading, spacing: 1) {
                HStack(spacing: style.spacing.s) {
                    rowTitle(T("gp370.plan.title"))
                    chevron("chevron.down")
                }
                if !isLarge {
                    Text(T("z2b.meals.plan"))
                        .font(.footnote)
                        .foregroundColor(style.secondaryText.color)
                        .multilineTextAlignment(.leading)
                }
            }
            .frame(maxWidth: .infinity, minHeight: slotHeight, alignment: .leading)
            .contentShape(Rectangle())
        }
        .menuOrder(.fixed)
        .menuStyle(.button)
        .buttonStyle(.plain)
        .accessibilityLabel(T("gp370.plan.title"))
        .accessibilityValue(T("z2b.meals.plan"))
        .modifier(Z2BoldWholeRow(barTop: barTop))
        .id(Self.rowID(Self.planID))
        .modifier(Z2BoldMealsRow())
    }
}

/// Zugeklappte Zeile: ganz über der Menüleiste oder gar nicht, nie halb dahinter.
private struct Z2BoldWholeRow: ViewModifier {
    let barTop: CGFloat

    func body(content: Content) -> some View {
        let edge: CGFloat = barTop
        return content.visualEffect { view, geo in
            let frame: CGRect = geo.frame(in: .global)
            let shown: Double = Z2BoldMealsLayout.rowOpacity(bottom: frame.maxY, height: frame.height, barTop: edge)
            let drop: CGFloat = Z2BoldMealsLayout.rowDrop(top: frame.minY, shown: shown, barTop: edge)
            return view.opacity(shown).offset(x: 0, y: drop)
        }
    }
}

/// Ränder einer Zeile der Seite.
private struct Z2BoldMealsRow: ViewModifier {
    func body(content: Content) -> some View {
        let side: CGFloat = Z2BoldMealsLayout.pageMargin
        return content
            .listRowInsets(EdgeInsets(top: 0, leading: side, bottom: 0, trailing: side))
            .listRowSeparator(.hidden)
            .listRowBackground(Color.clear)
    }
}

/// Ein Gericht rund, ohne Foto mit seinem Anfangsbuchstaben.
struct Z2BoldFood: View {
    let image: UIImage?
    let name: String
    let side: CGFloat

    var body: some View {
        Group {
            if let image {
                let zoomed: CGFloat = side * Z2PlateImages.zoom(image.size)
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .frame(width: zoomed, height: zoomed)
                    .frame(width: side, height: side)
                    .clipShape(Circle())
            } else {
                Circle()
                    .fill(Z2BoldTone.piece.color)
                    .overlay {
                        Text(verbatim: Z2FoodImage.initial(name))
                            .font(.system(size: side * 0.36, weight: .medium))
                            .foregroundColor(Z2BoldTone.ink.color)
                    }
            }
        }
        .frame(width: side, height: side)
        .accessibilityHidden(true)
    }
}

/// Porzellanteller mit einem Gericht, wie der große Teller auf „Heute“.
struct Z2BoldDishPlate: View {
    let image: UIImage?
    let name: String
    let side: CGFloat
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        let food: CGFloat = side * Z2BoldMealsLayout.foodShare
        return ZStack {
            Circle()
                .fill(light(Z2BoldTone.rim))
                .shadow(color: Z2BoldTone.shade.color.opacity(scheme == .dark ? 0.6 : 0.18), radius: 7, x: 0, y: 5)
            Circle()
                .fill(light(Z2BoldTone.edge))
                .frame(width: food + 3, height: food + 3)
            Z2BoldFood(image: image, name: name, side: food)
        }
        .frame(width: side, height: side)
        .accessibilityHidden(true)
    }

    private func light(_ tones: [SurfaceColor]) -> LinearGradient {
        LinearGradient(colors: tones.map(\.color), startPoint: UnitPoint(x: 0.15, y: 0.1), endPoint: UnitPoint(x: 0.85, y: 0.95))
    }
}

/// Meldet die Fläche der Liste. Bei gleicher Breite zählt die größte Höhe: Die Tastatur verkleinert die Teller nicht.
struct Z2BoldMealsArea: View {
    @Binding var size: CGSize

    var body: some View {
        GeometryReader { geo in
            Color.clear
                .onAppear { take(geo.size) }
                .onChange(of: geo.size) { _, new in take(new) }
        }
        .accessibilityHidden(true)
    }

    private func take(_ new: CGSize) {
        if new.width != size.width || new.height > size.height { size = new }
    }
}

/// Rollt die umschlossene Liste gerade so weit, dass die Zeile mit dieser Kennung sichtbar ist.
struct Z2BoldMealsScroll: ViewModifier {
    @Binding var target: String?

    func body(content: Content) -> some View {
        ScrollViewReader { proxy in
            content.onChange(of: target) { _, new in
                guard let new else { return }
                target = nil
                Task { @MainActor in
                    // Erst muss die neue Zeile in der Liste stehen.
                    try? await Task.sleep(for: .milliseconds(80))
                    Z2Motion.change { proxy.scrollTo(new) }
                }
            }
        }
    }
}
