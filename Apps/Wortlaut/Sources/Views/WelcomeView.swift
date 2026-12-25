import SwiftUI
import PhotoCore

/// Einstieg in drei Schritten: was die App tut, wofür, welche zwei Fragen das iPhone gleich stellt. Danach kommen Apples
/// Fragen und das Einverständnis-Blatt vor der ersten Aufnahme.
/// Eigene Seiten statt `OnboardingFlow`, damit Schrift, Band und Sprache dieselben sind wie in der App.
struct WelcomeView: View {
    /// Antwort auf „Wofür?“.
    let onFinish: (String) -> Void
    @Environment(CoreServices.self) private var core
    /// `-shotQuestion 1` nur für Bildschirmfotos.
    @State private var step = min(2, max(0, UserDefaults.standard.integer(forKey: "shotQuestion")))
    @State private var use = "other"
    @State private var isAsking = false

    private typealias P = AppRecipe.Palette

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            header
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    switch step {
                    case 0: welcome
                    case 1: purpose
                    default: questions
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, AppRecipe.margin)
                .padding(.bottom, 24)
            }
            .scrollBounceBehavior(.basedOnSize)
            .id(step)
            footer
        }
        .pageText()
        .background(P.paper.ignoresSafeArea())
    }

    private var header: some View {
        HStack {
            Button { move(to: step - 1) } label: {
                HeadIcon(symbol: "chevron.left")
            }
            .buttonStyle(.plain)
            .opacity(step > 0 ? 1 : 0)
            .disabled(step == 0)
            .accessibilityLabel(T("q.back"))
            Spacer()
            Text(T("q.step", step + 1, 3)).font(.subheadline).monospacedDigit().foregroundStyle(P.muted)
        }
        .padding(.horizontal, AppRecipe.margin)
        .padding(.top, 4)
    }

    // MARK: 1 – Was die App tut

    /// Der Anfang eines Beispielgesprächs. Der Punkt sitzt im ersten Stück, der Faden führt zu dem Satz, der dort gesagt wurde.
    /// Wer oben und wer unten steht, sagt die Zeile direkt über dem Streifen; dass die Namen nicht von selbst kommen, der Fuß.
    private var welcome: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Zwei kurze Sätze, je einer am Zeilenanfang.
            PageTitle(text: T("q.welcome.title").replacingOccurrences(of: ". ", with: ".\n")).padding(.top, 8)
            if let opening = DemoData.openingLine {
                Text(T("home.sample")).font(.subheadline).foregroundStyle(P.muted)
                    .fixedSize(horizontal: false, vertical: true)
                    .quietText()
                    .padding(.top, 34)
                SoundThread(band: ConversationBand.sample, ring: 6, lane: 30, showsFlags: false, depth: 24) {
                    VStack(alignment: .leading, spacing: 6) {
                        ThreadCaption(name: Speaker.display(opening.speaker))
                        ThreadSentence(text: opening.text, size: 30)
                    }
                }
                .padding(.top, 14)
                .accessibilityElement(children: .combine)
            }
            answer.padding(.top, 28)
        }
    }

    /// Was „Ich“ darauf sagt, an der Linie der eigenen Stimme.
    @ViewBuilder private var answer: some View {
        let lines = DemoData.lines("demo.1")
        if lines.count > 1 {
            VStack(alignment: .leading, spacing: 2) {
                ThreadCaption(name: Speaker.display(lines[1].speaker ?? ""))
                Text(lines[1].text).font(.body).foregroundStyle(P.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.leading, ThreadPath.indent)
            .overlay(alignment: .leading) { Capsule().fill(P.voice2).frame(width: 3) }
            .accessibilityElement(children: .combine)
        }
    }

    // MARK: 2 – Wofür

    private var purpose: some View {
        VStack(alignment: .leading, spacing: 0) {
            PageTitle(text: T("q.use.title")).padding(.top, 8)
            Text(T("q.use.sub")).font(.body).foregroundStyle(P.muted).padding(.top, 10).padding(.bottom, 20)
                .fixedSize(horizontal: false, vertical: true)
            ForEach([("health", T("q.use.health")), ("school", T("q.use.school")), ("work", T("q.use.work")), ("other", T("q.use.other"))], id: \.0) { id, name in
                Button { use = id; Haptics.tick(); move(to: 2) } label: {
                    HStack {
                        Text(name).typo(20, .semibold, relativeTo: .title3).foregroundStyle(P.ink)
                            .multilineTextAlignment(.leading)
                            .keepsWordsWhole()
                        Spacer(minLength: 8)
                        Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(P.muted)
                    }
                    .frame(minHeight: 64)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                Rectangle().fill(P.line).frame(height: 1)
            }
        }
    }

    // MARK: 3 – Was das iPhone gleich fragt

    private var questions: some View {
        VStack(alignment: .leading, spacing: 34) {
            PageTitle(text: T("q.ask.two")).padding(.top, 8)
            QuestionsOnThread(questions: .both)
        }
    }

    // MARK: Fuß

    /// Der Preis steht schon beim „Wofür?“, vor den Fragen des iPhones: Diese Seite hat danach nur eine Aussage.
    @ViewBuilder
    private var footer: some View {
        if step == 0 {
            Text(T("q.welcome.names") + "\n" + T("q.welcome.local")).font(.subheadline).foregroundStyle(P.muted)
                .fixedSize(horizontal: false, vertical: true)
                .quietText()
                .padding(.horizontal, AppRecipe.margin)
                .padding(.vertical, 8)
        }
        if step != 1 {
            Button(step == 0 ? T("q.next") : T("q.finish"), action: advance)
                .buttonStyle(PillButtonStyle())
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                .disabled(isAsking)
                .accessibilityIdentifier("welcome.next")
                .padding(.horizontal, AppRecipe.margin)
                .padding(.top, 8)
                .padding(.bottom, ScreenEdge.gap(46))
        } else if !core.purchases.hasAccess {
            Text(priceHint).font(.footnote).foregroundStyle(P.muted)
                .fixedSize(horizontal: false, vertical: true)
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, AppRecipe.margin)
                .padding(.top, 8)
                .padding(.bottom, ScreenEdge.gap(46))
        }
    }

    /// Letzter Schritt: erst Apples zwei Fragen, dann weiter zum Einverständnis-Blatt.
    private func advance() {
        guard step == 2 else { move(to: 1); return }
        isAsking = true
        Task {
            await OpenQuestions.current.ask()
            onFinish(use)
        }
    }

    private var priceHint: String {
        let free = Allowance.freePerWeek
        if let product = core.purchases.yearly {
            return Self.priceHint(free: free, price: T("plus.perYear", product.displayPrice), trial: core.purchases.trialDays(for: product))
        }
        #if DEBUG
        if UserDefaults.standard.object(forKey: "shotStage") != nil {
            let config = core.purchases.config
            let sample = config.sampleYearlyPrice.formatted(.currency(code: "EUR").locale(AppLanguageChoice.locale))
            return Self.priceHint(free: free, price: T("plus.perYear", sample), trial: config.trialDays)
        }
        #endif
        return T("q.price.unknown", free)
    }

    static func priceHint(free: Int, price: String, trial: Int) -> String {
        trial > 0 ? T("q.price.trial", free, trial, price) : T("q.price", free, price)
    }

    private func move(to next: Int) {
        guard (0...2).contains(next) else { return }
        step = next
    }
}
