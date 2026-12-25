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
    /// Die Punkte pulsieren kurz. Nur Zugabe: Streifen, Fäden und Wörter stehen ohne jede Bewegung da.
    @State private var pulse = false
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

    /// Aus Ton wird Text: je ein Punkt im Streifen, von dort läuft die Linie in den Satz. Alles steht sofort da und hängt an
    /// keiner Bewegung; auf dem Gerät blieb der Streifen früher leer, weil er erst nach einer Animation sichtbar wurde.
    private var sampleStrip: some View {
        let band = ConversationBand.sample
        return ConversationBand(band: band, lane: Self.lane)
            .padding(.vertical, Self.stripMargin)
            .overlay {
                GeometryReader { geo in
                    ZStack(alignment: .topLeading) {
                        sampleThreads(size: geo.size, band: band)
                        if !typeSize.isAccessibilitySize { sampleLabels(width: geo.size.width, band: band) }
                    }
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(T("home.sample"))
            .onAppear {
                guard !reduceMotion else { return }
                withAnimation(.easeInOut(duration: 0.7).repeatCount(5, autoreverses: true)) { pulse = true }
            }
    }

    /// Oben läuft die Linie vom ersten Satz im Bogen in sein Stück, unten vom Stück „Ich“ im Bogen zum zweiten Satz.
    @ViewBuilder
    private func sampleThreads(size: CGSize, band: Band) -> some View {
        let layout = BandLayout(band)
        let top = Self.stripMargin + ConversationBand.flagHeight
        let first = CGPoint(x: size.width * layout.position(of: 3), y: top + Self.lane / 2)
        let me = CGPoint(x: size.width * layout.position(of: 7.5), y: top + Self.lane * 1.5 + 2)
        sampleThread(from: first, turn: Self.stripMargin / 2, end: 0).stroke(ConversationBand.color(.first), style: Self.threadStyle)
        sampleThread(from: me, turn: size.height - Self.stripMargin / 2, end: size.height).stroke(ConversationBand.color(.me), style: Self.threadStyle)
        sampleDot(at: first)
        sampleDot(at: me)
    }

    private static let threadStyle = StrokeStyle(lineWidth: 3, lineJoin: .round)

    /// Senkrecht aus dem Punkt, bei `turn` nach links bis an den Rand, dort senkrecht bis `end`.
    private func sampleThread(from dot: CGPoint, turn: CGFloat, end: CGFloat) -> Path {
        let left: CGFloat = 1.5, arc: CGFloat = 14
        let way: CGFloat = end > dot.y ? 1 : -1
        var path = Path()
        path.move(to: dot)
        path.addLine(to: CGPoint(x: dot.x, y: turn - way * arc))
        path.addQuadCurve(to: CGPoint(x: dot.x - arc, y: turn), control: CGPoint(x: dot.x, y: turn))
        path.addLine(to: CGPoint(x: left + arc, y: turn))
        path.addQuadCurve(to: CGPoint(x: left, y: turn + way * arc), control: CGPoint(x: left, y: turn))
        path.addLine(to: CGPoint(x: left, y: end))
        return path
    }

    private func sampleDot(at place: CGPoint) -> some View {
        Circle().fill(P.paper).frame(width: 10, height: 10)
            .scaleEffect(pulse ? 1.3 : 1)
            .position(place)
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
