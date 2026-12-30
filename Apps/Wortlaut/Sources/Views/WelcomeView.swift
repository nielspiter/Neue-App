import SwiftUI
import PhotoCore

/// Einstieg auf einer Seite: was die App tut und was sie kostet. Danach kommt das Einverständnis-Blatt vor der ersten Aufnahme; die zwei
/// Fragen des iPhones (Mikrofon, Spracherkennung) stellt die Aufnahme selbst und nennt darin den Grund (Resources/<sprache>.lproj/InfoPlist.strings).
struct WelcomeView: View {
    let onFinish: () -> Void
    @Environment(CoreServices.self) private var core
    @Environment(\.dynamicTypeSize) private var typeSize
    /// Bei sehr großer Schrift bleibt unten nur der Knopf fest: Sonst hätte das Beispiel keinen Platz für einen ganzen Satz.
    private var isLarge: Bool { typeSize.isAccessibilitySize }
    /// Kleines iPhone: Überschrift und Beispiel rücken zusammen, damit die Antwort im Bild bleibt.
    private var isShortScreen: Bool { UIScreen.main.bounds.height < 700 }

    private typealias P = AppRecipe.Palette

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    welcome
                    if isLarge { notes.padding(.top, 28) }
                    if isLarge { price.padding(.top, 28) }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, AppRecipe.margin)
                .padding(.top, isLarge || isShortScreen ? 20 : 48)
                .padding(.bottom, 24)
            }
            .scrollBounceBehavior(.basedOnSize)
            footer
        }
        .pageText()
        .background(P.paper.ignoresSafeArea())
    }

    // MARK: Was die App tut

    private var title: String { T("q.welcome.title").replacingOccurrences(of: ". ", with: ".\n") }

    /// So groß, dass jeder der zwei Sätze in eine Zeile passt, höchstens 38. Unter 26 bricht ein langer Satz lieber um.
    static func titleSize(_ title: String, width: CGFloat) -> CGFloat {
        let wanted: CGFloat = 38
        let font = UIFont.systemFont(ofSize: UIFontMetrics(forTextStyle: .largeTitle).scaledValue(for: wanted), weight: .semibold)
        let widths: [CGFloat] = title.components(separatedBy: "\n").map { ($0 as NSString).size(withAttributes: [.font: font]).width }
        guard let widest = widths.max(), widest > width else { return wanted }
        return max((wanted * width / widest * 0.98).rounded(.down), 26)
    }

    /// Der Anfang eines Beispielgesprächs. Der Punkt sitzt im ersten Stück, der Faden führt zu dem Satz, der dort gesagt wurde.
    /// Wer oben und wer unten steht, sagt die Zeile direkt über dem Streifen; dass die Namen nicht von selbst kommen, der Fuß.
    private var welcome: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Zwei kurze Sätze, je einer am Zeilenanfang.
            PageTitle(text: title, size: isLarge ? 38 : Self.titleSize(title, width: UIScreen.main.bounds.width - AppRecipe.margin * 2))
                .padding(.top, 8)
            ExampleThread(size: 26, isShort: isLarge, lane: isLarge || isShortScreen ? 14 : 22).padding(.top, isLarge ? 28 : isShortScreen ? 32 : 48)
            if !isLarge { answer.padding(.top, 28) }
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

    /// Gratis-Umfang und Preis. Steht am Knopf, bei großer Schrift unter dem Beispiel.
    @ViewBuilder private var price: some View {
        if !core.purchases.hasPlus {
            Text(priceHint).font(.subheadline).foregroundStyle(P.ink)
                .fixedSize(horizontal: false, vertical: true)
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        }
    }

    /// Dass die Namen nicht von selbst kommen und wo alles bleibt. Bei großer Schrift steht es gleich unter dem Beispiel.
    private var notes: some View {
        Text(T("q.welcome.names") + "\n" + T("q.welcome.local")).font(.subheadline).foregroundStyle(P.ink)
            .fixedSize(horizontal: false, vertical: true)
            .quietText()
    }

    private var footer: some View {
        VStack(alignment: .leading, spacing: 0) {
            if !isLarge {
                notes.padding(.vertical, 8)
                price.padding(.top, 8)
            }
            // Kam die App über eine geteilte Tondatei auf, geht es mit ihr weiter statt mit einer Aufnahme.
            Button(ImportInbox.shared.files.isEmpty ? T("q.finish") : T("q.next")) { Haptics.tap(); onFinish() }
                .buttonStyle(PillButtonStyle())
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                .accessibilityIdentifier("welcome.next")
                .padding(.top, isLarge ? 8 : 16)
                .padding(.bottom, ScreenEdge.gap(46))
        }
        .padding(.horizontal, AppRecipe.margin)
        .padding(.top, isLarge ? 4 : 0)
        // Bei großer Schrift läuft der Text darunter durch; die Linie trennt ihn vom Knopf.
        .overlay(alignment: .top) { if isLarge { Rectangle().fill(P.line).frame(height: 1) } }
    }

    private var priceHint: String {
        let free = Allowance.freePerWeek
        if let product = core.purchases.yearly {
            return Self.priceHint(free: free, price: T("plus.perYear", product.textPrice), trial: core.purchases.trialDays(for: product))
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

/// Der Gedanke der App an einem Beispiel, als Beispiel beschriftet: der Streifen mit dem Punkt und der Satz, der dort gesagt wurde.
/// Auf dem Einstieg groß, auf der leeren Startseite klein in einer Karte.
struct ExampleThread: View {
    let size: CGFloat
    /// Die kurze Frage statt des ersten Satzes: Sie passt auch bei großer Schrift ganz ins Bild.
    var isShort = false
    var lane: CGFloat = 14
    /// So viel schmaler als die Seite ist der Platz (Karte).
    var inset: CGFloat = 0
    private typealias P = AppRecipe.Palette

    var body: some View {
        if let line = isShort ? DemoData.openingQuestion : DemoData.openingLine {
            VStack(alignment: .leading, spacing: 14) {
                Text(T("home.sample")).font(.subheadline).foregroundStyle(P.muted)
                    .fixedSize(horizontal: false, vertical: true)
                    .quietText()
                SoundThread(band: ConversationBand.sample, ring: isShort ? DemoData.openingQuestionTime : 6, lane: lane, showsFlags: false) {
                    VStack(alignment: .leading, spacing: 6) {
                        ThreadCaption(name: Speaker.display(line.speaker))
                        ThreadSentence(text: line.text, size: size, inset: inset)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityElement(children: .combine)
        }
    }
}
