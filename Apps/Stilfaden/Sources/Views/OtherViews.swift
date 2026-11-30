import SwiftUI
import UniformTypeIdentifiers
import SwiftData
import PhotoCore

/// Bilanz: Wert des Schranks, Kosten pro Tragen, Schläfer und Lieblinge, Fahrplan und Abzeichen.
struct BalanceView: View {
    @Environment(\.theme) private var theme
    @Environment(BadgeStore.self) private var badges
    @Query private var garments: [Garment]
    @Query private var looks: [Look]
    @Query private var events: [WearEvent]
    let onCheckOutfit: () -> Void
    let onAddPiece: () -> Void
    let onGo: (String) -> Void

    private var priced: [Garment] { garments.filter { ($0.price ?? 0) > 0 } }
    private var totalValue: Double { priced.reduce(0) { $0 + ($1.price ?? 0) } }
    private var averageCPW: Double? {
        let wears = priced.reduce(0) { $0 + max($1.wearCount, 1) }
        return wears > 0 ? totalValue / Double(wears) : nil
    }
    private var sleepers: [Garment] {
        garments.filter { WearMath.isSleeper(lastWorn: $0.lastWorn, addedAt: $0.addedAt) }
            .sorted { ($0.lastWorn ?? $0.addedAt) < ($1.lastWorn ?? $1.addedAt) }
    }
    private var favourites: [Garment] { garments.filter { $0.wearCount > 0 }.sorted { $0.wearCount > $1.wearCount } }
    private var wornThisMonth: Int {
        events.filter { Calendar.current.isDate($0.date, equalTo: .now, toGranularity: .month) }.count
    }
    /// Genutzt = in den letzten 90 Tagen getragen; neue Teile zählen die ersten zwei Wochen mit (gleiche Regel wie „Schläfer“).
    private var usedCount: Int { garments.filter { !WearMath.isSleeper(lastWorn: $0.lastWorn, addedAt: $0.addedAt) }.count }
    private var usedShare: Double {
        guard !garments.isEmpty else { return 0 }
        return Double(usedCount) / Double(garments.count)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    hero
                    if !garments.isEmpty {
                        Label(T("balance.used.explain", usedCount, garments.count), systemImage: "info.circle")
                            .font(theme.font(.footnote)).foregroundStyle(.secondary)
                    }
                    HStack(spacing: 10) {
                        StatTile(value: "\(garments.count)", label: T("balance.pieces"), systemImage: "square.grid.2x2.fill")
                        StatTile(value: "\(wornThisMonth)", label: T("balance.month"), systemImage: "calendar")
                        StatTile(value: "\(Streaks.compute(dates: events.map(\.date)).current)", label: T("balance.streak"), systemImage: "flame.fill")
                    }
                    if Unconfirmed.count(garments.map(\.needsCheck)) > 0 {
                        Label(T("unsure.balance", Unconfirmed.count(garments.map(\.needsCheck)), garments.count),
                              systemImage: "questionmark.circle.fill")
                            .font(theme.font(.footnote)).foregroundStyle(.orange)
                    }
                    WearMonthCard(events: events, garments: garments)
                    if !sleepers.isEmpty { pieceList(T("balance.sleepers"), T("balance.sleepers.sub"), sleepers.prefix(3), symbol: "moon.zzz.fill") }
                    if !favourites.isEmpty { pieceList(T("balance.favs"), T("balance.favs.sub"), favourites.prefix(3), symbol: "heart.fill") }
                    SectionHeader(T("balance.roadmap"))
                    RoadmapView(steps: roadmap)
                    SectionHeader(T("balance.badges"), trailing: "\(badges.unlocked.count)/\(badges.all.count)")
                    Card { BadgeGrid(store: badges) }
                    Text(T("balance.note")).font(theme.font(.footnote)).foregroundStyle(.secondary)
                }
                .padding(.horizontal, 20)
                // Platz für den runden Mittelknopf der Menüleiste, damit er keinen Text verdeckt.
                .padding(.bottom, 110)
            }
            .screenBackground()
            .navigationTitle(T("tab.balance"))
        }
    }

    private var hero: some View {
        Card(padding: 20) {
            HStack(spacing: 18) {
                ZStack {
                    ProgressRing(progress: usedShare, lineWidth: 11)
                    VStack(spacing: 0) {
                        Text("\(Int((usedShare * 100).rounded())) %").font(theme.font(.title3, weight: .bold)).monospacedDigit()
                        Text(T("balance.used")).font(.system(size: 10, weight: .semibold)).foregroundStyle(.secondary)
                    }
                }
                .frame(width: 96, height: 96)
                VStack(alignment: .leading, spacing: 6) {
                    Text(T("balance.cpw")).font(theme.font(.subheadline, weight: .semibold)).foregroundStyle(.secondary)
                    Text(averageCPW?.money ?? "–").font(theme.heading(.largeTitle)).foregroundStyle(theme.accent)
                    Text(priced.isEmpty ? T("balance.cpw.none") : T("balance.value", totalValue.moneyWhole, priced.count))
                        .font(theme.font(.footnote)).foregroundStyle(.secondary)
                    if !garments.isEmpty {
                        ShareLink(item: T("balance.share.text", Int((usedShare * 100).rounded()), garments.count)) {
                            Label(T("balance.share"), systemImage: "square.and.arrow.up")
                                .font(theme.font(.footnote, weight: .semibold))
                        }
                        .foregroundStyle(theme.accent)
                    }
                }
            }
        }
        .stitched()
    }

    private func pieceList(_ title: String, _ subtitle: String, _ list: ArraySlice<Garment>, symbol: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionHeader(title)
            Text(subtitle).font(theme.font(.footnote)).foregroundStyle(.secondary)
            Card(padding: 14) {
                VStack(spacing: 12) {
                    ForEach(Array(list.enumerated()), id: \.element.uid) { index, garment in
                        NavigationLink { GarmentDetailView(garment: garment) } label: {
                            HStack(spacing: 12) {
                                Swatch(hex: garment.colorHex, category: garment.category, size: 36)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(garment.name).font(theme.font(.subheadline, weight: .semibold)).foregroundStyle(.primary)
                                    Text(lastText(garment)).font(theme.font(.caption)).foregroundStyle(.secondary)
                                }
                                Spacer()
                                Image(systemName: symbol).foregroundStyle(theme.accentSecondary)
                            }
                        }
                        .buttonStyle(.plain)
                        if index < list.count - 1 { SeamDivider() }
                    }
                }
            }
        }
    }

    private func lastText(_ garment: Garment) -> String {
        guard let last = garment.lastWorn else { return T("balance.never") }
        return T("balance.last", garment.wearCount, last.formatted(.relative(presentation: .named)))
    }

    private struct Check {
        let id: String
        let done: Bool
        let title: String
        let detail: String
        var actionTitle: String? = nil
        var action: (() -> Void)? = nil
    }

    private var roadmap: [RoadmapStep] {
        let target = AppRecipe.closetTarget(OnboardingStore.load())
        var checks: [Check] = []
        checks.append(Check(id: "look", done: !looks.isEmpty, title: T("road.look"), detail: T("road.look.d"),
                            actionTitle: T("scan.title"), action: onCheckOutfit))
        checks.append(Check(id: "closet", done: garments.count >= target, title: T("road.closet", target),
                            detail: T("road.closet.d", garments.count, target), actionTitle: T("closet.add"), action: onAddPiece))
        checks.append(Check(id: "wear", done: !events.isEmpty, title: T("road.wear"), detail: T("road.wear.d"),
                            actionTitle: T("road.wear.go"), action: { onGo("today") }))
        checks.append(Check(id: "price", done: priced.count >= 3, title: T("road.price"), detail: T("road.price.d", priced.count),
                            actionTitle: T("road.price.go"), action: { onGo("closet") }))
        checks.append(Check(id: "sleeper", done: badges.isUnlocked("sleeper"), title: T("road.sleeper"), detail: T("road.sleeper.d"),
                            actionTitle: T("road.wear.go"), action: { onGo("today") }))
        checks.append(Check(id: "streak", done: badges.isUnlocked("streak_7"), title: T("road.streak"), detail: T("road.streak.d")))
        let current = checks.firstIndex { !$0.done }
        return checks.enumerated().map { index, check in
            let state: RoadmapStep.Status = check.done ? .done : (index == current ? .current : .upcoming)
            return RoadmapStep(id: check.id, title: check.title, detail: check.detail, state: state,
                               actionTitle: state == .current ? check.actionTitle : nil,
                               action: state == .current ? check.action : nil)
        }
    }
}

