import SwiftUI
import PhotoCore

/// Fragebogen in der Hausschrift: Begrüßung, Sportart, Wochenziel. Antworten sind große Zeilen mit Haarlinien; ein Tipp führt weiter.
struct StartFragen: View {
    let onDone: (OnboardingAnswers) -> Void
    @Environment(CoreServices.self) private var core
    @State private var answers = OnboardingStore.load()
    @State private var page = StartFragen.firstPage
    /// Kleines iPhone: Die Zeichnung ist niedriger, damit alle drei Aussagen über dem Knopf stehen.
    @State private var short = false
    @Environment(\.dynamicTypeSize) private var typeSize
    private var large: Bool { typeSize.isAccessibilitySize }

    static let pages = 3
    /// Weiter, wo der Nutzer war; derselbe Eintrag wie im Kern, damit „Zurücksetzen“ ihn mit löscht. `-shotQuestion` nur für Bildschirmfotos.
    private static let pageKey = "core.onboarding.index"
    private static var firstPage: Int {
        let shot = UserDefaults.standard.integer(forKey: "shotQuestion")
        return min(max(shot > 0 ? shot : UserDefaults.standard.integer(forKey: pageKey), 0), pages - 1)
    }

    var body: some View {
        VStack(spacing: 0) {
            header
            ScrollView {
                VStack(alignment: .leading, spacing: short ? 10 : 18) {
                    switch page {
                    case 0: welcome
                    case 1: sport
                    default: goal
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 16).padding(.top, short ? 4 : 12).padding(.bottom, 12)
            }
            .id(page)
            if page == 2, !large { price.padding(.horizontal, 16).padding(.top, 8).padding(.bottom, short ? 12 : 16) }
            if page == 0 {
                Button { go(to: 1) } label: { Text(T("q.finish")) }
                    .buttonStyle(StartButtonStyle())
                    .padding(.horizontal, 16).padding(.vertical, 10)
            }
        }
        .hrScreen()
        .tint(S.ink)
        .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { short = PlusView.isShort($0) }
    }

    private var header: some View {
        HStack {
            Button { go(to: page - 1) } label: {
                Image(systemName: "chevron.left").font(.system(size: 18, weight: .bold)).foregroundStyle(S.ink)
                    .frame(width: 44, height: 44)
            }
            .opacity(page > 0 ? 1 : 0).disabled(page == 0)
            .accessibilityHidden(page == 0)
            .accessibilityLabel(T("core.common.back"))
            Text(T("core.onboarding.counter", page + 1, Self.pages)).font(S.text(15, weight: .medium)).foregroundStyle(S.sub)
                .monospacedDigit()
                .frame(maxWidth: .infinity)
            Color.clear.frame(width: 44, height: 44)
        }
        .padding(.horizontal, 3)
    }

    private func title(_ text: String, _ sub: String? = nil) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            PageTitle(text)
            if let sub { Text(sub).font(S.text(17)).foregroundStyle(S.sub) }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    // MARK: Seiten

    @ViewBuilder private var welcome: some View {
        title(T("q.welcome.title").replacingOccurrences(of: ". ", with: ".\n"), T("q.welcome.sub"))
        // Fünf Läufe, der vierte war der schnellste. Der erste Satz darunter sagt, was die Ringe heißen.
        GeometryReader { geo in
            RingLoader(plan: RingPlan(id: "muster", count: 5, best: 3, style: .welcome), size: geo.size, shape: { RouteGlyph.sample }) { RingDrawing(picture: $0) }
        }
        .frame(height: short ? 140 : 226)
        VStack(alignment: .leading, spacing: 0) {
            ForEach(1..<4) { i in
                if i > 1 { line }
                Text(T("q.welcome.b\(i)")).font(S.text(17)).foregroundStyle(S.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, i == 1 ? 0 : (short ? 8 : 11)).padding(.bottom, short ? 8 : 11)
            }
        }
    }

    @ViewBuilder private var sport: some View {
        title(T("q.sport.title"))
        VStack(spacing: 0) {
            row(chosen: answers["sport"] == "run", label: T("sport.run")) { choice(T("sport.run")) } action: { answer("sport", "run") }
            line
            row(chosen: answers["sport"] == "ride", label: T("sport.ride")) { choice(T("sport.ride")) } action: { answer("sport", "ride") }
            line
            row(chosen: answers["sport"] == "both", label: T("q.sport.both")) { choice(T("q.sport.both")) } action: { answer("sport", "both") }
        }
    }

    @ViewBuilder private var goal: some View {
        title(T("q.goal.title"), T("q.goal.sub"))
        VStack(spacing: 0) {
            ForEach([10, 20, 30, 50], id: \.self) { km in
                if km > 10 { line }
                row(chosen: answers["goal"] == "\(km)", label: T("q.goal.n", km)) {
                    HStack(alignment: .firstTextBaseline, spacing: 5) {
                        Text(verbatim: "\(km)").font(S.light(short ? 44 : 52)).foregroundStyle(S.ink).monospacedDigit()
                        Text(T("unit.km")).font(S.text(17)).foregroundStyle(S.sub)
                    }
                } action: { answer("goal", "\(km)") }
            }
        }
        .padding(.top, short ? -4 : -10)
        // Sehr große Schrift: Der Preis rollt mit, sonst verdeckte er die Antworten.
        if large { price }
    }

    /// Der Preis steht schon hier, nicht erst nach dem Fragebogen (Messlatte A2), aber unten am Rand: Er gehört nicht zur Frage.
    @ViewBuilder private var price: some View {
        if !core.purchases.hasAccess {
            Text(priceLine).font(S.text(14)).foregroundStyle(S.sub).fixedSize(horizontal: false, vertical: true).frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var line: some View { Rectangle().fill(S.hair).frame(height: 1) }

    private func choice(_ text: String) -> some View { Text(text).font(S.light(36)).foregroundStyle(S.ink) }

    private func row<Content: View>(chosen: Bool, label: String, @ViewBuilder content: () -> Content, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack {
                content()
                Spacer(minLength: 8)
                Image(systemName: chosen ? "checkmark" : "chevron.right")
                    .font(.system(size: 15, weight: .semibold)).foregroundStyle(S.ink)
            }
            .frame(minHeight: short ? 80 : 104)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
        .accessibilityAddTraits(chosen ? .isSelected : [])
    }

    // MARK: Ablauf

    private func answer(_ id: String, _ value: String) {
        answers[id] = value
        OnboardingStore.save(answers)
        Haptics.tick()
        go(to: page + 1)
    }

    private func go(to next: Int) {
        guard next >= 0 else { return }
        guard next < Self.pages else {
            UserDefaults.standard.set(0, forKey: Self.pageKey)
            onDone(answers)
            return
        }
        UserDefaults.standard.set(next, forKey: Self.pageKey)
        page = next
    }

    /// Preis mit Gratis-Tagen, wie Apple ihn diesem Nutzer gibt. Ohne geladenen Preis nur, was gratis bleibt.
    private var priceLine: String {
        let purchases = core.purchases
        if let product = purchases.yearly {
            return Self.priceLine(product.displayPrice, period: T("core.period.year"), trialDays: purchases.trialDays(for: product))
        }
        if let product = purchases.monthly {
            return Self.priceLine(product.displayPrice, period: T("core.period.month"), trialDays: purchases.trialDays(for: product))
        }
        #if DEBUG
        // Bildschirmfotos: Im Simulator liefert Apple keinen Preis, dann der geplante Beispielpreis.
        if UserDefaults.standard.object(forKey: "shotStage") != nil {
            let sample = purchases.config.sampleYearlyPrice.formatted(.currency(code: "EUR").locale(LanguageChoice.locale))
            return Self.priceLine(sample, period: T("core.period.year"), trialDays: purchases.config.trialDays)
        }
        #endif
        return T("paywall.free")
    }

    static func priceLine(_ price: String, period: String, trialDays: Int) -> String {
        trialDays > 0 ? T("core.onboarding.price.nofree.trial", price, period, trialDays) : T("core.onboarding.price.nofree", price, period)
    }
}
