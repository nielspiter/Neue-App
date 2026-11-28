import SwiftUI
import SwiftData
import PhotoCore

/// Startseite: Merkmale des Rasens, der Hauptschritt, was diesen Monat ansteht, Stellen und Verlauf.
struct LawnHomeView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Query(sort: \LawnCheck.date, order: .reverse) private var checks: [LawnCheck]
    @Query private var marks: [CareMark]
    @Query(sort: \DiaryEntry.date, order: .reverse) private var entries: [DiaryEntry]
    let onScan: (CheckMode, String) -> Void
    let onShowCalendar: () -> Void

    @State private var appeared = false
    @State private var path = NavigationPath()
    @State private var addingEntry = false
    @State private var showsAllDiary = false

    private var lawnChecks: [LawnCheck] { checks.filter(\.countsForTraits) }
    private var latest: LawnCheck? { lawnChecks.first }
    private var month: Int { Calendar.current.component(.month, from: .now) }
    private var year: Int { Calendar.current.component(.year, from: .now) }
    private var profile: LawnProfile { LawnProfile(answers: OnboardingStore.load()) }

    private var monthTasks: [CareTask] {
        let problems = Set(latest?.analysis?.problems.map(\.kind) ?? [])
        let all = CareCalendar.tasks(profile: profile, problems: problems, southern: Hemisphere.isSouthern())
        return CareCalendar.tasks(in: month, of: all)
    }

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    stateCard.rise(appeared)
                    if let analysis = latest?.analysis,
                       let step = MainStep.make(analysis: analysis, profile: profile, month: month, southern: Hemisphere.isSouthern()) {
                        MainStepCard(step: step, area: Int(profile.area)).rise(appeared, delay: 0.05)
                    }
                    if latest?.analysis?.traits.allGood == true {
                        Label(T("step.rest"), systemImage: "checkmark.seal.fill")
                            .font(theme.font(.subheadline)).foregroundStyle(.primary)
                            .padding(14).frame(maxWidth: .infinity, alignment: .leading)
                            .cardSurface()
                    }
                    actions.rise(appeared, delay: 0.05)
                    monthCard.rise(appeared, delay: 0.1)
                    if lawnChecks.count >= 2 { historyCard.rise(appeared, delay: 0.15) }
                    if !Spots.names(checks).isEmpty { spotsSection.rise(appeared, delay: 0.15) }
                    if !checks.isEmpty { history.rise(appeared, delay: 0.2) }
                    diary.rise(appeared, delay: 0.2)
                    Label(T("home.neutral"), systemImage: "hand.thumbsup.fill")
                        .font(theme.font(.footnote)).foregroundStyle(.secondary)
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 110)
            }
            .screenBackground()
            .navigationTitle(T("home.title"))
            .sheet(isPresented: $addingEntry) { DiaryEntrySheet() }
            .navigationDestination(for: UUID.self) { id in
                if let check = checks.first(where: { $0.id == id }) {
                    CheckDetailView(check: check)
                }
            }
            .navigationDestination(for: String.self) { spot in
                SpotDetailView(spot: spot, onScan: { onScan(.lawn, spot) })
            }
            .onAppear {
                appeared = true
                // Nur für Bildschirmfotos in der CI (`-shotSpot YES`).
                if UserDefaults.standard.bool(forKey: "shotSpot"), path.isEmpty, let spot = Spots.names(checks).first {
                    path.append(spot)
                }
            }
        }
    }

    @ViewBuilder private var stateCard: some View {
        if let latest, let analysis = latest.analysis {
            NavigationLink(value: latest.id) {
                Card {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text(T("home.state")).font(theme.heading(.headline)).foregroundStyle(.primary)
                            Spacer()
                            Text(latest.date.formatted(.relative(presentation: .named)))
                                .font(theme.font(.caption)).foregroundStyle(.secondary)
                        }
                        TraitBoard(traits: analysis.traits, showsReasons: false)
                        HStack {
                            Text(analysis.headline).font(theme.font(.subheadline)).foregroundStyle(.primary)
                                .multilineTextAlignment(.leading)
                            Spacer()
                            Image(systemName: "chevron.right").foregroundStyle(.tertiary)
                        }
                    }
                }
            }
            .buttonStyle(.plain)
        } else {
            Card {
                VStack(spacing: 14) {
                    Image(systemName: "leaf.circle.fill").font(.system(size: 52)).foregroundStyle(theme.accent)
                    Text(T("home.empty.title")).font(theme.heading(.title3)).multilineTextAlignment(.center)
                    Text(T("home.empty.body")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
            }
        }
    }

    private var actions: some View {
        HStack(spacing: 12) {
            Button { onScan(.lawn, "") } label: {
                Label(T("mode.lawn.short"), systemImage: "square.grid.3x3.fill").frame(maxWidth: .infinity)
            }
            .buttonStyle(.primary)
            Button { onScan(.weed, "") } label: {
                Label(T("mode.weed.short"), systemImage: "camera.macro").frame(maxWidth: .infinity)
            }
            .buttonStyle(.secondary)
        }
    }

    private var monthCard: some View {
        Button(action: onShowCalendar) {
            Card {
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text(T("home.month", MonthName.long(month))).font(theme.heading(.headline)).foregroundStyle(.primary)
                        Spacer()
                        Text(T("home.calendar")).font(theme.font(.caption, weight: .semibold)).foregroundStyle(theme.accent)
                        Image(systemName: "chevron.right").font(.caption).foregroundStyle(theme.accent)
                    }
                    if monthTasks.isEmpty {
                        Text(T("home.month.none")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                    } else {
                        ForEach(monthTasks) { task in
                            let done = CareCalendar.isDone(task, marks: Set(marks.map(\.key)), year: year)
                            HStack(spacing: 12) {
                                Image(systemName: done ? "checkmark.circle.fill" : task.symbol)
                                    .foregroundStyle(done ? TraitLevel.good.color : theme.accent)
                                    .frame(width: 26)
                                Text(T(task.titleKey)).font(theme.font(.subheadline))
                                    .strikethrough(done).foregroundStyle(done ? Color.secondary : Color.primary)
                                Spacer()
                                if task.isFocus && !done {
                                    FocusTag()
                                }
                            }
                        }
                    }
                }
            }
        }
        .buttonStyle(.plain)
    }

    private var historyCard: some View {
        Card {
            VStack(alignment: .leading, spacing: 10) {
                Text(T("home.trend")).font(theme.heading(.headline))
                TraitHistory(checks: Array(lawnChecks.prefix(6).reversed()))
                Text(T("home.trend.d")).font(theme.font(.caption)).foregroundStyle(.secondary)
            }
        }
    }

    private var spotsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionHeader(T("home.spots"), trailing: "\(Spots.names(checks).count)")
            ForEach(Spots.names(checks), id: \.self) { spot in
                let spotChecks = Spots.checks(spot, in: checks)
                NavigationLink(value: spot) {
                    HStack(spacing: 12) {
                        LawnThumb(data: spotChecks.last?.photo)
                        VStack(alignment: .leading, spacing: 3) {
                            Text(spot).font(theme.font(.subheadline, weight: .semibold)).foregroundStyle(.primary)
                            Text(T("spot.count", spotChecks.count)).font(theme.font(.caption)).foregroundStyle(.secondary)
                        }
                        Spacer()
                        Image(systemName: "chevron.right").foregroundStyle(.tertiary)
                    }
                    .padding(12)
                    .cardSurface()
                }
                .buttonStyle(.plain)
            }
        }
    }

    /// Tagebuch: jede abgehakte Aufgabe mit Datum.
    private var diaryItems: [DiaryItem] { DiaryItem.merge(marks: marks, entries: entries) }

    private var diary: some View {
        let items = diaryItems
        return VStack(alignment: .leading, spacing: 8) {
            HStack {
                SectionHeader(T("home.diary"), trailing: items.isEmpty ? nil : "\(items.count)")
                Spacer()
                Button { addingEntry = true } label: {
                    Label(T("diary.add"), systemImage: "plus.circle.fill").font(theme.font(.subheadline, weight: .semibold))
                }
                .foregroundStyle(theme.accent)
            }
            if items.isEmpty {
                Text(T("diary.empty")).font(theme.font(.footnote)).foregroundStyle(.secondary)
                    .padding(12).frame(maxWidth: .infinity, alignment: .leading).cardSurface()
            }
            ForEach(items.prefix(showsAllDiary ? items.count : 6)) { item in
                HStack(alignment: .firstTextBaseline, spacing: 10) {
                    Image(systemName: item.symbol).foregroundStyle(theme.accent).frame(width: 22)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(item.title).font(theme.font(.subheadline))
                        if !item.note.isEmpty {
                            Text(item.note).font(theme.font(.caption)).foregroundStyle(.secondary)
                        }
                    }
                    Spacer()
                    Text(item.date.formatted(date: .abbreviated, time: .omitted))
                        .font(theme.font(.caption)).foregroundStyle(.secondary)
                }
                .padding(12)
                .cardSurface()
                .contextMenu {
                    if let id = item.entryID {
                        Button(role: .destructive) { deleteEntry(id) } label: { Label(T("common.delete"), systemImage: "trash") }
                    }
                }
            }
            if items.count > 6 && !showsAllDiary {
                Button(T("diary.more")) { showsAllDiary = true }
                    .font(theme.font(.footnote, weight: .semibold)).foregroundStyle(theme.accent)
            }
        }
    }

    private func deleteEntry(_ id: UUID) {
        for entry in entries where entry.id == id { context.delete(entry) }
        try? context.save()
    }

    private var history: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionHeader(T("home.history"), trailing: "\(checks.count)")
            ForEach(checks.prefix(12)) { check in
                NavigationLink(value: check.id) {
                    HStack(spacing: 12) {
                        LawnThumb(data: check.photo)
                        VStack(alignment: .leading, spacing: 3) {
                            Text(check.headline.isEmpty ? T("home.history.untitled") : check.headline)
                                .font(theme.font(.subheadline, weight: .semibold)).foregroundStyle(.primary)
                                .lineLimit(2).multilineTextAlignment(.leading)
                            Text([check.date.formatted(date: .abbreviated, time: .omitted), check.spot].filter { !$0.isEmpty }.joined(separator: " · "))
                                .font(theme.font(.caption)).foregroundStyle(.secondary)
                        }
                        Spacer()
                        Image(systemName: check.mode == .weed ? "camera.macro" : "leaf")
                            .foregroundStyle(check.mode == .weed ? theme.accentSecondary : theme.accent)
                    }
                    .padding(12)
                    .cardSurface()
                }
                .buttonStyle(.plain)
                .contextMenu {
                    Button(role: .destructive) {
                        context.delete(check)
                        try? context.save()
                    } label: { Label(T("common.delete"), systemImage: "trash") }
                }
            }
        }
    }
}

