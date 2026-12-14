import SwiftUI
import UIKit
import PhotoCore
import StoreKit

/// Ich (Entwurf 5, ruhiges Profil): Bilanz seit dem ersten Monat, Sprache, Monats-Lichtung, Fotozugriff, Daten,
/// Gratis-Zähler. Die Bezahlseite kommt nur, wenn man sie öffnet oder die Gratis-Grenze erreicht ist.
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
                    header
                        .listRowBackground(Color.clear)
                        .listRowInsets(EdgeInsets(top: 0, leading: 4, bottom: 4, trailing: 4))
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
                if !core.purchases.hasAccess {
                    Section {
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text(T("me.free", Fmt.month(.now))).textRole(.body)
                                Spacer()
                                Text(T("me.free.value", FreeAllowance.limit - store.freeLeft, FreeAllowance.limit))
                                    .lFont(.mono(13, .bold))
                            }
                            LengthBar(fraction: Double(FreeAllowance.limit - store.freeLeft) / Double(FreeAllowance.limit),
                                      color: LStyle.ac, height: 5)
                            Text(T("me.free.note")).textRole(.note).foregroundStyle(LStyle.mute)
                        }
                        .padding(.vertical, 4)
                        Button(T("me.full")) { core.isPaywallPresented = true }
                            .foregroundStyle(LStyle.ac)
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .lichtBackground()
            .toolbar(.hidden, for: .navigationBar)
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
                Text(T("limit.title", FreeAllowance.limit - store.freeLeft, FreeAllowance.limit))
                    .lFont(.head(24)).foregroundStyle(LStyle.fg)
                Text(T("limit.body", Fmt.month(.now), FreeAllowance.limit - store.freeLeft, Fmt.dayMonthShort(reset)))
                    .textRole(.body).foregroundStyle(LStyle.fg)
                HStack(spacing: 8) {
                    Button { showPaywall = true } label: {
                        VStack(spacing: 2) {
                            Text(T("limit.yearly", yearlyPrice)).textRole(.bodyStrong)
                            Text(T("limit.yearly.trial")).textRole(.note)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 6)
                    }
                    .buttonStyle(LButtonStyle(kind: .black))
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
