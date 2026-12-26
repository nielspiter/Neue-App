import SwiftUI
import StoreKit
import PhotoCore

/// Kauf und Wiederherstellen, an einer Stelle. Ergebnis = Meldung für den Nutzer, nil = nichts zu sagen.
@MainActor
enum FullVersion {
    static func buy(_ purchases: Purchases) async -> String? {
        guard let p = purchases.lifetime else { return T("buy.noPrice") }
        do {
            switch try await purchases.purchase(p) {
            case .active, .cancelled: return nil
            case .pending: return T("buy.pending")
            }
        } catch { return T("buy.failed") }
    }

    static func restore(_ purchases: Purchases) async -> String? {
        switch await purchases.restorePurchases() {
        case .restored: T("buy.restored")
        case .notFound: T("buy.notFound")
        case .unreachable: T("buy.unreachable")
        case .cancelled: nil
        }
    }

    /// Nur im Testbau: Bildschirmfotos mit `-showPaywall YES` oder mit Beispieldaten (`-seedDemo YES`).
    static var isSample: Bool {
        #if DEBUG
        return UserDefaults.standard.bool(forKey: "showPaywall") || UserDefaults.standard.bool(forKey: "seedDemo")
        #else
        return false
        #endif
    }

    /// Dort liefert Apple keinen Preis, darum ein Beispielpreis.
    static var samplePrice: String? { isSample ? 19.99.formatted(.currency(code: "EUR").locale(AppLang.locale)) : nil }
}

/// Bezahlseite: eine Straße. Bis zur Haltelinie reicht es gratis, dahinter geht es mit der Vollversion weiter bis zum Ziel; ein Preis, ein Knopf.
struct PaywallPage: View {
    let onClose: () -> Void
    @Environment(CoreServices.self) private var core
    @Environment(LearningStore.self) private var store
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var busy = false
    @State private var notice: Notice?

