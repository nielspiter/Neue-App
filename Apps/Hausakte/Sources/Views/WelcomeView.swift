import SwiftUI
import PhotoCore

/// Beispiel der Begrüßung: ein Satz, wie er in einem Vertrag steht, und die Frist, die Folenda daraus wirklich liest.
/// Beides läuft durch dieselbe Erkennung wie echte Papiere, damit die erste Seite nichts verspricht, was die App nicht kann.
struct WelcomeSample {
    let quote: String
    let hit: DeadlineFinder.Hit

    static func make(now: Date = AppClock.now) -> WelcomeSample? {
        guard let end = DateScan.make(31, 12, year(now), DateScan.calendar) else { return nil }
        let quote = T("q.sample.month", end.numeric)
        return DeadlineFinder.find(pages: [quote], now: now).map { WelcomeSample(quote: quote, hit: $0) }
    }

    /// Das Lieferjahr des Beispielvertrags: das laufende, ab November das nächste, damit die Frist nie schon vorbei ist.
    static func year(_ now: Date = AppClock.now) -> Int {
        let parts = DateScan.calendar.dateComponents([.year, .month], from: now)
        return (parts.year ?? 2027) + ((parts.month ?? 1) >= 11 ? 1 : 0)
    }
}

/// Musterpapiere der Begrüßung, je Sprache einmal gezeichnet.
@MainActor
enum SamplePapers {
    private static var drawn: [String: Data] = [:]

    static func source(_ kind: DemoPaper.Kind) -> PaperSource {
        let key = "\(kind)|\(AppLang.current)"
        if let hit = drawn[key] { return .draft(hit) }
        let made = DemoPaper.pdf(kind)
        drawn[key] = made
        return .draft(made)
    }
}

/// Musterpapier mit der Fundstelle in der Klammer, darunter das Datum, das Folenda daraus liest, kleiner als die Aussage der Seite.
/// Als Beispiel gekennzeichnet; steht in der Begrüßung und in der leeren Akte.
struct SampleStage: View {
    let height: CGFloat
    var width: CGFloat?
    var isCentered = true

    var body: some View {
        if let sample = WelcomeSample.make() {
            VStack(alignment: isCentered ? .center : .leading, spacing: 0) {
                FoundLine(source: SamplePapers.source(.electricity), quote: sample.quote, frame: .top(height), width: width ?? Typo.contentWidth)
                Text(T("q.sample.label", sample.hit.kind.label)).font(Typo.text(17)).foregroundStyle(Palette.quiet)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 20)
                BigText(text: sample.hit.date.longDate, size: 30, limit: 52).padding(.top, 5)
            }
            .frame(maxWidth: .infinity, alignment: isCentered ? .center : .leading)
        }
    }
}

/// Begrüßung in zwei Schritten: was Folenda tut (am Beispiel, mit der Klammer) und das erste Papier. Die Antwort öffnet
/// gleich die Kamera und bestimmt die Mappe, falls der Text des ersten Papiers nichts verrät.
struct WelcomeView: View {
    /// `true` = gleich scannen, `false` = erst umsehen.
    let onFinish: (Bool) -> Void

    @Environment(CoreServices.self) private var core
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize
    /// Nur für Bildschirmfotos der CI: `-shotQuestion 1` beginnt auf der zweiten Seite.
    @State private var page = min(UserDefaults.standard.integer(forKey: "shotQuestion"), 1)
    @State private var picked: Folder?

    private struct Choice: Identifiable {
        let folder: Folder
        let title: String
        let paper: DemoPaper.Kind
        var id: String { folder.rawValue }
    }

    private var choices: [Choice] {
        [Choice(folder: .ids, title: T("q.first.ids"), paper: .idCard),
         Choice(folder: .insurance, title: T("q.first.insurance"), paper: .contents),
         Choice(folder: .home, title: T("q.first.home"), paper: .lease),
         Choice(folder: .warranty, title: T("q.first.receipt"), paper: .receipt)]
    }

