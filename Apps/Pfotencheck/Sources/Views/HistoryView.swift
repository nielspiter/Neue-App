import SwiftUI
import SwiftData
import PhotoCore

/// Akte eines Tiers: alle Stellen auf der Körperlinie, darunter eine Zeile je Stelle, und der Bericht für die Praxis.
struct HistoryView: View {
    @Query(sort: \Pet.createdAt) private var pets: [Pet]
    @Query(sort: \HealthCheck.date, order: .reverse) private var checks: [HealthCheck]
    @AppStorage("pfote.selectedPet") private var selectedRaw = ""
    @State private var opened: HealthCheck?

    let onCheck: (SetupRequest) -> Void

    private var pet: Pet? { pets.first { $0.id.uuidString == selectedRaw } ?? pets.first }

    var body: some View {
        NavigationStack {
            ScrollView {
                if let pet { page(pet) } else { empty(nil).padding(.top, 60) }
            }
            .paper(top: pet == nil ? Palette.page : Palette.field)
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(item: $opened) { CheckDetailView(check: $0, onCheck: onCheck) }
            .onAppear {
                // Bildschirmfoto (`-shotDetail YES`): der neueste Check.
                if UserDefaults.standard.bool(forKey: "shotDetail"), opened == nil {
                    opened = checks.first { $0.petID == pet?.id }
                }
            }
        }
    }

    private func page(_ pet: Pet) -> some View {
        let mine = checks.filter { $0.petID == pet.id }
        let groups = SpotGroup.make(mine)
        let spots = groups.filter { $0.latest.area != .figure }
        let shape = mine.filter { $0.bodyScore > 0 && $0.area == .figure }
        return VStack(alignment: .leading, spacing: 0) {
            VStack(spacing: 6) {
                PetTabs(pets: pets, selected: pet.id, onSelect: { selectedRaw = $0.id.uuidString })
                    .padding(.top, 10)
                FigureField(maxWidth: 280) {
                    BodyFigure(species: pet.species, coat: pet.coat, marks: pet.marks(groups),
                               onMark: { mark in opened = groups.first { $0.id.uuidString == mark.id }?.relevant })
                }
            }
            .background(Palette.field)
            VStack(alignment: .leading, spacing: 26) {
                if mine.isEmpty {
                    empty(pet)
                } else {
                    VStack(alignment: .leading, spacing: 14) {
                        Text(summary(groups)).font(AppFont.section).foregroundStyle(Palette.ink)
                            .fixedSize(horizontal: false, vertical: true)
                            .accessibilityAddTraits(.isHeader)
                        VStack(spacing: 0) {
                            ForEach(spots) { group in
                                Button { opened = group.relevant } label: { SpotRow(group: group, species: pet.species) }
                                    .buttonStyle(.plain)
                            }
                            // Figur ohne Skalenwert (andere Tierarten) steht als normale Zeile da.
                            ForEach(groups.filter { $0.latest.area == .figure && shape.isEmpty }) { group in
                                Button { opened = group.relevant } label: { SpotRow(group: group, species: pet.species) }
                                    .buttonStyle(.plain)
                            }
                            Hairline()
                        }
                    }
                    if !shape.isEmpty { BodyTrend(checks: shape, onOpen: { opened = $0 }) }
                }
                if !mine.isEmpty || !pet.checkIns.isEmpty { ReportButtons(pet: pet, checks: mine) }
            }
            .padding(.horizontal, 24)
            .padding(.top, 22)
            .padding(.bottom, 28)
        }
    }

    private func summary(_ groups: [SpotGroup]) -> String {
        let open = groups.filter(\.isOpen).count
        return open == 0 ? T("history.spots", groups.count) : T("history.spots", groups.count) + ", " + T("history.open.count", open)
    }

    private func empty(_ pet: Pet?) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(T("history.empty.title")).font(AppFont.section).foregroundStyle(Palette.ink)
            Text(T("history.empty.body")).font(AppFont.body).foregroundStyle(Palette.muted)
            Button(T("history.empty.action")) { onCheck(SetupRequest(petID: pet?.id)) }.buttonStyle(.primary)
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.horizontal, pet == nil ? 24 : 0)
    }
}

