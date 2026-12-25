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
    @Environment(\.openMarket) private var openMarket

    var body: some View {
        let _ = chosenRaw
        let _ = setupDone
        let ebay = EbayConnect.state(config: EbayConnect.Config.fromBundle(), token: EbayTokenStore().load(),
                                     exchangeAvailable: EbayProxyExchange().isAvailable, now: .now)
        let rows = MarketStates.rows(offered: Boerse.offered(for: .current).map(\.id), chosen: BoerseSetup.load().chosen, ebay: ebay)
        let chosenCount = rows.filter(\.chosen).count
        Section {
            // Die erste Überschrift ist eine Zeile: So steht sie so nah unter „Profil“ wie im Entwurf und rollt mit.
            ProfileHeader(title: T("profile.boersen.section"), row: true)
            ForEach(rows) { row in
                marketRow(row, last: row.chosen && chosenCount == 1)
                    .profileRow()
                if row.boerse == .ebay, row.chosen {
                    EbayConnectCard()
                }
            }
            // D6 (23.12.2026): eine gemeinsame Zeile statt „Postleitzahl, Versand, VB“ unter jeder Börse.
            NavigationLink {
                BoerseSetupView(asksZip: true)
            } label: {
                Text(T("profile.market.shared")).fixedSize(horizontal: false, vertical: true)
            }
            .profileRow()
        } footer: {
            ProfileFooter(text: T("ww277.market.note"))
        }
    }

    /// Eine Zeile je Börse: Tipp auf den Namen öffnet ihre Angaben, rechts der Schalter „Hier verkaufe ich“. Der Zustand steht nur
    /// dabei, wenn er etwas Besonderes sagt (Verbindung mit eBay); „Übergabe an die App“ erklärt die Fußzeile für alle.
    private func marketRow(_ row: MarketStateRow, last: Bool) -> some View {
        let special = row.state == .connected || row.state == .connectable
        return HStack(spacing: 12) {
            Button { if row.chosen { openMarket(row.boerse) } } label: {
                HStack(spacing: 8) {
                    VStack(alignment: .leading, spacing: 1) {
                        if special {
                            ProfileToggleLabel(title: row.name, note: row.stateText, stamp: row.stamp)
                        } else {
                            // Der Name ist ein Wort: Er wächst nur so weit, dass er nicht getrennt wird.
                            Text(row.name).multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
                                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                        }
                        // Als Wort statt als Pfeil mitten in der Zeile: Rechts steht nur der Schalter.
                        if row.chosen {
                            Text(T("show.market.prefs")).font(.footnote).foregroundStyle(SurfaceStyle.current.secondaryText.color)
                                .fixedSize(horizontal: false, vertical: true)
                                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                        }
                    }
                    Spacer(minLength: 0)
                }
                .foregroundStyle(SurfaceStyle.current.primaryText.color)
                .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                .contentShape(Rectangle())
            }
            // Eigener Stil: In einer Liste löst sonst ein Tipp irgendwo in der Zeile beide Bedienelemente aus.
            .buttonStyle(.borderless)
            .disabled(!row.chosen)
            .accessibilityLabel(row.chosen ? T("ww277.market.prefs", row.name) : row.name)
            .accessibilityHidden(!row.chosen)
            Toggle(row.name, isOn: Binding(get: { row.chosen }, set: { on in
                MarketStates.setChosen(row.boerse, on)
                // Gespeicherte Werte neu lesen (die Ansicht hängt an `chosenKey`).
                chosenRaw = UserDefaults.standard.string(forKey: BoerseSetup.chosenKey) ?? ""
            }))
            .labelsHidden()
            // Die letzte gewählte Börse bleibt (mindestens eine, wie in der Einrichtung).
            .disabled(last)
            .accessibilityHint(T("ww277.market.hint"))
        }
    }
}

private struct OpenMarketKey: EnvironmentKey {
    static let defaultValue: (Boerse.ID) -> Void = { _ in }
}

extension EnvironmentValues {
    /// Öffnet im Profil die festen Angaben einer Börse.
    var openMarket: (Boerse.ID) -> Void {
        get { self[OpenMarketKey.self] }
        set { self[OpenMarketKey.self] = newValue }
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
