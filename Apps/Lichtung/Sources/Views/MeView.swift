import SwiftUI
import UIKit
import PhotoCore
import StoreKit

/// Ich (Fassung 2, Platz 1 c1 + Astra-Übernahmen): Kopf „Ich“, Karte „Gratis diesen Monat – 114 von 150 frei“,
/// Karte „FotoSaldo Voll“ mit Jahr/Monat-Kacheln, Verlängerungstext und „Abo verwalten“, darunter die ruhigen
/// Einstellungen (Sprache, Monats-Erinnerung, Fotozugriff, Daten) und die Kern-Blöcke (Datenschutz, Bedingungen,
/// Käufe wiederherstellen). Die Bezahlseite öffnet sich nur auf Tippen oder an der Gratis-Grenze.
struct MeView: View {
    @Environment(LibraryStore.self) private var store
    @Environment(CoreServices.self) private var core
    @Environment(\.openURL) private var openURL
    @AppStorage(LichtLanguage.key) private var language = ""
    @AppStorage(LibraryStore.reminderKey) private var reminderOn = false
    @State private var reminderDenied = false

    var body: some View {
        NavigationStack {
            CoreSettingsView(appSectionFirst: true, onDeleteAllData: { store.resetLocalData() }) {
                Section {
                    VStack(alignment: .leading, spacing: 14) {
                        header
                        if !core.purchases.hasAccess {
                            freeCard
                            plusCard
                        }
                    }
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets(top: 0, leading: 0, bottom: 4, trailing: 0))
                }
                Section {
                    Picker(selection: $language) {
                        Text(T("me.language.system")).tag("")
                        ForEach(LichtLanguage.codes, id: \.self) { Text(LichtLanguage.nativeName($0)).tag($0) }
                    } label: {
                        Text(T("me.language")).textRole(.body)
                    }
                    Toggle(isOn: $reminderOn) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(T("me.reminder")).textRole(.body)
                            Text(reminderDenied ? T("me.reminder.denied") : T("me.reminder.when")).textRole(.note).foregroundStyle(LStyle.mute)
                        }
                    }
                    .tint(LStyle.ac)
                    Button {
                        if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                    } label: {
                        LabeledContent {
                            Text(accessText).textRole(.note).foregroundStyle(LStyle.mute)
                        } label: {
                            Text(T("me.access")).textRole(.body).foregroundStyle(LStyle.fg)
                        }
                    }
                    LabeledContent {
                        Text(T("me.data.value")).textRole(.note).foregroundStyle(LStyle.mute)
                    } label: {
                        Text(T("me.data")).textRole(.body)
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .dockPadded()
            .lichtBackground()
            .toolbar(.hidden, for: .navigationBar)
            .task { await core.purchases.loadProducts() }
            .onChange(of: reminderOn) { _, on in
                Task {
                    let ok = await LibraryStore.setMonthlyReminder(on, title: T("reminder.title"), body: T("reminder.body"))
                    reminderDenied = !ok
                    if !ok { reminderOn = false }
                }
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(T("tab.me")).lFont(.head(34)).foregroundStyle(LStyle.fg).accessibilityAddTraits(.isHeader)
            Text(sinceText).textRole(.note).foregroundStyle(LStyle.mute)
        }
        .padding(.vertical, 6)
    }

    /// „Gratis diesen Monat – 114 von 150 frei“ mit feinem Balken.
    private var freeCard: some View {
        let left = store.freeLeft
        return VStack(alignment: .leading, spacing: 10) {
            Text(T("me.free", Fmt.month(.now))).textRole(.note).foregroundStyle(LStyle.mute)
            HStack(alignment: .lastTextBaseline, spacing: 8) {
                Text("\(left)").lFont(.display(48)).foregroundStyle(LStyle.fg)
                Text(T("me.free.value", FreeAllowance.limit)).textRole(.body).foregroundStyle(LStyle.mute)
            }
            .accessibilityElement(children: .combine)
            LengthBar(fraction: Double(left) / Double(FreeAllowance.limit), color: LStyle.ac, height: 6)
            Text(T("me.free.note")).textRole(.note).foregroundStyle(LStyle.mute)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .lCard(padding: 18)
    }

    /// FotoSaldo Voll: Jahr (hervorgehoben) und Monat als Kacheln, ehrlicher Verlängerungstext, Abo verwalten.
    private var plusCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(T("paywall.headline")).lFont(.head(19)).foregroundStyle(LStyle.fg)
                Text(T("me.plus.sub")).textRole(.note).foregroundStyle(LStyle.mute)
            }
            HStack(spacing: 10) {
                tile(T("me.plus.year"), yearlyPrice, T("me.plus.perMonth", yearlyPerMonth), on: true)
                tile(T("me.plus.month"), monthlyPrice, T("limit.monthly.note"), on: false)
            }
            Text(T("me.plus.renew")).textRole(.note).foregroundStyle(LStyle.mute).fixedSize(horizontal: false, vertical: true)
            Button {
                if let url = URL(string: "https://apps.apple.com/account/subscriptions") { openURL(url) }
            } label: {
                Text(T("me.plus.manage")).textRole(.bodyStrong).foregroundStyle(LStyle.ac)
            }
            .buttonStyle(.plain)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .lCard(padding: 18)
    }

