import SwiftUI
import PhotoCore

/// Begrüßung: Die Bauchlinie berührt den Teller. Der ganze Hinweis zur Auswertung ist einen Tipp entfernt (`NoticeSheet`).
struct WelcomePage: View {
    @Environment(CoreServices.self) private var core
    @State private var showsNotice = false
    let onNext: () -> Void

    var body: some View {
        GeometryReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    GeometryReader { box in picture(size: box.size) }
                        .frame(minHeight: 230, maxHeight: .infinity)
                        .accessibilityHidden(true)
                    texts.padding(.horizontal, Pass.side).padding(.top, 20)
                    Button(T("q.finish"), action: onNext)
                        .buttonStyle(PassButtonStyle())
                        .padding(.horizontal, Pass.side).padding(.top, 14).padding(.bottom, 12)
                }
                .frame(minHeight: proxy.size.height + proxy.safeAreaInsets.top)
            }
            .scrollIndicators(.hidden)
            .scrollBounceBehavior(.basedOnSize)
            .clearTop()
            .ignoresSafeArea(edges: .top)
        }
        .background(Pass.background.ignoresSafeArea())
        .sheet(isPresented: $showsNotice) { NoticeSheet() }
        .task { await core.purchases.loadProducts() }
    }

    private func picture(size: CGSize) -> some View {
        let unit: CGFloat = min(size.height / 524, 1.15) * 3.88
        let line = BellyLine(girth: Growing.share(week: 23), apexY: size.height - 141 * unit / 3.88, unit: unit, unitX: 3.88 * size.width / 393)
        let plate: CGFloat = min(262, size.height * 0.62)
        return ZStack(alignment: .topLeading) {
            line.fill(Pass.belly)
            Image("EntryPlate").resizable().scaledToFit()
                .frame(width: plate, height: plate)
                .rotationEffect(.degrees(-58))
                .shadow(color: Color.black.opacity(0.18), radius: 10, y: 6)
                .position(x: line.apex.x + plate * 0.47, y: line.apexY - 22 * unit / 3.88)
        }
        .frame(width: size.width, height: size.height)
        .clipped()
    }

    private var texts: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(T("q.welcome.title")).font(Pass.head(36, relativeTo: .largeTitle)).foregroundStyle(Pass.ink)
                .accessibilityAddTraits(.isHeader)
            Text(T("q.welcome.sub")).font(Pass.body(17)).foregroundStyle(Pass.ink)
            VStack(alignment: .leading, spacing: 0) {
                Text(T("welcome.notice")).font(Pass.body(14, relativeTo: .footnote)).foregroundStyle(Pass.mute)
                Button(T("welcome.more")) { showsNotice = true }.buttonStyle(PassLinkStyle())
                Text(priceHint).font(Pass.body(13, relativeTo: .footnote)).foregroundStyle(Pass.mute)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    /// Gratis-Prüfungen und Preis schon hier. Der Betrag kommt nur von Apple; ohne Antwort steht keiner da.
    private var priceHint: String {
        let free = core.gate.freeScans
        guard let yearly = core.purchases.yearly else { return coreText("onboarding.price.free", free) }
        let trial = core.purchases.trialDays(for: yearly)
        let period = coreText("period.year")
        return trial > 0 ? coreText("onboarding.price.trial", free, yearly.displayPrice, period, trial)
            : coreText("onboarding.price", free, yearly.displayPrice, period)
    }
}

/// Was die App tut, was übertragen wird und was sie nicht kann: der vollständige Hinweis der Begrüßung.
struct NoticeSheet: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Text(T("welcome.more")).font(Pass.head(30, relativeTo: .largeTitle)).foregroundStyle(Pass.ink)
                        .accessibilityAddTraits(.isHeader)
                    ForEach(["q.welcome.b4", "consent.note", "q.welcome.b1", "q.welcome.b2", "q.welcome.b3", "disclaimer.noMedication"], id: \.self) { key in
                        Text(T(key)).font(Pass.body(17)).foregroundStyle(Pass.ink).lineSpacing(3)
                    }
                }
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(Pass.side)
            }
            .passBackground()
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button(T("common.done")) { dismiss() } } }
        }
        .tint(Pass.ink)
    }
}

/// Text des Kerns in der Sprache der App.
func coreText(_ key: String) -> String { CoreText.current(key) }

func coreText(_ key: String, _ args: CVarArg...) -> String {
    String(format: CoreText.current(key), locale: AppLanguage.locale, arguments: args)
}