/// Eine Stelle: letztes Foto, Name, was zu sehen war, Stand.
struct SpotRow: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let group: SpotGroup
    let species: Species

    var body: some View {
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 10)) : AnyLayout(HStackLayout(alignment: .top, spacing: 14))
        VStack(spacing: 0) {
            Hairline()
            layout {
                CheckThumb(check: group.latest)
                VStack(alignment: .leading, spacing: 4) {
                    Text(Spots.name(area: group.latest.area, side: group.latest.side, point: group.latest.spot, species: species))
                        .font(AppFont.strong).foregroundStyle(Palette.ink)
                    Text(group.latest.headline).font(AppFont.small).foregroundStyle(Palette.ink)
                        .lineLimit(typeSize.isAccessibilitySize ? nil : 2)
                    if group.isOpen {
                        DotLine(level: group.urgency, text: state, font: AppFont.rounded(.subheadline, .semibold))
                    } else {
                        Text(state).font(AppFont.small).foregroundStyle(Palette.muted)
                    }
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.vertical, 14)
            .contentShape(Rectangle())
        }
        .accessibilityElement(children: .combine)
    }

    private var state: String {
        let date = Dates.ago(group.latest.date)
        let head = group.isOpen ? group.urgency.short : T("history.done")
        return group.checks.count > 1 ? "\(head) · \(date) · \(T("history.photos", group.checks.count))" : "\(head) · \(date)"
    }
}

/// Figur im Verlauf: Punkte auf einer Zeitlinie, das grüne Band ist der Bereich 4 bis 5.
struct BodyTrend: View {
    let checks: [HealthCheck]
    let onOpen: (HealthCheck) -> Void

    private var points: [HealthCheck] { Array(checks.prefix(7).reversed()) }

    var body: some View {
        TextSection(title: T("history.body")) {
            if let last = points.last {
                Text(BodyScore.label(last.bodyScore) + ", " + T("history.body.of", last.bodyScore)).font(AppFont.strong).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if points.count > 1 { chart }
            Text(T("history.body.note")).font(AppFont.rounded(.footnote)).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
            if let last = points.last {
                Button(T("history.body.open")) { onOpen(last) }.buttonStyle(QuietButtonStyle())
            }
        }
    }

    private var chart: some View {
        VStack(spacing: 6) {
            GeometryReader { geo in
                let unit = geo.size.height / 9
                let step = geo.size.width / CGFloat(points.count)
                ZStack(alignment: .topLeading) {
                    Rectangle().fill(Urgency.watch.color.opacity(0.18)).frame(height: unit * 2).offset(y: unit * 4)
                    Path { path in
                        for (index, check) in points.enumerated() {
                            let point = position(check, index: index, step: step, unit: unit)
                            if index == 0 { path.move(to: point) } else { path.addLine(to: point) }
                        }
                    }
                    .stroke(Palette.ink, style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
                    ForEach(Array(points.enumerated()), id: \.element.id) { index, check in
                        Circle().fill(Palette.ink).frame(width: 10, height: 10)
                            .position(position(check, index: index, step: step, unit: unit))
                    }
                }
            }
            .frame(height: 110)
            HStack(spacing: 0) {
                ForEach(points) { check in
                    Text("\(check.bodyScore)\n\(Dates.short(check.date))")
                        .font(AppFont.rounded(.caption)).foregroundStyle(Palette.muted)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity)
                }
            }
            .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(points.map { "\(Dates.short($0.date)): \($0.bodyScore)" }.joined(separator: ", "))
    }

    /// 9 liegt oben, 1 unten; jeder Wert in der Mitte seines Streifens.
    private func position(_ check: HealthCheck, index: Int, step: CGFloat, unit: CGFloat) -> CGPoint {
        CGPoint(x: step * (CGFloat(index) + 0.5), y: unit * (CGFloat(9 - check.bodyScore) + 0.5))
    }
}

/// Ein Check aus der Akte: was war, wie es weitergeht, was früher an derselben Stelle war, Notiz aus der Praxis.
struct CheckDetailView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \Pet.createdAt) private var pets: [Pet]
    @Query(sort: \HealthCheck.date, order: .reverse) private var checks: [HealthCheck]
    @Bindable var check: HealthCheck
    let onCheck: (SetupRequest) -> Void
    @State private var confirmDelete = false
    @State private var isGone = false

    private var species: Species { pets.first { $0.id == check.petID }?.species ?? .other }
    /// Andere Checks derselben Stelle, neueste zuerst.
    private var others: [HealthCheck] {
        let group = SpotGroup.make(checks.filter { $0.petID == check.petID }).first { $0.checks.contains { $0.id == check.id } }
        return (group?.checks ?? []).filter { $0.id != check.id }
    }

