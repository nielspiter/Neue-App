import SwiftUI
import PhotoCore

/// Die zwei Fragen am Anfang (Ernährungsweise, Umgang mit unklarer Herkunft): linksbündige Zeilen, jede mit einer Zutat, wie
/// Listinta sie dann anstreicht. Fragen und Texte stehen in `AppRecipe.questions`, die Antworten speichert der Kern.
struct QuestionsView: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.dynamicTypeSize) private var typeSize
    let onDone: (OnboardingAnswers) -> Void

    /// Derselbe Merker wie im Kern: „Einführung noch einmal“ und „Alles löschen“ setzen ihn zurück.
    nonisolated static let indexKey = "core.onboarding.index"

    @State private var answers = OnboardingStore.load()
    @State private var page = Self.firstPage()

    private var big: Bool { typeSize.isAccessibilitySize }
    private var isLast: Bool { page == 1 }

    /// Dort weitermachen, wo zuletzt aufgehört wurde; `-shotQuestion n` nur für Bildschirmfotos.
    static func firstPage(_ defaults: UserDefaults = .standard) -> Int {
        let shot = defaults.integer(forKey: "shotQuestion")
        return min(max(shot > 0 ? shot : defaults.integer(forKey: indexKey), 0), 1)
    }

    /// Eine Zutat, die bei dieser Ernährungsweise angestrichen wird. Das Urteil kommt aus der Tabelle wie jedes Ergebnis.
    static func example(_ diet: Diet) -> [MarkedWord] {
        let id: String
        switch diet {
        case .halal: id = "e441"
        case .kosher: id = "shellfish"
        case .vegetarian: id = "fish"
        case .vegan: id = "honey"
        }
        guard let entry = Lexicon.shared.entries.first(where: { $0.id == id }) else { return [] }
        let mark = LexiconRow.mark(entry, profile: DietProfile(diets: [diet], strictness: .normal))
        return MarkedWord.name(entry.name, verdict: mark.verdict, field: mark.field)
    }

    var body: some View {
        let question = AppRecipe.questions[page]
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                progress
                Text(question.title).font(ZKStyle.head(34)).foregroundStyle(ZKStyle.ink)
                    .accessibilityAddTraits(.isHeader)
                    .padding(.top, 27)
                if let subtitle = question.subtitle {
                    Text(subtitle).font(ZKStyle.text(17)).foregroundStyle(ZKStyle.mute).padding(.top, 8)
                }
                rows.padding(.top, 14)
                // Größte Schrift: Der Preis läuft mit, der Knopf bleibt unten stehen.
                if big { price.padding(.top, 20) }
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, ZKStyle.margin)
            .padding(.top, 12)
            .padding(.bottom, 24)
        }
        .id(page)
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            footer.padding(.horizontal, ZKStyle.margin).padding(.top, 8).padding(.bottom, 8).background(ZKStyle.page)
        }
        .background(ZKStyle.page.ignoresSafeArea())
        .shotScreen("frage-\(page)")
        .task { if core.purchases.products.isEmpty, !core.purchases.isLoading { await core.purchases.loadProducts() } }
    }

    /// Über die ganze Breite, auf beiden Seiten gleich.
    private var progress: some View {
        HStack(spacing: 5) {
            ForEach(0..<2, id: \.self) { step in
                Capsule().fill(step <= page ? ZKStyle.ink : ZKStyle.line).frame(height: 5)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(coreText("onboarding.progress"))
        .accessibilityValue("\(page + 1) / 2")
    }

    // MARK: Antworten

    @ViewBuilder private var rows: some View {
        VStack(alignment: .leading, spacing: 0) {
            if isLast {
                ForEach(Strictness.allCases) { strictness in
                    if strictness != Strictness.allCases.first { ZKRule() }
                    row(title: strictness.title, detail: strictness.subtitle, on: answers["strictness"] == strictness.rawValue,
                        square: false, example: ProfileScreen.example(strictness)) {
                        answers["strictness"] = strictness.rawValue
                    }
                }
            } else {
                ForEach(Diet.allCases) { diet in
                    if diet != Diet.allCases.first { ZKRule() }
                    row(title: diet.title, detail: diet.subtitle, on: answers.list("diets").contains(diet.rawValue),
                        square: true, example: Self.example(diet)) {
                        toggle(diet)
                    }
                }
            }
        }
    }

    private func row(title: String, detail: String, on: Bool, square: Bool, example: [MarkedWord],
                     action: @escaping () -> Void) -> some View {
        Button {
            Haptics.tick()
            action()
        } label: {
            ZKChoiceRow(title: title, detail: detail, selected: on, square: square, example: example).padding(.vertical, 6)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(on ? [.isSelected] : [])
    }

    private func toggle(_ diet: Diet) {
        var ids = answers.list("diets")
        if let index = ids.firstIndex(of: diet.rawValue) { ids.remove(at: index) } else { ids.append(diet.rawValue) }
        answers["diets"] = ids.isEmpty ? nil : ids.joined(separator: ",")
    }

    // MARK: Weiter

    private var footer: some View {
        VStack(alignment: .leading, spacing: 12) {
            if !big { price }
            HStack(spacing: 10) {
                if isLast {
                    Button { show(0) } label: { ZKRoundLabel(symbol: "chevron.left", size: 56) }
                        .buttonStyle(.plain)
                        .accessibilityLabel(coreText("common.back"))
                }
                // Solange nichts gewählt ist, sagt der Knopf selbst, was fehlt.
                Button(Self.buttonTitle(last: isLast, answered: isAnswered), action: next)
                    .buttonStyle(ZKBlockButtonStyle())
                    .disabled(!isAnswered)
            }
        }
    }

    private var isAnswered: Bool { answers[isLast ? "strictness" : "diets"] != nil }

    static func buttonTitle(last: Bool, answered: Bool) -> String {
        if last { return answered ? T("q.finish") : T("q.pick.one") }
        return answered ? T("common.next") : T("q.pick.some")
    }

    /// Der Preis steht schon hier (Messlatte A2).
    @ViewBuilder private var price: some View {
        if isLast, !core.purchases.hasAccess {
            Text(PlanView.priceText(core)).font(ZKStyle.text(13)).foregroundStyle(ZKStyle.mute)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func show(_ next: Int) {
        // Nach jeder Frage speichern: Wer die App zwischendurch schließt, fängt nicht von vorn an.
        OnboardingStore.save(answers)
        UserDefaults.standard.set(next, forKey: Self.indexKey)
        withAnimation(.easeInOut(duration: 0.2)) { page = next }
    }

    private func next() {
        guard isLast else { return show(1) }
        // Ohne Ernährungsweise gibt es nichts zu prüfen (zum Beispiel nach „Alles löschen“ mitten im Ablauf).
        guard answers["diets"] != nil else { return show(0) }
        OnboardingStore.save(answers)
        UserDefaults.standard.set(0, forKey: Self.indexKey)
        onDone(answers)
    }
}