    private func tile(_ title: String, _ price: String, _ note: String, on: Bool) -> some View {
        Button { core.isPaywallPresented = true } label: {
            VStack(alignment: .leading, spacing: 2) {
                Text(title).textRole(.note).foregroundStyle(LStyle.mute)
                Text(price).lFont(.mono(18, .bold)).foregroundStyle(LStyle.fg)
                Text(note).textRole(.note).foregroundStyle(LStyle.mute).lineLimit(2)
            }
            .padding(12)
            .frame(maxWidth: .infinity, minHeight: 76, alignment: .topLeading)
            .lEdge(on ? LStyle.ac : LStyle.line, radius: 16, width: on ? 1.5 : 1)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
    }

    private var yearlyPrice: String {
        core.purchases.yearly?.displayPrice ?? LimitSheet.euro(core.config.subscriptions.sampleYearlyPrice)
    }

    private var monthlyPrice: String {
        core.purchases.monthly?.displayPrice ?? LimitSheet.euro(core.config.subscriptions.sampleMonthlyPrice)
    }

    private var yearlyPerMonth: String {
        if let p = core.purchases.yearly { return (p.price / 12).formatted(p.priceFormatStyle) }
        return LimitSheet.euro(core.config.subscriptions.sampleYearlyPrice / 12)
    }

    private var sinceText: String {
        guard let first = store.ledger.firstMonth, let date = Ledger.date(ofMonth: first) else { return T("me.since.none") }
        return T("me.since", Fmt.bytes(store.ledger.totalFreed), Fmt.month(date))
    }

    private var accessText: String {
        switch store.access {
        case .full: return T("me.access.full")
        case .limited: return T("me.access.limited")
        case .denied: return T("me.access.denied")
        case .notAsked: return T("me.access.notAsked")
        }
    }
}

/// Ruhiges Blatt, wenn die Gratis-Grenze erreicht ist (Entwurf Ich 5): Durchsehen bleibt gratis, Löschen wieder
/// am Monatsersten oder mit Lichtung Voll. Preise kommen von Apple; Kauf über die Bezahlseite des Kerns.
struct LimitSheet: View {
    @Environment(LibraryStore.self) private var store
    @Environment(CoreServices.self) private var core
    @Environment(\.dismiss) private var dismiss
    @State private var showPaywall = false

    private var reset: Date { FreeAllowance.nextReset(after: .now) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text(store.freeLeft > 0 ? T("limit.title.partial", store.pending?.items.count ?? 0, store.freeLeft)
                     : T("limit.title", FreeAllowance.limit - store.freeLeft, FreeAllowance.limit))
                    .lFont(.head(24)).foregroundStyle(LStyle.fg)
                Text(T("limit.body", Fmt.month(.now), FreeAllowance.limit - store.freeLeft, Fmt.dayMonthShort(reset)))
                    .textRole(.body).foregroundStyle(LStyle.fg)
                if store.freeLeft > 0, store.pending != nil {
                    Button {
                        dismiss()
                        // Erst das Blatt schließen, dann fragt iOS nach.
                        Task {
                            try? await Task.sleep(nanoseconds: 600_000_000)
                            if await store.deletePendingWithinLimit() { core.notePositiveMoment() }
                        }
                    } label: {
                        Text(T("limit.partial", store.freeLeft)).lineLimit(1).minimumScaleFactor(0.7).frame(maxWidth: .infinity)
                    }
                    .buttonStyle(LButtonStyle())
                    .accessibilityIdentifier("limit.partial")
                }
                HStack(spacing: 8) {
                    Button { showPaywall = true } label: {
                        VStack(spacing: 2) {
                            Text(T("limit.yearly", yearlyPrice)).textRole(.bodyStrong)
                            Text(T("limit.yearly.trial")).textRole(.note)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 6)
                    }
                    .buttonStyle(LButtonStyle(kind: store.freeLeft > 0 && store.pending != nil ? .outline : .filled))
                    Button { showPaywall = true } label: {
                        VStack(spacing: 2) {
                            Text(T("limit.monthly", monthlyPrice)).textRole(.bodyStrong)
                            Text(T("limit.monthly.note")).textRole(.note)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 6)
                    }
                    .buttonStyle(LButtonStyle(kind: .outline))
                }
                Text(T("limit.fine")).textRole(.note).foregroundStyle(LStyle.mute)
                Button { dismiss() } label: {
                    Text(T("limit.later", Fmt.dayMonthShort(reset))).textRole(.bodyStrong).underline()
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.plain)
                .foregroundStyle(LStyle.fg)
                .padding(.top, 4)
            }
            .padding(LStyle.gutter)
        }
        .lichtBackground()
        .fullScreenCover(isPresented: $showPaywall) {
            PaywallView(content: core.paywall) { showPaywall = false }
                .environment(\.theme, core.config.theme)
                .environment(core)
        }
        .task { await core.purchases.loadProducts() }
    }

    private var yearlyPrice: String {
        core.purchases.yearly?.displayPrice ?? Self.euro(core.config.subscriptions.sampleYearlyPrice)
    }

    private var monthlyPrice: String {
        core.purchases.monthly?.displayPrice ?? Self.euro(core.config.subscriptions.sampleMonthlyPrice)
    }

    static func euro(_ value: Double) -> String {
        value.formatted(.currency(code: "EUR").locale(LichtLanguage.locale))
    }
}
