import SwiftUI
import SwiftData
import PhotoCore

/// „Gekauft“ = Nachkauf-Wache (P6): bezahlter Preis gegen heutigen Preis, Tage bis Fristende, Kassenbon-Kante.
struct BoughtView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \Watch.createdAt, order: .reverse) private var all: [Watch]

    private var bought: [Watch] {
        all.filter { $0.isPurchased && !$0.archived }.sorted { ($0.deadline ?? .distantFuture) < ($1.deadline ?? .distantFuture) }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if bought.isEmpty {
                        Text(T("tab.bought")).font(Typo.head(44)).foregroundStyle(Palette.ink).padding(.top, 16)
                        Text(T("bought.lead")).font(Typo.text(15, .medium)).foregroundStyle(Palette.muted).padding(.top, 4)
                        GaugeRule().padding(.vertical, 12)
                    } else {
                        totalBlock
                    }
                    if bought.isEmpty {
                        Text(T("bought.empty")).font(Typo.text(16)).foregroundStyle(Palette.ink).padding(.top, 8)
                    }
                    ForEach(bought) { w in
                        VStack(spacing: 10) {
                            NavigationLink(value: w.uuid) { ReceiptRow(watch: w) }
                                .buttonStyle(.plain)
                                .contextMenu {
                                    Button { w.archived = true; try? context.save() } label: { Label(T("bought.done"), systemImage: "checkmark") }
                                    Button(role: .destructive) { context.delete(w); try? context.save() } label: { Label(T("action.delete"), systemImage: "trash") }
                                }
                            if Claim.saving(w) != nil, !Claim.expired(w) { ClaimButton(watch: w) }
                        }
                        .padding(.bottom, 22)
                    }
                }
                .padding(.horizontal, 20)
            }
            .background(Palette.paper)
            .navigationDestination(for: UUID.self) { id in
                if let w = all.first(where: { $0.uuid == id }) { WatchDetailView(watch: w) }
            }
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    /// Entwurf „Summe zuerst“ (Platz 1, Runde 1): was jetzt zurückgeholt werden kann, riesig oben.
    private var totalBlock: some View {
        let open = bought.filter { Claim.saving($0) != nil && !Claim.expired($0) }
        let total = open.compactMap(Claim.saving).reduce(0, +)
        let currency = open.first?.currency ?? bought.first?.currency ?? "EUR"
        let next = bought.compactMap(\.deadline).filter { $0 >= Calendar.current.startOfDay(for: Date()) }.min()
        return VStack(alignment: .leading, spacing: 4) {
            Text(T("bought.total").upper).font(Typo.label).foregroundStyle(Palette.muted)
            Text(total.money(currency))
                .font(Typo.price(68, .bold, .largeTitle))
                .foregroundStyle(total > 0 ? Palette.down : Palette.ink)
                .minimumScaleFactor(0.5).lineLimit(1)
            Text(T("bought.total.count", open.count, bought.count)).font(Typo.text(14, .medium)).foregroundStyle(Palette.muted)
            if let next {
                Text(T("bought.total.next", PriceRules.daysLeft(until: next))).font(Typo.text(14, .medium)).foregroundStyle(Palette.ink)
            }
            Rectangle().fill(Palette.ink).frame(height: Palette.rule).padding(.top, 14).padding(.bottom, 16)
        }
        .padding(.top, 16)
        .accessibilityElement(children: .combine)
    }
}

/// Rechnet aus, ob sich Nachfragen lohnt.
enum Claim {
    static func saving(_ w: Watch) -> Double? {
        guard let paid = w.purchasePrice, let now = w.current, now < paid - 0.004 else { return nil }
        return paid - now
    }

    static func expired(_ w: Watch) -> Bool {
        guard let d = w.deadline else { return false }
        return PriceRules.daysLeft(until: d) < 0
    }

