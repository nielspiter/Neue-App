import SwiftUI
import PhotoCore

/// Profil (Entwurf P2, Knopf oben rechts): oben eine Live-Vorschau der Antwortschrift auf einem Lochrand-Zettel,
/// darunter je Einstellung zwei große Wort-Knöpfe mit dem aktuellen Wert in der Überschrift, Sprache und
/// Vertrauensperson als Zeilen mit „Ändern“, kein Konto. Danach die Blöcke des Kerns (Abo, Datenschutz mit
/// Zustimmung zurücknehmen, Hilfe, Rechtliches, alle Daten löschen).
struct ProfileView: View {
    @Environment(CoreServices.self) private var core
    @Environment(NoteStore.self) private var store
    @Environment(Asker.self) private var asker
    @Environment(Reader.self) private var reader
    @AppStorage(AppLanguageChoice.storageKey) private var language = AppLanguageChoice.system.rawValue
    @AppStorage(Prefs.readAloud) private var readAloud = true
    @AppStorage(Prefs.rate) private var rate = ReadingRate.slow.rawValue
    @AppStorage(Prefs.textSize) private var textSize = TextSize.large.rawValue
    @AppStorage(Prefs.trustedName) private var trustedName = ""
    @AppStorage(Prefs.trustedPhone) private var trustedPhone = ""
    @State private var confirmNotes = false
    @State private var editsTrusted = false

    var body: some View {
        VStack(spacing: 0) {
            BackBar(title: T("profile.title"))
            CoreSettingsView(appSectionFirst: true, onDeleteAllData: deleteEverything) {
                Section {
                    row { preview }
                    row { sizeControl }
                    row { rateControl }
                    row { autoReadControl }
                    row { languageRow }
                    row { trustedRow }
                    row { noAccountNote }
                    row { notesControl }
                    row { subscriptionNote }
                }
            }
            .scrollContentBackground(.hidden)
            .background(Look.paper)
        }
        .background(Look.paper.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
        .navigationBarBackButtonHidden(true)
        .confirmationDialog(T("profile.notes.confirm"), isPresented: $confirmNotes, titleVisibility: .visible) {
            Button(T("profile.notes.delete"), role: .destructive) { store.deleteAll() }
            Button(T("common.cancel"), role: .cancel) {}
        }
        .sheet(isPresented: $editsTrusted) {
            TrustedPersonSheet(name: $trustedName, phone: $trustedPhone)
        }
    }

    /// Eine Zeile der Liste ohne Kachel-Hintergrund und ohne Trennstrich (eigene Linien im Rätselheft-Stil).
    private func row<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        content()
            .listRowBackground(Look.paper)
            .listRowSeparator(.hidden)
            .listRowInsets(EdgeInsets(top: 6, leading: Look.gutter, bottom: 6, trailing: Look.gutter))
    }

    // MARK: Vorschau