/// Profil mit den gemeinsamen Einstellungen und der Morgen-Erinnerung.
struct ProfileScreen: View {
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @AppStorage("stilfaden.reminder") private var reminder = false
    @Query private var garments: [Garment]
    @Query private var events: [WearEvent]
    @State private var exportDoc: BackupDocument?
    @State private var showExport = false
    @State private var showImport = false
    @State private var backupMessage: String?

    var body: some View {
        NavigationStack {
            CoreSettingsView(onDeleteAllData: deleteAll) {
                Section {
                    Button(T("profile.redo")) { OnboardingStore.reset() }
                    Toggle(T("profile.reminder"), isOn: $reminder)
                        .onChange(of: reminder) { _, on in
                            Task {
                                Reminders.cancel(["stilfaden.morning"])
                                guard on else { return }
                                if await Reminders.requestPermission() {
                                    await Reminders.scheduleDaily(id: "stilfaden.morning", hour: 7, minute: 15, title: "Stilfaden", body: T("rem.morning"))
                                } else {
                                    reminder = false
                                }
                            }
                        }
                } header: {
                    Text(T("profile.style"))
                } footer: {
                    Text(T("profile.privacy"))
                }
                Section {
                    Button { makeBackup() } label: { Label(T("backup.save"), systemImage: "externaldrive.badge.plus") }
                    Button { showImport = true } label: { Label(T("backup.load"), systemImage: "externaldrive.badge.checkmark") }
                    if let backupMessage {
                        Text(backupMessage).font(.footnote).foregroundStyle(.secondary)
                    }
                } header: {
                    Text(T("backup.header"))
                } footer: {
                    Text(T("backup.footer"))
                }
            }
            .navigationTitle(T("tab.profile"))
            .fileExporter(isPresented: $showExport, document: exportDoc, contentType: .json,
                          defaultFilename: "Stilfaden-Sicherung") { result in
                if case .success = result { backupMessage = T("backup.saved", garments.count) }
            }
            .fileImporter(isPresented: $showImport, allowedContentTypes: [.json]) { result in
                guard case .success(let url) = result else { return }
                let access = url.startAccessingSecurityScopedResource()
                defer { if access { url.stopAccessingSecurityScopedResource() } }
                if let data = try? Data(contentsOf: url), let backup = try? ClosetBackup.decode(data) {
                    let added = ClosetBackup.restore(backup, context: context)
                    Wardrobe.evaluate(context: context, badges: badges)
                    backupMessage = T("backup.loaded", added)
                } else {
                    backupMessage = T("backup.failed")
                }
            }
        }
    }

