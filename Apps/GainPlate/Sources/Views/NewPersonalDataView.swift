import SwiftUI
import SwiftData
import PhotoCore

/// Neue Oberfläche, Auflage Prüfer „Angaben“: Geschlecht, Geburtsjahr und Größe ändern, der Plan wird mit denselben
/// Regeln wie nach dem Fragebogen neu gerechnet (`PersonalDataUpdate`). Das Gewicht steht nicht hier (Gewichts-Blatt).
/// Dazu der Profilname und „Fragen neu beantworten“ (mit Rückfrage). Aussehen nur über `SurfaceStyle.current`.
struct NewPersonalDataView: View {
    @Environment(CoreServices.self) private var core
    @Environment(PlanStore.self) private var planStore
    @Query(sort: \WeightEntry.date) private var weights: [WeightEntry]

    @State private var sex: GainPlan.Sex = .other
    @State private var birthYear: Int = Calendar.current.component(.year, from: .now) - 25
    @State private var heightCm: Double = 175
    @State private var loaded = false
    @State private var message: String?
    @State private var notice: SafetyNotice.Reason?
    @State private var confirmReset = false
    /// D44: Ernährungsform und Wünsche aus dem Fragebogen (nur auf dem iPhone, ändern den Plan nicht).
    @State private var diet: String = ""
    @State private var wishes: [String] = []

    private var style: SurfaceStyle { SurfaceStyle.current }
    /// GP-0346b: nur Jahre ab dem Mindestalter (vorher bis zum laufenden Jahr, abgelehnt erst beim Speichern).
    private var years: [Int] { Array(PersonalDataUpdate.allowedBirthYears().reversed()) }

    private var input: PersonalDataUpdate.Input {
        PersonalDataUpdate.Input(sex: sex, birthYear: birthYear, heightCm: heightCm)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: style.spacing.s) {
                fieldsCard
                if let message {
                    Text(message)
                        .font(.footnote)
                        .foregroundColor(style.secondaryText.color)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                if let notice {
                    Text(T(SafetyNotice.textKey(notice)))
                        .font(.subheadline)
                        .foregroundColor(style.primaryText.color)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .surfaceCard()
                }
                TargetNoticeCard()
                OwnTargetQuestions()
                eatingCard
                Button(T("pd1.save")) { save() }
                    .buttonStyle(SurfacePrimaryButtonStyle())
                    .disabled(planStore.plan == nil)
                NavigationLink {
                    ProfileNameView()
                } label: {
                    linkRow(symbol: "person.text.rectangle", title: T("pd1.name"))
                }
                .buttonStyle(.plain)
                Button {
                    confirmReset = true
                } label: {
                    linkRow(symbol: "arrow.counterclockwise", title: T("pd1.reanswer"))
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, style.spacing.m)
            .padding(.vertical, style.spacing.m)
        }
        .background(style.background.color.ignoresSafeArea())
        .navigationTitle(T("np13.row.angaben"))
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { load() }
        .confirmationDialog(T("pd1.reanswer.confirmTitle"), isPresented: $confirmReset, titleVisibility: .visible) {
            Button(T("pd1.reanswer.confirm"), role: .destructive) { core.resetOnboarding() }
            Button(T("np13.delete.cancel"), role: .cancel) {}
        } message: {
            Text(T("pd1.reanswer.message"))
        }
    }

    private var fieldsCard: some View {
        VStack(alignment: .leading, spacing: style.spacing.m) {
            Picker(T("pd1.sex"), selection: $sex) {
                Text(T("q.sex.male")).tag(GainPlan.Sex.male)
                Text(T("q.sex.female")).tag(GainPlan.Sex.female)
                Text(T("q.sex.other")).tag(GainPlan.Sex.other)
            }
            Picker(T("pd1.birthYear"), selection: $birthYear) {
                ForEach(years, id: \.self) { year in
                    Text(String(year)).tag(year)
                }
            }
            Stepper(value: $heightCm, in: PersonalDataUpdate.heightRange, step: 1) {
                HStack {
                    Text(T("pd1.height"))
                    Spacer(minLength: style.spacing.s)
                    Text(Units.lengthText(heightCm))
                        .monospacedDigit()
                        .foregroundColor(style.secondaryText.color)
                }
            }
            Text(T("pd1.footer"))
                .font(.footnote)
                .foregroundColor(style.secondaryText.color)
                .fixedSize(horizontal: false, vertical: true)
        }
        .foregroundColor(style.primaryText.color)
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceCard()
    }

