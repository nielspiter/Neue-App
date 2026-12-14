import SwiftUI
import SwiftData
import PhotoCore

/// Start (Leitbild F1, Platz 1 der Entwurfsseite): oben die große Kamera-Fläche – ein Tipp bis zur Kamera –,
/// darunter das eigene Prüfprofil, schnelles Nachschlagen einer E-Nummer und zuletzt geprüft.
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

    @AppStorage(DietProfile.dietsKey) private var dietsRaw = ""
    @AppStorage(DietProfile.strictKey) private var strictRaw = ""
    private var profile: DietProfile { DietProfile.from(dietsRaw: dietsRaw, strictRaw: strictRaw) }
    private var openQuestions: [Check] { checks.filter { $0.askedMakerAt != nil && !$0.makerAnswered } }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    scanCard
                    profileCard
                    lookupCard
                    if !openQuestions.isEmpty { questionsCard }
                    if checks.isEmpty {
                        howItWorks
                    } else {
                        recent
                    }
                }
                .padding(20)
                .padding(.bottom, 80)
            }
            .screenBackground()
            .navigationTitle(T("tab.check"))
            .navigationDestination(item: $opened) { check in
                CheckDetailView(check: check)
            }
        }
    }

    private var profileCard: some View {
        Button(action: onShowProfile) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(T("home.profile")).font(theme.font(.caption, weight: .semibold)).foregroundStyle(.secondary)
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

    /// Große Kamera-Fläche: die ganze Fläche ist der Knopf (ein Tipp bis zur Kamera).
    private var scanCard: some View {
        Button(action: onScan) {
            VStack(alignment: .leading, spacing: 14) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(T("home.scan.title")).font(theme.heading(.title2)).foregroundStyle(.white)
                        Text(T("home.scan.sub")).font(theme.font(.subheadline)).foregroundStyle(.white.opacity(0.85))
                    }
                    Spacer(minLength: 8)
                }
                ZStack {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .strokeBorder(style: StrokeStyle(lineWidth: 2, dash: [8, 6]))
                        .foregroundStyle(.white.opacity(0.55))
                    VStack(spacing: 8) {
                        Image(systemName: "text.viewfinder").font(.system(size: 44, weight: .regular))
                        Text(T("scan.button")).font(theme.font(.headline, weight: .semibold))
                    }
                    .foregroundStyle(.white)
                }
                .frame(height: 150)
                if !core.purchases.hasAccess {
                    Text(core.gate.freeScansLeft == 1 ? T("home.free.one") : T("home.free", core.gate.freeScansLeft))
                        .font(theme.font(.footnote)).foregroundStyle(.white.opacity(0.8))
                }
            }
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            // Immer kräftiges Kobaltblau (auch im Dunkelmodus), damit weiße Schrift gut lesbar bleibt.
            .background(Color(hex: 0x1F4FD8).gradient, in: RoundedRectangle(cornerRadius: theme.cornerRadius + 4, style: .continuous))
            .overlay(alignment: .topTrailing) {
                Circle().fill(theme.accentSecondary).frame(width: 12, height: 12).padding(16).accessibilityHidden(true)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("scan.button"))
        .accessibilityHint(T("home.scan.sub"))
    }

    private var lookupCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label(T("home.lookup"), systemImage: "books.vertical").font(theme.font(.headline, weight: .semibold))
            HStack {
                TextField(T("home.lookup.placeholder"), text: $lookup)
                    .textInputAutocapitalization(.characters)
                    .autocorrectionDisabled()
                    .submitLabel(.search)
                    .onSubmit(submitLookup)
                    .padding(10)
                    .background(Color.cardBackground, in: RoundedRectangle(cornerRadius: 10))
                Button(T("home.lookup.go"), action: submitLookup)
                    .buttonStyle(.bordered)
                    .disabled(lookup.trimmingCharacters(in: .whitespaces).isEmpty)
            }
            Text(T("home.lookup.free")).font(theme.font(.caption)).foregroundStyle(.secondary)
        }
        .padding(16)
        .cardSurface()
    }

    private var questionsCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(openQuestions.count == 1 ? T("home.questions.one") : T("home.questions", openQuestions.count), systemImage: "envelope.badge")
                .font(theme.font(.headline, weight: .semibold))
            ForEach(openQuestions.prefix(3)) { check in
                Button { opened = check } label: {
                    HStack {
                        Text(check.displayName).font(theme.font(.subheadline)).lineLimit(1)
                        Spacer()
                        if let asked = check.askedMakerAt {
                            Text(asked, format: .dateTime.day().month()).font(theme.font(.caption)).foregroundStyle(.secondary)
                        }
                    }
                }
                .buttonStyle(.plain)
            }
            Text(T("home.questions.hint")).font(theme.font(.caption)).foregroundStyle(.secondary)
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
            Button(T("home.all"), action: onShowShelf).font(theme.font(.subheadline, weight: .semibold))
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
                Text(check.displayName).font(theme.font(.subheadline, weight: .semibold)).lineLimit(1)
                HStack(spacing: 6) {
                    Text(check.date, format: .dateTime.day().month().year()).foregroundStyle(.secondary)
                    if check.askedMakerAt != nil && !check.makerAnswered {
                        Label(T("shelf.asked"), systemImage: "envelope").labelStyle(.titleAndIcon).foregroundStyle(theme.accentSecondary)
                    }
                }
                .font(theme.font(.caption))
            }
            Spacer(minLength: 6)
            StatusMark(status: status)
        }
        .padding(12)
        .cardSurface()
        .accessibilityElement(children: .combine)
    }
}
