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

    private static let choices: [(folder: Folder, key: String, symbol: String)] = [
        (.ids, "q.first.ids", "person.text.rectangle"), (.insurance, "q.first.insurance", "umbrella"),
        (.home, "q.first.home", "house"), (.warranty, "q.first.receipt", "cart")
    ]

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
                if let sample = WelcomeSample.make() {
                    paper(sample.quote)
                    Text(sample.hit.date.dayMonthShort)
                        .font(Typo.hero(56)).foregroundStyle(Palette.ink)
                        .lineLimit(1).minimumScaleFactor(0.5)
                        .padding(.top, 14)
                    Text(sample.hit.kind.label.capitalizedFirst + " · " + T("q.sample.remind"))
                        .font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.sub)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Text(T("q.welcome.title", AppBrand.displayName))
                    .font(Typo.title(for: T("q.welcome.title", AppBrand.displayName))).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                    .padding(.top, 30)
                VStack(alignment: .leading, spacing: 14) {
                    ForEach(["q.welcome.b1", "q.welcome.b2", "q.welcome.b3"], id: \.self) { key in
                        HStack(alignment: .top, spacing: 12) {
                            GlyphView(glyph: .check, size: 20, weight: 2).foregroundStyle(Palette.quiet)
                            Text(T(key)).font(Typo.text(17)).foregroundStyle(Palette.ink)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }
                .padding(.top, 18)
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

    /// Ausschnitt eines Vertrags: graue Zeilen, dazwischen die eine Stelle, um die es geht. Papier bleibt auch im
    /// Dunkelmodus weiß.
    private func paper(_ quote: String) -> some View {
        let gray = Color(red: 0xE3 / 255.0, green: 0xE6 / 255.0, blue: 0xEC / 255.0)
        let violet = Color(red: 0x7A / 255.0, green: 0x2B / 255.0, blue: 0xC4 / 255.0)
        func bar(_ width: CGFloat) -> some View {
            Capsule().fill(gray).frame(maxWidth: .infinity).frame(height: 6)
                .scaleEffect(x: width, y: 1, anchor: .leading)
        }
        return VStack(alignment: .leading, spacing: 11) {
            bar(0.92)
            bar(0.64)
            Text(quote)
                .font(Typo.text(17, .semibold)).foregroundStyle(Color.black)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 12).padding(.vertical, 8)
                .overlay {
                    HStack {
                        BracketShape(leading: true).stroke(violet, lineWidth: 3).frame(width: 9)
                        Spacer(minLength: 0)
                        BracketShape(leading: false).stroke(violet, lineWidth: 3).frame(width: 9)
                    }
                    .scaleEffect(x: closed ? 1 : 1.12, y: closed ? 1 : 1.25)
                    .opacity(closed ? 1 : 0)
                }
            bar(0.88)
            bar(0.4)
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(Palette.hair, lineWidth: 1))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(quote)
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
                VStack(spacing: 0) {
                    ForEach(Array(Self.choices.enumerated()), id: \.offset) { i, choice in
                        Button {
                            Haptics.tick()
                            UserDefaults.standard.set(choice.folder.rawValue, forKey: Prefs.firstFolderKey)
                            onFinish(true)
                        } label: {
                            HStack(spacing: 14) {
                                Image(systemName: choice.symbol).font(.system(size: 20, weight: .regular))
                                    .foregroundStyle(Palette.quiet).frame(width: 30)
                                    .accessibilityHidden(true)
                                Text(T(choice.key)).font(Typo.fitting(T(choice.key), 17, .medium, inset: 136)).foregroundStyle(Palette.ink)
                                    .fixedSize(horizontal: false, vertical: true)
                                Spacer(minLength: 8)
                                Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(Palette.sub)
                                    .accessibilityHidden(true)
                            }
                            .padding(.horizontal, 16).padding(.vertical, 20)
                            .contentShape(Rectangle())
                            .overlay(alignment: .top) {
                                if i > 0 { Rectangle().fill(Palette.hair).frame(height: 1).padding(.horizontal, 16) }
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
                .surfaceBox()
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
