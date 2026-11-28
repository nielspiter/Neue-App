import SwiftUI
import SwiftData
import PhotoCore

/// Elternbereich: nur hinter der Elternsperre. Wochenbericht, Einstellungen, Zustimmung, Abo und Löschen.
struct ParentsView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Environment(CoreServices.self) private var core
    @Query(sort: \Find.date, order: .reverse) private var finds: [Find]
    @AppStorage("kids.keepPhotos") private var keepPhotos = false
    @State private var profile = FamilyProfile(answers: OnboardingStore.load())
    @State private var showConsent = false
    @AppStorage(WeekendReminder.key) private var weekendReminder = false
    let unlocked: Bool
    let onUnlock: () -> Void
    let onLeave: () -> Void

    var body: some View {
        if unlocked || UserDefaults.standard.bool(forKey: "seedDemo") {
            NavigationStack {
                CoreSettingsView(onDeleteAllData: deleteAll) {
                    weekSection
                    bookSection
                    childSection
                    photoSection
                    consentSection
                    aiSection
                }
                    .navigationTitle(T("tab.parents"))
                .onChange(of: profile) { _, new in
                    var answers = OnboardingStore.load()
                    new.apply(to: &answers)
                    OnboardingStore.save(answers)
                }
                .sheet(isPresented: $showConsent) {
                    ConsentView(showsLater: false) { showConsent = false }
                }
            }
        } else {
            ParentGateView(reason: T("gate.reason.parents"), onPass: onUnlock, onCancel: onLeave)
        }
    }

    private var report: WeekReport { WeekReport.make(finds: finds) }

    private var weekSection: some View {
        Section {
            HStack {
                StatTile(value: "\(report.finds)", label: T("parents.week.finds"), systemImage: "binoculars.fill")
                StatTile(value: "\(report.categories.count)", label: T("parents.week.pages"), systemImage: "books.vertical.fill")
                StatTile(value: report.quizRate.map { "\(Int(($0 * 100).rounded())) %" } ?? "–", label: T("parents.week.quiz"), systemImage: "star.fill")
            }
            .listRowInsets(EdgeInsets(top: 8, leading: 8, bottom: 8, trailing: 8))
            if !report.categories.isEmpty {
                Text(T("parents.week.topics", report.categories.map(\.title).joined(separator: ", ")))
                    .font(theme.font(.subheadline))
            }
            Text(T("parents.week.missions", report.missionsDone)).font(theme.font(.subheadline))
            ForEach(talkTips, id: \.self) { tip in
                Label(tip, systemImage: "bubble.left.and.bubble.right.fill").font(theme.font(.subheadline))
            }
        } header: {
            Text(T("parents.week"))
        } footer: {
            Text(T("parents.week.footer"))
        }
    }

    /// Gesprächsideen aus den Funden der letzten Tage (von der KI, je Fund eine).
    private var talkTips: [String] {
        Self.uniqueTips(finds.prefix(12).compactMap { $0.analysis?.parentTip })
    }

    /// Jede Idee nur einmal, höchstens drei. Groß/klein und Leerzeichen zählen nicht.
    static func uniqueTips(_ tips: [String], limit: Int = 3) -> [String] {
        var seen = Set<String>()
        var result: [String] = []
        for tip in tips {
            let clean = tip.trimmingCharacters(in: .whitespacesAndNewlines)
            let key = clean.lowercased()
            guard !clean.isEmpty, seen.insert(key).inserted else { continue }
            result.append(clean)
            if result.count == limit { break }
        }
        return result
    }

    /// Entdecker-Buch (PDF) und Erinnerung: das Ergebnis mit einem Tipper zu Oma, Kita oder Drucker.
    private var bookSection: some View {
        Section {
            ShareLink(item: book, preview: SharePreview(T("book.file"), image: Image(systemName: "book.closed.fill"))) {
                Label(T("parents.book"), systemImage: "book.closed.fill")
            }
            .disabled(finds.isEmpty)
            Toggle(isOn: Binding(get: { weekendReminder }, set: { on in
                weekendReminder = on
                Task { weekendReminder = await WeekendReminder.set(on) }
            })) {
                Label(T("parents.reminder"), systemImage: "bell.fill")
            }
            .tint(theme.accent)
        } header: {
            Text(T("parents.share"))
        } footer: {
            Text(T("parents.share.footer"))
        }
    }

    private var book: ExplorerBook {
        ExplorerBook(title: T("book.title"), entries: finds.reversed().map { find in
            let a = find.analysis
            return BookEntry(name: find.name, date: find.date, category: find.category.title,
                             explanation: a?.explanation ?? [], funFact: a?.funFact ?? "", photo: find.photo)
        })
    }

    private var childSection: some View {
        Section {
            Picker(T("parents.age"), selection: $profile.ageBand) {
                ForEach(AgeBand.allCases) { band in Label(band.title, systemImage: band.symbol).tag(band) }
            }
            Toggle(T("parents.autoread"), isOn: $profile.autoRead).tint(theme.accent)
            NavigationLink(T("parents.interests")) {
                List(Interest.allCases) { interest in
                    Toggle(isOn: Binding(
                        get: { profile.interests.contains(interest) },
                        set: { on in
                            if on { if !profile.interests.contains(interest) { profile.interests.append(interest) } } else { profile.interests.removeAll { $0 == interest } }
                        }
                    )) { Label(interest.title, systemImage: interest.symbol) }
                    .tint(theme.accent)
                }
                .navigationTitle(T("parents.interests"))
            }
        } header: {
            Text(T("parents.child"))
        } footer: {
            Text(T("parents.child.footer"))
        }
    }

    private var photoSection: some View {
        Section {
            Toggle(T("consent.keep"), isOn: $keepPhotos).tint(theme.accent)
            if !keepPhotos, finds.contains(where: { $0.photo != nil }) {
                Button(T("parents.photos.remove"), role: .destructive) {
                    for find in finds { find.photo = nil }
                    try? context.save()
                }
            }
        } footer: {
            Text(T("consent.keep.sub"))
        }
    }

    private var consentSection: some View {
        Section {
            if core.hasAIConsent {
                Label(T("parents.consent.given", (ParentConsent.date ?? .now).formatted(date: .abbreviated, time: .omitted)), systemImage: "checkmark.shield.fill")
            } else {
                Label(T("parents.consent.missing"), systemImage: "exclamationmark.shield.fill").foregroundStyle(.orange)
                Button(T("parents.consent.give")) { showConsent = true }
            }
        } header: {
            Text(T("parents.consent"))
        } footer: {
            Text(T("parents.consent.footer"))
        }
    }

    private var aiSection: some View {
        Section {
            Text(T("parents.ai.body")).font(theme.font(.subheadline))
        } header: {
            Text(T("parents.ai"))
        }
    }

    private func deleteAll() {
        try? context.delete(model: Find.self)
        try? context.save()
        badges.reset()
        ParentConsent.withdraw(core: core)
        UserDefaults.standard.removeObject(forKey: "kids.keepPhotos")
        weekendReminder = false
        Task { _ = await WeekendReminder.set(false) }
    }
}