    private func makeBackup() {
        let backup = ClosetBackup(garments: garments, events: events)
        guard let data = try? ClosetBackup.encoder().encode(backup) else { return }
        exportDoc = BackupDocument(data: data)
        showExport = true
    }

    private func deleteAll() {
        try? context.delete(model: Garment.self)
        try? context.delete(model: Look.self)
        try? context.delete(model: WearEvent.self)
        try? context.save()
        badges.reset()
        reminder = false
        Reminders.cancel(["stilfaden.morning"])
    }
}

/// Nach dem Fragebogen: dein Stilfaden – die Antworten als Faden mit Knoten, dann der Weg in drei Schritten.
struct StyleThreadView: View {
    @Environment(\.theme) private var theme
    let answers: OnboardingAnswers
    let onContinue: () -> Void
    @State private var appeared = false
    @State private var privacyOpen = false

    private var knots: [(String, String, String)] {
        let occasions = answers.list("occasions").compactMap(Occasion.init(rawValue:)).map(\.title)
        let colors = answers.list("colors").map(colorTitle)
        return [
            ("sparkles", T("plan.knot.style"), styleTitle(answers["style"])),
            ("calendar", T("plan.knot.occasions"), occasions.isEmpty ? Occasion.casual.title : occasions.joined(separator: ", ")),
            ("paintpalette.fill", T("plan.knot.colors"), colors.isEmpty ? T("q.colors.neutral") : colors.joined(separator: ", ")),
            ("target", T("plan.knot.goal"), goalTitle(answers["goal"]))
        ]
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .center, spacing: 18) {
                Text(T("plan.title")).font(theme.heading(.largeTitle)).multilineTextAlignment(.center).padding(.top, 36)
                Text(T("plan.sub")).font(theme.font(.body)).foregroundStyle(.secondary).multilineTextAlignment(.center)
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(Array(knots.enumerated()), id: \.offset) { index, knot in
                        HStack(alignment: .top, spacing: 14) {
                            VStack(spacing: 0) {
                                Circle().fill(theme.accentSecondary)
                                    .overlay(Image(systemName: knot.0).font(.system(size: 13, weight: .bold)).foregroundStyle(.white))
                                    .frame(width: 32, height: 32)
                                if index < knots.count - 1 {
                                    Rectangle().fill(.clear).frame(width: 2, height: 34)
                                        .overlay(Rectangle().stroke(theme.accent.opacity(0.5), style: StrokeStyle(lineWidth: 2, dash: [4, 3])))
                                }
                            }
                            VStack(alignment: .leading, spacing: 2) {
                                Text(knot.1).font(theme.font(.caption, weight: .semibold)).foregroundStyle(theme.accent)
                                Text(knot.2).font(theme.font(.headline, weight: .semibold))
                            }
                            .padding(.top, 5)
                        }
                        .opacity(appeared ? 1 : 0)
                        .offset(x: appeared ? 0 : -16)
                        .animation(.spring(response: 0.5, dampingFraction: 0.8).delay(Double(index) * 0.12), value: appeared)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(20)
                .cardSurface()
                .stitched()

                VStack(alignment: .leading, spacing: 12) {
                    step(1, "camera.aperture", T("plan.step.1"))
                    step(2, "square.grid.2x2.fill", T("plan.step.2"))
                    step(3, "sun.horizon.fill", T("plan.step.3"))
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                // Ein Satz, der Rest auf Wunsch („Genauer“).
                VStack(spacing: 6) {
                    Text(T("plan.privacy.short")).font(theme.font(.footnote)).foregroundStyle(.secondary).multilineTextAlignment(.center)
                    Button(privacyOpen ? T("plan.privacy.less") : T("plan.privacy.more")) {
                        withAnimation(.snappy) { privacyOpen.toggle() }
                    }
                    .font(theme.font(.footnote, weight: .semibold))
                    .foregroundStyle(theme.accent)
                    if privacyOpen {
                        Text(T("plan.privacy")).font(theme.font(.footnote)).foregroundStyle(.secondary).multilineTextAlignment(.center)
                            .transition(.opacity)
                    }
                }
            }
            .padding(.horizontal, 22)
            .padding(.bottom, 16)
        }
        .screenBackground()
        .safeAreaInset(edge: .bottom) {
            Button(T("plan.cta"), action: onContinue)
                .buttonStyle(.primary)
                .padding(.horizontal, 22)
                .padding(.vertical, 10)
        }
        .onAppear {
            appeared = true
            Haptics.success()
        }
    }

