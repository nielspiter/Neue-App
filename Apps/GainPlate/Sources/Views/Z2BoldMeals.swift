import PhotoCore
import SwiftUI
import UIKit

/// Ein Gericht auf der neuen Seite „Mahlzeiten“. `detail` ist leer, wo keine Zahlen gezeigt werden (Schutzfall, zahlenarm).
struct Z2BoldDish: Identifiable {
    let id: String
    let name: String
    let detail: String?
    /// Eigenes Foto, klein (Zeile) oder für den Teller; `nil` ohne Foto.
    let picture: (_ isMini: Bool) -> UIImage?
    let log: () -> Void
}

/// Eine Gruppe: eine Tageszeit, „Gemerkt“ oder (ohne Titel) die Liste eines Reiters.
struct Z2BoldDishGroup: Identifiable {
    let id: String
    let title: String
    let kind: TodayTimeGroups.Kind?
    let dishes: [Z2BoldDish]
    /// Offen, solange heute nichts anderes gewählt wurde.
    var opensByItself: Bool = false
}

/// Neue Gestaltung „Mahlzeiten“: die Tageszeit von jetzt offen als Teller im Raster (auf kurzen Bildschirmen als Zeilen), die
/// anderen als Zeile mit kleinen Fotos. Mehrere Zeilen der `List` von `Z2MealsTabView`, darum ohne eigenen Behälter.
struct Z2BoldMeals: View {
    let groups: [Z2BoldDishGroup]
    /// Beim Suchen sind alle Treffer offen, und es wird nichts gemerkt.
    let isSearching: Bool
    let isFew: Bool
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
        let fewID: String? = isFew && !isSearching ? groups.first(where: { isOpen($0) })?.id : nil
        ForEach(Array(groups.enumerated()), id: \.element.id) { index, group in
            if isOpen(group) {
                openRows(group, showsHint: group.id == fewID)
            } else {
                foldedRow(group, hasLine: Z2BoldMealsLayout.hasLine(isOpen: false, nextIsOpen: nextIsOpen(after: index)))
            }
        }
        if showsPlan { planRow }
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

    @ViewBuilder private func foldedRow(_ group: Z2BoldDishGroup, hasLine: Bool) -> some View {
        Group {
            if group.dishes.isEmpty, let kind = group.kind {
                emptyRow(group.title, kind: kind)
            } else {
                Button { toggle(group, open: true) } label: { foldedLabel(group) }
                    .buttonStyle(.plain)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(Text(verbatim: group.title))
                    .accessibilityValue(T("gp374.fold.closed"))
                    .accessibilityAddTraits([.isButton, .isHeader])
                    .accessibilityAction { toggle(group, open: true) }
            }
        }
        .overlay(alignment: .bottom) { if hasLine { line } }
        .modifier(Z2BoldWholeRow(barTop: barTop))
        .id(Self.rowID(group.id))
        .modifier(Z2BoldMealsRow())
    }

    private func foldedLabel(_ group: Z2BoldDishGroup) -> some View {
        let limit: Int = Z2BoldMealsLayout.miniLimit(isBigText: typeSize > .large)
        return HStack(spacing: style.spacing.s) {
            rowTitle(group.title)
            Spacer(minLength: 0)
            if !isLarge {
                HStack(spacing: Z2BoldMealsLayout.miniGap) {
                    ForEach(group.dishes.prefix(limit)) { dish in mini(dish) }
                }
            }
            chevron("chevron.down")
        }
        .frame(minHeight: foldedHeight)
        .contentShape(Rectangle())
    }

    /// Noch nichts zu dieser Tageszeit: gleich der Weg zum Eintragen.
    private func emptyRow(_ title: String, kind: TodayTimeGroups.Kind) -> some View {
        HStack(spacing: style.spacing.s) {
            rowTitle(title)
            Spacer(minLength: 0)
            Button { onAdd(kind) } label: {
                Text(T("gp355b.meals.add"))
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(style.kcalAccent.color)
                    .frame(minWidth: 44, minHeight: 44, alignment: .trailing)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.borderless)
            .accessibilityLabel(T(Z2MealGroups.addA11yKey, T(kind.titleKey)))
        }
        .frame(minHeight: foldedHeight)
    }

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

