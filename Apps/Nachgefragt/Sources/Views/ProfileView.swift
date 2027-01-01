import SwiftUI
import PhotoCore

/// Profil: oben die Schriftgröße an einer Schnur, die dicker wird, darunter eine Zeile je Einstellung mit dem jetzigen Wert.
/// Danach die Blöcke des Kerns (Abo, Datenschutz mit Zustimmung zurücknehmen, Hilfe, Rechtliches, alle Daten löschen).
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
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    @State private var confirmNotes = false
    @State private var editsTrusted = false

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                BackButton()
                Spacer(minLength: 0)
            }
            CoreSettingsView(appSectionFirst: true, onDeleteAllData: deleteEverything) {
                Section {
                    row { title }
                    row { sizePart }
                    row(vertical: 0) { rateRow }
                    row(vertical: 0) { autoReadRow }
                    row(vertical: 0) { trustedRow }
                    row(vertical: 0) { languageRow }
                    row(vertical: 0) { premiumRow }
                    row { accountNote }
                    row { notesPart }
                    Group {
                        row { subscriptionNote }
                        if LookVariant.isTestBuild { row(vertical: 0) { lookRow } }
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(Look.paper)
        }
        .background(Look.paper.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
        .navigationBarBackButtonHidden(true)
        .onDisappear { reader.stop() }
        .confirmationDialog(T("profile.notes.confirm"), isPresented: $confirmNotes, titleVisibility: .visible) {
            Button(T("profile.notes.delete"), role: .destructive) {
                asker.forgetAnswers()
                store.deleteAll()
                AnswerCopies.clear()
            }
            Button(T("common.cancel"), role: .cancel) {}
        }
        .sheet(isPresented: $editsTrusted) {
            TrustedPersonSheet(name: $trustedName, phone: $trustedPhone).keepsTextSize()
        }
    }

    /// Eine Zeile der Liste ohne Kachel und ohne Trennstrich des Systems (eigene Linien). Die Liste bringt schon einen Seitenrand mit.
    private func row<Content: View>(vertical: CGFloat = 6, @ViewBuilder _ content: () -> Content) -> some View {
        content()
            .listRowBackground(Look.paper)
            .listRowSeparator(.hidden)
            .listRowInsets(EdgeInsets(top: vertical, leading: 2, bottom: vertical, trailing: 2))
    }

    private var title: some View {
        Text(T("profile.title"))
            .font(Look.screenTitle)
            .tracking(-0.8)
            .foregroundStyle(Look.ink)
            .accessibilityAddTraits(.isHeader)
    }

    // MARK: Schriftgröße

    private var currentSize: TextSize { TextSize(rawValue: textSize) ?? .large }
    private var currentRate: ReadingRate { ReadingRate(rawValue: rate) ?? .slow }
    private var sizeIndex: Int { TextSize.ladder.firstIndex(of: currentSize) ?? 1 }

    /// Der Satz zeigt die Größe selbst und wächst sofort mit.
    private var sizePart: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(T("profile.size.sample"))
                .font(.system(.title))
                .tracking(-0.5)
                .foregroundStyle(Look.ink)
                .fixedSize(horizontal: false, vertical: true)
            SizeCord(index: sizeIndex, count: TextSize.ladder.count).padding(.horizontal, -20)
            HStack(spacing: 0) {
                ForEach(Array(TextSize.ladder.enumerated()), id: \.element) { index, size in
                    Button { choose(size) } label: {
                        Text(verbatim: "Aa")
                            .font(.system(size: 22 + 4 * CGFloat(index), weight: .semibold))
                            .foregroundStyle(size == currentSize ? Look.accentText : Look.mute)
                            .frame(maxWidth: .infinity, minHeight: 48)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(T("profile.size.label", size.title))
                    .accessibilityAddTraits(size == currentSize ? .isSelected : [])
                }
            }
            .padding(.horizontal, -20)
            ButtonPair {
                Button(T("profile.smaller")) { if let next = currentSize.smaller { choose(next) } }
                    .buttonStyle(.wordOutlined)
                    .disabled(currentSize.smaller == nil)
            } second: {
                Button(T("profile.larger")) { if let next = currentSize.larger { choose(next) } }
                    .buttonStyle(.wordOutlined)
                    .disabled(currentSize.larger == nil)
            }
        }
    }

    private func choose(_ size: TextSize) {
        Haptics.tick()
        textSize = size.rawValue
    }

    // MARK: Einstellungen

    private var rateRow: some View {
        Menu {
            ForEach(ReadingRate.allCases) { choice in
                Button(choice.title) { changeRate(choice) }
            }
        } label: {
            settingLabel(T("profile.rate"), value: currentRate.title)
        }
        .buttonStyle(.plain)
    }

    private var autoReadRow: some View {
        Toggle(isOn: $readAloud) {
            Text(T("profile.read.auto"))
                .font(Look.body)
                .foregroundStyle(Look.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
        .tint(Look.accent)
        .padding(.vertical, 8)
        .frame(minHeight: 60)
        .overlay(alignment: .bottom) { line }
    }

    private var trustedRow: some View {
        Button { editsTrusted = true } label: { settingLabel(T("profile.trusted"), value: trustedValue) }
            .buttonStyle(.plain)
            .accessibilityHint(T("profile.trusted.change"))
    }

    private var languageRow: some View {
        Menu {
            ForEach(AppLanguageChoice.allCases) { choice in
                Button(choice.nativeName) {
                    AppLanguageChoice.apply(choice)
                    language = choice.rawValue
                }
            }
        } label: {
            settingLabel(T("profile.language"), value: (AppLanguageChoice(rawValue: language) ?? .system).nativeName)
        }
        .buttonStyle(.plain)
        .accessibilityHint(T("profile.language.footer"))
    }

    /// Nur in Testversionen: bisherige oder neue Gestaltung des Ergebnisses „Vorsicht“.
    private var lookRow: some View {
        let chosen: LookVariant = LookVariant(rawValue: lookRaw) ?? .classic
        return Menu {
            ForEach(LookVariant.allCases) { choice in
                Button(choice.title) { lookRaw = choice.rawValue }
            }
        } label: {
            settingLabel(T("look.title"), value: chosen.title, showsLine: false)
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("profile.lookVariant")
    }

    @ViewBuilder
    private var premiumRow: some View {
        if core.purchases.hasAccess {
            settingLabel("Premium", value: T("profile.premium.active"), showsArrow: false, showsLine: false)
        } else {
            Button { core.isPaywallPresented = true } label: {
                settingLabel("Premium", value: T("profile.premium.none"), showsLine: false)
            }
            .buttonStyle(.plain)
        }
    }

    private var trustedValue: String {
        let name = trustedName.trimmingCharacters(in: .whitespaces)
        if !name.isEmpty { return name }
        return TrustedPerson(name: trustedName, phone: trustedPhone).isSet ? trustedPhone : T("profile.trusted.none")
    }

    private var line: some View { Rectangle().fill(Look.rule).frame(height: Look.hairline) }

    /// Links das Wort, rechts der jetzige Wert mit Pfeil. Bei sehr großer Schrift oder langen Wörtern steht der Wert darunter.
    private func settingLabel(_ title: String, value: String, showsArrow: Bool = true, showsLine: Bool = true) -> some View {
        HStack(spacing: 10) {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 12) {
                    Text(title).foregroundStyle(Look.ink)
                    Spacer(minLength: 0)
                    Text(value).foregroundStyle(Look.mute)
                }
                .lineLimit(1)
                VStack(alignment: .leading, spacing: 0) {
                    Text(title).foregroundStyle(Look.ink)
                    Text(value).foregroundStyle(Look.mute)
                }
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .font(Look.body)
            if showsArrow {
                Image(systemName: "chevron.right").font(Look.pill).foregroundStyle(Look.mute).accessibilityHidden(true)
            }
        }
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity, minHeight: 60)
        .overlay(alignment: .bottom) { if showsLine { line } }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    /// Tempo ändern und sofort eine kurze Probe vorlesen.
    private func changeRate(_ next: ReadingRate) {
        rate = next.rawValue
        reader.read([SpokenPart(id: "sample", text: T("profile.read.sample"))], languageCode: AppLanguageChoice.resolvedCode, rate: next)
    }

    private var accountNote: some View {
        Text(T("profile.noAccount"))
            .smallText()
            .foregroundStyle(Look.mute)
            .fixedSize(horizontal: false, vertical: true)
    }

    /// Video-Abgleich, Empfehlung 9: Viele glauben, Löschen der App beende das Abo.
    private var subscriptionNote: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(T("profile.sub.title"))
                .font(Look.bodyStrong)
                .foregroundStyle(Look.ink)
            Text(T("profile.sub.text"))
                .smallText()
                .foregroundStyle(Look.mute)
        }
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .combine)
    }

    private var notesPart: some View {
        VStack(alignment: .leading, spacing: 8) {
            Button(T("profile.notes.delete")) { confirmNotes = true }
                .buttonStyle(.wordOutlined)
                .disabled(store.notes.isEmpty)
            if store.deleteFailed { NoticeLine(text: T("notes.deleteFailed")) }
            Text(T("profile.notes.footer"))
                .smallText()
                .foregroundStyle(Look.mute)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.top, 10)
    }

    /// „Alle Daten löschen“ des Kerns: Antworten und ihre Kopien, Einstellungen, Sprache, Vertrauensperson, Entwürfe.
    /// Der Tageszähler der Gratis-Fragen bleibt (sonst wäre Löschen ein Weg zu unbegrenzten Gratis-Fragen).
    private func deleteEverything() {
        reader.stop()
        store.deleteAll()
        AnswerCopies.clear()
        Prefs.removeAll()
        AppLanguageChoice.reset()
        core.paywall = AppRecipe.makePaywall()
        asker.forgetSession()
    }
}

