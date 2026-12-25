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

/// Bezahlseite: zwei Straßen (gratis hört an der Haltelinie auf, die Vollversion läuft weiter), was gratis bleibt, ein Preis, ein Knopf.
struct PaywallPage: View {
    let onClose: () -> Void
    @Environment(CoreServices.self) private var core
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
            .padding(.horizontal, 12).padding(.top, 2)
            if big { StopLine() }
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if big { largeContent } else { content }
                }
                .padding(.top, big ? 12 : 0).padding(.bottom, big ? 24 : 10)
            }
            .shotScroll()
            footer
        }
        .asphalt()
        .task { await core.purchases.loadProducts() }
        .onChange(of: core.purchases.hasAccess) { _, on in if on { onClose() } }
        .notice($notice)
    }

    @ViewBuilder private var content: some View {
        VStack(alignment: .leading, spacing: 6) {
            ScreenTitle(text: T("buy.title"))
            Text(T("paywall.sub")).font(AppFont.body).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, 24)
        Text(T("paywall.lane.free", FreeLimits.legQuestions)).font(AppFont.body).foregroundStyle(Palette.ink)
            .fixedSize(horizontal: false, vertical: true).padding(.horizontal, 24).padding(.top, 14)
        FreeLane(ends: true).padding(.top, 6)
        Text(T("paywall.lane.full")).font(AppFont.bodyBold).foregroundStyle(Palette.ink)
            .fixedSize(horizontal: false, vertical: true).padding(.horizontal, 24).padding(.top, 16)
        FreeLane(ends: false).padding(.top, 6)
        VStack(alignment: .leading, spacing: 0) {
            Text(T("paywall.freeOnly")).font(AppFont.text(14, relativeTo: .footnote)).foregroundStyle(Palette.muted)
                .frame(maxWidth: .infinity, alignment: .trailing).accessibilityHidden(true)
            benefit(T("paywall.b.exams"), T("paywall.day", FreeLimits.examsPerDay), spoken: T("paywall.free.day", FreeLimits.examsPerDay))
            benefit(T("paywall.b.photos"), T("paywall.total", FreeLimits.signPhotos), spoken: T("paywall.free.total", FreeLimits.signPhotos))
            priceLine.padding(.top, 14)
        }
        .padding(.horizontal, 24).padding(.top, 14)
    }

    /// Sehr große Schrift: Der Preis steht gleich unter dem Titel, alles untereinander, die Straßen entfallen.
    private var largeContent: some View {
        VStack(alignment: .leading, spacing: 0) {
            ScreenTitle(text: T("buy.title")).dynamicTypeSize(...DynamicTypeSize.accessibility2)
            priceLine.padding(.top, 10)
            VStack(alignment: .leading, spacing: 0) {
                largeBenefit(T("paywall.b.legs"), T("paywall.free.day", FreeLimits.legQuestions))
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
            let layout = big ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0)) : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 14))
            layout {
                Text(price).font(AppFont.number(58)).tracking(-1.7).foregroundStyle(Palette.ink).lineLimit(1).minimumScaleFactor(0.5)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                Text(T("buy.terms")).font(AppFont.text(17)).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true)
            }
            .accessibilityElement(children: .combine)
            if FullVersion.samplePrice != nil { Text(T("paywall.sample")).font(AppFont.small).foregroundStyle(Palette.muted) }
        } else if core.purchases.isLoading {
            ProgressView().tint(Palette.ink).frame(minHeight: 64)
        } else {
            // Nie einen Preis zeigen, den Apple nicht geliefert hat.
            Text(T("buy.noPrice")).font(AppFont.body).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true)
            UnderlineButton(title: T("common.retry")) { Task { await core.purchases.reloadProducts() } }
        }
    }

    private func benefit(_ title: String, _ free: String, spoken: String) -> some View {
        VStack(spacing: 0) {
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                Text(title).font(AppFont.body).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Text(free).font(AppFont.text(14, relativeTo: .footnote)).foregroundStyle(Palette.muted).lineLimit(1).fixedSize()
            }
            .padding(.vertical, 8).frame(minHeight: 44)
            StopLine()
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(title + ", " + spoken)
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
        VStack(spacing: 4) {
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