    var body: some View {
        ScrollView {
            // Nach dem Löschen läuft noch die Zurück-Bewegung: Einen gelöschten Eintrag darf niemand mehr lesen.
            if !isGone { content }
        }
        .background(Palette.page.ignoresSafeArea())
        .navigationTitle(isGone ? "" : Dates.medium(check.date))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button(role: .destructive) { confirmDelete = true } label: { Image(systemName: "trash") }
                    .accessibilityLabel(T("detail.delete"))
            }
        }
        .confirmationDialog(T("detail.delete.confirm"), isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(T("detail.delete"), role: .destructive, action: delete)
            Button(T("common.cancel"), role: .cancel) {}
        }
        .onDisappear { if !isGone { try? context.save() } }
    }

    private var content: some View {
        VStack(alignment: .leading, spacing: 26) {
            if let data = check.photo, let image = UIImage(data: data) {
                Color.clear.frame(height: 240)
                    .overlay { Image(uiImage: image).resizable().scaledToFill() }
                    .clipped()
                    .accessibilityHidden(true)
            }
            VStack(alignment: .leading, spacing: 26) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(place).font(AppFont.small).foregroundStyle(Palette.muted)
                    DotLine(level: check.urgency, text: check.urgency.title, font: AppFont.title)
                        .accessibilityAddTraits(.isHeader)
                        .dynamicTypeSize(...DynamicTypeSize.accessibility3)
                    if !check.isOpen { Text(T("history.done")).font(AppFont.strong).foregroundStyle(Palette.muted) }
                }
                .fixedSize(horizontal: false, vertical: true)
                next
                let analysis = check.analysis
                TextSection(title: T("result.seen")) {
                    Sentences(items: [check.headline.sentence] + (analysis?.observations ?? []))
                }
                BodyScale(score: check.bodyScore, summary: analysis?.bodyCondition.summary ?? "")
                if let analysis {
                    if check.isOpen, !analysis.untilVet.isEmpty {
                        TextSection(title: check.urgency == .watch ? T("result.care") : T("result.now")) { Sentences(items: analysis.untilVet) }
                    }
                    if !analysis.warningSigns.isEmpty {
                        TextSection(title: T("result.warning"), tint: Palette.alarm) { Sentences(items: analysis.warningSigns) }
                    }
                    if !analysis.possibleCauses.isEmpty { CausesView(causes: analysis.possibleCauses) }
                }
                if !others.isEmpty { earlier }
                note
                VetDisclaimer()
            }
            .padding(.horizontal, 24)
        }
        .padding(.top, check.photo == nil ? 12 : 0)
        .padding(.bottom, 28)
    }

    private var place: String {
        let name = Spots.name(area: check.area, side: check.side, point: check.spot, species: species)
        return check.petName.isEmpty ? name : "\(pets.first { $0.id == check.petID }?.displayName ?? check.petName) · \(name)"
    }

    @ViewBuilder
    private var next: some View {
        if check.isOpen {
            VStack(alignment: .leading, spacing: 18) {
                if check.urgency >= .soon, !check.vetVisited {
                    Text(check.urgency.advice).font(AppFont.body).foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                    if check.urgency == .emergency { EmergencyActions() }
                    Button(T("next.vet.done"), action: markVet).buttonStyle(.secondary)
                }
                FollowUpLine(check: check)
                if check.followUpDate != nil, !check.followUpDone {
                    Button(T("plan.follow.action")) { onCheck(SetupRequest(followUp: check)) }.buttonStyle(.primary)
                }
                Button(T("detail.close"), action: close).buttonStyle(QuietButtonStyle())
            }
        }
    }

    private var earlier: some View {
        TextSection(title: T("detail.earlier")) {
            VStack(spacing: 0) {
                ForEach(others) { item in
                    NavigationLink { CheckDetailView(check: item, onCheck: onCheck) } label: {
                        VStack(spacing: 0) {
                            Hairline()
                            HStack(alignment: .top, spacing: 14) {
                                CheckThumb(check: item, size: 56)
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(Dates.medium(item.date)).font(AppFont.small).foregroundStyle(Palette.muted)
                                    DotLine(level: item.urgency, text: item.urgency.short, font: AppFont.rounded(.subheadline, .semibold))
                                    Text(item.headline).font(AppFont.small).foregroundStyle(Palette.ink)
                                }
                                .multilineTextAlignment(.leading)
                                .fixedSize(horizontal: false, vertical: true)
                                Spacer(minLength: 0)
                            }
                            .padding(.vertical, 12)
                            .contentShape(Rectangle())
                        }
                    }
                    .buttonStyle(.plain)
                }
                Hairline()
            }
        }
    }

    private var note: some View {
        TextSection(title: T("detail.note")) {
            TextField(T("detail.note.placeholder"), text: $check.note, axis: .vertical)
                .font(AppFont.body)
                .lineLimit(2...10)
                .padding(14)
                .background(Palette.field, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
    }

    private func markVet() {
        check.vetVisited = true
        saved()
        Achievements.evaluate(context: context, badges: badges)
    }

    private func close() {
        check.vetVisited = true
        check.followUpDone = true
        saved()
    }

    private func saved() {
        try? context.save()
        Haptics.success()
        CareReminders.refresh(context)
    }

    private func delete() {
        isGone = true
        dismiss()
        let doomed = check
        let modelContext = context
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 600_000_000)
            modelContext.delete(doomed)
            try? modelContext.save()
            CareReminders.refresh(modelContext)
        }
    }
}
