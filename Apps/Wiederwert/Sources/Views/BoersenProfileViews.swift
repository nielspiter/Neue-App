import SwiftUI
import PhotoCore

/// WW-0210 (nur mit `NewFlow.isOn`): Abschnitt „Deine Börsen“ oben im Profil (Entwurf „Liste, eBay zuerst“, Platz 1).
/// Ehrlicher Zustand aus `BoerseProfileRows` („Verbunden“ nur bei echter eBay-Verbindung, sonst „Übergabe von Hand“);
/// Tipp führt zu den festen Angaben dieser Börse (`BoersePrefsView`).
struct BoersenProfileSection: View {
    /// WW-0254: nach „Börsen wählen“ sofort die neue Liste (ohne eigene Angabe zeichnete SwiftUI den Abschnitt nicht neu).
    @AppStorage(BoerseSetup.chosenKey) private var chosenRaw = ""

    var body: some View {
        let _ = chosenRaw
        let state = EbayConnect.state(config: EbayConnect.Config.fromBundle(), token: EbayTokenStore().load(),
                                      exchangeAvailable: EbayProxyExchange().isAvailable, now: .now)
        Section {
            ForEach(BoerseProfileRows.rows(ebay: state)) { row in
                NavigationLink {
                    BoersePrefsView(boerse: row.boerse)
                } label: {
                    ProfileToggleLabel(title: row.name, note: row.stateText)
                }
                .profileRow()
            }
            // WW-0251: Börsen wählen und gemeinsame Angaben hier statt als zweiter Eintrag „Börsen und Angaben“ (nur Titel).
            NavigationLink {
                BoerseSetupView()
            } label: {
                Text(T("profile.boersen.choose")).fixedSize(horizontal: false, vertical: true)
            }
            .profileRow()
        } header: {
            Text(T("profile.boersen.section")).foregroundStyle(Color.quietText)
        } footer: {
            // WW-0211: eigener Zweittext statt Grau des Systems; Lauf 48433041071 meldete auf dieser Seite bei größter Schrift
            // „Contrast failed“ ohne Element. Nachgerechnet (hell, Seitengrund F2F2F7): Systemgrau 3,3:1, eigener Zweittext
            // 5,1:1 (dunkel 8,2:1). Zustand unter dem Namen 5,7:1 auf der Zeile, Abschnittskopf 5,1:1: beide schon ausreichend.
            Text(T("profile.boerse.manual.note")).foregroundStyle(Color.quietText)
                .fixedSize(horizontal: false, vertical: true)  // Lauf 48524352531: als abgeschnitten gemeldet
        }
    }
}

/// WW-0210: feste Angaben je Börse (WW-0195) als einfache Seite. Reihenfolge der Felder vorläufig, bis die Formular-Fotos
/// des Inhabers da sind. Gespeichert wird erst mit „Speichern“; bis dahin gelten die gemeinsamen Angaben.
struct BoersePrefsView: View {
    let boerse: Boerse.ID
    @State private var value: BoerseDefaults
    @State private var custom: Bool
    @State private var saved = false

    init(boerse: Boerse.ID) {
        self.boerse = boerse
        _value = State(initialValue: BoersePreferences.load(for: boerse))
        _custom = State(initialValue: BoersePreferences.isCustom(boerse))
    }

    private var negotiable: Binding<Int> {
        Binding(get: { value.negotiable.map { $0 ? 1 : 2 } ?? 0 },
                set: { value.negotiable = $0 == 0 ? nil : $0 == 1 })
    }

    var body: some View {
        let name = Boerse.find(boerse).name
        Form {
            // WW-0211: Der erklärende Satz als eigene Zeile, nicht als Abschnitts-Kopf: dort wurde er abgeschnitten
            // (Lauf 48433041071, hell und größte Schrift).
            Section {
                Text(T("prefs.title.note", name)).fixedSize(horizontal: false, vertical: true)
            }
            Section {
                Picker(T("profile.shipping"), selection: $value.shippingRaw) {
                    ForEach(ShippingChoice.allCases) { Text($0.title).tag($0.rawValue) }
                }
                .pickerStyle(.navigationLink)
                field(T("prefs.carrier"), prompt: T("prefs.carrier.prompt"), text: $value.carrier)
                field(T("prefs.zip"), prompt: T("prefs.zip.prompt"), text: $value.zip)
                    .keyboardType(.numberPad)
                Picker(T("prefs.negotiable"), selection: negotiable) {
                    Text(T("prefs.negotiable.unset")).tag(0)
                    Text(T("prefs.negotiable.yes")).tag(1)
                    Text(T("prefs.negotiable.no")).tag(2)
                }
                .pickerStyle(.navigationLink)
                field(T("prefs.signature"), prompt: T("prefs.signature.prompt"), text: $value.signature, multiline: true)
            } footer: {
                Text(custom ? T("prefs.custom.note") : T("prefs.shared.note")).foregroundStyle(Color.quietText)
            }
            Section {
                Button(saved ? T("prefs.saved") : T("prefs.save")) {
                    BoersePreferences.save(value, for: boerse)
                    value = BoersePreferences.load(for: boerse)
                    custom = BoersePreferences.isCustom(boerse)  // WW-0224: nichts abweichend = wieder gemeinsam
                    saved = true
                    Announce.say(T("prefs.saved"))
                }
                if custom {
                    Button(T("prefs.revert")) {
                        BoersePreferences.revert(boerse)
                        value = BoersePreferences.load(for: boerse)
                        custom = false
                        saved = false
                        Announce.say(T("prefs.reverted"))  // WW-0244
                    }
                }
            }
        }
        .navigationTitle(name)
        .onChange(of: value) { _, _ in saved = false }
    }

    // WW-0211 (Lauf 48440780300: Element ohne Beschreibung): jedes Feld mit Namen für VoiceOver und sichtbarem Platzhalter.
    private func field(_ label: String, prompt: String, text: Binding<String>, multiline: Bool = false) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label).textRole(.note).foregroundStyle(Color.quietText)
            if multiline {
                TextField(label, text: text, prompt: Text(prompt), axis: .vertical).lineLimit(1...4)
                    .accessibilityLabel(Text(label))
            } else {
                TextField(label, text: text, prompt: Text(prompt))
                    .accessibilityLabel(Text(label))
            }
        }
        .accessibilityElement(children: .contain)
    }
}
