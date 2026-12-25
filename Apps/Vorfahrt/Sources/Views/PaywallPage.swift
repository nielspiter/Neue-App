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

    /// Nur im Testbau und nur für Bildschirmfotos (`-showPaywall YES`): Dort liefert Apple keinen Preis.
    static var samplePrice: String? {
        #if DEBUG
        guard UserDefaults.standard.bool(forKey: "showPaywall") else { return nil }
        return 19.99.formatted(.currency(code: "EUR").locale(AppLang.locale))
        #else
        return nil
        #endif
    }
}

/// Bezahlseite: der eigene Weg bis zur Prüfung, der Preis groß, drei Vorteile neben dem, was gratis bleibt.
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
                Spacer()
                IconButton(symbol: "xmark", label: T("common.close"), action: onClose)
            }
            .padding(.horizontal, 12)
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    ScreenTitle(text: T("buy.title"))
                    Text(T("paywall.sub")).font(AppFont.body).foregroundStyle(Palette.muted)
                        .fixedSize(horizontal: false, vertical: true).padding(.top, 6)
                    ExamRoad(height: big ? 130 : 176).padding(.top, 14)
                    priceLine.padding(.top, 22)
                    VStack(spacing: 0) {
                        benefit(T("paywall.b.legs"), T("paywall.free.day", FreeLimits.legQuestions))
                        benefit(T("paywall.b.exams"), T("paywall.free.day", FreeLimits.examsPerDay))
                        benefit(T("paywall.b.photos"), T("paywall.free.total", FreeLimits.signPhotos))
                    }
                    .padding(.top, 14)
                    if big { links.padding(.top, 12) }
                }
                .padding(.horizontal, 24).padding(.bottom, 24)
            }
            footer
        }
        .asphalt()
        .task { await core.purchases.loadProducts() }
        .onChange(of: core.purchases.hasAccess) { _, on in if on { onClose() } }
        .notice($notice)
    }

    @ViewBuilder private var priceLine: some View {
        if let price {
            let layout = big ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0)) : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 14))
            layout {
                Text(price).font(AppFont.number(64)).foregroundStyle(Palette.ink).lineLimit(1).minimumScaleFactor(0.5)
                Text(T("buy.terms")).font(AppFont.body).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true)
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

    private func benefit(_ title: String, _ free: String) -> some View {
        VStack(spacing: 0) {
            StopLine()
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    Text(title).font(AppFont.body).foregroundStyle(Palette.ink).lineLimit(1)
                    Spacer(minLength: 0)
                    Text(free).font(AppFont.small).foregroundStyle(Palette.muted).lineLimit(1)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(AppFont.body).foregroundStyle(Palette.ink)
                    Text(free).font(AppFont.small).foregroundStyle(Palette.muted)
                }
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.vertical, 12)
        }
        .accessibilityElement(children: .combine)
    }

    private var footer: some View {
        VStack(spacing: 4) {
            LaneButton(title: T("buy.unlock")) { buy() }.disabled(busy || price == nil)
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            if !big { links }
        }
        .padding(.horizontal, 24).padding(.top, 10).padding(.bottom, 4)
        .softFooter()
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
            Text(title).font(AppFont.small).foregroundStyle(Palette.muted).lineLimit(1).minimumScaleFactor(0.8)
                .frame(minWidth: 44, minHeight: 44).contentShape(Rectangle())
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
