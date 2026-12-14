import SwiftUI
import SwiftData
import PhotoCore

/// Profil, Grundstil Kreidekreis, Entwurf „Zwei Reiter“: „Wohnung“ (Angaben zur Wohnung, Stellen, Lüften heute,
/// Grenzen der App) und „App“ (Abo, Sprache, Abzeichen, Datenschutz, Hilfe und Löschen aus dem Kern).
struct ProfileScreen: View {
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Query private var spots: [Spot]
    @AppStorage(AppLanguage.key) private var language = ""
    @SceneStorage("wandklar.profile.tab") private var page = "home"
    /// Neu zeichnen, wenn der Fragebogen neu beantwortet wurde.
    @State private var refresh = 0

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                tabs
                    .padding(.horizontal, Style.gutter)
                    .padding(.top, 6)
                    .padding(.bottom, 10)
                if page == "app" { appPage } else { homePage }
            }
            .wandBackground()
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    // MARK: Reiter

    private var tabs: some View {
        HStack(spacing: 0) {
            tabButton("home", title: T("profile.tab.home"))
            tabButton("app", title: T("profile.tab.app"))
        }
        .overlay(RoundedRectangle(cornerRadius: Style.corner).strokeBorder(Style.ink, lineWidth: Style.stroke))
    }

    private func tabButton(_ id: String, title: String) -> some View {
        let active = page == id
        return Button { page = id } label: {
            Text(title)
                .font(Style.label(13, relativeTo: .subheadline))
                .foregroundStyle(active ? Style.paper : Style.ink)
                .frame(maxWidth: .infinity, minHeight: 44)
                .background(active ? Style.ink : Color.clear)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(active ? .isSelected : [])
    }

    // MARK: Wohnung

    private var homePage: some View {
        let answers = OnboardingStore.load()
        let _ = refresh
        let plan = AiringLog.plan
        let airedToday = AiringLog.doneHours().intersection(plan.hours).count
        return ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                fact(T("profile.housing"), Self.housingText(answers))
                fact(T("profile.household"), Self.householdText(answers))
                fact(T("profile.data.open"), "\(spots.filter { $0.resolvedAt == nil }.count)")
                fact(T("profile.data.resolved"), "\(spots.filter { $0.resolvedAt != nil }.count)")
                fact(T("profile.data.photos"), "\(spots.reduce(0) { $0 + $1.checks.count })")
                fact(T("profile.aired"), T("profile.aired.value", "\(airedToday)", "\(plan.perDay)"))
                Button(T("profile.redo")) {
                    OnboardingStore.reset()
                    refresh += 1
                }
                .buttonStyle(.chalkOutline)
                .padding(.top, 16)
                Text(T("profile.home.footer"))
                    .font(Style.text(13, relativeTo: .footnote)).foregroundStyle(Style.mute)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 10)
                Text(T("profile.data.footer"))
                    .font(Style.text(13, relativeTo: .footnote)).foregroundStyle(Style.mute)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 6)
                // Ehrliche Grenzen der App, in normaler Schrift, damit niemand eine Einschätzung für ein Gutachten hält.
                MonoLabel(text: T("profile.limits")).padding(.top, 22).padding(.bottom, 2)
                NumberedList(items: [T("profile.limits.1"), T("profile.limits.2"), T("profile.limits.3")])
            }
            .padding(.horizontal, Style.gutter)
            .padding(.bottom, 24)
        }
    }

    /// Steckbrief-Zeile: Feldname klein in Schreibmaschinenschrift, Wert groß darunter, Haarlinie.
    private func fact(_ key: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            MonoLabel(text: key)
            Text(value)
                .font(Style.heading(18, relativeTo: .headline)).foregroundStyle(Style.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.vertical, 11)
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(alignment: .bottom) { Hairline() }
        .accessibilityElement(children: .combine)
    }

    // MARK: App

    private var appPage: some View {
        CoreSettingsView(onDeleteAllData: deleteAll) {
            // Sprache der App, sofort wirksam (koordination/SOLL.md, Nachtrag 04:40).
            Section {
                Picker(selection: $language) {
                    Text(T("lang.system")).tag("")
                    ForEach(AppLanguage.codes, id: \.self) { code in
                        Text(AppLanguage.nativeName(code)).tag(code)
                    }
                } label: {
                    Label(T("lang.title"), systemImage: "globe")
                }
            } footer: {
                Text(T("lang.footer"))
            }
            Section {
                BadgeGrid(store: badges)
                    .padding(.vertical, 6)
            } header: {
                Text(T("profile.badges", "\(badges.unlocked.count)", "\(badges.all.count)"))
            }
        }
        .scrollContentBackground(.hidden)
    }

    private func deleteAll() {
        for spot in spots { Reminders.cancel(["wandklar.recheck.\(spot.id.uuidString)"]) }
        try? context.delete(model: SpotCheck.self)
        try? context.delete(model: Spot.self)
        try? context.delete(model: ClimateReading.self)
        try? context.save()
        badges.reset()
        Reminders.cancel(AiringLog.reminderIDs)
        AiringLog.reset()
    }

    static func housingText(_ answers: OnboardingAnswers) -> String {
        let value = answers["housing"] ?? ""
        return ["rent", "own_flat", "own_house"].contains(value) ? T("q.housing.\(value)") : T("profile.unknown")
    }

    static func householdText(_ answers: OnboardingAnswers) -> String {
        let list = answers.list("household").filter { ["kids", "lungs", "pregnant", "immune"].contains($0) }
        if list.isEmpty { return answers.list("household").contains("none") ? T("q.household.none") : T("profile.unknown") }
        return list.map { T("q.household.\($0)") }.joined(separator: ", ")
    }
}
