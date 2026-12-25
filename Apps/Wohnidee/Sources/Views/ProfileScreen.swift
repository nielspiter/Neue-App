import SwiftUI
import PhotoCore

/// Profil: Abo zuerst, dann Sprache und Wohnsituation; was übertragen wird und die Abzeichen stehen auf eigenen Unterseiten.
struct ProfileScreen: View {
    let rooms: [SavedRoom]
    let onDeleteAll: () -> Void
    @Environment(BadgeStore.self) private var badges
    @AppStorage(AppLanguage.storageKey) private var language = ""

    var body: some View {
        NavigationStack {
            CoreSettingsView(layout: CoreSettingsLayout(order: [.subscription, .app, .privacy, .help, .legal]), onDeleteAllData: onDeleteAll) {
                Section {
                    Picker(T("profile.language"), selection: Binding(get: { language }, set: { AppLanguage.select($0) })) {
                        Text(T("profile.language.device")).tag("")
                        ForEach(AppLanguage.all, id: \.code) { Text($0.name).tag($0.code) }
                    }
                    .accessibilityIdentifier("profile.language")
                    row(T("profile.housing"), housing)
                    Button(T("profile.redo")) { OnboardingStore.reset() }
                        .foregroundStyle(Grundriss.accent)
                } header: { Text(T("profile.home")) }
                Section {
                    NavigationLink(T("profile.leaves")) { sentPage }
                    NavigationLink { badgePage } label: {
                        row(T("profile.badges"), T("profile.badges.v", badges.unlocked.count, badges.all.count))
                    }
                }
            }
            .font(Grundriss.body)
            .navigationTitle(T("tab.profile"))
            .navigationBarTitleDisplayMode(.large)
        }
    }

    private var sentPage: some View {
        List {
            Section {
                fact(T("profile.leaves.photo"), T("profile.leaves.photo.v"))
                fact(T("profile.leaves.input"), T("profile.leaves.input.v"))
                fact(T("profile.leaves.rooms"), T("profile.leaves.rooms.v"))
            } footer: { Text(T("profile.ai.body")) }
        }
        .font(Grundriss.body)
        .navigationTitle(T("profile.leaves"))
        .navigationBarTitleDisplayMode(.inline)
    }

    /// Abzeichen als schlichte Liste: was es gibt und was schon geschafft ist.
    private var badgePage: some View {
        List(badges.all) { badge in
            let isDone = badges.isUnlocked(badge.id)
            HStack(alignment: .firstTextBaseline) {
                fact(badge.title, badge.detail)
                Spacer(minLength: 8)
                if isDone { Image(systemName: "checkmark").font(.body.weight(.semibold)).foregroundStyle(Grundriss.accent) }
            }
            .opacity(isDone ? 1 : 0.7)
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(isDone ? .isSelected : [])
        }
        .font(Grundriss.body)
        .navigationTitle(T("profile.badges"))
        .navigationBarTitleDisplayMode(.inline)
    }

    private func fact(_ title: String, _ detail: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title).font(Grundriss.strong).foregroundStyle(Grundriss.ink)
            Text(detail).font(Grundriss.note).foregroundStyle(Grundriss.mute)
        }
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .combine)
    }

    private var housing: String {
        switch OnboardingStore.load()["housing"] {
        case "rent": return T("q.housing.rent")
        case "own": return T("q.housing.own")
        default: return "–"
        }
    }

    /// Links die Sache, rechts die Angabe; bei großer Schrift untereinander.
    private func row(_ key: String, _ value: String) -> some View {
        AdaptiveRow {
            Text(key).foregroundStyle(Grundriss.ink)
            Spacer(minLength: 0)
            Text(value).foregroundStyle(Grundriss.mute).multilineTextAlignment(.trailing)
        }
        .accessibilityElement(children: .combine)
    }
}
