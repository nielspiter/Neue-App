import SwiftUI
import StoreKit
import PhotoCore

/// Stand des Abos, wie Apple ihn kennt.
enum PlusStatus: Equatable {
    case none
    /// Gratis-Test bis zu diesem Tag. `price` = was danach abgebucht wird; nil = gekündigt.
    case trial(until: CivilDay, price: String?)
    /// Bezahltes Abo. `price` = was sich am Ende verlängert; nil = gekündigt oder unbekannt.
    case active(until: CivilDay?, price: String?)

    @MainActor
    static func load(_ purchases: Purchases) async -> PlusStatus {
        #if DEBUG
        // Nur für automatische Bildschirmfotos (`-shotTrial YES`).
        if UserDefaults.standard.bool(forKey: "shotTrial") {
            return .trial(until: CivilDay(2027, 3, 16), price: PlusPlan.samples(purchases.config).first?.priceLine)
        }
        #endif
        for await entitlement in StoreKit.Transaction.currentEntitlements {
            guard case .verified(let transaction) = entitlement, transaction.revocationDate == nil,
                  purchases.config.subscriptionIDs.contains(transaction.productID) else { continue }
            let end = transaction.expirationDate.map { CivilDay($0) }
            let price = await renewalPrice(purchases, productID: transaction.productID)
            if transaction.offerType == .introductory, let end { return .trial(until: end, price: price) }
            return .active(until: end, price: price)
        }
        return purchases.hasAccess ? .active(until: nil, price: nil) : .none
    }

    /// „29,99 € pro Jahr“, wenn sich das Abo verlängert.
    @MainActor
    private static func renewalPrice(_ purchases: Purchases, productID: String) async -> String? {
        await purchases.loadProducts()
        guard let product = purchases.products.first(where: { $0.id == productID }),
              let list = try? await product.subscription?.status else { return nil }
        let renews = list.contains { status in
            guard case .verified(let info) = status.renewalInfo else { return false }
            return info.willAutoRenew
        }
        guard renews else { return nil }
        return productID == purchases.config.yearlyID ? T("plus.perYear", product.displayPrice) : T("plus.perMonth", product.displayPrice)
    }

    /// Wert in der Zeile auf „Ich“: „gratis bis 16. März“.
    var short: String? {
        switch self {
        case .none: return nil
        case .trial(let day, _): return T("abo.short.trial", Fmt.dayMonth(day))
        case .active: return T("me.on")
        }
    }

    var title: String {
        switch self {
        case .none: return Brand.plusName
        case .trial(let day, _): return T("abo.trial", Fmt.dayMonth(day))
        case .active: return T("abo.active", Brand.plusName)
        }
    }

    var detail: String? {
        switch self {
        case .none: return T("abo.none")
        case .trial(_, let price): return price.map { T("abo.trial.then", $0) } ?? T("abo.ends")
        case .active(let day?, let price?): return T("abo.renews", Fmt.day(day), price)
        case .active(let day?, nil): return T("abo.until", Fmt.day(day))
        case .active: return nil
        }
    }
}

/// Abo: Stand, ändern oder kündigen, Käufe wiederherstellen. Die zwei Häuser sagen, dass ein Abo für beide Zuhause reicht.
struct AboPage: View {
    @Environment(CoreServices.self) private var core
    @Environment(DataStore.self) private var store
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var status: PlusStatus = .none
    @State private var promise: Reminders.Promise = .none
    @State private var showManage = false
    @State private var showPlus = false
    @State private var notice: String?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                houses.padding(.top, 20)
                VStack(alignment: .leading, spacing: 8) {
                    ScreenTitle(status.title)
                    if let detail {
                        Text(detail)
                            .font(Style.text(.body))
                            .foregroundStyle(Style.ink)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    if status == .none {
                        Button(T("plus.open")) { showPlus = true }.buttonStyle(.ink).padding(.top, 10)
                    }
                }
                .padding(.top, 28)
                rows.padding(.top, 24)
            }
            .padding(.horizontal, Style.gutter)
            .padding(.bottom, 24)
        }
        .pageBackground()
        .navigationTitle(T("abo.title"))
        .manageSubscriptionsSheet(isPresented: $showManage)
        .plusPage(isPresented: $showPlus)
        .task { promise = await Reminders.promise() }
        .task(id: core.purchases.hasAccess) { status = await PlusStatus.load(core.purchases) }
        .onChange(of: showManage) { _, isOpen in
            guard !isOpen else { return }
            Task { status = await PlusStatus.load(core.purchases) }
        }
        .alert(notice ?? "", isPresented: Binding(get: { notice != nil }, set: { if !$0 { notice = nil } })) {
            Button(T("common.ok"), role: .cancel) {}
        }
    }

    /// Bei einem laufenden Gratis-Test auch, wann die Erinnerung kommt; nur, wenn sie kommen kann.
    private var detail: String? {
        guard case .trial(let day, let price) = status, price != nil, promise == .sure else { return status.detail }
        return [status.detail, T("abo.reminder", Fmt.dayMonth(day.adding(days: -2)))].compactMap { $0 }.joined(separator: " ")
    }

    private var houses: some View {
        let large = typeSize.isAccessibilitySize
        return VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 8) {
                house(.me, name: T("bar.me"), note: Brand.plusName, isPlanned: status == .none)
                house(.other, name: store.name(.other), note: T("abo.other"), isPlanned: true)
            }
            .frame(height: 172)
            GroundLine().padding(.horizontal, -Style.gutter)
            if large {
                Text(store.name(.other) + ": " + T("abo.other"))
                    .font(Style.text(.body))
                    .foregroundStyle(Style.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 12)
            }
        }
    }

    private func house(_ role: ParentRole, name: String, note: String, isPlanned: Bool) -> some View {
        HouseBody(role: role, roof: 60, isPlanned: isPlanned)
            .overlay(alignment: .top) {
                VStack(spacing: 4) {
                    Text(name).font(.system(size: 19, weight: .semibold))
                    Text(note).font(.system(size: 15))
                }
                .foregroundStyle(isPlanned ? Style.ink : Style.onHome(role))
                .lineLimit(2)
                .multilineTextAlignment(.center)
                .minimumScaleFactor(0.7)
                .padding(.horizontal, 10)
                .padding(.top, 74)
            }
            .accessibilityElement(children: .combine)
    }

    private var rows: some View {
        VStack(alignment: .leading, spacing: 0) {
            Rectangle().fill(Style.hairline).frame(height: 1)
            if status != .none {
                ArrowRow(text: T("abo.manage"), detail: T("abo.manage.note")) { showManage = true }.rowRule()
            }
            ArrowRow(text: CoreText.current("paywall.restore")) { Task { await restore() } }.rowRule()
            ArrowRow(text: CoreText.current("paywall.terms")) { openURL(core.config.legal.terms) }.rowRule()
            ArrowRow(text: CoreText.current("paywall.privacy")) { openURL(core.config.legal.privacy) }
        }
    }

    private func restore() async {
        switch await core.purchases.restorePurchases() {
        case .restored:
            Haptics.success()
            status = await PlusStatus.load(core.purchases)
        case .notFound:
            notice = CoreText.current("paywall.restore.none.message")
        case .unreachable:
            notice = CoreText.current("paywall.restore.unreachable")
        case .cancelled:
            break
        }
    }
}
