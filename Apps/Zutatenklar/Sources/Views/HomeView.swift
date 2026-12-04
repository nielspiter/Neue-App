import SwiftUI
import SwiftData
import PhotoCore

/// Start: eigenes Prüfprofil, großer Prüf-Knopf, schnelles Nachschlagen einer E-Nummer, zuletzt geprüft.
struct HomeView: View {
    @Environment(\.theme) private var theme
    @Environment(CoreServices.self) private var core
    @Query(sort: \Check.date, order: .reverse) private var checks: [Check]
    let onScan: () -> Void
    let onLookup: (String) -> Void
    let onShowShelf: () -> Void
    let onShowProfile: () -> Void

    @State private var lookup = ""
    @State private var opened: Check?
    @State private var typing = false
    @Environment(\.modelContext) private var context

    @AppStorage(DietProfile.dietsKey) private var dietsRaw = ""
    @AppStorage(DietProfile.strictKey) private var strictRaw = ""
    private var profile: DietProfile { DietProfile.from(dietsRaw: dietsRaw, strictRaw: strictRaw) }
    private var openQuestions: [Check] { checks.filter { $0.askedMakerAt != nil && !$0.makerAnswered } }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    profileCard
                    scanCard
                    lookupCard
                    if !openQuestions.isEmpty { questionsCard }
                    if checks.isEmpty {
                        howItWorks
                    } else {
                        recent
                    }
                }
                .padding(16)
                .padding(.bottom, 80)
            }
            .screenBackground()
            .navigationTitle(T("tab.check"))
            .navigationDestination(item: $opened) { check in
                CheckDetailView(check: check)
            }
            .onAppear { if UserDefaults.standard.bool(forKey: "shotTyping") { typing = true } }
            .sheet(isPresented: $typing) {
                TypeIngredientsSheet { reading in
                    let check = Check(reading: reading, photo: nil)
                    context.insert(check)
                    try? context.save()
                    opened = check
                }
            }
        }
    }

    private var profileCard: some View {
        Button(action: onShowProfile) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(T("home.profile")).textRole(.note).foregroundStyle(.secondary)
                    FlowLayout(spacing: 6) {
                        ForEach(profile.diets) { Chip($0.title, systemImage: $0.symbol) }
                        Chip(profile.strictness.title, systemImage: profile.strictness.symbol)
                    }
                }
                Spacer(minLength: 8)
                Image(systemName: "chevron.right").foregroundStyle(.tertiary)
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .cardSurface()
        }
        .buttonStyle(.plain)
        .accessibilityHint(T("home.profile.hint"))
    }

    private var scanCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(T("home.scan.title")).textRole(.bodyStrong)
            Text(T("home.scan.sub")).textRole(.note).foregroundStyle(.secondary)
            Button(action: onScan) {
                Label(T("scan.button"), systemImage: "text.viewfinder")
            }
            .buttonStyle(.primary)
            Button { typing = true } label: {
                VStack(spacing: 2) {
                    Label(T("type.button"), systemImage: "keyboard")
                    Text(T("type.button.d")).textRole(.note).foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(.secondary)
            if !core.purchases.hasAccess {
                Text(T("home.free", AppRecipe.trialDays))
                    .textRole(.note).foregroundStyle(.secondary)
            } else if CheckGate.showsCapHint(usedToday: CheckQuota.standard.usedToday()) {
                Text(T("cap.hint", CheckGate.dailyCap - CheckQuota.standard.usedToday()))
                    .textRole(.note).foregroundStyle(.secondary)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardSurface()
    }

    private var lookupCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label(T("home.lookup"), systemImage: "books.vertical").textRole(.bodyStrong)
            HStack {
                TextField(T("home.lookup.placeholder"), text: $lookup)
                    .textInputAutocapitalization(.characters)
                    .autocorrectionDisabled()
                    .submitLabel(.search)
                    .onSubmit(submitLookup)
                    .padding(12)
                    .background(Color.cardBackground, in: RoundedRectangle(cornerRadius: 12))
                Button(T("home.lookup.go"), action: submitLookup)
                    .buttonStyle(.bordered)
                    .disabled(lookup.trimmingCharacters(in: .whitespaces).isEmpty)
            }
            Text(T("home.lookup.free")).textRole(.note).foregroundStyle(.secondary)
        }
        .padding(16)
        .cardSurface()
    }

    private var questionsCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(openQuestions.count == 1 ? T("home.questions.one") : T("home.questions", openQuestions.count), systemImage: "envelope.badge")
                .textRole(.bodyStrong)
            ForEach(openQuestions.prefix(3)) { check in
                Button { opened = check } label: {
                    HStack {
                        Text(check.displayName).textRole(.note).lineLimit(1)
                        Spacer()
                        if let asked = check.askedMakerAt {
                            Text(asked, format: .dateTime.day().month()).textRole(.note).foregroundStyle(.secondary)
                        }
                    }
                }
                .buttonStyle(.plain)
            }
            Text(T("home.questions.hint")).textRole(.note).foregroundStyle(.secondary)
        }
        .padding(16)
        .cardSurface()
    }

    private var howItWorks: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(T("home.how"))
            RoadmapView(steps: [
                RoadmapStep(id: "photo", title: T("plan.step.photo"), detail: T("plan.step.photo.d"), state: .current,
                            actionTitle: T("scan.button"), action: onScan),
                RoadmapStep(id: "clarify", title: T("plan.step.clarify"), detail: T("plan.step.clarify.d"), state: .upcoming),
                RoadmapStep(id: "shelf", title: T("plan.step.shelf"), detail: T("plan.step.shelf.d"), state: .upcoming)
            ])
        }
    }

    private var recent: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionHeader(T("home.recent"), trailing: nil)
            ForEach(checks.prefix(4)) { check in
                Button { opened = check } label: { CheckRow(check: check, profile: profile) }
                    .buttonStyle(.plain)
            }
            Button(T("home.all"), action: onShowShelf).textRole(.bodyStrong)
        }
    }

    private func submitLookup() {
        let query = lookup.trimmingCharacters(in: .whitespaces)
        guard !query.isEmpty else { return }
        onLookup(query)
        lookup = ""
    }
}

/// Eine Zeile für ein geprüftes Produkt (Start und Regal).
struct CheckRow: View {
    @Environment(\.theme) private var theme
    let check: Check
    let profile: DietProfile

    private var status: CheckStatus { Rules.status(check, profile: profile) }

    var body: some View {
        HStack(spacing: 12) {
            ProductThumb(data: check.photo, status: status)
            VStack(alignment: .leading, spacing: 3) {
                Text(check.displayName).textRole(.bodyStrong).lineLimit(1)
                HStack(spacing: 6) {
                    Text(check.date, format: .dateTime.day().month().year()).foregroundStyle(.secondary)
                    if check.askedMakerAt != nil && !check.makerAnswered {
                        Label(T("shelf.asked"), systemImage: "envelope").labelStyle(.titleAndIcon).foregroundStyle(theme.accentSecondary)
                    }
                }
                .textRole(.note)
            }
            Spacer(minLength: 6)
            StatusMark(status: status)
        }
        .padding(12)
        .cardSurface()
        .accessibilityElement(children: .combine)
    }
}