    private func mini(_ dish: Z2BoldDish) -> some View {
        let side: CGFloat = Z2BoldMealsLayout.miniSide(screen)
        return Z2BoldFood(image: dish.picture(true), name: dish.name, side: side - 4)
            .frame(width: side, height: side)
            .background(style.card.color, in: Circle())
            .shadow(color: Z2BoldTone.shade.color.opacity(0.16), radius: 2, x: 0, y: 1)
    }

    // MARK: Offen

    @ViewBuilder private func openRows(_ group: Z2BoldDishGroup, showsHint: Bool) -> some View {
        let isExpanded: Bool = expanded.contains(group.id)
        let shown: [Z2BoldDish] = Z2ShortList.shown(group.dishes, expanded: isExpanded)
        let addsTile: Bool = group.kind != nil && !isLarge && Z2BoldMealsLayout.addIsTile(shown: shown.count, isShort: isShort)
        if !group.title.isEmpty {
            openHeader(group).id(Self.rowID(group.id)).modifier(Z2BoldMealsRow())
        }
        if isLarge {
            ForEach(shown) { dish in largeRow(dish).modifier(Z2BoldMealsRow()) }
        } else if isShort {
            ForEach(shown) { dish in dishRow(dish).modifier(Z2BoldMealsRow()) }
        } else {
            // Jede Reihe ist eine Zeile der Liste: Fotos weiter unten lädt sie erst beim Rollen.
            let lines: [Range<Int>] = Z2BoldMealsLayout.lines(dishes: shown.count, hasAdd: addsTile)
            let hasTwoLines: Bool = Z2BoldMealsLayout.needsTwoLines(shown.map(\.name), width: nameRoom, measure: { nameWidth($0) })
            ForEach(lines, id: \.lowerBound) { line in
                plateLine(Array(shown[line]), hasTwoLines: hasTwoLines,
                          addKind: addsTile && line.upperBound == shown.count ? group.kind : nil)
                    .modifier(Z2BoldMealsRow())
            }
        }
        if let kind = group.kind, !addsTile {
            addLine(kind).modifier(Z2BoldMealsRow())
        }
        let more: Int = Z2ShortList.moreCount(total: group.dishes.count, expanded: isExpanded)
        if more > 0 {
            moreButton(more, id: group.id).modifier(Z2BoldMealsRow())
        }
        if showsHint {
            Text(T("z2b.meals.hint"))
                .font(.body)
                .foregroundColor(style.secondaryText.color)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity)
                .padding(.vertical, style.spacing.m)
                .modifier(Z2BoldMealsRow())
        }
    }

    @ViewBuilder private func openHeader(_ group: Z2BoldDishGroup) -> some View {
        let title = Text(verbatim: group.title)
            .font(.title2.weight(.bold))
            .foregroundColor(style.primaryText.color)
            .fixedSize(horizontal: false, vertical: true)
        if isSearching {
            title
                .accessibilityAddTraits(.isHeader)
                .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
        } else {
            Button { toggle(group, open: false) } label: {
                HStack(spacing: style.spacing.m) {
                    title
                    Spacer(minLength: 0)
                    chevron("chevron.up")
                }
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(Text(verbatim: group.title))
            .accessibilityValue(T("gp374.fold.open"))
            .accessibilityAddTraits([.isButton, .isHeader])
            .accessibilityAction { toggle(group, open: false) }
        }
    }

    /// Eine Reihe mit bis zu zwei Tellern. Steht nur „Andere Mahlzeit“ da, gehört sie in die Mitte.
    private func plateLine(_ dishes: [Z2BoldDish], hasTwoLines: Bool, addKind: TodayTimeGroups.Kind?) -> some View {
        let side: CGFloat = Z2BoldMealsLayout.plateSide(screen: screen, isFew: isFew && !isSearching)
        return HStack(alignment: .top, spacing: Z2BoldMealsLayout.columnGap) {
            ForEach(dishes) { dish in tile(dish, side: side, hasTwoLines: hasTwoLines) }
            if let addKind {
                addTile(addKind, plate: dishes.isEmpty ? nil : side)
            } else if dishes.count == 1 {
                Color.clear.frame(height: 1).frame(maxWidth: .infinity).accessibilityHidden(true)
            }
        }
        .padding(.top, style.spacing.xs)
        .padding(.bottom, style.spacing.s)
    }

    private var nameRoom: CGFloat { Z2BoldMealsLayout.columnWidth(screen) }

    private func nameWidth(_ text: String) -> CGFloat {
        Z2BoldMealsLayout.nameWidth(text, category: UIContentSizeCategory(typeSize))
    }

    /// `hasTwoLines`: In dieser Gruppe ist unter jedem Teller Platz für zwei Zeilen Name.
    private func tile(_ dish: Z2BoldDish, side: CGFloat, hasTwoLines: Bool) -> some View {
        VStack(spacing: style.spacing.s) {
            Z2BoldDishPlate(image: dish.picture(false), name: dish.name, side: side)
                .overlay(alignment: .bottomTrailing) {
                    plus(dish).offset(x: Z2BoldMealsLayout.plusOverhang)
                }
            tileWords(dish, hasTwoLines: hasTwoLines)
        }
        .frame(maxWidth: .infinity)
    }

    /// Höchstens zwei Zeilen; VoiceOver liest den ganzen Namen.
    private func tileWords(_ dish: Z2BoldDish, hasTwoLines: Bool) -> some View {
        let name: String = hasTwoLines
            ? Z2BoldMealsLayout.balancedName(dish.name, width: nameRoom, measure: { nameWidth($0) }) : dish.name
        return VStack(spacing: 0) {
            Text(verbatim: Z2WholeWords.joined(name))
                .font(.subheadline.weight(.semibold))
                .lineLimit(2, reservesSpace: hasTwoLines)
                .accessibilityLabel(Text(verbatim: dish.name))
            if let detail = dish.detail {
                Text(verbatim: detail).font(.subheadline)
            }
        }
        .foregroundColor(style.primaryText.color)
        .multilineTextAlignment(.center)
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .combine)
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

    /// Kurzer Bildschirm: Teller, Name mit kcal und Plus in einer Zeile.
    private func dishRow(_ dish: Z2BoldDish) -> some View {
        HStack(spacing: style.spacing.m) {
            Z2BoldDishPlate(image: dish.picture(false), name: dish.name, side: Z2BoldMealsLayout.dishRowPlate)
            words(dish, lineLimit: 2)
            Spacer(minLength: 0)
            plus(dish)
        }
        .frame(minHeight: Z2BoldMealsLayout.dishRowHeight)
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

    private func addWords(_ alignment: HorizontalAlignment) -> some View {
        VStack(alignment: alignment, spacing: 0) {
            Text(T("z2b.meals.other")).font(.subheadline.weight(.semibold))
            Text(T("z2b.meals.other.log")).font(.subheadline)
        }
        .foregroundColor(style.primaryText.color)
        .multilineTextAlignment(alignment == .center ? .center : .leading)
        .fixedSize(horizontal: false, vertical: true)
    }

    /// `plate` ist die Höhe des Tellers daneben; `nil`: kein Gericht, der Kreis steht allein.
    private func addTile(_ kind: TodayTimeGroups.Kind, plate: CGFloat?) -> some View {
        let circle: CGFloat = plate == nil ? Z2BoldMealsLayout.addSideAlone : Z2BoldMealsLayout.addSide
        return Button { onAdd(kind) } label: {
            VStack(spacing: style.spacing.s) {
                dashedCircle(circle)
                    .frame(height: plate ?? circle)
                addWords(.center)
            }
            .frame(maxWidth: .infinity, minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T(Z2MealGroups.addA11yKey, T(kind.titleKey)))
    }

    private func addLine(_ kind: TodayTimeGroups.Kind) -> some View {
        Button { onAdd(kind) } label: {
            HStack(spacing: style.spacing.m) {
                dashedCircle(Z2BoldMealsLayout.addRowCircle)
                    .frame(width: Z2BoldMealsLayout.dishRowPlate)
                addWords(.leading)
                Spacer(minLength: 0)
            }
            .frame(minHeight: Z2BoldMealsLayout.addRowHeight)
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
                rowTitle(T("gp370.plan.title"))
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
