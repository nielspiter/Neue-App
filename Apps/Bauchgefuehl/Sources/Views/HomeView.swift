import SwiftUI
import SwiftData
import PhotoCore

/// Heute im Grundstil „Mutterpass“: Woche riesig, Wochen-Streifen (Gravidogramm), Maßband, nächster Termin als Stempel,
/// Schnellwege als nummerierte Liste; darunter Folsäure/Jod, Koffein, letzte Prüfungen.
struct HomeView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \FoodCheck.date, order: .reverse) private var checks: [FoodCheck]
    @Query(sort: \CaffeineEntry.date, order: .reverse) private var caffeine: [CaffeineEntry]
    @Query(sort: \Appointment.date) private var appointments: [Appointment]
    @AppStorage(Pregnancy.dueKey) private var dueRaw: Double = 0
    @State private var supplementTick = 0

    let onScan: () -> Void
    let onShowHistory: () -> Void
    let onShowLexicon: () -> Void
    let onShowProfile: () -> Void
    let onOpen: (FoodCheck) -> Void

    private var due: Date? { dueRaw > 0 ? Date(timeIntervalSince1970: dueRaw) : nil }
    private var caffeineToday: Int { Caffeine.total(caffeine) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    if let due {
                        let progress = Pregnancy.progress(due: due)
                        let info = WeekInfo.info(for: progress.week)
                        passHeader(due: due, progress: progress)
                        GravidogramStrip(week: progress.week)
                        babyField(info)
                    } else {
                        noDue
                    }
                    scanEntry
                    nextAppointment
                    quickRows
                    supplementCard
                    caffeineCard
                    if !checks.isEmpty { recentCard }
                    scanCard
                    roadmap
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 12)
            }
            .scrollIndicators(.hidden)
            .background(Pass.background.ignoresSafeArea())
            .navigationTitle(T("tab.home"))
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    // MARK: Kopf wie im Mutterpass (Platz 1 „Mutterpass“, entwuerfe/platz1-neu.html)

    /// Datum als Feldname, Termin als Stempel, darunter die Woche riesig („23+4“).
    private func passHeader(due: Date, progress: (week: Int, day: Int)) -> some View {
        let left = max(Pregnancy.daysUntilDue(due), 0)
        return VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .center) {
                PassCaption(Date.now.formatted(.dateTime.weekday(.abbreviated).day().month(.wide).locale(AppLanguage.locale)))
                Spacer(minLength: 8)
                Button(action: onShowProfile) {
                    PassStamp(T("home.duedate", due.formatted(.dateTime.day().month(.wide).locale(AppLanguage.locale))))
                }
                .buttonStyle(.plain)
                .accessibilityHint(T("home.editdue"))
            }
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .lastTextBaseline, spacing: 10) {
                    weekNumber(progress)
                    weekSide(left)
                }
                VStack(alignment: .leading, spacing: 4) {
                    weekNumber(progress)
                    weekSide(left)
                }
            }
        }
    }

    private func weekNumber(_ progress: (week: Int, day: Int)) -> some View {
        (Text("\(progress.week)").foregroundColor(Pass.ink)
         + Text("+\(progress.day)").font(Pass.number(50)).foregroundColor(Pass.stamp))
            .font(Pass.number(96))
            .tracking(-2)
            .lineLimit(1)
            .minimumScaleFactor(0.5)
            .accessibilityLabel(Pregnancy.label(week: progress.week, day: progress.day))
    }

    private func weekSide(_ left: Int) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            PassCaption(T("home.week.caption"))
            Text(T("home.daysleft", left)).font(Pass.body(15, bold: true)).foregroundStyle(Pass.ink)
        }
    }

    private var noDue: some View {
        PassField {
            Text(T("home.nodue.title")).font(Pass.head(24)).foregroundStyle(Pass.ink)
            Button(T("home.nodue.button"), action: onShowProfile)
                .font(Pass.body(16, bold: true))
                .foregroundStyle(Pass.stamp)
        }
    }

    /// Maßband statt Obst-Bild: Länge, Gewicht, Vergleich.
    private func babyField(_ info: WeekInfo) -> some View {
        PassField {
            PassCaption(T("home.baby.today"))
            Text(info.measures).font(Pass.body(17, bold: true)).foregroundStyle(Pass.ink)
            Text(T("home.baby.like", info.size)).font(Pass.body(14)).foregroundStyle(Pass.mute)
        }
        .accessibilityElement(children: .combine)
    }

    // MARK: Nächster Termin als Stempel

    private var nextAppointment: some View {
        let start = Calendar.current.startOfDay(for: .now)
        let next = appointments.first { $0.date >= start }
        let days = next.map { Calendar.current.dateComponents([.day], from: start, to: Calendar.current.startOfDay(for: $0.date)).day ?? 0 } ?? 0
        return VStack(alignment: .leading, spacing: 4) {
            PassRule()
            HStack {
                PassCaption(T("home.next"))
                Spacer()
                if next != nil {
                    PassStamp(days == 0 ? T("home.next.today") : T("home.next.in", days), angle: 3)
                }
            }
            .padding(.top, 8)
            NavigationLink { AppointmentsView() } label: {
                VStack(alignment: .leading, spacing: 2) {
                    if let next {
                        Text(T("appt.\(next.kindRaw)") + ", " + next.date.formatted(.dateTime.weekday(.abbreviated).day().month(.twoDigits).hour().minute().locale(AppLanguage.locale)))
                            .font(Pass.head(21, relativeTo: .title3)).foregroundStyle(Pass.ink)
                        if !next.note.isEmpty {
                            Text(next.note).font(Pass.body(14)).foregroundStyle(Pass.mute).lineLimit(2)
                        }
                    } else {
                        Text(T("home.next.none")).font(Pass.body(16, bold: true)).foregroundStyle(Pass.stamp)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .buttonStyle(.plain)
        }
    }

    // MARK: Hauptaufgabe sichtbar: Essen prüfen als feine Karte (Blindtest echte Fotos)

    private var scanEntry: some View {
        Button(action: onScan) {
            HStack(spacing: 14) {
                Image(systemName: "camera.fill")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(Color.white)
                    .frame(width: 44, height: 44)
                    .background(Pass.stamp, in: Circle())
                VStack(alignment: .leading, spacing: 2) {
                    Text(T("home.scan.title")).font(Pass.head(17, relativeTo: .headline)).foregroundStyle(Pass.ink)
                    Text(T("home.scan.short")).font(Pass.body(14, relativeTo: .subheadline)).foregroundStyle(Pass.mute)
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right").font(.system(size: 13, weight: .semibold)).foregroundStyle(Pass.mute.opacity(0.5))
            }
            .padding(14)
            .background(Pass.paper, in: RoundedRectangle(cornerRadius: Pass.corner, style: .continuous))
            .shadow(color: .black.opacity(0.05), radius: 8, y: 4)
        }
        .buttonStyle(.plain)
    }

    // MARK: Schnellwege (zwei, der Rest liegt unter Werkzeuge)

    private var quickRows: some View {
        VStack(spacing: 0) {
            PassRule()
            NavigationLink { KickCounterView() } label: { PassRow(number: "shoeprints.fill", title: T("tool.kicks")) }
            PassRule(strong: false)
            NavigationLink { ContractionTimerView() } label: { PassRow(number: "stopwatch", title: T("tool.contractions")) }
            PassRule(strong: false)
        }
        .buttonStyle(.plain)
    }

    private func thisWeek(_ info: WeekInfo) -> some View {
        Card {
            VStack(alignment: .leading, spacing: 10) {
                Text(T("home.thisweek")).font(theme.heading(.headline))
                Label { Text(info.baby) } icon: { Image(systemName: "heart.fill").foregroundStyle(theme.accent) }
                    .font(theme.font(.subheadline))
                Label { Text(info.you) } icon: { Image(systemName: "person.fill").foregroundStyle(theme.accent) }
                    .font(theme.font(.subheadline))
                Label { Text(info.tip) } icon: { Image(systemName: "lightbulb.fill").foregroundStyle(theme.accentSecondary) }
                    .font(theme.font(.subheadline))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    // MARK: Prüfen

    private var scanCard: some View {
        Card {
            VStack(alignment: .center, spacing: 12) {
                HStack(spacing: 10) {
                    TrafficLight(verdict: .ok, size: 14)
                    Text(T("home.scan.title")).font(theme.heading(.title3))
                }
                Text(T("home.scan.body"))
                    .font(theme.font(.subheadline))
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                // Das Foto startet nur der runde Knopf in der Menüleiste (kein doppelter Hauptknopf).
                Button(action: onShowLexicon) {
                    Label(T("home.lexicon.button"), systemImage: "magnifyingglass")
                }
                .buttonStyle(.secondary)
            }
            .frame(maxWidth: .infinity)
        }
    }

    // MARK: Koffein

    private var caffeineCard: some View {
        Card {
            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .firstTextBaseline) {
                    Label(T("home.caffeine.title"), systemImage: "cup.and.saucer.fill")
                        .font(theme.heading(.headline))
                    Spacer()
                    Text(T("home.caffeine.value", caffeineToday, Caffeine.dailyLimit))
                        .font(theme.font(.subheadline, weight: .semibold))
                        .monospacedDigit()
                        .foregroundStyle(caffeineToday > Caffeine.dailyLimit ? Verdict.avoid.color : .primary)
                }
                CaffeineBar(today: caffeineToday)
                Text(caffeineHint)
                    .font(theme.font(.footnote))
                    .foregroundStyle(.secondary)
                Text(T("home.caffeine.source"))
                    .font(theme.font(.caption2))
                    .foregroundStyle(.tertiary)
                ScrollView(.horizontal) {
                    HStack(spacing: 8) {
                        ForEach(Caffeine.Drink.allCases) { drink in
                            Button { add(drink) } label: {
                                VStack(spacing: 4) {
                                    Image(systemName: drink.symbol).font(.title3)
                                    Text(T("drink.\(drink.rawValue)")).font(theme.font(.caption, weight: .semibold)).lineLimit(1)
                                    Text(T("mg.value", drink.mg)).font(theme.font(.caption2)).foregroundStyle(.secondary)
                                }
                                .frame(width: 86, height: 78)
                                .background(theme.accent.opacity(0.08), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel(T("drink.add.a11y", T("drink.\(drink.rawValue)"), drink.mg))
                        }
                    }
                }
                .scrollIndicators(.hidden)
                if let last = caffeine.first, Calendar.current.isDateInToday(last.date) {
                    Button(T("home.caffeine.undo"), systemImage: "arrow.uturn.backward") {
                        context.delete(last)
                        try? context.save()
                    }
                    .font(theme.font(.footnote, weight: .semibold))
                }
            }
        }
    }

    private var caffeineHint: String {
        if caffeineToday > Caffeine.dailyLimit { return T("home.caffeine.over") }
        if caffeineToday == 0 { return T("home.caffeine.none") }
        return T("home.caffeine.left", Caffeine.dailyLimit - caffeineToday)
    }

    private func add(_ drink: Caffeine.Drink) {
        Haptics.tick()
        context.insert(CaffeineEntry(mg: drink.mg, kind: drink.rawValue))
        try? context.save()
        Achievements.evaluate(context: context, badges: badges)
    }

    // MARK: Folsäure und Jod

    private var supplementCard: some View {
        let _ = supplementTick
        let taken = SupplementLog.isTaken()
        let streak = SupplementLog.streak()
        return Card {
            HStack(spacing: 14) {
                Button {
                    SupplementLog.toggle()
                    supplementTick += 1
                    Haptics.tick()
                    Achievements.evaluate(context: context, badges: badges)
                } label: {
                    Image(systemName: taken ? "checkmark.circle.fill" : "circle")
                        .font(.system(size: 40))
                        .foregroundStyle(taken ? Verdict.ok.color : theme.accent)
                }
                .accessibilityLabel(taken ? T("home.supplement.undo") : T("home.supplement.mark"))
                VStack(alignment: .leading, spacing: 3) {
                    Text(T("home.supplement.title")).font(theme.heading(.headline))
                    Text(taken ? T("home.supplement.done") : T("home.supplement.open"))
                        .font(theme.font(.subheadline))
                        .foregroundStyle(.secondary)
                    if streak.current > 1 {
                        Text(T("home.supplement.streak", streak.current))
                            .font(theme.font(.caption, weight: .semibold))
                            .foregroundStyle(theme.accent)
                    }
                }
                Spacer(minLength: 0)
            }
        }
    }

    // MARK: Zuletzt geprüft

    private var recentCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionHeader(T("home.recent"), trailing: nil)
            Card(padding: 6) {
                VStack(spacing: 0) {
                    ForEach(Array(checks.prefix(3).enumerated()), id: \.element.id) { index, check in
                        Button { onOpen(check) } label: {
                            HStack(spacing: 12) {
                                VerdictDot(verdict: check.verdict, size: 30)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(check.dishName.isEmpty ? T("history.unnamed") : check.dishName)
                                        .font(theme.font(.body, weight: .semibold))
                                        .foregroundStyle(.primary)
                                        .lineLimit(1)
                                    Text(check.date.formatted(.relative(presentation: .named).locale(AppLanguage.locale)))
                                        .font(theme.font(.caption))
                                        .foregroundStyle(.secondary)
                                }
                                Spacer()
                                VerdictTag(verdict: check.verdict)
                            }
                            .padding(10)
                        }
                        .buttonStyle(.plain)
                        if index < min(checks.count, 3) - 1 { Divider().padding(.leading, 52) }
                    }
                }
            }
            Button(T("home.recent.all"), action: onShowHistory)
                .font(theme.font(.subheadline, weight: .semibold))
        }
    }

    // MARK: Weg durch die Drittel

    private var roadmap: some View {
        let week = due.map { Pregnancy.progress(due: $0).week }
        let current = week.map { Pregnancy.trimester(week: $0) } ?? 1
        func state(_ trimester: Int) -> RoadmapStep.Status {
            trimester < current ? .done : (trimester == current ? .current : .upcoming)
        }
        let steps: [RoadmapStep] = [1, 2, 3].map { trimester in
            RoadmapStep(
                id: "t\(trimester)", title: T("road.t\(trimester)"), detail: T("road.t\(trimester).d"), state: state(trimester),
                actionTitle: trimester == current ? T("road.action") : nil,
                action: trimester == current ? onShowLexicon : nil
            )
        } + [RoadmapStep(id: "after", title: T("road.after"), detail: T("road.after.d"), state: .upcoming)]
        return VStack(alignment: .leading, spacing: 10) {
            SectionHeader(T("road.title"), trailing: nil)
            RoadmapView(steps: steps)
        }
    }
}