    private var big: Bool { typeSize.isAccessibilitySize }
    private var price: String? { FullVersion.samplePrice ?? core.purchases.lifetime?.displayPrice }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                IconButton(symbol: "xmark", label: T("common.close"), action: onClose)
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 24).padding(.top, 2).padding(.bottom, big ? 10 : 0)
            if big { StopLine() }
            GeometryReader { page in
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        if big { largeContent } else { content(room: page.size.height) }
                    }
                    .padding(.top, big ? 12 : 0).padding(.bottom, big ? 24 : Self.tail)
                    .coordinateSpace(name: Self.pageSpace)
                }
                .shotScroll()
            }
            footer
        }
        .asphalt()
        .task { await core.purchases.loadProducts() }
        .onChange(of: core.purchases.hasAccess) { _, on in if on { onClose() } }
        .notice($notice)
    }

    /// Höhen von Haltelinie und Ziel: Die Texte bestimmen sie, die Straße daneben richtet sich danach.
    private struct Lines: PreferenceKey {
        static let defaultValue: [String: Anchor<CGPoint>] = [:]
        static func reduce(value: inout [String: Anchor<CGPoint>], nextValue: () -> [String: Anchor<CGPoint>]) {
            value.merge(nextValue()) { _, new in new }
        }
    }

    private static let stopLine = "stop"
    private static let goalLine = "goal"
    private static let pageSpace = "page"
    /// Luft unter dem Inhalt.
    private static let tail: CGFloat = 10

    /// `room` = sichtbare Höhe über dem Fuß.
    @ViewBuilder private func content(room: CGFloat) -> some View {
        ScreenTitle(text: T("buy.title")).padding(.horizontal, 24).padding(.top, 6)
        VStack(alignment: .leading, spacing: 0) {
            section(T("paywall.free.title"), [
                T("paywall.free.legs", FreeLimits.legQuestions), T("paywall.free.exams", FreeLimits.examsPerDay),
                T("paywall.free.photos", FreeLimits.signPhotos)
            ], color: Palette.muted)
            .padding(.top, 22).frame(minHeight: 170, alignment: .top)
            StopLine().anchorPreference(key: Lines.self, value: .leading) { [Self.stopLine: $0] }
            section(T("me.section.full"), [legsLine, T("paywall.b.exams"), T("paywall.b.photos")], color: Palette.ink)
                .padding(.top, 16).padding(.bottom, 14).frame(minHeight: 166, alignment: .top)
            StopLine().anchorPreference(key: Lines.self, value: .leading) { [Self.goalLine: $0] }
            Text(T("paywall.sub")).font(AppFont.text(15)).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 14).frame(minHeight: 117, alignment: .top)
        }
        .padding(.leading, 132).padding(.trailing, 24)
        .backgroundPreferenceValue(Lines.self) { lines in
            GeometryReader { geo in
                if let stop = lines[Self.stopLine], let goal = lines[Self.goalLine] {
                    // Passt nicht alles auf den Bildschirm, läuft die Straße gerade unter den Fuß: Er schnitte sonst die Kurve an.
                    let fits = geo.frame(in: .named(Self.pageSpace)).maxY <= room
                    PaywallRoad(freeMarks: FreeLimits.legQuestions, stop: geo[stop].y, goal: geo[goal].y, runsOut: !fits)
                        .frame(height: geo.size.height + (fits ? 0 : Self.tail))
                }
            }
        }
        .padding(.top, 14)
    }

    /// „auch Ihre 9 unsicheren Fragen“ steht nur da, wenn es welche gibt.
    private var legsLine: String {
        let shaky = store.counts[.shaky] ?? 0
        return shaky > 0 ? T("paywall.b.shaky", shaky) : T("paywall.b.legs")
    }

    private func section(_ title: String, _ lines: [String], color: Color) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title).font(AppFont.text(17, weight: .semibold)).foregroundStyle(Palette.ink).accessibilityAddTraits(.isHeader)
            ForEach(lines, id: \.self) { Text($0).font(AppFont.text(15)).foregroundStyle(color) }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    /// Sehr große Schrift: Der Preis steht gleich unter dem Titel, alles untereinander, die Straßen entfallen.
    private var largeContent: some View {
        VStack(alignment: .leading, spacing: 0) {
            ScreenTitle(text: T("buy.title")).dynamicTypeSize(...DynamicTypeSize.accessibility2)
            priceLine.padding(.top, 10)
            VStack(alignment: .leading, spacing: 0) {
                largeBenefit(legsLine, T("paywall.free.day", FreeLimits.legQuestions))
                largeBenefit(T("paywall.b.exams"), T("paywall.free.day", FreeLimits.examsPerDay))
                largeBenefit(T("paywall.b.photos"), T("paywall.free.total", FreeLimits.signPhotos))
            }
            .padding(.top, 14)
            Text(T("paywall.sub")).font(AppFont.body).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true).padding(.top, 20)
            links.padding(.top, 12)
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility3)
        .padding(.horizontal, 24)
    }

    @ViewBuilder private var priceLine: some View {
        if let price {
            let layout = big ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0)) : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 12))
            layout {
                Text(price).font(AppFont.number(48)).tracking(-1.4).foregroundStyle(Palette.ink).lineLimit(1).minimumScaleFactor(0.5)
                    .layoutPriority(1).dynamicTypeSize(...DynamicTypeSize.accessibility1)
                Text(T("buy.terms")).font(AppFont.text(17)).foregroundStyle(Palette.muted)
                    // Neben dem Preis immer eine Zeile.
                    .lineLimit(big ? nil : 1).minimumScaleFactor(big ? 1 : 0.75).fixedSize(horizontal: false, vertical: true)
            }
            .accessibilityElement(children: .combine)
            if FullVersion.samplePrice != nil { Text(T("paywall.sample")).font(AppFont.small).foregroundStyle(Palette.muted).padding(.bottom, 4) }
        } else if core.purchases.isLoading {
            ProgressView().tint(Palette.ink).frame(minHeight: 64)
        } else {
            // Nie einen Preis zeigen, den Apple nicht geliefert hat.
            Text(T("buy.noPrice")).font(AppFont.body).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true)
            UnderlineButton(title: T("common.retry")) { Task { await core.purchases.reloadProducts() } }
        }
    }

    private func largeBenefit(_ title: String, _ free: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title).font(AppFont.body).foregroundStyle(Palette.ink)
            Text(free).font(AppFont.text(14, relativeTo: .footnote)).foregroundStyle(Palette.muted)
            StopLine().padding(.top, 12)
        }
        .fixedSize(horizontal: false, vertical: true).padding(.top, 12)
        .accessibilityElement(children: .combine)
    }

    private var footer: some View {
        VStack(alignment: .leading, spacing: 4) {
            // Preis und Knopf stehen immer zusammen, auch wenn die Seite rollt.
            if !big { priceLine }
            LaneButton(title: T(big ? "buy.unlockShort" : "buy.unlock")) { buy() }.disabled(busy || price == nil)
            if !big { links }
        }
        .padding(.horizontal, 24).padding(.top, 10).padding(.bottom, 4)
        .fixedFooter()
    }

    private var links: some View {
        let layout = big ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0)) : AnyLayout(HStackLayout(spacing: 0))
        return layout {
            link(T("kern.paywall.restore")) { restore() }
            if !big { Spacer(minLength: 8) }
            link(T("kern.paywall.terms")) { openURL(core.config.legal.terms) }
            if !big { Spacer(minLength: 8) }
            link(T("kern.paywall.privacy")) { openURL(core.config.legal.privacy) }
        }
    }

    private func link(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title).font(big ? AppFont.bodyBold : AppFont.text(14, relativeTo: .footnote)).underline(big)
                .foregroundStyle(big ? Palette.ink : Palette.muted).lineLimit(1).minimumScaleFactor(0.8)
                .frame(minWidth: 44, minHeight: big ? 58 : 44).contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func buy() {
        busy = true
        Task {
            let message = await FullVersion.buy(core.purchases)
            busy = false
            show(message)
        }
    }

    private func restore() {
        Task { show(await FullVersion.restore(core.purchases)) }
    }

    private func show(_ message: String?) {
        guard let message, !core.purchases.hasAccess else { return }
        notice = Notice(title: T("buy.title"), text: message, cancel: T("common.close"))
    }
}