/// Kleines Schild „Wichtig für dich“.
struct FocusTag: View {
    @Environment(\.theme) private var theme

    var body: some View {
        Text(T("calendar.focus")).font(theme.font(.caption2, weight: .bold))
            .foregroundStyle(theme.onAccent)
            .padding(.horizontal, 6).padding(.vertical, 3)
            .background(theme.accentSecondary, in: RoundedRectangle(cornerRadius: 4))
    }
}

/// Eine Stelle über die Zeit: erstes und letztes Foto nebeneinander, alle Befunde mit Datum.
struct SpotDetailView: View {
    @Environment(\.theme) private var theme
    @Query(sort: \LawnCheck.date, order: .reverse) private var checks: [LawnCheck]
    let spot: String
    let onScan: () -> Void

    private var spotChecks: [LawnCheck] { Spots.checks(spot, in: checks) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                if let first = spotChecks.first, let last = spotChecks.last {
                    HStack(spacing: 10) {
                        photo(first, label: T("spot.before"))
                        if spotChecks.count > 1 { photo(last, label: T("spot.now")) }
                    }
                }
                Button(action: onScan) {
                    Label(T("spot.followup"), systemImage: "camera.fill").frame(maxWidth: .infinity)
                }
                .buttonStyle(.primary)
                Text(T("spot.followup.free")).font(theme.font(.caption)).foregroundStyle(.secondary)
                if spotChecks.count >= 2 {
                    Card { TraitHistory(checks: spotChecks.suffix(6).map { $0 }) }
                }
                ForEach(spotChecks.reversed()) { check in
                    NavigationLink(value: check.id) {
                        HStack {
                            Text(check.date.formatted(date: .abbreviated, time: .omitted)).font(theme.font(.subheadline, weight: .semibold))
                            Text(check.headline).font(theme.font(.subheadline)).foregroundStyle(.secondary).lineLimit(1)
                            Spacer()
                            Image(systemName: "chevron.right").foregroundStyle(.tertiary)
                        }
                        .padding(12)
                        .cardSurface()
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 18)
            .padding(.bottom, 40)
        }
        .screenBackground()
        .navigationTitle(spot)
        .navigationBarTitleDisplayMode(.inline)
    }