    private var isLarge: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        Group {
            if page == 0 { intro } else { first }
        }
        .background(Palette.paper.ignoresSafeArea())
        .coversStatusBar()
    }

    // MARK: Seite 1

    /// Erst die Aussage, dann der Beleg am Beispiel, dann das Datum, das Folenda daraus liest.
    private var intro: some View {
        let plain = T("q.welcome.title", AppBrand.displayName)
        // Bei sehr großer Schrift eigene Umbrüche nach dem Namen und vor „in“, damit „Fristen“ nicht allein in seiner Zeile steht.
        let name = AppBrand.displayName
        let broken = plain.replacingOccurrences(of: name + " ", with: name + "\n").replacingOccurrences(of: " in ", with: "\nin ")
        let title = isLarge ? broken : plain
        let font = isLarge ? Typo.fittingLines(title, 32, .semibold, .largeTitle, inset: 40)
            : Typo.fitting(plain, 34, .semibold, .largeTitle, inset: 40)
        return ScrollView {
            VStack(alignment: isLarge ? .leading : .center, spacing: 0) {
                Text(title)
                    .font(font).tracking(-0.5).foregroundStyle(Palette.ink)
                    .multilineTextAlignment(isLarge ? .leading : .center)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                SampleStage(height: paperHeight, width: isLarge ? nil : min(308, Typo.contentWidth), isCentered: !isLarge)
                    .padding(.top, isLarge ? 24 : 28)
                if isLarge { next.padding(.top, 28) }
            }
            .frame(maxWidth: .infinity, alignment: isLarge ? .leading : .center)
            .padding(.horizontal, 20).padding(.top, 20).padding(.bottom, 20)
        }
        .scrollBounceBehavior(.basedOnSize)
        .bottomButton(isPinned: !isLarge) { next }
    }

    /// So viel Papier, dass das Datum darunter auf jedem iPhone ohne Rollen zu sehen ist.
    private var paperHeight: CGFloat { max(250, min(376, Typo.screen.height - 476)) }

    private var next: some View {
        VStack(spacing: 16) {
            Text(T("q.welcome.local")).font(Typo.text(16)).foregroundStyle(Palette.quiet)
                .multilineTextAlignment(isLarge ? .leading : .center)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: isLarge ? .leading : .center)
            Button(T("common.continue")) {
                Haptics.tap()
                turn(to: 1)
            }
            .buttonStyle(.slab)
            .accessibilityIdentifier("welcomeNext")
        }
    }

    private func turn(to new: Int) {
        withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.25)) { page = new }
    }

    // MARK: Seite 2

    private var first: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Button { turn(to: 0) } label: {
                    GlyphView(glyph: .back, size: 22, weight: 2).foregroundStyle(Palette.ink)
                        .frame(width: 44, height: 44, alignment: .leading)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(T("common.back"))
                Text(T("q.first.title")).font(Typo.title(for: T("q.first.title"))).tracking(-0.5).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                    .padding(.top, 14)
                Text(T("q.first.sub")).font(Typo.text(17)).foregroundStyle(Palette.quiet)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 6)
                VStack(spacing: 10) {
                    ForEach(choices) { choiceRow($0) }
                }
                .padding(.top, 26)
                Text(freeLine).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.sub)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 20)
                if isLarge { later.padding(.top, 14) }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 20).padding(.top, 8).padding(.bottom, 20)
        }
        .scrollBounceBehavior(.basedOnSize)
        .bottomButton(isPinned: !isLarge) { later }
    }

    private var later: some View {
        Button { onFinish(false) } label: { QuietLabel(title: T("q.first.later")) }.buttonStyle(.plain)
    }

    private func choiceRow(_ choice: Choice) -> some View {
        Button { pick(choice.folder) } label: {
            HStack(spacing: 14) {
                RadioMark(on: picked == choice.folder)
                Text(choice.title).font(Typo.fitting(choice.title, 17, .medium, inset: isLarge ? 130 : 190)).foregroundStyle(Palette.ink)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                if !isLarge { PageMini(source: SamplePapers.source(choice.paper), width: 44, radius: 3) }
            }
            .padding(.horizontal, 16).padding(.vertical, 10)
            .frame(maxWidth: .infinity, minHeight: 82, alignment: .leading)
            .surfaceBox(18)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(picked == choice.folder ? .isSelected : [])
    }

    /// Der Punkt füllt sich kurz, dann öffnet sich die Kamera.
    private func pick(_ folder: Folder) {
        guard picked == nil else { return }
        Haptics.tick()
        picked = folder
        UserDefaults.standard.set(folder.rawValue, forKey: Prefs.firstFolderKey)
        Task {
            try? await Task.sleep(for: .milliseconds(220))
            onFinish(true)
        }
    }

    /// Was gratis ist; der Preis steht nur da, wenn Apple ihn geliefert hat.
    private var freeLine: String {
        let free = T("paywall.free", DocStore.freeDocuments)
        guard let price = PriceLine.text(core.purchases) else { return free }
        return free + " " + T("q.first.more", price)
    }
}

/// Preis in einer Zeile, nur mit echten Beträgen von Apple; `nil`, solange keine da sind.
@MainActor
enum PriceLine {
    static func text(_ purchases: Purchases) -> String? {
        text(yearly: purchases.yearly?.displayPrice, lifetime: purchases.lifetime?.displayPrice)
    }

    nonisolated static func text(yearly: String?, lifetime: String?) -> String? {
        switch (yearly, lifetime) {
        case (let y?, let l?): return T("me.price.both", y, l)
        case (let y?, nil): return T("me.price.year", y)
        case (nil, let l?): return T("me.price.once", l)
        case (nil, nil): return nil
        }
    }
}

extension String {
    /// Erster Buchstabe groß („kündbar bis“ → „Kündbar bis“).
    var capitalizedFirst: String { prefix(1).uppercased() + dropFirst() }
}