    /// Live-Vorschau: wächst sofort mit, wenn „Kleiner“ oder „Größer“ getippt wird.
    private var preview: some View {
        PaperNote {
            VStack(alignment: .leading, spacing: 2) {
                Text(T("profile.preview"))
                    .font(Look.small)
                    .foregroundStyle(Look.mute)
                Text(T("profile.preview.sample"))
                    .font(Look.lead)
                    .foregroundStyle(Look.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, 12)
            .padding(.top, 6)
            .padding(.bottom, 10)
        }
        .accessibilityElement(children: .combine)
    }

    // MARK: Schalter

    private var currentSize: TextSize { TextSize(rawValue: textSize) ?? .large }
    private var currentRate: ReadingRate { ReadingRate(rawValue: rate) ?? .slow }

    private var sizeControl: some View {
        VStack(alignment: .leading, spacing: 6) {
            label(T("profile.size"), value: currentSize.title)
            SegmentPair(
                left: T("profile.smaller"),
                right: T("profile.larger"),
                selected: nil,
                leftEnabled: currentSize.smaller != nil,
                rightEnabled: currentSize.larger != nil,
                onLeft: { if let next = currentSize.smaller { textSize = next.rawValue } },
                onRight: { if let next = currentSize.larger { textSize = next.rawValue } }
            )
        }
    }

    private var rateControl: some View {
        VStack(alignment: .leading, spacing: 6) {
            label(T("profile.read"), value: currentRate.title)
            SegmentPair(
                left: T("profile.slower"),
                right: T("profile.faster"),
                selected: nil,
                leftEnabled: currentRate.slower != nil,
                rightEnabled: currentRate.faster != nil,
                onLeft: { changeRate(currentRate.slower) },
                onRight: { changeRate(currentRate.faster) }
            )
        }
    }

    private var autoReadControl: some View {
        VStack(alignment: .leading, spacing: 6) {
            label(T("profile.read.auto"), value: nil)
            SegmentPair(
                left: T("profile.on"),
                right: T("profile.off"),
                selected: readAloud ? 0 : 1,
                onLeft: { readAloud = true },
                onRight: { readAloud = false }
            )
        }
    }

    /// Kleine Überschrift in Großbuchstaben, aktueller Wert fett in Schwarz („SCHRIFT: SEHR GROSS“).
    private func label(_ title: String, value: String?) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 6) {
            Text(value == nil ? title : title + ":")
                .foregroundStyle(Look.mute)
            if let value {
                Text(value)
                    .foregroundStyle(Look.ink)
            }
        }
        .font(Look.capsLabel)
        .textCase(.uppercase)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }

    /// Tempo ändern und sofort eine kurze Probe vorlesen.
    private func changeRate(_ next: ReadingRate?) {
        guard let next else { return }
        rate = next.rawValue
        reader.speak(T("profile.read.sample"), languageCode: AppLanguageChoice.resolvedCode, rate: next)
    }

    // MARK: Zeilen mit „Ändern“

    private var languageRow: some View {
        HStack(alignment: .center, spacing: 10) {
            VStack(alignment: .leading, spacing: 2) {
                Text(T("profile.language.current", (AppLanguageChoice(rawValue: language) ?? .system).nativeName))
                    .font(Look.rowTitle)
                    .foregroundStyle(Look.ink)
                Text(T("profile.language.footer"))
                    .font(Look.small)
                    .foregroundStyle(Look.mute)
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            Menu {
                ForEach(AppLanguageChoice.allCases) { choice in
                    Button(choice.nativeName) {
                        AppLanguageChoice.apply(choice)
                        language = choice.rawValue
                    }
                }
            } label: {
                changeLabel
            }
            .accessibilityLabel(T("profile.language.change"))
        }
        .padding(.vertical, 6)
        .overlay(alignment: .top) { Rectangle().fill(Look.rule).frame(height: Look.border) }
        .overlay(alignment: .bottom) { Rectangle().fill(Look.rule).frame(height: Look.border) }
    }

    private var trustedRow: some View {
        let person = TrustedPerson(name: trustedName, phone: trustedPhone)
        return HStack(alignment: .center, spacing: 10) {
            VStack(alignment: .leading, spacing: 2) {
                Text(T("profile.trusted"))
                    .font(Look.rowTitle)
                    .foregroundStyle(Look.ink)
                Text(person.isSet || !trustedName.isEmpty ? person.displayName : T("profile.trusted.none"))
                    .font(Look.small)
                    .foregroundStyle(Look.mute)
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            Button { editsTrusted = true } label: { changeLabel }
                .buttonStyle(.plain)
                .accessibilityLabel(T("profile.trusted.change"))
        }
        .padding(.vertical, 6)
        .overlay(alignment: .bottom) { Rectangle().fill(Look.rule).frame(height: Look.border) }
    }

    private var changeLabel: some View {
        Text(T("profile.change"))
            .font(Look.bodyStrong)
            .foregroundStyle(Look.ink)
            .lineLimit(1)
            .padding(.horizontal, 12)
            .frame(minHeight: 48)
            .overlay(Rectangle().stroke(Look.rule, lineWidth: Look.border))
            .fixedSize()
    }

    private var noAccountNote: some View {
        SideBarBox(bar: Look.highlight, fill: Look.card, framed: false) {
            Text(T("profile.noAccount"))
                .font(Look.body)
                .foregroundStyle(Look.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// Video-Abgleich, Empfehlung 9: Viele glauben, Löschen der App beende das Abo.
    private var subscriptionNote: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(T("profile.sub.title"))
                .font(Look.bodyStrong)
                .foregroundStyle(Look.ink)
                .fixedSize(horizontal: false, vertical: true)
            Text(T("profile.sub.text"))
                .font(Look.body)
                .foregroundStyle(Look.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
    }

    private var notesControl: some View {
        VStack(alignment: .leading, spacing: 6) {
            label(T("profile.notes"), value: String(store.notes.count))
            Button(T("profile.notes.delete")) { confirmNotes = true }
                .buttonStyle(.wordDestructive)
                .disabled(store.notes.isEmpty)
            Text(T("profile.notes.footer"))
                .font(Look.small)
                .foregroundStyle(Look.mute)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// „Alle Daten löschen“ des Kerns: Zettel, Einstellungen, Vertrauensperson, Entwürfe.
    /// Der Tageszähler der Gratis-Fragen bleibt (sonst wäre Löschen ein Weg zu unbegrenzten Gratis-Fragen).
    private func deleteEverything() {
        reader.stop()
        store.deleteAll()
        Prefs.removeAll()
        asker.forgetSession()
    }
}

/// Vertrauensperson eintragen: Name und Telefonnummer, nur auf diesem iPhone.
struct TrustedPersonSheet: View {
    @Binding var name: String
    @Binding var phone: String
    @Environment(\.dismiss) private var dismiss

    init(name: Binding<String>, phone: Binding<String>) {
        _name = name
        _phone = phone
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Look.gap) {
                Text(T("profile.trusted"))
                    .font(Look.screenTitle)
                    .foregroundStyle(Look.ink)
                    .accessibilityAddTraits(.isHeader)
                field(T("profile.trusted.name"), text: $name)
                    .textContentType(.name)
                field(T("profile.trusted.phone"), text: $phone)
                    .keyboardType(.phonePad)
                    .textContentType(.telephoneNumber)
                Text(T("profile.trusted.footer"))
                    .font(Look.small)
                    .foregroundStyle(Look.mute)
                    .fixedSize(horizontal: false, vertical: true)
                Button(T("common.done")) { dismiss() }
                    .buttonStyle(.word)
            }
            .padding(Look.gutter)
        }
        .background(Look.paper.ignoresSafeArea())
    }

    private func field(_ title: String, text: Binding<String>) -> some View {
        TextField(title, text: text)
            .font(Look.lead)
            .foregroundStyle(Look.ink)
            .padding(12)
            .background(Look.card)
            .overlay(Rectangle().stroke(Look.rule, lineWidth: Look.border))
    }
}