    private func photo(_ check: LawnCheck, label: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Group {
                if let data = check.photo, let image = UIImage(data: data) {
                    Image(uiImage: image).resizable().scaledToFill()
                } else {
                    LawnThumb(data: nil, size: 160)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 200)
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            Text("\(label) · \(check.date.formatted(date: .abbreviated, time: .omitted))")
                .font(theme.font(.caption, weight: .semibold)).foregroundStyle(.secondary)
        }
    }
}

/// Gespeicherten Befund ansehen.
struct CheckDetailView: View {
    let check: LawnCheck

    var body: some View {
        ScrollView {
            if let analysis = check.analysis {
                LawnReport(analysis: analysis, mode: check.mode, photo: check.photo.flatMap { UIImage(data: $0) }, previous: nil)
                    .padding(.horizontal, 18)
                    .padding(.bottom, 40)
            }
        }
        .screenBackground()
        .navigationTitle(check.date.formatted(date: .abbreviated, time: .omitted))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if let analysis = check.analysis {
                ToolbarItem(placement: .primaryAction) {
                    ShareLink(item: FindingText.make(analysis, date: check.date, spot: check.spot)) {
                        Image(systemName: "square.and.arrow.up")
                    }
                    .accessibilityLabel(T("share.finding.button"))
                }
            }
        }
    }
}
