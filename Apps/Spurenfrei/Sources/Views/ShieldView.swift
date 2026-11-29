import SwiftUI
import SwiftData
import PhotoCore

/// Start "Prüfen": das eigene Schutzprofil, der Knopf zum Prüfen, was ansteht und die letzten Prüfungen.
struct ShieldView: View {
    @Environment(\.theme) private var theme
    @Environment(CoreServices.self) private var core
    @Query(sort: \Check.date, order: .reverse) private var checks: [Check]
    @AppStorage(Keys.cardShown) private var cardShown = false
    let onScan: () -> Void
    let onShowCard: () -> Void
    let onShowShelf: () -> Void

    @AppStorage(AllergyProfile.storageKey) private var answersData = Data()
    @AppStorage(Household.extrasKey) private var extrasData = Data()
    @AppStorage(Household.activeKey) private var activeID = Person.meID
    private var people: [Person] { Household.people(answersData: answersData, extrasData: extrasData) }
    private var person: Person { Household.active(people, id: activeID) }
    private var profile: AllergyProfile { person.profile }

    private var due: [Check] { ShelfInsights.dueForRecheck(checks) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    PersonPicker(people: people, activeID: $activeID)
                    shieldCard
                    scanCard
                    if !due.isEmpty { recheckCard }
                    if let last = checks.first { lastCheck(last) }
                    if !startSteps.allSatisfy({ $0.state == .done }) {
                        SectionHeader(T("home.start"))
                        RoadmapView(steps: startSteps)
                    }
                    if profile.severity == .severe { emergencyCard }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 110) // Platz für die schwebende Menüleiste
            }
            .screenBackground()
            .navigationTitle(T("home.title"))
        }
    }

    // MARK: Schutzprofil

    private var shieldCard: some View {
        Card(padding: 20) {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Label(person.isMe ? T("home.profile") : T("home.profile.for", person.name), systemImage: "checkmark.shield.fill")
                        .font(theme.font(.headline, weight: .semibold))
                        .foregroundStyle(theme.accent)
                    Spacer()
                    InfoPill(profile.severity.title, systemImage: profile.severity.symbol,
                             tint: profile.severity == .severe ? FindingStatus.contains.color : .secondary)
                }
                if profile.isEmpty {
                    Text(T("home.profile.empty")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                } else {
                    FlowLayout(spacing: 8) {
                        ForEach(profile.allergens) { allergen in
                            HStack(spacing: 6) {
                                AllergenLetter(allergen: allergen, tint: theme.accent)
                                Text(allergen.title).font(theme.font(.subheadline, weight: .semibold))
                            }
                            .padding(.trailing, 10)
                            .padding(3)
                            .background(Capsule().fill(theme.accent.opacity(0.1)))
                        }
                        ForEach(profile.custom, id: \.self) { entry in
                            Label(entry, systemImage: "plus.circle.fill")
                                .font(theme.font(.subheadline, weight: .semibold))
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(Capsule().fill(theme.accentSecondary.opacity(0.18)))
                        }
                    }
                }
                Text(T("home.profile.change")).font(theme.font(.caption)).foregroundStyle(.secondary)
            }
        }
    }

    // MARK: Prüfen

    private var scanCard: some View {
        Card(padding: 20) {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(T("home.scan.title")).font(theme.heading(.title2))
                    Text(T("home.scan.sub")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                }
                // Die drei Arten öffnen die Kamera; der große Knopf zum Prüfen ist der schwebende Knopf unten,
                // damit es keinen doppelten Hauptknopf gibt.
                HStack(spacing: 10) {
                    mode("list.bullet.rectangle.portrait.fill", T("home.mode.label"))
                    mode("fork.knife", T("home.mode.dish"))
                    mode("menucard.fill", T("home.mode.menu"))
                }
                if !core.purchases.hasAccess {
                    InfoPill(T("home.free", core.gate.freeScansLeft), systemImage: "camera", tint: theme.accent)
                }
            }
        }
    }

    private func mode(_ symbol: String, _ title: String) -> some View {
        Button(action: onScan) {
        VStack(spacing: 6) {
            Image(systemName: symbol).font(.title3).foregroundStyle(theme.accent)
            Text(title).font(theme.font(.caption, weight: .semibold)).lineLimit(1).minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(theme.accent.opacity(0.07)))
        .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }

    // MARK: Erneut prüfen

    private var recheckCard: some View {
        Button(action: onShowShelf) {
            Card {
                HStack(spacing: 14) {
                    Image(systemName: "arrow.triangle.2.circlepath")
                        .font(.title2)
                        .foregroundStyle(FindingStatus.traces.color)
                        .frame(width: 40)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(due.count == 1 ? T("home.recheck.title.one") : T("home.recheck.title", due.count)).font(theme.font(.headline, weight: .semibold))
                        Text(T("home.recheck.sub")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                    }
                    Spacer()
                    Image(systemName: "chevron.right").foregroundStyle(.secondary)
                }
            }
        }
        .buttonStyle(.plain)
    }

    // MARK: Zuletzt

    private func lastCheck(_ check: Check) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionHeader(T("home.last"))
            NavigationLink { CheckDetailView(check: check) } label: { CheckRow(check: check, profile: profile) }
                .buttonStyle(.plain)
            Button(T("home.last.all"), action: onShowShelf)
                .font(theme.font(.subheadline, weight: .semibold))
        }
    }

    // MARK: Erste Schritte (Fahrplan)

    private var startSteps: [RoadmapStep] {
        let hasCheck = !checks.isEmpty
        let rechecked = ShelfInsights.recheckedProducts(checks) > 0
        let raw: [(String, String, String, Bool, String?, (() -> Void)?)] = [
            ("profile", T("step.profile"), T("step.profile.d"), !profile.isEmpty, nil, nil),
            ("check", T("step.check"), T("step.check.d"), hasCheck, T("scan.button"), onScan),
            ("card", T("step.card"), T("step.card.d"), cardShown, T("step.card.action"), onShowCard),
            ("recheck", T("step.recheck"), T("step.recheck.d"), rechecked, T("step.recheck.action"), onShowShelf)
        ]
        let firstOpen = raw.firstIndex { !$0.3 }
        return raw.enumerated().map { index, step in
            let state: RoadmapStep.Status = step.3 ? .done : (index == firstOpen ? .current : .upcoming)
            return RoadmapStep(id: step.0, title: step.1, detail: step.2, state: state,
                               actionTitle: state == .current ? step.4 : nil, action: state == .current ? step.5 : nil)
        }
    }

    // MARK: Notfall

    private var emergencyCard: some View {
        Label {
            VStack(alignment: .leading, spacing: 4) {
                Text(T("home.emergency.title")).font(theme.font(.subheadline, weight: .semibold))
                Text(T("home.emergency.body")).font(theme.font(.footnote)).foregroundStyle(.secondary)
            }
        } icon: {
            Image(systemName: "cross.case.fill").foregroundStyle(FindingStatus.contains.color)
        }
        .padding(.top, 4)
    }
}

