import SwiftUI
import SwiftData
import PhotoCore

/// Bilanz: die letzten fünf gewählten Gerichte auf dem gedeckten Tisch, ein Tipp öffnet den Besuch, darunter dieselben als Zeilen; ein Haken heißt „passte gut“.
struct RecordView: View {
    @Environment(BadgeStore.self) private var badges
    @Environment(\.heute) private var heute
    @State private var profile = DinerProfile(answers: OnboardingStore.load())
    @Query(sort: \Visit.date, order: .reverse) private var visits: [Visit]
    let onScan: () -> Void

    private var recent: [Visit] { Array(MenuInsights.rated(visits).prefix(5)) }

    var body: some View {
        // Um Mitternacht neu zeichnen: aus „heute“ wird ein Datum.
        let _ = heute
        let recent = self.recent
        let good = MenuInsights.goodChoices(visits)
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    Seitentitel(titel: MenuInsights.recordTitle(good: MenuInsights.goodChoices(recent), of: recent.count))
                        .padding(.horizontal, 24)
                        .padding(.top, 8)
                        .padding(.bottom, 20)
                    plates(recent)
                    VStack(alignment: .leading, spacing: 0) {
                        if recent.isEmpty {
                            Text(T("record.fit.empty")).font(.body).foregroundStyle(Farbe.tinte).padding(.bottom, 16)
                            Button(T("scan.button"), action: onScan).buttonStyle(.primary).padding(.bottom, 16)
                        } else {
                            // VoiceOver liest dasselbe schon auf den Tellern.
                            ForEach(recent) { line($0) }
                                .padding(.vertical, 7)
                                .accessibilityHidden(true)
                            Spacer().frame(height: 8)
                        }
                        NavigationLink { PathView(onScan: onScan) } label: {
                            Zeile(titel: T("path.good"), wert: T("record.of", min(good, 10), 10))
                        }
                        Haarlinie()
                        NavigationLink { BadgesView() } label: {
                            Zeile(titel: T("record.badges"), wert: T("record.of", badges.unlocked.count, badges.all.count))
                        }
                        Text(hatBilder(recent) ? T("record.note") + " " + T("bild.hinweis") : T("record.note"))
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
            .weicheUnterkante()
            .seitengrund()
            .toolbar(.hidden, for: .navigationBar)
            .onAppear { profile = DinerProfile(answers: OnboardingStore.load()) }
        }
    }

    private func hatBilder(_ recent: [Visit]) -> Bool { recent.contains { $0.beispielbild(profile) != nil } }

    /// Fünf Teller in zwei Reihen, das Neueste zuerst; noch freie Plätze sind leer gedeckt.
    private func plates(_ recent: [Visit]) -> some View {
        ZStack {
            Tischtuch()
            VStack(spacing: 10) {
                plateRow(recent, 0..<3)
                plateRow(recent, 3..<5)
            }
        }
        .frame(height: Tischmass.hoehe)
        .clipped()
    }

    private func plateRow(_ recent: [Visit], _ plaetze: Range<Int>) -> some View {
        HStack(spacing: 28) {
            ForEach(plaetze, id: \.self) { index in
                if index < recent.count {
                    plate(recent[index])
                } else {
                    Teller(durchmesser: Self.tellerbreite) { EmptyView() }.accessibilityHidden(true)
                }
            }
        }
    }

    private static let tellerbreite: CGFloat = 83

    /// Ohne Beispielbild steht der Name des Gerichts auf dem Teller.
    private func plate(_ visit: Visit) -> some View {
        let passt = visit.chosenFit >= MenuInsights.goodFit
        return NavigationLink { VisitDetailView(visit: visit) } label: {
            Speiseteller(bild: visit.beispielbild(profile), durchmesser: Self.tellerbreite, worte: [visit.plateName], schriftanteil: 0.15)
                .overlay(alignment: .topTrailing) {
                    if passt { Tellerhaken(groesse: 24).offset(x: 2, y: -2) }
                }
                .contentShape(Circle())
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(Self.plateLabel(visit))
        }
        .buttonStyle(.plain)
    }

    private func line(_ visit: Visit) -> some View {
        Speisezeile(name: visit.plateName, zusatz: Self.shortDay(visit.date), wert: MenuInsights.fitWord(visit.chosenFit).lowercasedFirst,
                    leise: visit.chosenFit < MenuInsights.goodFit)
            // In der allergrößten Schrift bräche ein langer Name mitten im Wort.
            .dynamicTypeSize(...DynamicTypeSize.accessibility3)
    }

    private static func plateLabel(_ visit: Visit) -> String {
        let passung = MenuInsights.fitWord(visit.chosenFit).lowercasedFirst
        return [visit.plateName, shortDay(visit.date), passung].joined(separator: ", ")
    }

    private static func shortDay(_ date: Date) -> String {
        Calendar.current.isDate(date, inSameDayAs: CoreClock.now)
            ? T("date.today").lowercasedFirst
            : date.formatted(Date.FormatStyle.dateTime.day().month(.defaultDigits).locale(AppLanguageChoice.locale))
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
                        Speisezeile(name: T("record.top"), wert: MenuInsights.topPickShare(visits).formatted(.percent.precision(.fractionLength(0)).locale(AppLanguageChoice.locale)))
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
