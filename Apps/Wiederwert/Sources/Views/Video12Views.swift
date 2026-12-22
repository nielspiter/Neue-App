import SwiftUI
import PhotoCore

/// WW-0277 (Video 10.12., E16; nur neue Oberfläche ohne „Neuer Ablauf“): ganz oben im Profil jede Börse mit sichtbarem
/// Zustand und einem Schalter „Hier verkaufe ich“. Zustand ehrlich aus `MarketStates`: „Verbunden“ nur bei eBay mit echter
/// Verbindung (Anmeldung bei eBay selbst über `EbayConnectCard`, erscheint nur, wenn das Verbinden eingerichtet ist),
/// sonst „Übergabe an die App“. Keine Anmeldung mit Passwort bei Börsen, nichts wird automatisch eingestellt.
struct MarketStateSection: View {
    /// Nach jedem Umschalten neu zeichnen (gespeicherte Wahl der Einrichtung).
    @AppStorage(BoerseSetup.chosenKey) private var chosenRaw = ""
    @AppStorage(BoerseSetup.doneKey) private var setupDone = false

    var body: some View {
        let _ = chosenRaw
        let _ = setupDone
        let ebay = EbayConnect.state(config: EbayConnect.Config.fromBundle(), token: EbayTokenStore().load(),
                                     exchangeAvailable: EbayProxyExchange().isAvailable, now: .now)
        let rows = MarketStates.rows(offered: Boerse.offered(for: .current).map(\.id), chosen: BoerseSetup.load().chosen, ebay: ebay)
        let chosenCount = rows.filter(\.chosen).count
        Section {
            ForEach(rows) { row in
                Toggle(isOn: Binding(get: { row.chosen }, set: { on in
                    MarketStates.setChosen(row.boerse, on)
                    // Gespeicherte Werte neu lesen (die Ansicht hängt an `chosenKey`).
                    chosenRaw = UserDefaults.standard.string(forKey: BoerseSetup.chosenKey) ?? ""
                })) {
                    ProfileToggleLabel(title: row.name, note: row.stateText, stamp: row.stamp)
                }
                // Die letzte gewählte Börse bleibt (mindestens eine, wie in der Einrichtung).
                .disabled(row.chosen && chosenCount == 1)
                .accessibilityHint(T("ww277.market.hint"))
                .profileRow()
                if row.boerse == .ebay, row.chosen {
                    EbayConnectCard()
                }
                // Feste Angaben je Börse (Postleitzahl, Versand, VB), wie unter „Deine Börsen“ im neuen Ablauf.
                if row.chosen {
                    NavigationLink {
                        BoersePrefsView(boerse: row.boerse)
                    } label: {
                        // Der Name steht schon in der Zeile darüber; nur VoiceOver hört ihn noch einmal.
                        Text(T("ww277.market.prefs.short")).fixedSize(horizontal: false, vertical: true)
                            .accessibilityLabel(T("ww277.market.prefs", row.name))
                    }
                    .profileRow()
                }
            }
        } header: {
            Text(T("profile.boersen.section")).foregroundStyle(Color.quietText)
        } footer: {
            Text(T("ww277.market.note")).foregroundStyle(Color.quietText)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

/// WW-0277: Zeile „Archiv“ im Profil (nur Test-Fassungen mit neuer Oberfläche, siehe `ProfileScreen`).
struct ArchivePageSection: View {
    var body: some View {
        Section {
            NavigationLink {
                ArchivePageView()
            } label: {
                Text(T("ww277.archive.title"))
            }
            .profileRow()
        }
    }
}

/// WW-0277: Seite „Archiv“. Je Teil ein Schalter (ab Werk aus); einschalten holt das Teil in die Ansicht zurück.
struct ArchivePageView: View {
    var body: some View {
        Form {
            Section {
                Text(T("ww277.archive.lead")).fixedSize(horizontal: false, vertical: true)
            }
            Section {
                ForEach(Video12Archive.Item.allCases) { item in
                    ArchiveRow(item: item)
                }
            }
        }
        .navigationTitle(T("ww277.archive.title"))
    }
}

/// WW-0277: eine Zeile im Archiv: Name, ein Satz dazu, Schalter `wiederwert.archive.<name>` (ab Werk aus).
struct ArchiveRow: View {
    let item: Video12Archive.Item
    @AppStorage private var isOn: Bool

    init(item: Video12Archive.Item) {
        self.item = item
        _isOn = AppStorage(wrappedValue: false, item.key)
    }

    var body: some View {
        Toggle(isOn: $isOn) {
            ProfileToggleLabel(title: T(item.titleKey), note: T(item.noteKey))
        }
    }
}
