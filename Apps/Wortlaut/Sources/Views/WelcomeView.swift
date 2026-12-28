import SwiftUI
import PhotoCore

/// Einstieg auf einer Seite: was die App tut und was sie kostet. Danach kommt das Einverständnis-Blatt vor der ersten Aufnahme; die zwei
/// Fragen des iPhones (Mikrofon, Spracherkennung) stellt die Aufnahme selbst und nennt darin den Grund (Resources/<sprache>.lproj/InfoPlist.strings).
struct WelcomeView: View {
    let onFinish: () -> Void
    @Environment(CoreServices.self) private var core

    private typealias P = AppRecipe.Palette

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    welcome
                    if !core.purchases.hasPlus {
                        Text(priceHint).font(.footnote).foregroundStyle(P.muted)
                            .fixedSize(horizontal: false, vertical: true)
                            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                            .padding(.top, 28)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, AppRecipe.margin)
                .padding(.top, 48)
                .padding(.bottom, 24)
            }
            .scrollBounceBehavior(.basedOnSize)
            footer
        }
        .pageText()
        .background(P.paper.ignoresSafeArea())
    }

    // MARK: Was die App tut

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
                SoundThread(band: ConversationBand.sample, ring: 6, showsFlags: false) {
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

    // MARK: Fuß

    private var footer: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("q.welcome.names") + "\n" + T("q.welcome.local")).font(.subheadline).foregroundStyle(P.muted)
                .fixedSize(horizontal: false, vertical: true)
                .quietText()
                .padding(.vertical, 8)
            // Kam die App über eine geteilte Tondatei auf, geht es mit ihr weiter statt mit einer Aufnahme.
            Button(ImportInbox.shared.files.isEmpty ? T("q.finish") : T("q.next"), action: onFinish)
                .buttonStyle(PillButtonStyle())
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                .accessibilityIdentifier("welcome.next")
                .padding(.top, 8)
                .padding(.bottom, ScreenEdge.gap(46))
        }
        .padding(.horizontal, AppRecipe.margin)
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
}
