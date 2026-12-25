import SwiftUI
import SwiftData
import PhotoCore

/// Start: deine Tiere, ihr Zustand auf einen Blick und genau ein nächster Schritt.
struct HomeView: View {
    @Environment(\.theme) private var theme
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @Query(sort: \Pet.createdAt) private var pets: [Pet]
    @Query(sort: \HealthCheck.date, order: .reverse) private var checks: [HealthCheck]
    @AppStorage("pfote.selectedPet") private var selectedRaw = ""
    @State private var showAddPet = false
    @State private var monthlyPet: Pet?

    let onCheck: (SetupRequest) -> Void

    private var pet: Pet? { pets.first { $0.id.uuidString == selectedRaw } ?? pets.first }
    private var petChecks: [HealthCheck] { checks.filter { $0.petID == pet?.id } }
    private var openChecks: [HealthCheck] { petChecks.filter(\.isOpen) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    petStrip
                    if let pet {
                        statusCard(pet)
                        nextStep(pet)
                        checkupCard(pet)
                        monthlyCard(pet)
                        if !petChecks.isEmpty {
                            SectionHeader(T("home.recent"), trailing: "\(petChecks.count)")
                            ForEach(petChecks.prefix(3)) { check in
                                NavigationLink { CheckDetailView(check: check, onCheck: onCheck) } label: { CheckRow(check: check, showPet: false) }
                                    .buttonStyle(.plain)
                            }
                        }
                    } else {
                        EmptyStateView(systemImage: "pawprint.fill", title: T("home.noPet.title"), message: T("home.noPet.body"),
                                       actionTitle: T("pet.add"), action: { showAddPet = true })
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            .screenBackground()
            .navigationTitle(pet.map { T("home.title", $0.name) } ?? T("tab.home"))
            .sheet(isPresented: $showAddPet) { PetEditor(pet: nil) }
            .sheet(item: $monthlyPet) { MonthlyCheckView(pet: $0) }
            .onAppear { if UserDefaults.standard.bool(forKey: "shotMonthly"), monthlyPet == nil { monthlyPet = pet } }
        }
    }

    // MARK: Tiere oben

