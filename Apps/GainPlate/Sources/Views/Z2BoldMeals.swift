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
    let log: () -> Void
}

/// Eine Gruppe: eine Tageszeit, „Gemerkt“ oder (ohne Titel) die Liste eines Reiters.
struct Z2BoldDishGroup: Identifiable {
    let id: String
    let title: String
    let kind: TodayTimeGroups.Kind?
    let dishes: [Z2BoldDish]
    /// Heute zu dieser Tageszeit gegessen („350 kcal“); `nil`: noch nichts oder keine Zahlen (Schutzfall, zahlenarm).
    var eaten: String?
    /// Offen, solange heute nichts anderes gewählt wurde.
    var opensByItself: Bool = false
}

/// Neue Gestaltung „Mahlzeiten“: die Tageszeit von jetzt offen mit einer Zeile je Gericht, die anderen zugeklappt als
/// eine Zeile: Name, was gegessen wurde, kleine Fotos der Gerichte, rechts „Eintragen“ (E14). Offen steht dafür unten „Andere Mahlzeit
/// eintragen“. Mehrere Zeilen der `List` von `Z2MealsTabView`, darum ohne eigenen Behälter.
struct Z2BoldMeals: View {
    let groups: [Z2BoldDishGroup]
    /// Beim Suchen sind alle Treffer offen, und es wird nichts gemerkt.
    let isSearching: Bool
    /// Bei wenigen Gerichten erklärt ein Hinweis die Seite.
    let canHint: Bool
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
    private var isShort: Bool { Z2BoldMealsLayout.isShort(screen) }
    private var foldedHeight: CGFloat { Z2BoldMealsLayout.foldedHeight(screen) }

    static let planID = "plan"
    static let endID = "end"
    static func rowID(_ id: String) -> String { "meals.row." + id }

    private var today: String { _ = scenePhase; return Z2MealFolds.dayKey(.now) }

    private func isOpen(_ group: Z2BoldDishGroup) -> Bool {
        if isSearching || group.title.isEmpty { return true }
        return Z2MealFolds.isOpen(group.id, raw: folds, day: today, byDefault: group.opensByItself)
    }

    var body: some View {
        let open: [Z2BoldDishGroup] = groups.filter { isOpen($0) }
        let showsHint: Bool = hints(open: open)
        ForEach(Array(groups.enumerated()), id: \.element.id) { index, group in
            if isOpen(group) {
                openRows(group, showsHint: showsHint && group.id == open.first?.id)
            } else {
                foldedRow(group, hasLine: Z2BoldMealsLayout.hasLine(isOpen: false, nextIsOpen: nextIsOpen(after: index)))
            }
        }
        if showsPlan { planRow }
        // Alles zugeklappt: Der Hinweis steht am Ende.
        if showsHint, open.isEmpty { hint }
    }

    private func hints(open: [Z2BoldDishGroup]) -> Bool {
        // Steht der Satz schon in einer leeren offenen Gruppe, kommt er nicht noch einmal.
        guard canHint, !isSearching, !open.contains(where: { isBlank($0) }) else { return false }
        let all: Int = groups.reduce(0) { $0 + $1.dishes.count }
        let visible: Int = open.reduce(0) { $0 + $1.dishes.count }
        return Z2BoldMealsLayout.showsHint(dishes: all, open: visible, isShort: isShort || isLarge)
    }

    /// `nil`: danach kommt nichts mehr.
    private func nextIsOpen(after index: Int) -> Bool? {
        if index + 1 < groups.count { return isOpen(groups[index + 1]) }
        return showsPlan ? false : nil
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

    /// Der Kopf einer Tageszeit klappt sie um. Zugeklappt steht rechts „Eintragen“; offen steht es unter den Gerichten (`addLine`).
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
                    .accessibilityLabel(Text(verbatim: [group.title, group.eaten].compactMap { $0 }.joined(separator: ", ")))
                    .accessibilityValue(T(isOpen ? "gp374.fold.open" : "gp374.fold.closed"))
                    .accessibilityAddTraits([.isButton, .isHeader])
                    .accessibilityAction { toggle(group, open: !isOpen) }
            }
            if !isOpen, let kind = group.kind { addButton(kind) }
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

