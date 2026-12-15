import SwiftUI
import SwiftData
import PhotoCore

/// „Ich“: Prüfungskarte oben (Datum, Tagesziel), Fehlerspur je Fach (Astra-Runde 1), Sprache, dann Abo, Datenschutz, Hilfe aus dem Kern.
struct ProfileScreen: View {
    @Environment(\.modelContext) private var context
    @Query private var cards: [StudyCard]
    @AppStorage(AppSprache.key) private var language = ""
    @AppStorage(StudyPlan.minutesKey) private var minutes = 20
    @State private var hasExam = StudyPlan.exam() != nil
    @State private var exam = StudyPlan.exam() ?? Calendar.current.date(byAdding: .month, value: 3, to: .now) ?? .now

    var body: some View {
        NavigationStack {
            CoreSettingsView(appSectionFirst: true, onDeleteAllData: deleteAll) {
                Section {
                    Toggle(T("profile.exam.toggle"), isOn: $hasExam)
                    if hasExam {
                        DatePicker(T("profile.exam"), selection: $exam, in: Date.now..., displayedComponents: .date)
                    }
                    Picker(T("profile.minutes"), selection: $minutes) {
                        ForEach([10, 20, 30, 40, 60], id: \.self) { Text(T("minutes.value", $0)).tag($0) }
                    }
                } header: {
                    Text(T("profile.plan"))
                } footer: {
                    Text(T("profile.plan.footer"))
                }
                Section {
                    let subjects = Array(Set(cards.filter { $0.lastAnswer >= 0 }.map { $0.deck?.subject ?? "other" })).sorted()
                    if subjects.isEmpty {
                        Text(T("profile.trail.empty")).foregroundStyle(Palette.muted)
                    }
                    ForEach(subjects, id: \.self) { subject in
                        let trail = Repetition.errorTrail(cards, subject: subject)
                        HStack {
                            Text(Subjects.title(subject)).foregroundStyle(Palette.ink)
                            Spacer()
                            ErrorTrail(answers: trail, size: 16)
                        }
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel(T("profile.trail.a11y", Subjects.title(subject), trail.filter { $0 != .again }.count, trail.count))
                    }
                } header: {
                    Text(T("profile.trail"))
                } footer: {
                    Text(T("profile.trail.footer"))
                }
                Section {
                    Picker(T("profile.language"), selection: $language) {
                        Text(T("profile.language.system")).tag("")
                        ForEach(AppSprache.supported, id: \.self) { code in
                            Text(AppSprache.nativeName(code)).tag(code)
                        }
                    }
                } footer: {
                    Text(T("profile.language.footer"))
                }
                Section {
                    Text(T("disclaimer.long")).font(.footnote).foregroundStyle(Palette.muted)
                }
            }
            .navigationTitle(T("tab.me"))
            .onChange(of: hasExam) { _, _ in saveExam() }
            .onChange(of: exam) { _, _ in saveExam() }
        }
    }

    private func saveExam() {
        if hasExam {
            UserDefaults.standard.set(exam.timeIntervalSince1970, forKey: StudyPlan.examKey)
        } else {
            UserDefaults.standard.removeObject(forKey: StudyPlan.examKey)
        }
    }

    private func deleteAll() {
        try? context.delete(model: StudyCard.self)
        try? context.delete(model: Deck.self)
        try? context.save()
        UserDefaults.standard.removeObject(forKey: StudyPlan.examKey)
        hasExam = false
    }
}