    private func step(_ number: Int, _ icon: String, _ text: String) -> some View {
        HStack(spacing: 12) {
            Text("\(number)")
                .font(theme.font(.headline, weight: .bold))
                .frame(width: 30, height: 30)
                .foregroundStyle(theme.accent)
                .overlay(Circle().strokeBorder(theme.accent, style: StrokeStyle(lineWidth: 1.5, dash: [3, 2])))
            Image(systemName: icon).foregroundStyle(theme.accentSecondary).frame(width: 22)
            Text(text).font(theme.font(.subheadline))
        }
    }

    private func styleTitle(_ id: String?) -> String {
        switch id {
        case "classic": return T("q.style.classic")
        case "minimal": return T("q.style.minimal")
        case "sporty": return T("q.style.sporty")
        case "creative": return T("q.style.creative")
        default: return T("q.style.casual")
        }
    }

    private func colorTitle(_ id: String) -> String {
        switch id {
        case "earth": return T("q.colors.earth")
        case "dark": return T("q.colors.dark")
        case "pastel": return T("q.colors.pastel")
        case "bright": return T("q.colors.bright")
        default: return T("q.colors.neutral")
        }
    }

    private func goalTitle(_ id: String?) -> String {
        switch id {
        case "save": return T("q.goal.save")
        case "polished": return T("q.goal.polished")
        case "morning": return T("q.goal.morning")
        default: return T("q.goal.wear_more")
        }
    }
}
