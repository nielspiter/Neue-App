import SwiftUI
import SwiftData
import PhotoCore

/// Bilanz der Woche: Gegessenes gestapelt, Weggeworfenes darunter im Rot. Das Brett dazwischen zeigt den Anteil.
struct BalanceView: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(BadgeStore.self) private var badges
    @Query private var recipes: [SavedRecipe]
    @Query private var pantry: [PantryItem]
    let onScan: () -> Void
    @State private var showBadges = false
    @ScaledMetric(relativeTo: .largeTitle) private var wordSize: CGFloat = 43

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

    private var wasted: [PantryItem] {
        pantry.filter { $0.usedAt == nil && thisWeek($0.discardedAt) }.sorted { ($0.discardedAt ?? .distantPast) > ($1.discardedAt ?? .distantPast) }
    }

    var body: some View {
        let balance = self.balance
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Group {
                    Titel(text: title(balance)).padding(.top, 8)
                    Text(balance.usedValue >= 0.5 ? T("balance.week.value", LocalMoney.local(balance.usedValue)) : T("balance.week"))
                        .font(.subheadline).foregroundStyle(Kante.grau).padding(.top, 6)
                }
                .padding(.horizontal, Kante.rand)
                if eaten.isEmpty && wasted.isEmpty {
                    LeeresBrett(wort: T("pantry.used"), text: T("balance.empty"), schwarz: true)
                } else {
                    stack(balance)
                    if !wasted.isEmpty { wastedRows }
                }
                goalRow
                if isLarge, showsScan { scanButton.padding(.top, 16) }
            }
            .padding(.bottom, 20)
        }
        .seite()
        // Steht fest über der Leiste, sonst ragt nur ein Streifen davon ins Bild.
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if !isLarge, showsScan { scanButton.padding(.vertical, 12).background(Kante.grund) }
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

    private func stack(_ balance: Pantry.Balance) -> some View {
        let eaten = self.eaten
        let platz = Kante.breite - 2 * Kante.rand
        // Ohne Gegessenes gibt es kein Schwarz auf dem Brett.
        let rot = eaten.isEmpty ? Kante.breite
            : Kante.bilanzRot(gegessen: balance.usedCount, weggeworfen: balance.wastedCount, breite: Kante.breite)
        return VStack(alignment: .leading, spacing: 0) {
            if eaten.isEmpty {
                Text(T("balance.empty")).foregroundStyle(Kante.grau)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, Kante.rand)
                    .padding(.bottom, 16)
            }
            ForEach(Array(eaten.enumerated()), id: \.element.persistentModelID) { index, item in
                let size = Kante.passend(item.name, wordSize, platz: platz)
                Text(item.name)
                    .font(.system(size: size, weight: .semibold)).tracking(-0.025 * size)
                    .lineLimit(isLarge ? 3 : 1)
                    .minimumScaleFactor(0.55)
                    .padding(.horizontal, Kante.rand)
                    .padding(.top, 2)
                if index < eaten.count - 1 { Brett(dicke: 2) }
            }
            Brett(dicke: 12, farbe: Kante.tinte).overlay(alignment: .trailing) { Kante.rot.frame(width: rot) }.accessibilityHidden(true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 20)
    }

    /// Direkt unter dem Brett, waagerecht: je Weggeworfenes eine Zeile, so hoch wie die Zeilen des Gegessenen darüber.
    private var wastedRows: some View {
        let platz = Kante.breite - 2 * Kante.rand
        let layout = isLarge ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0))
            : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 12))
        return VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(wasted.enumerated()), id: \.element.persistentModelID) { index, item in
                let size = Kante.passend(item.name, wordSize, platz: platz)
                layout {
                    Text(item.name)
                        .font(.system(size: size, weight: .semibold)).tracking(-0.025 * size)
                        .lineLimit(isLarge ? 3 : 1)
                        .minimumScaleFactor(0.55)
                    if index == 0 {
                        if !isLarge { Spacer(minLength: 0) }
                        Text(T("pantry.wasted")).font(.body.weight(.semibold)).fixedSize(horizontal: !isLarge, vertical: true)
                    }
                }
                .padding(.vertical, 4)
            }
        }
        .foregroundStyle(Color.white)
        .padding(.horizontal, Kante.rand)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Kante.rot)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("balance.wasted.spoken", wasted.map(\.name).joined(separator: ", ")))
    }

    private var goalRow: some View {
        let done = Achievements.cookedThisWeek(recipes), goal = Achievements.weeklyGoal
        return VStack(spacing: 0) {
            line(T("balance.goal"), T("balance.of", done, goal), chevron: false)
            Linie()
            Button { showBadges = true } label: {
                line(T("progress.badges"), T("balance.of", badges.unlocked.count, badges.all.count), chevron: true)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, Kante.rand)
        .padding(.top, 8)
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
