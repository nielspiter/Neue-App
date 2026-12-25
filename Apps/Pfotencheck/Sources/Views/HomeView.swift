import SwiftUI
import SwiftData
import PhotoCore

/// Start: das Tier als Linie mit den Stellen, um die es geht, ein Satz dazu und genau ein nächster Schritt.
struct HomeView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
    @Query(sort: \Pet.createdAt) private var pets: [Pet]
    @Query(sort: \HealthCheck.date, order: .reverse) private var checks: [HealthCheck]
    @AppStorage("pfote.selectedPet") private var selectedRaw = ""
    @AppStorage(Contact.phoneKey) private var vetPhone = ""
    @State private var sheet: HomeSheet?
    @State private var opened: HealthCheck?
    @State private var askCheckup = false

    let onCheck: (SetupRequest) -> Void

    enum HomeSheet: String, Identifiable {
        case addPet, food, monthly
        var id: String { rawValue }
    }

    private var pet: Pet? { pets.first { $0.id.uuidString == selectedRaw } ?? pets.first }

    var body: some View {
        NavigationStack {
            ScrollView {
                if let pet {
                    page(pet)
                } else {
                    empty
                }
            }
            .paper(top: pet == nil ? Palette.page : Palette.field)
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(item: $opened) { CheckDetailView(check: $0, onCheck: onCheck) }
            .sheet(item: $sheet) { item in
                switch item {
                case .addPet: PetEditor(pet: nil)
                case .food: FoodCheckView(petID: pet?.id)
                case .monthly: if let pet { MonthlyCheckView(pet: pet) }
                }
            }
            .onAppear {
                if UserDefaults.standard.bool(forKey: "shotMonthly") { sheet = .monthly }
                if UserDefaults.standard.bool(forKey: "shotFood") { sheet = .food }
            }
        }
    }

    private var empty: some View {
        VStack(alignment: .leading, spacing: 18) {
            FigureField(maxWidth: 260) { BodyFigure(species: .dog, coat: .cream) }
                .padding(.top, 60)
                .background(Palette.field)
            VStack(alignment: .leading, spacing: 14) {
                Text(T("home.noPet.title")).font(AppFont.title).foregroundStyle(Palette.ink)
                Text(T("home.noPet.body")).font(AppFont.body).foregroundStyle(Palette.muted)
                Button(T("pet.add")) { sheet = .addPet }.buttonStyle(.primary)
                foodRow(nil)
            }
            .padding(.horizontal, 24)
        }
        .padding(.bottom, 24)
    }

    private func page(_ pet: Pet) -> some View {
        let mine = checks.filter { $0.petID == pet.id }
        let groups = SpotGroup.make(mine)
        let concerns = OnboardingStore.load().list("concerns").compactMap { BodyArea(rawValue: $0) }
        let step = NextStep.of(mine, concerns: concerns, species: pet.species)
        return VStack(alignment: .leading, spacing: 0) {
            VStack(spacing: 6) {
                PetTabs(pets: pets, selected: pet.id, onSelect: { selectedRaw = $0.id.uuidString }, onAdd: { sheet = .addPet })
                    .padding(.top, 10)
                FigureField {
                    BodyFigure(species: pet.species, coat: pet.coat, marks: marks(pet, groups: groups, step: step),
                               onMark: { mark in opened = groups.first { $0.id.uuidString == mark.id }?.relevant },
                               onTap: { startAt($0, pet: pet) })
                }
            }
            .background(Palette.field)
            VStack(alignment: .leading, spacing: 0) {
                now(pet, checks: mine, step: step)
                    .padding(.top, 22)
                    .padding(.bottom, 26)
                rows(pet)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 28)
        }
    }

    private func marks(_ pet: Pet, groups: [SpotGroup], step: NextStep) -> [BodyMark] {
        var all = pet.marks(groups)
        if case .look(let area) = step, area != .figure {
            all.append(BodyMark(id: "due", point: Spots.anchor(area, pet.species), kind: .due))
        }
        return all
    }

    /// Tippen auf das Tier: genau dort beginnt der neue Check.
    private func startAt(_ point: CGPoint, pet: Pet) {
        Haptics.tick()
        let hit = Spots.hit(point, species: pet.species, current: .skin)
        onCheck(SetupRequest(petID: pet.id, area: hit.area, spot: Spots.isFree(hit.area) ? hit.point : nil))
    }

    // MARK: Jetzt

    @ViewBuilder
    private func now(_ pet: Pet, checks: [HealthCheck], step: NextStep) -> some View {
        switch step {
        case .vet(let id):
            if let check = checks.first(where: { $0.id == id }) {
                statement(check, title: check.urgency.title, detail: check.urgency.advice, pet: pet) {
                    if check.urgency == .emergency {
                        EmergencyActions()
                    } else if let url = Contact.phoneURL(vetPhone) {
                        Button(T("emergency.callVet")) { openURL(url) }.buttonStyle(.primary)
                    } else {
                        Button(T("vet.find")) { openURL(Contact.practiceMapURL) }.buttonStyle(.primary)
                    }
                    Button(T("next.vet.done")) { markVet(check) }.buttonStyle(QuietButtonStyle())
                }
            }
        case .followUp(let id):
            if let check = checks.first(where: { $0.id == id }) {
                statement(check, title: T("next.follow"), detail: T("next.follow.d"), pet: pet) {
                    Button(T("plan.follow.action")) { onCheck(SetupRequest(followUp: check)) }.buttonStyle(.primary)
                }
            }
        case .appointment(let id):
            if let check = checks.first(where: { $0.id == id }) {
                statement(check, title: check.urgency.title, detail: appointmentDetail(check), pet: pet) {
                    Button(T("plan.follow.action")) { onCheck(SetupRequest(followUp: check)) }.buttonStyle(.primary)
                    Button(T("next.vet.done")) { markVet(check) }.buttonStyle(QuietButtonStyle())
                }
            }
        case .look(let area):
            look(area, pet: pet, checks: checks)
        }
    }

    private func appointmentDetail(_ check: HealthCheck) -> String {
        guard let date = check.followUpDate, !check.followUpDone else { return check.urgency.advice }
        return check.urgency.advice + " " + T("plan.follow", Dates.weekday(date)) + "."
    }

    private func statement<Actions: View>(_ check: HealthCheck, title: String, detail: String, pet: Pet,
                                          @ViewBuilder actions: () -> Actions) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            Button { opened = check } label: {
                VStack(alignment: .leading, spacing: 6) {
                    Text(Spots.name(area: check.area, side: check.side, point: check.spot, species: pet.species))
                        .font(AppFont.small).foregroundStyle(Palette.muted)
                    DotLine(level: check.urgency, text: title, font: AppFont.rounded(.title2, .bold))
                    Text(check.headline).font(AppFont.body).foregroundStyle(Palette.ink)
                    Text(detail).font(AppFont.small).foregroundStyle(Palette.muted)
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityHint(T("home.open.hint"))
            VStack(spacing: 6) { actions() }
            freeLeft
        }
    }

    private func look(_ area: BodyArea, pet: Pet, checks: [HealthCheck]) -> some View {
        let waiting = checks.first { $0.isOpen && $0.followUpDate != nil && !$0.followUpDone }
        let name = Spots.areaName(area, pet.species)
        return VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 6) {
                if let waiting, let date = waiting.followUpDate {
                    DotLine(level: waiting.urgency, text: T("plan.follow", Dates.weekday(date)), font: AppFont.rounded(.title2, .bold))
                    Text(waiting.headline).font(AppFont.body).foregroundStyle(Palette.ink)
                } else {
                    Text(checks.isEmpty ? T("home.first.title") : T("home.status.ok"))
                        .font(AppFont.rounded(.title2, .bold)).foregroundStyle(Palette.ink)
                }
                Text(checks.isEmpty ? T("home.first.body") : T("next.round.d", name)).font(AppFont.small).foregroundStyle(Palette.muted)
            }
            .fixedSize(horizontal: false, vertical: true)
            Button(T("next.round.action", name)) { onCheck(SetupRequest(petID: pet.id, area: area)) }
                .buttonStyle(.primary)
            freeLeft
        }
    }

    @ViewBuilder
    private var freeLeft: some View {
        if !core.purchases.hasAccess {
            Text(T("home.free", core.gate.freeScansLeft))
                .font(AppFont.rounded(.footnote)).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    // MARK: Weiteres

    private func rows(_ pet: Pet) -> some View {
        VStack(spacing: 0) {
            foodRow(pet)
            Button { askCheckup = true } label: {
                LinkRow(title: T("checkup.title"), detail: checkupText(pet))
            }
            .buttonStyle(.plain)
            .confirmationDialog(T("checkup.ask", pet.displayName), isPresented: $askCheckup, titleVisibility: .visible) {
                Button(T("checkup.done")) { markCheckup(pet) }
                Button(T("vet.find")) { openURL(Contact.practiceMapURL) }
                Button(T("common.cancel"), role: .cancel) {}
            }
            Button { sheet = .monthly } label: {
                LinkRow(title: T("checkin.row"), detail: monthlyText(pet))
            }
            .buttonStyle(.plain)
            Hairline()
        }
    }

    private func foodRow(_ pet: Pet?) -> some View {
        Button { sheet = .food } label: {
            LinkRow(title: T("food.title"), detail: T("food.entry"))
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("home.food")
    }

    private func checkupText(_ pet: Pet) -> String {
        guard let next = Triage.nextCheckup(last: pet.lastCheckup, ageGroup: pet.ageGroup) else { return T("checkup.unknown") }
        if next <= .now { return T("checkup.due") }
        return T("checkup.next", Dates.month(next))
    }

    private func monthlyText(_ pet: Pet) -> String {
        let entries = pet.checkIns
        if MonthlyCheck.isDue(entries, petCreated: pet.createdAt) { return T("checkin.invite") }
        if let finding = MonthlyCheck.findings(entries, fragile: pet.species.isFragile).first { return T(finding) }
        guard let last = entries.last else { return T("checkin.invite") }
        return T("checkin.last", Dates.medium(last.date))
    }

    private func markVet(_ check: HealthCheck) {
        check.vetVisited = true
        try? context.save()
        Haptics.success()
        CareReminders.refresh(context)
        Achievements.evaluate(context: context, badges: badges)
    }

    private func markCheckup(_ pet: Pet) {
        pet.lastCheckup = .now
        try? context.save()
        Haptics.success()
        core.notePositiveMoment()
        CareReminders.refresh(context)
        Achievements.evaluate(context: context, badges: badges)
    }
}