    /// Fertiger Text für die Nachfrage beim Shop (Kundendienst, Chat oder E-Mail).
    static func message(_ w: Watch) -> String {
        let date = (w.purchasedAt ?? Date()).formatted(.dateTime.day().month(.wide).year().locale(AppLang.locale))
        return T("bought.claim.message", w.title, date, (w.purchasePrice ?? 0).money(w.currency),
                 (w.current ?? 0).money(w.currency), (saving(w) ?? 0).money(w.currency))
    }
}

/// Großer echter Knopf „Zurückholen“: öffnet die Shop-Seite (Text liegt dann in der Zwischenablage) oder teilt den Text.
struct ClaimButton: View {
    let watch: Watch
    @Environment(\.openURL) private var openURL

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            if let url = watch.url {
                BlockButton(title: T("bought.back"), symbol: "arrow.uturn.backward") {
                    UIPasteboard.general.string = Claim.message(watch)
                    Haptics.success()
                    openURL(url)
                }
                .accessibilityIdentifier("claimButton")
                Text(T("bought.claim.copied")).font(Typo.text(12, .regular, .caption)).foregroundStyle(Palette.muted)
            } else {
                ShareLink(item: Claim.message(watch)) {
                    HStack(spacing: 8) { Image(systemName: "arrow.uturn.backward"); Text(T("bought.back")) }
                        .font(Typo.text(16, .bold, .headline))
                        .frame(maxWidth: .infinity, minHeight: 50)
                        .foregroundStyle(Palette.onAccent)
                        .background(Palette.accent)
                }
                .accessibilityIdentifier("claimButton")
                Text(T("bought.claim.share")).font(Typo.text(12, .regular, .caption)).foregroundStyle(Palette.muted)
            }
        }
    }
}

/// Ein Kauf als Kassenbon: gezackte Unterkante, bezahlt / heute / Differenz in Festbreite.
struct ReceiptRow: View {
    let watch: Watch

    private var saving: Double? { Claim.saving(watch) }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(watch.displayShop.upper).font(Typo.label).foregroundStyle(Palette.muted)
                Spacer()
                if let d = watch.deadline {
                    let left = PriceRules.daysLeft(until: d)
                    Text(left < 0 ? T("bought.expired") : T("bought.left", left)).font(Typo.label)
                        .foregroundStyle(left >= 0 && left <= 3 ? Palette.up : Palette.muted)
                }
            }
            Text(watch.title).font(Typo.text(17, .semibold, .headline)).foregroundStyle(Palette.ink)
            line(T("bought.paid"), watch.purchasePrice)
            line(T("bought.today"), watch.current)
            if let saving {
                HStack {
                    Text(T("bought.back").upper).font(Typo.label).foregroundStyle(Palette.onMark)
                        .padding(.horizontal, 6).padding(.vertical, 2).background(Palette.mark)
                    Spacer()
                    Text(saving.money(watch.currency)).font(Typo.price(22)).foregroundStyle(Palette.down)
                }
            }
        }
        .padding(14)
        .background(Palette.wash)
        .overlay(alignment: .bottom) { ZigZag().fill(Palette.paper).frame(height: 6).offset(y: 3) }
        .accessibilityElement(children: .combine)
    }

    private func line(_ label: String, _ value: Double?) -> some View {
        HStack {
            Text(label).font(Typo.text(14)).foregroundStyle(Palette.muted)
            Text(String(repeating: ".", count: 30)).font(Typo.price(12, .regular)).foregroundStyle(Palette.hair).lineLimit(1)
            Text(value.map { $0.money(watch.currency) } ?? "–").font(Typo.price(15, .semibold)).foregroundStyle(Palette.ink)
        }
    }
}

/// Gezackte Abrisskante eines Kassenbons.
struct ZigZag: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        let w: CGFloat = 8
        p.move(to: CGPoint(x: 0, y: rect.maxY))
        var x: CGFloat = 0
        while x < rect.width {
            p.addLine(to: CGPoint(x: x + w / 2, y: 0))
            p.addLine(to: CGPoint(x: min(x + w, rect.width), y: rect.maxY))
            x += w
        }
        p.closeSubpath()
        return p
    }
}