    /// Zugeklappt stehen rechts so viele Fotos, wie neben den Namen passen; offen der Pfeil zum Zuklappen.
    private func slotLabel(_ group: Z2BoldDishGroup, isOpen: Bool) -> some View {
        let words = slotWords(group, isOpen: isOpen)
        let photos: [Z2BoldDish] = isOpen || isLarge ? [] : group.dishes
        return Group {
            if photos.isEmpty {
                HStack(spacing: style.spacing.m) {
                    words
                    Spacer(minLength: 0)
                    if isOpen, !isSearching { chevron("chevron.up") }
                }
            } else {
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: style.spacing.s) { words; Spacer(minLength: 0); minis(photos, limit: 3) }
                    HStack(spacing: style.spacing.s) { words; Spacer(minLength: 0); minis(photos, limit: 2) }
                    HStack(spacing: style.spacing.s) { words; Spacer(minLength: 0); minis(photos, limit: 1) }
                    words
                }
            }
        }
        .frame(maxWidth: .infinity, minHeight: isOpen ? Z2BoldMealsLayout.headerHeight(screen) : foldedHeight, alignment: .leading)
        .contentShape(Rectangle())
    }

    /// „Frühstück 900 kcal“ in einer Zeile; bei größter Schrift steht die Zahl darunter.
    private func slotWords(_ group: Z2BoldDishGroup, isOpen: Bool) -> some View {
        let layout: AnyLayout = isLarge ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0))
            : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: style.spacing.s))
        return layout {
            rowTitle(group.title, isOpen: isOpen)
            if let eaten = group.eaten {
                Text(verbatim: eaten)
                    .font(.footnote)
                    .foregroundColor(style.secondaryText.color)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                    .layoutPriority(1)
            }
        }
        .multilineTextAlignment(.leading)
    }

    /// Kleine Fotos einer zugeklappten Tageszeit, nebeneinander und mit Abstand zur Trennlinie.
    private func minis(_ dishes: [Z2BoldDish], limit: Int) -> some View {
        let side: CGFloat = Z2BoldMealsLayout.miniSide(screen)
        return HStack(spacing: Z2BoldMealsLayout.miniGap) {
            ForEach(dishes.prefix(limit)) { dish in
                Z2BoldFood(image: dish.picture(true), name: dish.name, side: side)
            }
        }
        .accessibilityHidden(true)
    }

    private func rowTitle(_ text: String, isOpen: Bool) -> some View {
        let font: Font = isOpen ? .title2.weight(.bold) : .body.weight(.semibold)
        return Text(verbatim: text)
            .font(font)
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

    @ViewBuilder private func openRows(_ group: Z2BoldDishGroup, showsHint: Bool) -> some View {
        let isExpanded: Bool = expanded.contains(group.id)
        let shown: [Z2BoldDish] = Z2ShortList.shown(group.dishes, expanded: isExpanded)
        if !group.title.isEmpty {
            slotRow(group, isOpen: true).id(Self.rowID(group.id)).modifier(Z2BoldMealsRow())
        }
        if isLarge {
            ForEach(shown) { dish in largeRow(dish).modifier(Z2BoldMealsRow()) }
        } else {
            ForEach(shown) { dish in dishRow(dish).modifier(Z2BoldMealsRow()) }
        }
        let more: Int = Z2ShortList.moreCount(total: group.dishes.count, expanded: isExpanded)
        if more > 0 {
            moreButton(more, id: group.id).modifier(Z2BoldMealsRow())
        }
        // E14: „Eintragen“ der offenen Tageszeit, auch ohne Gerichte.
        if let kind = group.kind { addLine(kind, isFirst: group.dishes.isEmpty).modifier(Z2BoldMealsRow()) }
        // Eine leere Tageszeit ist aufgeklappt nie ohne Satz.
        if showsHint || isBlank(group) { hint }
    }

    private func isBlank(_ group: Z2BoldDishGroup) -> Bool { group.kind != nil && group.dishes.isEmpty && !isSearching }

    /// Ein kurzer Satz. Der Weg zum Eintragen steht schon darüber.
    private var hint: some View {
        Text(T("z2b.meals.hint"))
            .font(.subheadline)
            .foregroundColor(style.secondaryText.color)
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.vertical, style.spacing.m)
            .modifier(Z2BoldMealsRow())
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
        Button(action: dish.log) {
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

    /// Bedienungshilfen-Größen: ein Gericht je Zeile, der Name bekommt die ganze Breite.
    private func largeRow(_ dish: Z2BoldDish) -> some View {
        VStack(alignment: .leading, spacing: style.spacing.s) {
            HStack {
                Z2BoldDishPlate(image: dish.picture(false), name: dish.name, side: 92)
                Spacer(minLength: 0)
                plus(dish)
            }
            words(dish)
        }
        .padding(.vertical, style.spacing.s)
    }

    /// Teller, Name mit kcal und Plus in einer Zeile.
    private func dishRow(_ dish: Z2BoldDish) -> some View {
        HStack(spacing: style.spacing.m) {
            Z2BoldDishPlate(image: dish.picture(false), name: dish.name, side: Z2BoldMealsLayout.dishPlate(screen))
            words(dish, lineLimit: 2)
                .frame(maxWidth: .infinity, alignment: .leading)
            plus(dish)
        }
        .frame(minHeight: Z2BoldMealsLayout.dishRowHeight(screen))
    }

    private func dashedCircle(_ side: CGFloat) -> some View {
        Circle()
            .strokeBorder(Z2PlateTone.dash.color, style: StrokeStyle(lineWidth: 2, dash: [6, 5]))
            .overlay {
                Image(systemName: "plus")
                    .font(.system(size: max(side * 0.18, 18), weight: .medium))
                    .foregroundColor(style.kcalAccent.color)
            }
            .frame(width: side, height: side)
    }

    /// „Andere Mahlzeit / eintragen“; ohne Gerichte darüber nur „Eintragen“.
    private func addWords(isFirst: Bool) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            if isFirst {
                Text(T("gp355b.meals.add")).font(.subheadline.weight(.semibold))
            } else {
                Text(T("z2b.meals.other")).font(.subheadline.weight(.semibold))
                Text(T("z2b.meals.other.log")).font(.subheadline)
            }
        }
        .foregroundColor(style.primaryText.color)
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
    }

    /// Letzte Zeile der offenen Tageszeit: öffnet dasselbe Blatt wie „Eintragen“ an den zugeklappten.
    private func addLine(_ kind: TodayTimeGroups.Kind, isFirst: Bool) -> some View {
        Button { onAdd(kind) } label: {
            HStack(spacing: style.spacing.m) {
                dashedCircle(Z2BoldMealsLayout.addCircle(screen))
                    .frame(width: Z2BoldMealsLayout.dishPlate(screen))
                addWords(isFirst: isFirst)
                Spacer(minLength: 0)
            }
            .frame(minHeight: Z2BoldMealsLayout.addRowHeight(screen))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T(Z2MealGroups.addA11yKey, T(kind.titleKey)))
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
            HStack(spacing: style.spacing.m) {
                rowTitle(T("gp370.plan.title"), isOpen: false)
                Spacer(minLength: 0)
                if !isLarge {
                    Text(T("z2b.meals.plan"))
                        .font(.subheadline)
                        .foregroundColor(style.secondaryText.color)
                        .multilineTextAlignment(.trailing)
                }
                chevron("chevron.down")
            }
            .frame(minHeight: foldedHeight)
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
            return view.opacity(Z2BoldMealsLayout.rowOpacity(bottom: frame.maxY, height: frame.height, barTop: edge))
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
