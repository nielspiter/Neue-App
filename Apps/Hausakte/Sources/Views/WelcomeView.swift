import SwiftUI
import PhotoCore

/// Beispiel der Begrüßung: ein Satz, wie er in einem Vertrag steht, und die Frist, die Folenda daraus wirklich liest.
/// Beides läuft durch dieselbe Erkennung wie echte Papiere, damit die erste Seite nichts verspricht, was die App nicht kann.
struct WelcomeSample {
    let quote: String
    let hit: DeadlineFinder.Hit

    static func make(now: Date = .now) -> WelcomeSample? {
        let calendar = DateScan.calendar
        guard let end = DateScan.make(31, 12, calendar.component(.year, from: now) + 1, calendar) else { return nil }
        let quote = T("q.sample", end.numeric)
        return DeadlineFinder.find(pages: [quote], now: now).map { WelcomeSample(quote: quote, hit: $0) }
    }
}

/// Begrüßung in zwei Schritten: was Folenda tut (am Beispiel, mit der Klammer) und das erste Papier. Die Antwort öffnet
/// gleich die Kamera und bestimmt die Mappe, falls der Text des ersten Papiers nichts verrät.
struct WelcomeView: View {
    /// `true` = gleich scannen, `false` = erst umsehen.
    let onFinish: (Bool) -> Void

    @Environment(CoreServices.self) private var core
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// Nur für Bildschirmfotos der CI: `-shotQuestion 1` beginnt auf der zweiten Seite.
    @State private var page = min(UserDefaults.standard.integer(forKey: "shotQuestion"), 1)
    @State private var closed = false

    private static let choices: [(folder: Folder, key: String, sketch: PaperSketch.Style)] = [
        (.ids, "q.first.ids", .card), (.insurance, "q.first.insurance", .policy),
        (.home, "q.first.home", .lease), (.warranty, "q.first.receipt", .receipt)
    ]
    @Environment(\.dynamicTypeSize) private var typeSize
    private var columns: Int { typeSize.isAccessibilitySize ? 1 : 2 }

    var body: some View {
        Group {
            if page == 0 { intro } else { first }
        }
        .background(Palette.paper.ignoresSafeArea())
        .coversStatusBar()
    }

    // MARK: Seite 1

    private var intro: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                if let sample = WelcomeSample.make() { stage(sample) }
                Text(T("q.welcome.title", AppBrand.displayName))
                    .font(Typo.title(for: T("q.welcome.title", AppBrand.displayName))).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                    .padding(.top, 34)
                Text(T("q.welcome.body")).font(Typo.text(17)).foregroundStyle(Palette.quiet)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 10)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 20).padding(.top, 28).padding(.bottom, 20)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            VStack(spacing: 12) {
                Text(T("q.welcome.local")).font(Typo.text(14, .regular, .footnote)).foregroundStyle(Palette.sub)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                Button(T("common.continue")) {
                    Haptics.tap()
                    withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.25)) { page = 1 }
                }
                .buttonStyle(.slab)
                .accessibilityIdentifier("welcomeNext")
            }
            .padding(.horizontal, 20).padding(.vertical, 12)
            .background(Palette.paper)
        }
        .onAppear {
            if reduceMotion { closed = true } else { withAnimation(.easeOut(duration: 0.35).delay(0.35)) { closed = true } }
        }
    }

    /// Die Idee in einem Bild: Das Papier steckt in der Mappe, die Klammer hält die Stelle, vorn steht die Frist.
    private func stage(_ sample: WelcomeSample) -> some View {
        FolderStage(visible: 190, backTop: 48) {
            SamplePaper(quote: sample.quote, closed: closed)
                .frame(height: 250)
                .padding(.leading, 26).padding(.trailing, 48)
        } front: {
            VStack(alignment: .leading, spacing: 2) {
                Text(sample.hit.date.dayMonthShort)
                    .font(Typo.hero(56)).foregroundStyle(Palette.folderInk)
                    .lineLimit(1).minimumScaleFactor(0.5)
                Text(sample.hit.kind.label.capitalizedFirst + " · " + T("q.sample.remind"))
                    .font(Typo.text(15, .medium, .subheadline)).foregroundStyle(Palette.folderSub)
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 20).padding(.top, 12).padding(.bottom, 20)
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    // MARK: Seite 2

    private var first: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Button { withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.25)) { page = 0 } } label: {
                    GlyphView(glyph: .back, size: 22, weight: 2).foregroundStyle(Palette.ink)
                        .frame(width: 44, height: 44, alignment: .leading)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(T("common.back"))
                Text(T("q.first.title")).font(Typo.title(for: T("q.first.title"))).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                    .padding(.top, 14)
                Text(T("q.first.sub")).font(Typo.text(17)).foregroundStyle(Palette.sub)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 6)
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 17, alignment: .top), count: columns),
                          alignment: .leading, spacing: 24) {
                    ForEach(Self.choices, id: \.key) { choice in
                        Button {
                            Haptics.tick()
                            UserDefaults.standard.set(choice.folder.rawValue, forKey: Prefs.firstFolderKey)
                            onFinish(true)
                        } label: {
                            VStack(alignment: .leading, spacing: 11) {
                                if columns > 1 { PaperSketch(style: choice.sketch).frame(height: 140) }
                                Text(T(choice.key)).font(Typo.inColumn(T(choice.key), 16, columns: columns)).foregroundStyle(Palette.ink)
                                    .multilineTextAlignment(.leading)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.top, 26)
                Text(freeLine).font(Typo.text(14, .regular, .footnote)).foregroundStyle(Palette.sub)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 16)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 20).padding(.top, 8).padding(.bottom, 20)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            Button(T("q.first.later")) { onFinish(false) }
                .buttonStyle(.slabOutline)
                .padding(.horizontal, 20).padding(.vertical, 12)
                .background(Palette.paper)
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