    private var eatingCard: some View {
        VStack(alignment: .leading, spacing: style.spacing.m) {
            Picker(T("nq41.diet.title"), selection: $diet) {
                Text(T("ns.diet.none")).tag("")
                ForEach(NewQuestionnaire.dietRaws, id: \.self) { raw in
                    Text(NewQuestionnaire.dietTitle(raw)).tag(raw)
                }
            }
            .onChange(of: diet) { _, value in
                storeAnswer(NewQuestionnaire.dietID, value.isEmpty ? nil : value)
            }
            // GP-0355 (I36): Die Antwort hat keine Folge (nirgends gelesen außer hier); ab Werk der Testversion im Archiv,
            // damit sie nichts verspricht, was die App nicht bietet. Gespeicherte Antworten bleiben unverändert.
            if Z2ProfileTen.showsWishes() {
            Text(T("nq41.wish.title"))
                .font(.subheadline.weight(.semibold))
            ForEach(NewQuestionnaire.wishRaws, id: \.self) { raw in
                Toggle(NewQuestionnaire.wishTitle(raw), isOn: Binding(
                    get: { wishes.contains(raw) },
                    set: { _ in
                        let value: String? = NewQuestionnaire.toggledWishes(wishes, raw)
                        wishes = value.map { $0.split(separator: ",").map(String.init) } ?? []
                        storeAnswer(NewQuestionnaire.wishesID, value)
                    }))
            }
            }
            Text(T("nq41.diet.sub"))
                .font(.footnote)
                .foregroundColor(style.secondaryText.color)
                .fixedSize(horizontal: false, vertical: true)
        }
        .foregroundColor(style.primaryText.color)
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceCard()
    }

    private func storeAnswer(_ id: String, _ value: String?) {
        var answers: OnboardingAnswers = OnboardingStore.load()
        answers[id] = value
        OnboardingStore.save(answers)
    }

    private func linkRow(symbol: String, title: String) -> some View {
        HStack(spacing: style.spacing.m) {
            Image(systemName: symbol)
                .foregroundColor(style.secondaryText.color)
                .frame(width: 28)
            Text(title)
                .font(.body.weight(.semibold))
                .foregroundColor(style.primaryText.color)
            Spacer(minLength: style.spacing.s)
            Image(systemName: "chevron.right")
                .font(.footnote.weight(.semibold))
                .foregroundColor(style.secondaryText.color)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
        .surfaceCard()
    }

    private func load() {
        let stored: OnboardingAnswers = OnboardingStore.load()
        diet = stored[NewQuestionnaire.dietID] ?? ""
        wishes = stored.list(NewQuestionnaire.wishesID)
        guard !loaded, let plan = planStore.plan else { return }
        loaded = true
        let now: PersonalDataUpdate.Input = PersonalDataUpdate.current(plan: plan, answers: HealthAnswer.answers())
        sex = now.sex
        birthYear = PersonalDataUpdate.clampedBirthYear(now.birthYear)
        if PersonalDataUpdate.isTooYoung(now.birthYear) { message = T("pd1.underAge") }
        heightCm = min(max(now.heightCm.rounded(), PersonalDataUpdate.heightRange.lowerBound),
                       PersonalDataUpdate.heightRange.upperBound)
    }

    private func save() {
        notice = nil
        if let rejection = PersonalDataUpdate.rejection(for: input) {
            message = rejection == .underAge ? T("pd1.underAge") : T("pd1.heightRange")
            return
        }
        let kg: Double? = weights.last?.kg
        let result: PersonalDataUpdate.Result = PersonalDataUpdate.save(input, planStore: planStore, currentKg: kg)
        if result.isSaved {
            message = T(result.unchanged ? "gp412.unchanged" : "pd1.saved")
            notice = result.notice
        }
    }
}
