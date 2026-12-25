import SwiftUI
import SwiftData
import PhotoCore

/// Bilanz der Woche: Gegessenes gestapelt, Weggeworfenes senkrecht im Rot. Je mehr weggeworfen, desto breiter das Rot.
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

    /// Höchstens zwei Namen, der Rest als Zahl.
    private var wastedText: String {
        var parts = wasted.prefix(2).map(\.name)
        if wasted.count > 2 { parts.append("+\(wasted.count - 2)") }
        return parts.joined(separator: ", ")
    }

    var body: some View {
        let balance = self.balance
        let rot = Kante.bilanzRot(gegessen: balance.usedCount, weggeworfen: balance.wastedCount, breite: Kante.breite)
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Group {
                    Titel(text: title(balance)).padding(.top, 8)
                    Text(balance.usedValue >= 0.5 ? T("balance.week.value", LocalMoney.local(balance.usedValue)) : T("balance.week"))
                        .font(.subheadline).foregroundStyle(Kante.grau).padding(.top, 6)
                }
                .padding(.leading, Kante.rand)
                .padding(.trailing, rot + 8)
                if eaten.isEmpty && wasted.isEmpty {
                    LeeresBrett(wort: T("pantry.used"), text: T("balance.empty"), schwarz: true)
                } else {
                    stack(rot: rot)
                }
                goalRow(rot: rot)
                if Achievements.cookedThisWeek(recipes) < Achievements.weeklyGoal {
                    Button(action: onScan) { Label(T("scan.title"), systemImage: "camera") }
                        .buttonStyle(KantenKnopf(hell: true))
                        .padding(.leading, Kante.rand)
                        .padding(.trailing, rot + 16)
                        .padding(.top, 16)
                }
            }
            .padding(.bottom, 20)
        }
        .background(alignment: .trailing) { Kante.rot.frame(width: rot).accessibilityHidden(true) }
        .seite()
        .sheet(isPresented: $showBadges) { TotalsSheet(recipes: recipes, pantry: pantry).schriftgrenze() }
    }

    private func title(_ balance: Pantry.Balance) -> String {
        balance.usedCount + balance.wastedCount == 0 ? T("balance.none") : T("balance.title", balance.usedCount, balance.wastedCount)
    }

    private func stack(rot: CGFloat) -> some View {
        let eaten = self.eaten
        let platz = Kante.breite - rot - 2 * Kante.rand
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
                    .padding(.top, 6)
                if index < eaten.count - 1 { Brett(dicke: 2) }
            }
            Brett(dicke: 8, farbe: Kante.tinte)
        }
        .frame(maxWidth: .infinity, minHeight: wasted.isEmpty ? 0 : 190, alignment: .bottomLeading)
        .padding(.trailing, rot)
        .overlay(alignment: .trailing) { if rot > 0 { wastedWord(width: rot) } }
        .padding(.top, 36)
    }

    /// Von oben nach unten zu lesen, endet am schwarzen Brett.
    private func wastedWord(width: CGFloat) -> some View {
        GeometryReader { geo in
            Text(wastedText)
                .font(.system(size: min(40, width * 0.72), weight: .semibold))
                .tracking(-0.8)
                .foregroundStyle(Color.white)
                .lineLimit(1)
                .minimumScaleFactor(0.4)
                .frame(width: geo.size.height, height: width, alignment: .trailing)
                .rotationEffect(.degrees(90))
                .position(x: geo.size.width / 2, y: geo.size.height / 2)
        }
        .frame(width: width)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("balance.wasted.spoken", wasted.map(\.name).joined(separator: ", ")))
    }

    private func goalRow(rot: CGFloat) -> some View {
        let done = Achievements.cookedThisWeek(recipes), goal = Achievements.weeklyGoal
        return VStack(spacing: 0) {
            line(T("balance.goal"), T("balance.of", done, goal), chevron: false)
            Linie()
            Button { showBadges = true } label: {
                line(T("progress.badges"), T("balance.of", badges.unlocked.count, badges.all.count), chevron: true)
            }
            .buttonStyle(.plain)
        }
        .padding(.leading, Kante.rand)
        .padding(.trailing, rot + 16)
        .padding(.top, 16)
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
        .frame(minHeight: 56)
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