/// „Meine Daten“ von der Startseite: in einfachen Worten, was gesendet wird und was bleibt, dazu alle Antworten löschen.
struct MyDataSheet: View {
    @Environment(CoreServices.self) private var core
    @Environment(NoteStore.self) private var store
    @Environment(Asker.self) private var asker
    @Environment(\.dismiss) private var dismiss
    @State private var confirmsDelete = false

    var body: some View {
        let service = core.config.aiService
        ScrollView {
            VStack(alignment: .leading, spacing: Look.gap) {
                Text(T("mydata.button"))
                    .font(Look.screenTitle)
                    .foregroundStyle(Look.ink)
                    .accessibilityAddTraits(.isHeader)
                point(T("consent.what.title"), T("consent.what.text"))
                point(T("consent.who.title", service.name), T("consent.who.text", service.name))
                point(T("consent.stays.title"), T("consent.stays.text"))
                Button(T("profile.notes.delete")) { confirmsDelete = true }
                    .buttonStyle(.wordOutlined)
                    .disabled(store.notes.isEmpty)
                if store.deleteFailed { NoticeLine(text: T("notes.deleteFailed")) }
                Button(T("common.done")) { dismiss() }
                    .buttonStyle(.word)
            }
            .padding(Look.gutter)
        }
        .background(Look.paper.ignoresSafeArea())
        .confirmationDialog(T("profile.notes.confirm"), isPresented: $confirmsDelete, titleVisibility: .visible) {
            Button(T("profile.notes.delete"), role: .destructive) {
                asker.forgetAnswers()
                store.deleteAll()
                AnswerCopies.clear()
            }
            Button(T("common.cancel"), role: .cancel) {}
        }
    }

    private func point(_ title: String, _ text: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(Look.sectionTitle)
                .foregroundStyle(Look.ink)
            Text(text)
                .font(Look.lead)
                .foregroundStyle(Look.ink)
        }
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .combine)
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
                    .smallText()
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
            .padding(16)
            .background(Look.card, in: RoundedRectangle(cornerRadius: Look.radius, style: .continuous))
    }
}
