import SwiftUI
import SwiftData
import PhotoCore

/// Bilanz: die letzten fünf gewählten Gerichte auf ihren Tellern, ein Haken heißt „passte gut“.
struct RecordView: View {
    @Environment(BadgeStore.self) private var badges
    @Environment(\.dynamicTypeSize) private var schriftgrad
    @State private var profile = DinerProfile(answers: OnboardingStore.load())
    @Query(sort: \Visit.date, order: .reverse) private var visits: [Visit]
    let onScan: () -> Void

    private var recent: [Visit] { Array(MenuInsights.chosen(visits).prefix(5)) }

    var body: some View {
        let recent = self.recent
        let good = MenuInsights.goodChoices(visits)
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    Seitentitel(titel: MenuInsights.recordTitle(good: MenuInsights.goodChoices(recent), of: recent.count))
                        .padding(.horizontal, 24)
                        .padding(.top, 8)
                        .padding(.bottom, 20)
                    if recent.isEmpty {
                        Speiseteller(bild: nil, durchmesser: 96).frame(maxWidth: .infinity).padding(.vertical, 24)
                    } else {
                        plates(recent).padding(.horizontal, 24)
                    }
                    VStack(alignment: .leading, spacing: 0) {
                        if recent.isEmpty {
                            Text(T("record.fit.empty")).font(.body).foregroundStyle(Farbe.tinte).padding(.bottom, 16)
                            Button(T("scan.button"), action: onScan).buttonStyle(.primary).padding(.bottom, 16)
                        }
                        NavigationLink { PathView(onScan: onScan) } label: {
                            Zeile(titel: T("path.good"), wert: T("record.of", min(good, 10), 10))
                        }
                        Haarlinie()
                        NavigationLink { BadgesView() } label: {
                            Zeile(titel: T("record.badges"), wert: T("record.of", badges.unlocked.count, badges.all.count))
                        }
                        Text(recent.contains { $0.beispielbild(profile) != nil } ? T("record.note") + " " + T("record.pictures") : T("record.note"))
                            .font(.footnote)
                            .foregroundStyle(Farbe.neben)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.top, 14)
                    }
                    .buttonStyle(.plain)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 18)
                }
            }
            .seitengrund()
            .toolbar(.hidden, for: .navigationBar)
            .onAppear { profile = DinerProfile(answers: OnboardingStore.load()) }
        }
    }

    /// Das Neueste zuerst: drei Teller nebeneinander, darunter zwei. Bei größter Schrift untereinander.
    @ViewBuilder private func plates(_ recent: [Visit]) -> some View {
        if schriftgrad.isAccessibilitySize {
            VStack(alignment: .leading, spacing: 18) {
                ForEach(recent) { visit in
                    HStack(spacing: 14) {
                        plate(visit, durchmesser: 72)
                        words(visit, alignment: .leading)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .accessibilityElement(children: .combine)
                }
            }
        } else {
            let breite = max((UIScreen.main.bounds.width - 64) / 3, 1)
            VStack(spacing: 22) {
                ForEach(0..<2, id: \.self) { reihe in
                    let teil = reihe == 0 ? Array(recent.prefix(3)) : Array(recent.dropFirst(3))
                    HStack(alignment: .top, spacing: 8) {
                        ForEach(teil) { visit in
                            VStack(spacing: 10) {
                                plate(visit, durchmesser: min(breite - 8, 104))
                                words(visit, alignment: .center)
                            }
                            .frame(width: breite)
                            .accessibilityElement(children: .combine)
                        }
                    }
                    .frame(maxWidth: .infinity)
                }
            }
        }
    }

    private func plate(_ visit: Visit, durchmesser: CGFloat) -> some View {
        Speiseteller(bild: visit.beispielbild(profile), durchmesser: durchmesser, worte: [])
            .overlay(alignment: .topTrailing) {
                if visit.chosenFit >= MenuInsights.goodFit {
                    Haken(groesse: 26).overlay { Circle().strokeBorder(Farbe.grund, lineWidth: 2) }
                }
            }
    }

    private func words(_ visit: Visit, alignment: HorizontalAlignment) -> some View {
        VStack(alignment: alignment, spacing: 1) {
            // Fester Bindestrich: „Falafel-Bowl“ bleibt in einer Zeile.
            Text(visit.plateName.replacingOccurrences(of: "-", with: "\u{2011}")).fontWeight(.semibold).foregroundStyle(Farbe.tinte)
                .minimumScaleFactor(0.75)
            Text(MenuInsights.fitWord(visit.chosenFit).lowercasedFirst).foregroundStyle(Farbe.neben)
        }
        .font(.subheadline)
        .lineLimit(2)
        .multilineTextAlignment(alignment == .center ? .center : .leading)
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityValue(Self.shortDay(visit.date))
    }

    private static func shortDay(_ date: Date) -> String {
        Calendar.current.isDate(date, inSameDayAs: CoreClock.now)
            ? T("date.today").lowercasedFirst
            : date.formatted(.dateTime.day().month(.defaultDigits))
    }
}