    private var petStrip: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 14) {
                ForEach(pets) { item in
                    let status = checks.first { $0.petID == item.id && $0.isOpen }?.urgency
                    Button {
                        Haptics.tick()
                        selectedRaw = item.id.uuidString
                    } label: {
                        VStack(spacing: 6) {
                            PetAvatar(species: item.species, size: 60, status: status ?? .watch)
                                .overlay(Circle().stroke(item.id == pet?.id ? theme.accent : .clear, lineWidth: 2.5).padding(-4))
                            Text(item.name)
                                .font(theme.font(.caption, weight: item.id == pet?.id ? .bold : .medium))
                                .lineLimit(1)
                        }
                        .frame(width: 74)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(item.name)
                    .accessibilityAddTraits(item.id == pet?.id ? .isSelected : [])
                }
                Button { showAddPet = true } label: {
                    VStack(spacing: 6) {
                        Image(systemName: "plus")
                            .font(.title3.weight(.semibold))
                            .foregroundStyle(theme.accent)
                            .frame(width: 60, height: 60)
                            .overlay(Circle().strokeBorder(theme.accent.opacity(0.4), style: StrokeStyle(lineWidth: 2, dash: [5, 4])))
                        Text(T("pet.add.short")).font(theme.font(.caption)).foregroundStyle(.secondary)
                    }
                    .frame(width: 74)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(T("pet.add"))
            }
            .padding(.vertical, 6)
            .padding(.horizontal, 4)
        }
    }

    // MARK: Zustand

    private func statusCard(_ pet: Pet) -> some View {
        let worst = openChecks.map(\.urgency).max()
        let level = worst ?? .watch
        return Card(padding: 20) {
            HStack(spacing: 16) {
                ZStack {
                    Circle().fill(level.color.opacity(0.14))
                    Image(systemName: worst == nil ? "heart.fill" : level.symbol)
                        .font(.system(size: 30, weight: .semibold))
                        .foregroundStyle(level.color)
                }
                .frame(width: 72, height: 72)
                VStack(alignment: .leading, spacing: 4) {
                    Text(worst == nil ? T("home.status.ok") : T("home.status.open", openChecks.count))
                        .font(theme.heading(.headline))
                    Text(worst == nil ? statusOkDetail(pet) : level.advice)
                        .font(theme.font(.subheadline))
                        .foregroundStyle(.secondary)
                    if !core.purchases.hasAccess {
                        InfoPill(T("home.free", core.gate.freeScansLeft), systemImage: "camera", tint: theme.accent)
                            .padding(.top, 2)
                    }
                }
            }
        }
    }

    private func statusOkDetail(_ pet: Pet) -> String {
        guard let last = petChecks.first else { return T("home.status.first") }
        let days = Calendar.current.dateComponents([.day], from: last.date, to: .now).day ?? 0
        return days == 0 ? T("home.status.lastToday") : T("home.status.last", days)
    }

    // MARK: Nächster Schritt

    @ViewBuilder
    private func nextStep(_ pet: Pet) -> some View {
        let today = Calendar.current.startOfDay(for: .now)
        let vetOpen = openChecks.first { $0.urgency >= .today && !$0.vetVisited }
        let followDue = petChecks.first { !$0.followUpDone && ($0.followUpDate.map { Calendar.current.startOfDay(for: $0) <= today } ?? false) }
        let nextCheckup = Triage.nextCheckup(last: pet.lastCheckup, ageGroup: pet.ageGroup)

        Card {
            VStack(alignment: .leading, spacing: 12) {
                Text(T("next.label")).font(.caption.weight(.semibold)).foregroundStyle(theme.accent)
                if let vetOpen {
                    Text(T("next.vet", T("area.\(vetOpen.areaRaw)"))).font(theme.heading(.headline))
                    Text(vetOpen.urgency.advice).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                    if vetOpen.urgency == .emergency { EmergencyActions() }
                    Button {
                        vetOpen.vetVisited = true
                        try? context.save()
                        Haptics.success()
                    } label: { Label(T("next.vet.done"), systemImage: "checkmark") }
                    .buttonStyle(.secondary)
                } else if let followDue {
                    Text(T("next.follow", T("area.\(followDue.areaRaw)"))).font(theme.heading(.headline))
                    Text(T("next.follow.d")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                    Button {
                        onCheck(SetupRequest(petID: pet.id, area: followDue.area, followUpOf: followDue.id))
                    } label: { Label(T("plan.follow.action"), systemImage: "arrow.triangle.2.circlepath.camera.fill") }
                    .buttonStyle(.primary)
                } else if nextCheckup == nil || (nextCheckup ?? .distantFuture) <= .now {
                    Text(T("next.checkup", pet.name)).font(theme.heading(.headline))
                    Text(T("next.checkup.d")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                    Button {
                        markCheckup(pet)
                    } label: { Label(T("checkup.done"), systemImage: "checkmark") }
                    .buttonStyle(.secondary)
                } else {
                    let area = suggestedArea(pet)
                    Text(T("next.round", T("area.\(area.rawValue)"))).font(theme.heading(.headline))
                    Text(T("next.round.d")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                    Button {
                        onCheck(SetupRequest(petID: pet.id, area: area))
                    } label: { Label(T("next.round.action", T("area.\(area.rawValue)")), systemImage: "camera.fill") }
                    .buttonStyle(.primary)
                }
            }
        }
    }

    /// Bereich, der am längsten nicht angesehen wurde; Sorgen-Bereiche aus dem Fragebogen zuerst.
    private func suggestedArea(_ pet: Pet) -> BodyArea {
        let concerns = OnboardingStore.load().list("concerns").compactMap { BodyArea(rawValue: $0) }
        let rotation = concerns + [BodyArea.coat, .eye, .ear, .mouth, .skin, .paw, .figure].filter { !concerns.contains($0) }
        let lastSeen: (BodyArea) -> Date = { area in petChecks.first { $0.areaRaw == area.rawValue }?.date ?? .distantPast }
        return rotation.min { lastSeen($0) < lastSeen($1) } ?? .coat
    }

    // MARK: Vorsorge

    private func checkupCard(_ pet: Pet) -> some View {
        let next = Triage.nextCheckup(last: pet.lastCheckup, ageGroup: pet.ageGroup)
        return Card {
            HStack(spacing: 14) {
                Image(systemName: "cross.case.fill")
                    .font(.title2)
                    .foregroundStyle(theme.accent)
                    .frame(width: 44, height: 44)
                    .background(theme.accent.opacity(0.12), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                VStack(alignment: .leading, spacing: 3) {
                    Text(T("checkup.title")).font(theme.font(.subheadline, weight: .semibold))
                    Text(checkupText(next)).font(.caption).foregroundStyle(.secondary)
                }
                Spacer(minLength: 0)
            }
        }
    }

    /// Monatsblick: fällig als Einladung, sonst Auffälligkeiten des letzten Mals (falls es welche gab).
    @ViewBuilder
    private func monthlyCard(_ pet: Pet) -> some View {
        let checkIns = pet.checkIns
        let findings = MonthlyCheck.findings(checkIns)
        if MonthlyCheck.isDue(checkIns, petCreated: pet.createdAt) || !findings.isEmpty {
            Button { monthlyPet = pet } label: {
                Card {
                    HStack(spacing: 14) {
                        Image(systemName: findings.isEmpty ? "calendar.badge.checkmark" : "exclamationmark.circle.fill")
                            .font(.title2)
                            .foregroundStyle(findings.isEmpty ? theme.accent : Urgency.soon.color)
                            .frame(width: 44, height: 44)
                            .background(theme.accent.opacity(0.12), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                        VStack(alignment: .leading, spacing: 3) {
                            Text(T("checkin.title", pet.name.isEmpty ? T("pet.yours") : pet.name))
                                .font(theme.font(.subheadline, weight: .semibold))
                            Text(findings.isEmpty ? T("checkin.invite") : T(findings[0]))
                                .font(.caption).foregroundStyle(.secondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        Spacer(minLength: 0)
                        Image(systemName: "chevron.right").foregroundStyle(.tertiary)
                    }
                }
            }
            .buttonStyle(.plain)
        }
    }

    private func checkupText(_ next: Date?) -> String {
        guard let next else { return T("checkup.unknown") }
        if next <= .now { return T("checkup.due") }
        return T("checkup.next", next.formatted(.dateTime.month(.wide).year()))
    }

    private func markCheckup(_ pet: Pet) {
        pet.lastCheckup = .now
        try? context.save()
        Haptics.success()
        core.notePositiveMoment()
        Achievements.evaluate(context: context, badges: badges)
    }
}
