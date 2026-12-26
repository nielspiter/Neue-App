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
    @Environment(CoreServices.self) private var core
    @Environment(\.rand) private var rand
    @State private var zeigtDatenblatt = false
    /// Der Titel ist weggerollt.
    @State private var weg = false
    var mass = Mass()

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
        let kante = rand.top
        NavigationStack {
            ScrollViewReader { scroll in
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        Titel(T("tab.me"))
                            .onGeometryChange(for: Bool.self, of: { $0.frame(in: .global).maxY < kante }) { weg = $0 }
                        gespart
                        IchAbo().padding(.top, 12)
                        einstellungen.padding(.top, 24)
                        daten.padding(.top, 24)
                        IchAllgemein(fuss: T("detail.disclaimer"), mitFotoDienst: true, onAllesLoeschen: deleteAll).padding(.top, 24)
                    }
                    .padding(.top, rand.titel).padding(.horizontal, 20).padding(.bottom, 16)
                }
                .task {
                    guard ShotDemo.scrolled else { return }
                    try? await Task.sleep(for: .milliseconds(900))
                    scroll.scrollTo("datenblatt", anchor: .top)
                }
            }
            .tint(Palette.accent)
            .ueberLeiste()
            .overlay(alignment: .top) { Kopfleiste(titel: T("tab.me"), weg: weg) }
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(isPresented: $zeigtDatenblatt) { DataSheetView() }
            .task {
                guard ShotDemo.sheet == "datenblatt" else { return }
                try? await Task.sleep(for: .milliseconds(700))
                zeigtDatenblatt = true
            }
        }
    }

    /// Sobald es etwas zu zeigen gibt: erster gemessener Preis minus Kaufpreis, nur bei Käufen, die billiger waren als am Anfang.
    @ViewBuilder private var gespart: some View {
        let saved = Self.saved(watches)
        if !saved.isEmpty {
            VStack(alignment: .leading, spacing: 0) {
                Text(T("me.saved")).schrift(.neben).foregroundStyle(Palette.muted)
                ForEach(saved) { BigPrice($0.amount.money($0.currency)) }
                Text(T("me.saved.hint")).schrift(.klein).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true)
            }
            .padding(.top, 12)
            .accessibilityElement(children: .combine)
        }
    }

    private var einstellungen: some View {
        IchTeil(T("me.settings")) {
            // Ohne Plus prüft die App nur beim Öffnen; dass Mitteilungen sonst nicht kommen, steht hier dabei.
            Zeile(titel: T("settings.alarms"), zusatz: core.purchases.hasAccess ? nil : T("settings.alarms.plus"), daneben: true) {
                Toggle(T("settings.alarms"), isOn: $alarms).labelsHidden()
                    // Der Schalter von iOS ragt sonst über die Linien hinaus.
                    .padding(.trailing, 2)
            }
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
    }

    private var daten: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("me.data")).schrift(.text, .semibold).foregroundStyle(Palette.ink).accessibilityAddTraits(.isHeader)
            VStack(alignment: .leading, spacing: 4) {
                sheetLine(T("sheet.local.title"), T("me.sheet.local"))
                sheetLine(T("sheet.out.title"), T("me.sheet.out"))
                sheetLine(T("sheet.never.title"), T("me.sheet.never"))
            }
            .padding(.top, 8).padding(.bottom, 12)
            .accessibilityElement(children: .combine)
            Button { zeigtDatenblatt = true } label: { IchPfeilZeile(titel: T("me.datasheet")) }.buttonStyle(.plain).id("datenblatt")
            GaugeRule()
        }
    }

    private func sheetLine(_ title: String, _ text: String) -> some View {
        (Text(title + ": ").font(.custom(Typo.face(.medium), fixedSize: mass.size(.neben))).foregroundStyle(Palette.ink) + Text(text).foregroundStyle(Palette.muted))
            .schrift(.neben)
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

/// Datenblatt: was auf dem iPhone gespeichert wird und was wann hinausgeht.
struct DataSheetView: View {
    var body: some View {
        Unterseite(titel: T("me.datasheet")) {
            teil(T("sheet.local.title"), [T("sheet.local.1"), T("sheet.local.2")])
            teil(T("sheet.out.title"), [T("sheet.out.1"), T("sheet.out.2")])
            teil(T("sheet.never.title"), [T("sheet.never.1"), T("sheet.never.2")])
        } fuss: { EmptyView() }
    }

    private func teil(_ kopf: String, _ saetze: [String]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(kopf).schrift(.text, .semibold).foregroundStyle(Palette.ink).accessibilityAddTraits(.isHeader)
            ForEach(saetze, id: \.self) { Text($0).schrift(.neben).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true) }
        }
        .padding(.top, 24)
    }
}
