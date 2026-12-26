import SwiftUI
import SwiftData
import PhotoCore

/// Bilanz der Woche: Gegessenes liegt auf dem schwarzen Brett, Weggeworfenes kippt darunter ins Grau. Das Grau ist so breit wie sein
/// Anteil. Hauptsache ist die Überschrift mit den Zahlen.
struct BalanceView: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(BadgeStore.self) private var badges
    @Query private var recipes: [SavedRecipe]
    @Query private var pantry: [PantryItem]
    let onScan: () -> Void
    @State private var showBadges = false
    @ScaledMetric(relativeTo: .title2) private var wordSize: CGFloat = 21
    @ScaledMetric(relativeTo: .title2) private var wordFactor: CGFloat = 1

    private var balance: Pantry.Balance { Pantry.balanceThisWeek(pantry) }
    private var isLarge: Bool { typeSize.isAccessibilitySize }

    private func thisWeek(_ date: Date?) -> Bool {
        guard let date else { return false }
        return Calendar.current.isDate(date, equalTo: .now, toGranularity: .weekOfYear)
    }

    /// Neuestes oben.
    private var eaten: [PantryItem] {
        pantry.filter { thisWeek($0.usedAt) }.sorted { ($0.usedAt ?? .distantPast) > ($1.usedAt ?? .distantPast) }
    }

    /// Das Wertvollste (geschätzt) zuerst, bei gleichem Wert das Neueste.
    private var wasted: [PantryItem] {
        let thrown = pantry.filter { $0.usedAt == nil && thisWeek($0.discardedAt) }
        return thrown.sorted { a, b in
            if a.estValue != b.estValue { return a.estValue > b.estValue }
            return (a.discardedAt ?? .distantPast) > (b.discardedAt ?? .distantPast)
        }
    }

    var body: some View {
        let balance = self.balance
        let share = Kante.bilanzRot(gegessen: balance.usedCount, weggeworfen: balance.wastedCount, breite: Kante.breite)
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Group {
                    Titel(text: title(balance), size: isLarge ? 32 : 38).padding(.top, 8)
                    Text(balance.usedValue >= 0.5 ? T("balance.week.value", LocalMoney.local(balance.usedValue)) : T("balance.week"))
                        .font(.subheadline).foregroundStyle(Kante.grau).padding(.top, 6)
                }
                .padding(.horizontal, Kante.rand)
                if eaten.isEmpty && wasted.isEmpty {
                    LeeresBrett(wort: T("pantry.used"), text: T("balance.empty"), schwarz: true)
                } else {
                    stack(share)
                    if !wasted.isEmpty { wastedWords(share) }
                }
                goalRow
                if isLarge, showsScan { scanButton.padding(.top, 16) }
            }
            .padding(.bottom, 20)
        }
        .seite()
        // Steht fest über der Leiste, sonst ragt nur ein Streifen davon ins Bild.
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if !isLarge, showsScan {
                scanButton.padding(.vertical, 12).background(Kante.grund)
            } else {
                // Kein fester Knopf: Der Text läuft weich unter die Leiste.
                Kante.grund.frame(height: 1).weicherRand(true).accessibilityHidden(true)
            }
        }
        .sheet(isPresented: $showBadges) { TotalsSheet(recipes: recipes, pantry: pantry).schriftgrenze() }
    }

    private var showsScan: Bool { Achievements.cookedThisWeek(recipes) < Achievements.weeklyGoal }

    private var scanButton: some View {
        Button(action: onScan) { Label(T("scan.title"), systemImage: "camera") }
            .buttonStyle(KantenKnopf(hell: true))
            .padding(.horizontal, Kante.rand)
    }

    private func title(_ balance: Pantry.Balance) -> String {
        balance.usedCount + balance.wastedCount == 0 ? T("balance.none") : T("balance.title", balance.usedCount, balance.wastedCount)
    }

    /// Gegessenes als Fließtext auf dem schwarzen Brett. Der graue Teil des Bretts ist der Anteil des Weggeworfenen.
    private func stack(_ share: CGFloat) -> some View {
        let eaten = self.eaten
        return VStack(alignment: .leading, spacing: 0) {
            if eaten.isEmpty {
                Text(T("balance.empty")).foregroundStyle(Kante.grau)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, Kante.rand)
            } else {
                // So breit wie ein Leerzeichen; den Zeilenabstand gibt `eatenWord` dazu.
                FlowLayout(spacing: isLarge ? 7 : 4) {
                    ForEach(eaten, id: \.persistentModelID) { item in
                        eatenWord(item, isLast: item.persistentModelID == eaten.last?.persistentModelID)
                    }
                }
                .padding(.horizontal, Kante.rand)
            }
            // Ohne Gegessenes gibt es kein Schwarz auf dem Brett.
            Brett(dicke: 12, farbe: eaten.isEmpty ? Kante.brett : Kante.tinte)
                .overlay(alignment: .trailing) { Kante.brett.frame(width: share) }
                .accessibilityHidden(true)
                .padding(.top, 14)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 24)
    }

    private func eatenWord(_ item: PantryItem, isLast: Bool) -> some View {
        let size = Kante.passend(item.name + ",", wordSize, platz: Kante.breite - 2 * Kante.rand)
        return Text(isLast ? item.name : item.name + ",")
            .font(.system(size: size)).tracking(-0.025 * size)
            .padding(.vertical, 2)
            .contentShape(Rectangle())
            .modifier(EntryActions(item: item, label: item.name + ", " + T("pantry.used")))
    }

    /// Unter dem Brett: Jedes weggeworfene Lebensmittel kippt über die Kante ins Grau, das Wertvollste zuerst und am größten.
    private func wastedWords(_ share: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            if !isLarge {
                // Direkt am Grau, über dem Namen, der hineinkippt: Wort und Name gehören zusammen.
                Text(T("pantry.wasted")).font(.subheadline).foregroundStyle(Kante.grau)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .frame(maxWidth: .infinity, alignment: .trailing)
                    .padding(.leading, Kante.rand)
                    .padding(.trailing, share + 12)
                    .padding(.top, 12)
                    .accessibilityHidden(true)
            }
            ForEach(Array(wasted.enumerated()), id: \.element.persistentModelID) { index, item in
                wastedWord(item, index: index, share: share)
                    .modifier(EntryActions(item: item, label: T("balance.wasted.spoken", item.name)))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(alignment: .trailing) {
            if !isLarge { Kante.brett.frame(width: share).accessibilityHidden(true) }
        }
    }

    @ViewBuilder
    private func wastedWord(_ item: PantryItem, index: Int, share: CGFloat) -> some View {
        let isFirst = index == 0
        if isLarge {
            // Größte Schrift: Der Name steht gerade und ganz im Seitenrand, „Weggeworfen“ im Grau darunter, erst dann die Linie.
            FachZeile(name: item.name, rechts: T("pantry.wasted"), haupt: isFirst ? 28 : nil, rot: true,
                      feld: Kante.brett, imFeld: Kante.tinte)
        } else {
            KippFach(name: item.name, groesse: Kante.bilanzGroesse(platz: index) * wordFactor, kante: share,
                     grad: isFirst ? 8 : 6, brett: isFirst ? 4 : 1, oben: isFirst ? 14 : 16, istGrau: true)
        }
    }

    private var goalRow: some View {
        let done = Achievements.cookedThisWeek(recipes), goal = Achievements.weeklyGoal
        return VStack(spacing: 0) {
            VStack(spacing: 0) {
                line(T("balance.goal"), T("balance.of", done, goal), chevron: false)
                if !isLarge { goalFields(goal).padding(.bottom, 16) }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(goalSpoken(done, goal))
            Linie()
            Button { showBadges = true } label: {
                line(T("progress.badges"), T("balance.of", badges.unlocked.count, badges.all.count), chevron: true)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, Kante.rand)
        .padding(.top, isLarge ? 24 : 8)
    }

    /// Diese Woche gekocht, das Älteste zuerst.
    private var cookedThisWeek: [SavedRecipe] {
        let cooked = recipes.filter { thisWeek($0.cookedAt) }
        return cooked.sorted { ($0.cookedAt ?? .distantPast) < ($1.cookedAt ?? .distantPast) }
    }

    private func goalSpoken(_ done: Int, _ goal: Int) -> String {
        let parts = [T("balance.goal"), T("balance.of", done, goal)] + cookedThisWeek.map(\.title)
        return parts.joined(separator: ", ")
    }

    /// Ein Feld je Gericht des Wochenziels: gekocht mit Foto auf schwarzem Brett, offen als leerer Umriss. Mehr als drei stehen in zwei Reihen.
    private func goalFields(_ goal: Int) -> some View {
        let cooked = Array(cookedThisWeek.suffix(goal))
        let column = GridItem(.flexible(), spacing: 8, alignment: .top)
        let columns = Array(repeating: column, count: min(max(goal, 1), 3))
        return LazyVGrid(columns: columns, alignment: .leading, spacing: 12) {
            ForEach(0..<max(goal, 1), id: \.self) { index in
                goalField(index < cooked.count ? cooked[index] : nil)
            }
        }
    }

    @ViewBuilder
    private func goalField(_ recipe: SavedRecipe?) -> some View {
        let hoehe: CGFloat = 116
        if let recipe {
            VStack(alignment: .leading, spacing: 0) {
                if let datei = recipe.idea.flatMap({ Beispielbild.datei($0) }) {
                    GerichtFoto(datei: datei, hoehe: hoehe, klein: true)
                } else {
                    // Ohne passendes Bild bleibt das Feld ruhig grau, der Name darunter sagt, was es war.
                    Kante.flaeche.frame(height: hoehe)
                }
                Brett(farbe: Kante.tinte)
                Text(recipe.title).font(.footnote).lineLimit(2).minimumScaleFactor(0.8)
                    .multilineTextAlignment(.leading)
                    .padding(.top, 6)
            }
        } else {
            VStack(spacing: 0) {
                Rectangle().strokeBorder(Kante.brett, lineWidth: 1).frame(height: hoehe)
                Brett()
            }
        }
    }

    private func line(_ title: String, _ value: String, chevron: Bool) -> some View {
        let layout = isLarge ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2)) : AnyLayout(HStackLayout(spacing: 8))
        return layout {
            Text(title).frame(maxWidth: .infinity, alignment: .leading)
            HStack(spacing: 6) {
                Text(value)
                if chevron { Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).accessibilityHidden(true) }
            }
            .foregroundStyle(Kante.grau)
        }
        .frame(minHeight: 48)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

/// Ein Eintrag der Bilanz: langes Drücken löscht ihn, für VoiceOver als Aktion.
private struct EntryActions: ViewModifier {
    @Environment(\.modelContext) private var context
    let item: PantryItem
    let label: String

    func body(content: Content) -> some View {
        content
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(label)
            .accessibilityAction(named: Text(T("balance.delete"))) { delete() }
            .contextMenu {
                Button(role: .destructive) { delete() } label: { Label(T("balance.delete"), systemImage: "trash") }
            }
    }

    private func delete() {
        withAnimation { context.delete(item) }
        PantryActions.save(context)
    }
}

/// Abzeichen und alles seit dem ersten Tag.
private struct TotalsSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(BadgeStore.self) private var badges
    let recipes: [SavedRecipe]
    let pantry: [PantryItem]

    var body: some View {
        let cooked = recipes.filter { $0.cookedAt != nil }
        let total = Pantry.balance(pantry)
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .top) {
                    Titel(text: T("progress.badges"))
                    Spacer(minLength: 12)
                    RunderKnopf(symbol: "xmark", label: T("common.close")) { dismiss() }
                }
                BadgeGrid(store: badges).padding(.top, 20)
                Text(T("balance.total")).font(.title3.weight(.semibold)).padding(.top, 30).padding(.bottom, 6).accessibilityAddTraits(.isHeader)
                line(T("progress.cooked"), "\(cooked.count)")
                line(T("progress.streak"), streak(Streaks.compute(dates: cooked.compactMap(\.cookedAt)).best))
                line(T("progress.rescued"), "\(cooked.reduce(0) { $0 + ($1.idea?.uses.count ?? 0) })")
                line(T("balance.eaten"), "\(total.usedCount)")
                line(T("pantry.wasted"), "\(total.wastedCount)")
                if total.usedCount + total.wastedCount > 0 {
                    line(T("balance.rate"), total.rescueRate.formatted(.percent.precision(.fractionLength(0))))
                }
                if total.usedValue > 0 { line(T("balance.value"), LocalMoney.local(total.usedValue)) }
            }
            .padding(Kante.rand)
        }
        .foregroundStyle(Kante.tinte)
        .background(Kante.grund.ignoresSafeArea())
    }

    private func streak(_ days: Int) -> String { days == 1 ? T("balance.day.one") : T("balance.days", days) }

    private func line(_ title: String, _ value: String) -> some View {
        VStack(spacing: 0) {
            Linie()
            HStack(spacing: 12) {
                Text(title)
                Spacer(minLength: 0)
                Text(value).foregroundStyle(Kante.grau).monospacedDigit()
            }
            .frame(minHeight: 50)
        }
        .accessibilityElement(children: .combine)
    }
}