/// Zeile für eine Prüfung.
struct CheckRow: View {
    @Environment(\.theme) private var theme
    let check: Check
    let profile: AllergyProfile

    var body: some View {
        Card(padding: 12) {
            HStack(spacing: 14) {
                Group {
                    if let data = check.photo, let image = UIImage(data: data) {
                        Image(uiImage: image).resizable().scaledToFill()
                    } else {
                        ZStack { theme.accent.opacity(0.12); Image(systemName: symbol).foregroundStyle(theme.accent) }
                    }
                }
                .frame(width: 48, height: 48)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                VStack(alignment: .leading, spacing: 3) {
                    Text(check.displayName).font(theme.font(.headline, weight: .semibold)).lineLimit(1)
                    if let verdict {
                        Text(summary(verdict)).font(theme.font(.subheadline)).foregroundStyle(.secondary).lineLimit(2)
                    }
                    Text(check.date.formatted(date: .abbreviated, time: .omitted)).font(.caption).foregroundStyle(.tertiary)
                }
                Spacer()
                if let verdict { VerdictDot(verdict: verdict) }
            }
        }
    }

    private var verdict: Verdict? {
        check.analysis.map { AllergenCheck.verdict(for: $0, profile: profile) }
    }

    private var symbol: String {
        switch check.kind {
        case .dish: return "fork.knife"
        case .menu: return "menucard"
        default: return "list.bullet.rectangle.portrait"
        }
    }

    private func summary(_ verdict: Verdict) -> String {
        if verdict.hits.isEmpty { return VerdictStyle(verdict, theme: theme).title }
        return verdict.hits.prefix(3).map(\.title).joined(separator: ", ")
    }
}
