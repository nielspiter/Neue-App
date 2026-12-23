import SwiftUI
import StoreKit
import PhotoCore

/// Bezahlseite „Zapuno Voll“: was wirklich dazukommt, zwei Preise, ein Knopf. Kauf und Zugang laufen über den Kern (`Purchases`).
struct FullView: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var size
    @State private var once = true
    @State private var isBusy = false
    @State private var note: String?

    private var purchases: Purchases { core.purchases }

    /// Ein Angebot mit dem Preis, den Apple abbucht; `product` fehlt nur bei den Beispielpreisen der Bildschirmfotos.
    private struct Offer {
        let product: Product?
        let price: String
    }

    private var lifetime: Offer? { offer(purchases.lifetime, sample: 19.99) }
    private var year: Offer? { offer(purchases.yearly, sample: 4.99) }

    private func offer(_ product: Product?, sample: Double) -> Offer? {
        if let product { return Offer(product: product, price: product.displayPrice) }
        #if DEBUG
        if ShotArgs.isActive { return Offer(product: nil, price: sample.money()) }
        #endif
        return nil
    }

    private var isOnce: Bool { lifetime != nil && (once || year == nil) }
    private var selected: Offer? { isOnce ? lifetime : year }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: size.isAccessibilitySize ? 14 : 24) {
                Button { dismiss() } label: {
                    Image(systemName: "xmark").font(.system(size: 17, weight: .semibold)).foregroundStyle(Palette.ink)
                        .frame(width: 44, height: 44, alignment: .leading)
                        .contentShape(Rectangle())
                }
                .accessibilityLabel(T("plus.close"))
                Text(T("paywall.headline")).font(StyleFont.label(size.isAccessibilitySize ? 26 : 32)).foregroundStyle(Palette.ink)
                    .accessibilityAddTraits(.isHeader)
                // Bei sehr großer Schrift zählt zuerst der Preis; was dazukommt, steht dann darunter.
                if size.isAccessibilitySize {
                    offers
                    gains
                } else {
                    sets
                    gains
                    offers
                }
                Text(T("plus.free")).font(StyleFont.text(15)).foregroundStyle(Palette.sub).fixedSize(horizontal: false, vertical: true)
                if size.isAccessibilitySize { small }
            }
            .padding(.horizontal, 16).padding(.bottom, 16)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            VStack(spacing: 8) {
                buyButton
                if !size.isAccessibilitySize { small }
            }
            .padding(.horizontal, 16).padding(.top, 10).padding(.bottom, 4)
            .background(Palette.bg)
        }
        .stellwerkBackground()
        .task { await purchases.loadProducts() }
        .onChange(of: purchases.hasAccess) { _, on in if on { dismiss() } }
    }

    /// Worum es geht, ohne Worte: mehrere Fernseher statt einem.
    private var sets: some View {
        HStack(alignment: .top, spacing: 20) {
            ForEach(["devices.shot.name", "plus.tv.kitchen", "plus.tv.grandma"], id: \.self) { key in
                VStack(spacing: 8) {
                    TVOutline(corner: 8, foot: 6).stroke(Palette.ink, style: StrokeStyle(lineWidth: 1.5, lineCap: .round))
                        .aspectRatio(1.5, contentMode: .fit)
                    Text(T(key)).font(StyleFont.text(15)).foregroundStyle(Palette.ink).lineLimit(1).minimumScaleFactor(0.7)
                }
                .frame(maxWidth: .infinity)
            }
        }
        .accessibilityHidden(true)
    }

    private var gains: some View {
        VStack(alignment: .leading, spacing: 14) {
            gain(T("plus.b1"))
            gain(T("plus.b2"))
        }
    }

    private func gain(_ text: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Image(systemName: "plus").font(.system(size: 15, weight: .bold)).foregroundStyle(Palette.accent).accessibilityHidden(true)
            Text(text).font(StyleFont.text(17)).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true)
        }
    }

    @ViewBuilder private var offers: some View {
        if lifetime == nil, year == nil {
            VStack(alignment: .leading, spacing: 10) {
                Text(T(purchases.isLoading ? "plus.loading" : "plus.unavailable")).font(StyleFont.text(16)).foregroundStyle(Palette.ink)
                if !purchases.isLoading {
                    SignalButton(title: T("plus.retry"), filled: false) { Task { await purchases.reloadProducts() } }
                    if purchases.canUseDeveloperUnlock {
                        Button(T("plus.test")) { purchases.setDeveloperUnlock(true) }.font(StyleFont.text(15)).foregroundStyle(Palette.accent)
                    }
                }
            }
        } else {
            VStack(spacing: 0) {
                if let lifetime { row(T("plus.once"), T("plus.once.note"), lifetime.price, on: isOnce) { once = true } }
                if lifetime != nil, year != nil { Rectangle().fill(Palette.hair).frame(height: 1).padding(.leading, 52) }
                if let year { row(T("plus.year"), T("plus.year.note"), year.price, on: !isOnce) { once = false } }
            }
            .background(Palette.card, in: RoundedRectangle(cornerRadius: Palette.radius, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: Palette.radius, style: .continuous).stroke(Palette.hair, lineWidth: 1))
        }
    }

    private func row(_ title: String, _ sub: String, _ price: String, on: Bool, action: @escaping () -> Void) -> some View {
        let names = VStack(alignment: .leading, spacing: 2) {
            Text(title).font(StyleFont.button(17)).foregroundStyle(Palette.ink)
            if !size.isAccessibilitySize { Text(sub).font(StyleFont.text(13)).foregroundStyle(Palette.sub) }
        }
        let amount = Text(price).font(StyleFont.number(24)).monospacedDigit().foregroundStyle(Palette.ink).lineLimit(1).fixedSize()
        return Button(action: action) {
            HStack(spacing: 14) {
                Image(systemName: on ? "checkmark.circle.fill" : "circle").font(.system(size: 22))
                    .foregroundStyle(on ? Palette.accent : Palette.sub.opacity(0.5))
                if size.isAccessibilitySize {
                    // Größte Schrift: Preis unter den Namen, nie abgeschnitten.
                    VStack(alignment: .leading, spacing: 6) { names; amount }
                    Spacer(minLength: 0)
                } else {
                    names
                    Spacer(minLength: 8)
                    amount
                }
            }
            .multilineTextAlignment(.leading)
            .padding(.horizontal, 16).padding(.vertical, 12)
            .frame(minHeight: 68)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(on ? .isSelected : [])
    }

    private var buyButton: some View {
        SignalButton(title: isBusy ? T("plus.loading.buy") : T(isOnce ? "plus.buy.once" : "plus.buy.year")) { Task { await buy() } }
            .disabled(isBusy || selected == nil)
            .opacity(selected == nil ? 0.4 : 1)
    }

    private var small: some View {
        VStack(spacing: 2) {
            if let note { Text(note).font(StyleFont.text(15, bold: true)).foregroundStyle(Palette.ink) }
            if let selected {
                Text(T(isOnce ? "plus.fine.once" : "plus.fine.year", selected.price)).font(StyleFont.text(13)).foregroundStyle(Palette.sub)
            }
            // In einer Zeile; passt es nicht (große Schrift, lange Sprache), untereinander.
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 20) { links }
                VStack(spacing: 0) { links }
            }
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
    }

    @ViewBuilder private var links: some View {
        link(T("plus.restore")) { Task { note = T(await purchases.restore() ? "plus.restore.ok" : "plus.restore.none") } }
        link(T("plus.terms")) { openURL(core.config.legal.terms) }
        link(T("plus.privacy")) { openURL(core.config.legal.privacy) }
    }

    private func link(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title).font(StyleFont.text(13)).foregroundStyle(Palette.sub).lineLimit(1).frame(minHeight: 44).contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func buy() async {
        guard let product = selected?.product else { return }
        isBusy = true
        defer { isBusy = false }
        do {
            switch try await purchases.purchase(product) {
            case .active: dismiss()
            case .pending: note = T("plus.pending")
            case .cancelled: break
            }
        } catch {
            note = error.localizedDescription
        }
    }
}
