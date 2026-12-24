import SwiftUI
import PhotoCore

/// Profil: Gratis-Stand, Einheit, Sprache; darunter die Blöcke des Kerns (Abo, Datenschutz, Hilfe, Rechtliches, Alles löschen).
/// Preise stehen nur auf der Bezahlseite, so wie Apple sie liefert.
struct ProfileView: View {
    @Environment(CoreServices.self) private var core
    @Environment(GarageStore.self) private var store
    @AppStorage(LupeLanguage.key) private var language = ""
    @AppStorage(Units.key) private var units = Units.km.rawValue
    @Environment(\.dynamicTypeSize) private var typeSize
    #if DEBUG
    @State private var showsDeleteAsk = false
    #endif

    var body: some View {
        NavigationStack {
            ScrollViewReader { proxy in
                CoreSettingsView(
                    layout: CoreSettingsLayout(order: [.app, .subscription, .privacy, .help, .legal]),
                    onDeleteAllData: { store.deleteAll() }
                ) {
                    Section {
                        header
                            .listRowBackground(Color.clear)
                            .listRowInsets(EdgeInsets(top: 0, leading: 4, bottom: 0, trailing: 4))
                    }
                    Section {
                        LupeStack(spacing: 12) {
                            Text(T("profile.units")).font(.body).foregroundStyle(Lupe.fg)
                            LupeSpacer()
                            LupeSwitch(items: [.init(id: Units.km.rawValue, title: T("profile.units.km")),
                                               .init(id: Units.miles.rawValue, title: T("profile.units.miles"))], selection: $units)
                                .fixedSize(horizontal: !typeSize.isAccessibilitySize, vertical: false)
                        }
                        Picker(selection: $language) {
                            ForEach(LupeLanguage.codes, id: \.self) { Text(LupeLanguage.name($0)).tag($0) }
                        } label: {
                            Text(T("profile.language")).font(.body).foregroundStyle(Lupe.fg)
                        }
                        .tint(Lupe.mute)
                    } footer: {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(T("profile.data", store.reports.count, store.photoCount))
                            if store.isLocked {
                                Text(T("profile.data.locked")).foregroundStyle(Lupe.warn)
                            } else if let error = store.lastError {
                                Text(T("profile.data.error", error)).foregroundStyle(Lupe.warn)
                            }
                        }
                    }
                }
                .listSectionSpacing(Lupe.groupGap)
                .scrollContentBackground(.hidden)
                .lupeTopBar(Lupe.profileBg)
                .background(Lupe.profileBg.ignoresSafeArea())
                .toolbar(.hidden, for: .navigationBar)
                .task {
                    // Nur Bildschirmfoto: der untere Teil samt KI-Hinweis (der Abo-Block rückt nach oben).
                    guard UserDefaults.standard.bool(forKey: "shotProfileEnd") else { return }
                    try? await Task.sleep(nanoseconds: 500_000_000)
                    proxy.scrollTo(ProfileView.endID, anchor: .top)
                }
            }
            #if DEBUG
            // Nur Bildschirmfoto: dieselbe Rückfrage mit denselben Texten, die sonst erst nach einem Tipp erscheint.
            .confirmationDialog(CoreText.current("settings.delete.confirmTitle"), isPresented: $showsDeleteAsk, titleVisibility: .visible) {
                Button(CoreText.current("settings.delete.confirm"), role: .destructive) {}
            } message: {
                Text(CoreText.current("settings.delete.message"))
            }
            .onAppear { showsDeleteAsk = UserDefaults.standard.bool(forKey: "shotDeleteAsk") }
            #endif
        }
    }

    /// Kennung des Abo-Blocks im Kern.
    private static let endID = "core.settings.subscription"

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(T("tab.profile")).lupeSize(32, .semibold).foregroundStyle(Lupe.fg)
                .accessibilityAddTraits(.isHeader)
            Text(status).lupe(.rowTitle).foregroundStyle(Lupe.ac)
                .fixedSize(horizontal: false, vertical: true)
            Text(T("profile.free.text")).lupe(.body).foregroundStyle(Lupe.mute)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var status: String {
        if core.purchases.hasAccess { return T("profile.free.premium") }
        return T(store.freeInspectionUsed ? "profile.free.used" : "profile.free.open")
    }
}
