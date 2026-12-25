import SwiftUI
import PhotoCore

/// Einstieg in drei Schritten: was die App tut, wofür, welche zwei Fragen das iPhone gleich stellt. Danach kommen Apples
/// Fragen und das Einverständnis-Blatt vor der ersten Aufnahme.
/// Eigene Seiten statt `OnboardingFlow`, damit Schrift, Band und Sprache dieselben sind wie in der App.
struct WelcomeView: View {
    /// Antwort auf „Wofür?“.
    let onFinish: (String) -> Void
    @Environment(CoreServices.self) private var core
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize
    /// `-shotQuestion 1` nur für Bildschirmfotos.
    @State private var step = min(2, max(0, UserDefaults.standard.integer(forKey: "shotQuestion")))
    @State private var use = "other"
    @State private var filled: Double = 0
    @State private var showsLabels = false
    @State private var isAsking = false

    private typealias P = AppRecipe.Palette
    /// Der Streifen ist hier das Bild der Seite.
    private static let lane: CGFloat = 24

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

    private var welcome: some View {
        VStack(alignment: .leading, spacing: 0) {
            PageTitle(text: T("q.welcome.title")).padding(.top, 8)
            Text(T("q.welcome.sub")).font(.body).foregroundStyle(P.muted).padding(.top, 10)
                .fixedSize(horizontal: false, vertical: true)
            // Aus dem Streifen laufen die zwei Sätze heraus: oben, was die anderen sagen, unten „Ich“.
            VStack(alignment: .leading, spacing: 0) {
                sampleLine(0)
                sampleStrip
                sampleLine(1)
            }
            .padding(.top, 30)
            // Ehrlich dazu: Die Namen im Beispiel kommen nicht von selbst.
            Text(T("speaker.byHand")).font(.subheadline).foregroundStyle(P.muted)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 14)
        }
    }

    /// Ein Satz des Beispiels; seine Linie geht in den Faden zum Streifen über.
    @ViewBuilder
    private func sampleLine(_ index: Int) -> some View {
        let lines = DemoData.lines("demo.1")
        if lines.indices.contains(index) {
            VStack(alignment: .leading, spacing: 3) {
                VoiceLine(name: lines[index].speaker ?? "", time: index == 0 ? 0 : 9)
                Text(lines[index].text).font(AppRecipe.Typo.gantari(22, .regular, relativeTo: .title2)).foregroundStyle(P.ink)
                    .quietText()
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.leading, 18)
            .overlay(alignment: .leading) {
                Rectangle().fill(ConversationBand.color(index == 0 ? .first : .me)).frame(width: 3)
            }
            .accessibilityElement(children: .combine)
        }
    }

    /// Freier Raum über und unter dem Streifen für Fäden und Wörter.
    private static let stripMargin: CGFloat = 36

    /// Der Streifen füllt sich, wie er später bei jeder Aufnahme entsteht; danach erscheinen Fäden und Wörter dazu.
    private var sampleStrip: some View {
        let band = ConversationBand.sample
        return ConversationBand(band: band, lane: Self.lane)
            .mask(alignment: .leading) { GeometryReader { geo in Rectangle().frame(width: geo.size.width * filled) } }
            .padding(.vertical, Self.stripMargin)
            .overlay {
                GeometryReader { geo in
                    ZStack(alignment: .topLeading) {
                        sampleThreads(size: geo.size, band: band)
                        if !typeSize.isAccessibilitySize { sampleLabels(width: geo.size.width, band: band) }
                    }
                }
                .opacity(showsLabels ? 1 : 0)
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(T("home.sample"))
            .task {
                guard filled < 1 else { return }
                if reduceMotion { filled = 1; showsLabels = true; return }
                withAnimation(.easeInOut(duration: 1.8).delay(0.2)) { filled = 1 }
                try? await Task.sleep(for: .seconds(2))
                withAnimation(.easeOut(duration: 0.3)) { showsLabels = true }
            }
    }

    /// Vom ersten Satz senkrecht in sein Stück, vom Stück „Ich“ im Bogen zum zweiten Satz, wie der Faden der Aufnahme.
    @ViewBuilder
    private func sampleThreads(size: CGSize, band: Band) -> some View {
        let top = Self.stripMargin + ConversationBand.flagHeight
        Rectangle().fill(ConversationBand.color(.first)).frame(width: 3, height: top + 6)
        Path { path in
            let x = size.width * BandLayout(band).position(of: 7.5)
            let from = top + Self.lane * 2 - 4, turn = size.height - Self.stripMargin / 2, arc: CGFloat = 14
            path.move(to: CGPoint(x: x, y: from))
            path.addLine(to: CGPoint(x: x, y: turn - arc))
            path.addQuadCurve(to: CGPoint(x: x - arc, y: turn), control: CGPoint(x: x, y: turn))
            path.addLine(to: CGPoint(x: 1.5 + arc, y: turn))
            path.addQuadCurve(to: CGPoint(x: 1.5, y: turn + arc), control: CGPoint(x: 1.5, y: turn))
            path.addLine(to: CGPoint(x: 1.5, y: size.height))
        }
        .stroke(ConversationBand.color(.me), style: StrokeStyle(lineWidth: 3, lineJoin: .round))
    }

    /// Was das Fähnchen und was der Zwischenraum bedeutet. Wer spricht, steht an den Sätzen.
    private func sampleLabels(width: CGFloat, band: Band) -> some View {
        let layout = BandLayout(band)
        func place(_ time: Double) -> CGFloat { width * layout.position(of: time) }
        let flag = place(band.marks.first ?? 0)
        let below = Self.stripMargin + ConversationBand.flagHeight + Self.lane * 2 + 2
        return ZStack(alignment: .topLeading) {
            tick(x: flag + 0.5, from: 14, to: Self.stripMargin)
            Rectangle().fill(P.muted.opacity(0.55)).frame(width: 10, height: 1).offset(x: flag + 0.5, y: 14)
            Text(T("q.sample.marked")).offset(x: flag + 14, y: 6)
            tick(x: place(17.5), from: below - 12, to: below + 10)
            Text(T("q.sample.pause")).fixedSize().offset(x: place(17.5) - 18, y: below + 11)
        }
        .font(.footnote).foregroundStyle(P.ink)
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .lineLimit(1)
        .frame(maxWidth: .infinity, alignment: .topLeading)
    }

    private func tick(x: CGFloat, from: CGFloat, to: CGFloat) -> some View {
        Rectangle().fill(P.muted.opacity(0.55)).frame(width: 1, height: max(0, to - from)).offset(x: x, y: from)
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
                        Text(name).font(AppRecipe.Typo.gantari(20, .semibold, relativeTo: .title3)).foregroundStyle(P.ink)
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
