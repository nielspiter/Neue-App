import SwiftUI
import SwiftData
import UserNotifications
import PhotoCore

/// „Ich“: Zahlen, Einstellungen (Sprache, Alarme, Aussehen), Datenblatt, Abo und Rechtliches (`IchAllgemein`).
struct ProfileView: View {
    @Environment(\.modelContext) private var context
    @Query private var watches: [Watch]
    @AppStorage(AppLang.key) private var language = ""
    @AppStorage(Prefs.alarmsKey) private var alarms = true
    @AppStorage(Prefs.appearanceKey) private var appearance = 0

    /// Ersparnis je Währung; verschiedene Währungen werden nie zusammengezählt.
    struct Saved: Identifiable, Equatable {
        let currency: String
        let amount: Double
        var id: String { currency }
    }

    static func saved(_ watches: [Watch]) -> [Saved] {
        var sums: [String: Double] = [:]
        for w in watches where w.isPurchased {
            guard let first = w.sortedMarks.first?.price, let paid = w.purchasePrice, paid > 0, paid < first else { continue }
            sums[w.currency, default: 0] += first - paid
        }
        return sums.sorted { $0.value > $1.value }.map { Saved(currency: $0.key, amount: $0.value) }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 28) {
                    savedHeader
                    IchAbo()
                    IchTeil(T("me.settings")) {
                        IchZeile(T("settings.alarms")) { Toggle(T("settings.alarms"), isOn: $alarms).labelsHidden() }
                            .onChange(of: alarms) { _, on in
                                Task {
                                    if on { _ = await Reminders.requestPermission() }
                                    await WatchService.planDeadlines(watches)
                                }
                            }
                        IchAuswahl(T("settings.language"), wahl: $language, werte: [""] + AppLang.codes) {
                            $0.isEmpty ? T("settings.language.system") : AppLang.nativeName($0)
                        }
                        IchAuswahl(T("settings.appearance"), wahl: $appearance, werte: [0, 1, 2]) {
                            T(["settings.appearance.system", "settings.appearance.light", "settings.appearance.dark"][$0])
                        }
                    }
                    IchTeil(T("me.data"), obenLinie: false) {
                        VStack(alignment: .leading, spacing: 4) {
                            sheetLine(T("sheet.local.title"), T("me.sheet.local"))
                            sheetLine(T("sheet.out.title"), T("me.sheet.out"))
                            sheetLine(T("sheet.never.title"), T("me.sheet.never"))
                        }
                        .padding(.bottom, 12)
                        .accessibilityElement(children: .combine)
                        GaugeRule()
                        NavigationLink { DataSheetView() } label: { IchPfeilZeile(titel: T("me.datasheet")) }.buttonStyle(.plain)
                    }
                    IchAllgemein(fuss: T("detail.disclaimer"), mitFotoDienst: true, onAllesLoeschen: deleteAll)
                }
                .padding(.horizontal, 20).padding(.top, 4).padding(.bottom, 24)
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            }
            .tint(Palette.accent)
            .background(Palette.paper)
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    /// Kopf: „Gespart“ groß, sobald es etwas zu zeigen gibt; sonst nur der Titel.
    /// Gespart = erster gemessener Preis minus Kaufpreis, nur bei gekauften Wachen, die billiger als am Anfang gekauft wurden.
    private var savedHeader: some View {
        let saved = Self.saved(watches)
        return VStack(alignment: .leading, spacing: 6) {
            ScreenTitle(T("tab.me"))
            if !saved.isEmpty {
                Text(T("me.saved")).font(Typo.label).foregroundStyle(Palette.muted).padding(.top, 8)
                ForEach(saved) { s in
                    let text = s.amount.money(s.currency)
                    Text(text)
                        .font(Typo.price(saved.count == 1 ? 56 : 34, .bold, .largeTitle)).foregroundStyle(Palette.down)
                        .minimumScaleFactor(0.5).lineLimit(1)
                        .numberEdge(text, size: saved.count == 1 ? 56 : 34)
                }
                Text(T("me.saved.hint")).font(Typo.text(13, .medium)).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .accessibilityElement(children: .combine)
    }

    private func sheetLine(_ title: String, _ text: String) -> some View {
        (Text(title + ": ").font(Typo.text(15, .medium)).foregroundStyle(Palette.ink) + Text(text).font(Typo.text(15)).foregroundStyle(Palette.muted))
            .fixedSize(horizontal: false, vertical: true)
    }

    /// Alle Wachen und Käufe einzeln löschen, dazu die Einstellungen.
    static func erase(_ context: ModelContext, defaults: UserDefaults = .standard) {
        for w in (try? context.fetch(FetchDescriptor<Watch>())) ?? [] { context.delete(w) }
        try? context.save()
        Prefs.reset(defaults)
    }

    private func deleteAll() {
        Self.erase(context)
        _ = ShareInbox.shared.drain()
        Self.forgetShopPages()
        // Zugestellte Mitteilungen nennen Produkte und Preise.
        UNUserNotificationCenter.current().removeAllDeliveredNotifications()
        Task { await WatchService.planDeadlines([]) }
    }

    /// Was iOS beim Laden der Shop-Seiten für die App zwischenspeichert: Seiten und Cookies.
    static func forgetShopPages(cache: URLCache = .shared, cookies: HTTPCookieStorage = .shared) {
        cache.removeAllCachedResponses()
        cookies.removeCookies(since: .distantPast)
    }
}

/// Datenblatt: was auf dem iPhone gespeichert wird und was wann hinausgeht (SOLL.md 4).
struct DataSheetView: View {
    var body: some View {
        List {
            Section(T("sheet.local.title")) {
                row("iphone", T("sheet.local.1"))
                row("bell", T("sheet.local.2"))
            }
            Section(T("sheet.out.title")) {
                row("camera", T("sheet.out.1"))
                row("safari", T("sheet.out.2"))
            }
            Section(T("sheet.never.title")) {
                row("person.crop.circle.badge.xmark", T("sheet.never.1"))
                row("megaphone", T("sheet.never.2"))
            }
        }
        .navigationTitle(T("me.datasheet"))
    }

    private func row(_ symbol: String, _ text: String) -> some View {
        Label { Text(text).font(.subheadline) } icon: { Image(systemName: symbol).foregroundStyle(Palette.accent) }
    }
}
