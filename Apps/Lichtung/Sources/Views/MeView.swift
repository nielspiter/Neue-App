import SwiftUI
import UIKit
import PhotoCore
import StoreKit

/// Ich: Kopf, Karte „Gratis im Dezember – 112 von 150 frei“ mit einem Verweis auf FotoSaldo Voll, darunter die ruhigen
/// Einstellungen (Sprache, Monatssaldo, Fotozugriff, Behaltenes) und die Kern-Blöcke (Abo, Datenschutz, Hilfe, Rechtliches).
/// Abo verwalten, Wiederherstellen und Verlängerung stehen nur einmal, im Block des Kerns. Preise nur, wenn Apple sie geliefert hat.
struct MeView: View {
    @Environment(LibraryStore.self) private var store
    @Environment(CoreServices.self) private var core
    @Environment(\.openURL) private var openURL
    @AppStorage(LichtLanguage.key) private var language = ""
    @AppStorage(LibraryStore.reminderKey) private var reminderOn = false
    @State private var reminderDenied = false
    @State private var showsDeleteAsk = false

    var body: some View {
        NavigationStack {
            CoreSettingsView(appSectionFirst: true, onDeleteAllData: { store.resetLocalData() }) {
                Section {
                    VStack(alignment: .leading, spacing: 14) {
                        header
                        if !core.purchases.hasAccess { freeCard }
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
                    Toggle(isOn: Binding(get: { reminderOn }, set: setReminder)) {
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
                    if store.keptCount > 0 {
                        Button { store.forgetKept() } label: {
                            LabeledContent {
                                Text(T("me.kept.reset")).textRole(.note).foregroundStyle(LStyle.ac)
                            } label: {
                                Text(T("me.kept", store.keptCount)).textRole(.body).foregroundStyle(LStyle.fg)
                            }
                        }
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .dockPadded()
            .lichtBackground()
            .toolbar(.hidden, for: .navigationBar)
            .task { await core.purchases.loadProducts() }
            // Der Schalter zeigt nur „ein“, wenn die Erinnerung wirklich geplant ist und erscheinen darf.
            .task { if reminderOn, !(await LibraryStore.reminderIsActive()) { reminderOn = false } }
            #if DEBUG
            // Nur Bildschirmfoto: dieselbe Rückfrage mit denselben Kern-Texten, die sonst erst nach einem Tipp erscheint.
            .confirmationDialog(CoreText.current("settings.delete.confirmTitle"), isPresented: $showsDeleteAsk, titleVisibility: .visible) {
                Button(CoreText.current("settings.delete.confirm"), role: .destructive) {}
            } message: {
                Text(CoreText.current("settings.delete.message"))
            }
            .onAppear { showsDeleteAsk = UserDefaults.standard.bool(forKey: "shotDeleteAsk") }
            #endif
        }
    }

    private func setReminder(_ on: Bool) {
        reminderOn = on
        Task {
            let ok = await LibraryStore.setMonthlyReminder(on, title: T("reminder.title"), body: T("reminder.body"))
            reminderDenied = !ok
            if !ok { reminderOn = false }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(T("tab.me")).lFont(.head(28)).foregroundStyle(LStyle.fg).accessibilityAddTraits(.isHeader)
            Text(sinceText).textRole(.note).foregroundStyle(LStyle.mute)
        }
        .padding(.vertical, 6)
    }

    /// „Gratis im Dezember – 112 von 150 frei“ mit feinem Balken, darunter der eine Weg zum Abo.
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
            ThinRule().padding(.top, 4)
            Button { core.isPaywallPresented = true } label: {
                HStack(spacing: 8) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(T("me.plus")).textRole(.bodyStrong).foregroundStyle(LStyle.ac)
                        if let price = Offer(core).line { Text(price).textRole(.note).foregroundStyle(LStyle.mute) }
                    }
                    Spacer(minLength: 8)
                    Image(systemName: "chevron.right").font(.system(size: 13, weight: .semibold)).foregroundStyle(LStyle.edge)
                }
                .frame(minHeight: 36)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .combine)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .lCard(padding: 18)
    }

    private var sinceText: String {
        guard let first = store.ledger.firstMonth, let date = Ledger.date(ofMonth: first) else { return T("me.since.none") }
        return T("me.since", Fmt.size(ByteSum(bytes: store.ledger.totalFreed, isEstimate: store.ledger.totalIsEstimate)), Fmt.month(date))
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

/// Angebot in einem Satz, nur aus dem, was Apple geliefert hat: kein Beispielpreis, „gratis testen“ nur bei Anspruch.
struct Offer {
    let line: String?

    @MainActor init(_ core: CoreServices) {
        guard let yearly = core.purchases.yearly else { line = nil; return }
        let days = core.purchases.trialDays(for: yearly)
        line = days > 0 ? T("offer.trial", days, yearly.displayPrice) : T("offer.year", yearly.displayPrice)
    }
}

/// Ruhiges Blatt, wenn die Gratis-Grenze erreicht ist, so hoch wie sein Inhalt: Durchsehen bleibt gratis, Löschen wieder am
/// Monatsersten, ein Teil sofort oder alles mit FotoSaldo Voll. Kauf über die Bezahlseite des Kerns.
struct LimitSheet: View {
    @Environment(LibraryStore.self) private var store
    @Environment(CoreServices.self) private var core
    @Environment(\.dismiss) private var dismiss
    @State private var showPaywall = false
    @State private var height: CGFloat = 340

    private var reset: Date { FreeAllowance.nextReset(after: .now) }

    var body: some View {
        let canPart = store.freeLeft > 0 && store.pending != nil
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text(canPart ? T("limit.title.partial", store.pending?.items.count ?? 0, store.freeLeft)
                     : T("limit.title", FreeAllowance.limit - store.freeLeft, FreeAllowance.limit))
                    .lFont(.head(24)).foregroundStyle(LStyle.fg)
                    .fixedSize(horizontal: false, vertical: true)
                Text(canPart ? T("limit.body.partial", Fmt.month(.now), store.freeLeft, Fmt.dayMonthShort(reset))
                     : T("limit.body", Fmt.month(.now), FreeAllowance.limit - store.freeLeft, Fmt.dayMonthShort(reset)))
                    .textRole(.body).foregroundStyle(LStyle.sub)
                    .fixedSize(horizontal: false, vertical: true)
                if canPart {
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
                Button { showPaywall = true } label: {
                    VStack(spacing: 2) {
                        Text(T("limit.full")).textRole(.bodyStrong).lineLimit(1).minimumScaleFactor(0.7)
                        if let price = Offer(core).line { Text(price).textRole(.note).lineLimit(1).minimumScaleFactor(0.7) }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 6)
                }
                .buttonStyle(LButtonStyle(kind: canPart ? .outline : .filled))
                Button { dismiss() } label: {
                    Text(T("limit.later", Fmt.dayMonthShort(reset))).textRole(.bodyStrong)
                        .frame(maxWidth: .infinity, minHeight: 44).contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .foregroundStyle(LStyle.ac)
            }
            .padding(.horizontal, LStyle.gutter)
            .padding(.top, 32)
            .padding(.bottom, 12)
            .background {
                GeometryReader { geo in
                    Color.clear
                        .onAppear { height = geo.size.height }
                        .onChange(of: geo.size.height) { _, new in height = new }
                }
            }
        }
        .scrollBounceBehavior(.basedOnSize)
        .lichtBackground()
        .presentationDetents([.height(height)])
        .presentationDragIndicator(.visible)
        .fullScreenCover(isPresented: $showPaywall) {
            PaywallView(content: core.paywall) { showPaywall = false }
                .environment(\.theme, core.config.theme)
                .environment(core)
        }
        .task { await core.purchases.loadProducts() }
    }
}