/// Dein Weg: Zahlen über alle Besuche und die nächsten Schritte.
struct PathView: View {
    @Query(sort: \Visit.date, order: .reverse) private var visits: [Visit]
    let onScan: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                Seitentitel(titel: T("record.path"))
                VStack(spacing: 12) {
                    Speisezeile(name: T("record.places"), wert: "\(MenuInsights.places(visits).count)")
                    Speisezeile(name: T("record.good"), wert: "\(MenuInsights.goodChoices(visits))")
                    if let fit = MenuInsights.averageFit(visits) {
                        Speisezeile(name: T("record.fit"), wert: MenuInsights.fitWord(fit).lowercasedFirst)
                        Speisezeile(name: T("record.top"), wert: MenuInsights.topPickShare(visits).formatted(.percent.precision(.fractionLength(0))))
                    }
                }
                RoadmapView(steps: milestones)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 24)
        }
        .seitengrund()
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
    }

    private var milestones: [RoadmapStep] {
        let goals: [(String, Bool)] = [
            ("first", !visits.isEmpty),
            ("pick", !MenuInsights.chosen(visits).isEmpty),
            ("waiter", visits.contains { $0.usedWaiterCard }),
            ("places", MenuInsights.places(visits).count >= 3),
            ("good", MenuInsights.goodChoices(visits) >= 10)
        ]
        let current = goals.firstIndex { !$0.1 }
        return goals.enumerated().map { index, goal in
            let state: RoadmapStep.Status = goal.1 ? .done : index == current ? .current : .upcoming
            let canScan = state == .current && (goal.0 == "first" || goal.0 == "places" || goal.0 == "good")
            return RoadmapStep(
                id: goal.0,
                title: T("path.\(goal.0)"),
                detail: T("path.\(goal.0).d"),
                state: state,
                actionTitle: canScan ? T("scan.button") : nil,
                action: canScan ? onScan : nil
            )
        }
    }
}

/// Abzeichen als Liste: erreicht mit Haken, offen mit leerem Kreis.
struct BadgesView: View {
    @Environment(BadgeStore.self) private var badges

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Seitentitel(titel: T("record.badges"), satz: T("record.of", badges.unlocked.count, badges.all.count)).padding(.bottom, 18)
                ForEach(badges.all) { badge in
                    Haarlinie()
                    HStack(alignment: .top, spacing: 14) {
                        Wahlkreis(an: badges.isUnlocked(badge.id))
                        VStack(alignment: .leading, spacing: 2) {
                            Text(badge.title).font(.body.weight(.semibold)).foregroundStyle(Farbe.tinte)
                            Text(badge.detail).font(.body).foregroundStyle(Farbe.neben)
                        }
                        .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(.vertical, 12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .accessibilityElement(children: .combine)
                    .accessibilityValue(T(badges.isUnlocked(badge.id) ? "badge.done" : "badge.open"))
                }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 24)
        }
        .seitengrund()
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
    }
}
