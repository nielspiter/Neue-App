import SwiftUI
import SwiftData
import PhotoCore

/// Gesundheits-Akte: alle Checks je Tier, Figur-Verlauf, Bericht für die Tierarztpraxis.
struct HistoryView: View {
    @Environment(\.theme) private var theme
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \Pet.createdAt) private var pets: [Pet]
    @Query(sort: \HealthCheck.date, order: .reverse) private var checks: [HealthCheck]
    @State private var petFilter: UUID?
    @State private var showOpenOnly = false

    let onCheck: (SetupRequest) -> Void

    private var filtered: [HealthCheck] {
        checks.filter { (petFilter == nil || $0.petID == petFilter) && (!showOpenOnly || $0.isOpen) }
    }
    private var selectedPet: Pet? { pets.first { $0.id == petFilter } }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    if pets.count > 1 { petPicker }
                    stats
                    if let pet = selectedPet ?? (pets.count == 1 ? pets.first : nil) {
                        let bodyChecks = checks.filter { $0.petID == pet.id && $0.bodyScore > 0 }
                        if !bodyChecks.isEmpty { BodyTrend(checks: bodyChecks) }
                        ShareLink(item: Triage.vetReport(petName: pet.name, speciesName: T("species.\(pet.speciesRaw)"),
                                                         checks: checks.filter { $0.petID == pet.id })) {
                            Label(T("history.report", pet.name), systemImage: "doc.text.fill")
                        }
                        .buttonStyle(.secondary)
                        .disabled(!checks.contains { $0.petID == pet.id })
                        PetReportButton(pet: pet, checks: checks.filter { $0.petID == pet.id })
                    }
                    if filtered.isEmpty {
                        EmptyStateView(systemImage: "folder", title: T("history.empty.title"), message: T("history.empty.body"),
                                       actionTitle: T("check.new"), action: { onCheck(SetupRequest(petID: petFilter)) })
                    } else {
                        ForEach(months, id: \.self) { month in
                            SectionHeader(month.formatted(.dateTime.month(.wide).year()))
                            ForEach(filtered.filter { Calendar.current.isDate($0.date, equalTo: month, toGranularity: .month) }) { check in
                                NavigationLink { CheckDetailView(check: check, onCheck: onCheck) } label: {
                                    CheckRow(check: check, showPet: petFilter == nil && pets.count > 1)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    SectionHeader(T("progress.badges"), trailing: "\(badges.unlocked.count)/\(badges.all.count)")
                    Card { BadgeGrid(store: badges) }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            .screenBackground()
            .navigationTitle(T("tab.history"))
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Toggle(isOn: $showOpenOnly) {
                        Label(T("history.openOnly"), systemImage: "line.3.horizontal.decrease.circle")
                    }
                    .toggleStyle(.button)
                }
            }
        }
    }

    private var months: [Date] {
        let calendar = Calendar.current
        var seen: [Date] = []
        for check in filtered {
            let start = calendar.dateInterval(of: .month, for: check.date)?.start ?? check.date
            if !seen.contains(start) { seen.append(start) }
        }
        return seen
    }

    private var petPicker: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                filterChip(T("history.all"), symbol: "square.grid.2x2.fill", selected: petFilter == nil) { petFilter = nil }
                ForEach(pets) { pet in
                    filterChip(pet.name, symbol: pet.species.symbol, selected: petFilter == pet.id) { petFilter = pet.id }
                }
            }
        }
    }

    private func filterChip(_ title: String, symbol: String, selected: Bool, action: @escaping () -> Void) -> some View {
        Button {
            Haptics.tick()
            action()
        } label: {
            Label(title, systemImage: symbol)
                .font(theme.font(.subheadline, weight: .semibold))
                .padding(.horizontal, 14)
                .padding(.vertical, 9)
                .foregroundStyle(selected ? theme.onAccent : .primary)
                .background(selected ? AnyShapeStyle(theme.accent) : AnyShapeStyle(Color.cardBackground), in: Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    private var stats: some View {
        let scope = checks.filter { petFilter == nil || $0.petID == petFilter }
        let open = scope.filter(\.isOpen).count
        let areas = Set(scope.map(\.areaRaw)).count
        return HStack(spacing: 10) {
            StatTile(value: "\(scope.count)", label: T("history.checks"), systemImage: "stethoscope")
            StatTile(value: "\(open)", label: T("history.openCount"), systemImage: "circle.dashed")
            StatTile(value: "\(areas)/\(BodyArea.allCases.count - 1)", label: T("history.areas"), systemImage: "checkmark.seal")
        }
    }
}

/// Verlauf der Figur (Körperzustand 1 bis 9) als kleine Balken.
struct BodyTrend: View {
    @Environment(\.theme) private var theme
    let checks: [HealthCheck]

    var body: some View {
        let points = Array(checks.prefix(8).reversed())
        Card {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text(T("history.body")).font(theme.font(.headline, weight: .bold))
                    Spacer()
                    if let last = points.last {
                        Text(BodyScore.label(last.bodyScore)).font(.caption.weight(.semibold)).foregroundStyle(theme.accent)
                    }
                }
                HStack(alignment: .bottom, spacing: 8) {
                    ForEach(points) { check in
                        VStack(spacing: 4) {
                            Text("\(check.bodyScore)").font(.caption2.weight(.bold)).monospacedDigit()
                            RoundedRectangle(cornerRadius: 6, style: .continuous)
                                .fill((4...5).contains(check.bodyScore) ? AnyShapeStyle(theme.accent) : AnyShapeStyle(Urgency.soon.color))
                                .frame(height: CGFloat(check.bodyScore) * 9)
                            Text(check.date.formatted(.dateTime.day().month(.defaultDigits))).font(.system(size: 9)).foregroundStyle(.secondary)
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
                .frame(height: 120, alignment: .bottom)
                Text(T("history.body.note")).font(.caption).foregroundStyle(.secondary)
            }
        }
        .accessibilityElement(children: .combine)
    }
}

/// Ein Check aus der Akte: Fahrplan abhaken, Notiz vom Tierarzt, Kontrollfoto.
struct CheckDetailView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(BadgeStore.self) private var badges
    @Bindable var check: HealthCheck
    let onCheck: (SetupRequest) -> Void
    @State private var confirmDelete = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                if let data = check.photo, let image = UIImage(data: data) {
                    Image(uiImage: image).resizable().scaledToFill()
                        .frame(height: 220).frame(maxWidth: .infinity)
                        .clipShape(RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous))
                        .accessibilityHidden(true)
                }
                VStack(alignment: .leading, spacing: 8) {
                    HStack(spacing: 8) {
                        UrgencyBadge(level: check.urgency)
                        ConfidenceBadge(check.confidence, reason: check.analysis?.confidenceReason, style: .pill)
                    }
                    Text(check.headline).font(theme.heading(.title3))
                    Text(meta).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                }
                if let analysis = check.analysis {
                    Card {
                        VStack(alignment: .leading, spacing: 8) {
                            ForEach(analysis.observations, id: \.self) { line in
                                Label(line, systemImage: "circle.fill").labelStyle(BulletLabelStyle(color: theme.accent))
                                    .font(theme.font(.subheadline))
                            }
                        }
                    }
                }
                SectionHeader(T("result.next"))
                RoadmapView(steps: CheckPlan.steps(
                    level: check.urgency, followUp: check.followUpDate, vetVisited: check.vetVisited, followUpDone: check.followUpDone,
                    onFollowUp: { onCheck(SetupRequest(petID: check.petID, area: check.area, followUpOf: check.id)) },
                    onVet: { markVet() }
                ))
                if let analysis = check.analysis, !analysis.warningSigns.isEmpty {
                    Card {
                        VStack(alignment: .leading, spacing: 8) {
                            Label(T("result.warning"), systemImage: "exclamationmark.triangle.fill")
                                .font(theme.font(.headline, weight: .bold)).foregroundStyle(Urgency.emergency.color)
                            ForEach(analysis.warningSigns, id: \.self) { sign in
                                Label(sign, systemImage: "circle.fill").labelStyle(BulletLabelStyle(color: Urgency.emergency.color))
                                    .font(theme.font(.subheadline))
                            }
                        }
                    }
                }
                SectionHeader(T("detail.note"))
                TextField(T("detail.note.placeholder"), text: $check.note, axis: .vertical)
                    .lineLimit(3...8)
                    .padding(14)
                    .cardSurface()
                if check.isOpen {
                    Button(T("detail.close")) {
                        check.vetVisited = true
                        check.followUpDone = true
                        FollowUpReminder.cancel(for: check)
                        try? context.save()
                        Haptics.success()
                    }
                    .buttonStyle(.secondary)
                }
                VetDisclaimer()
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .screenBackground()
        .navigationTitle(check.date.formatted(date: .abbreviated, time: .omitted))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button(role: .destructive) { confirmDelete = true } label: { Image(systemName: "trash") }
                    .accessibilityLabel(T("detail.delete"))
            }
        }
        .confirmationDialog(T("detail.delete.confirm"), isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(T("detail.delete"), role: .destructive) {
                FollowUpReminder.cancel(for: check)
                // Erst zurück, dann löschen, damit die Ansicht nie einen gelöschten Eintrag zeigt.
                let doomed = check
                let modelContext = context
                dismiss()
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    modelContext.delete(doomed)
                    try? modelContext.save()
                }
            }
        }
    }

    private var meta: String {
        let area = T("area.\(check.areaRaw)")
        return check.petName.isEmpty ? area : "\(check.petName) · \(area)"
    }

    private func markVet() {
        check.vetVisited = true
        try? context.save()
        Haptics.success()
        Achievements.evaluate(context: context, badges: badges)
    }
}
