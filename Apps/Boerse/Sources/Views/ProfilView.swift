import SwiftUI
import SwiftData
import StoreKit
import PhotoCore

/// „Ich“: Depot und Steuern, App (Sperre, Sprache, Export), Abo, Datenschutz und Hinweise.
/// Alles auf einer linken Kante, Trennlinien statt Karten, keine Symbole.
struct ProfilView: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var schriftgroesse
    @Query(sort: \Position.name) private var positionen: [Position]
    @Query(sort: \Buchung.datum) private var buchungen: [Buchung]
    @AppStorage(Steuerland.key) private var landRaw = Steuerland.de.rawValue
    @AppStorage(DepotEinstellung.gemeinsamKey) private var gemeinsam = false
    @AppStorage(DepotEinstellung.freistellungKey) private var freistellung = 1000.0
    @AppStorage(DepotEinstellung.depotgebuehrKey) private var depotgebuehr = 0.0
    @AppStorage(AppSprache.key) private var language = ""
    @AppStorage(AppSperre.key) private var sperre = false
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    @State private var freistellungText = ""
    @State private var depotgebuehrText = ""
    @State private var exportURL: URL?
    /// Es gibt etwas zu teilen, aber die Datei ließ sich nicht schreiben.
    @State private var exportMisslungen = false
    @State private var teiltExport = false
    @State private var showManage = false
    @State private var confirmDelete = false
    @State private var restoreMessage: String?
    @State private var erklaerung: Herkunft?
    private enum Feld: Hashable { case freistellung, depotgebuehr }
    @FocusState private var fokus: Feld?

    var body: some View {
        NavigationStack {
            HauptSeite(T("tab.me")) {
                VStack(alignment: .leading, spacing: 28) {
                    bestand.padding(.top, 4).padding(.bottom, -4)
                    depotTeil
                    appTeil
                    aboTeil
                    datenschutzTeil
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .textGrenze()
                .padding(.horizontal, stil.rand)
                .padding(.bottom, 24)
            }
            .scrollDismissesKeyboard(.interactively)
            .grundFlaeche()
            .tint(stil.akzent)
            .toolbar(.hidden, for: .navigationBar)
            .manageSubscriptionsSheet(isPresented: $showManage)
            .sheet(item: $erklaerung) { BelegBlatt(herkunft: $0) }
            .sheet(isPresented: $teiltExport) { if let exportURL { ShareSheet(items: [exportURL]) } }
            .confirmationDialog(T("profile.delete.confirm"), isPresented: $confirmDelete, titleVisibility: .visible) {
                Button(T("profile.delete"), role: .destructive, action: allesLoeschen)
            }
            .alert(restoreMessage ?? "", isPresented: Binding(get: { restoreMessage != nil }, set: { if !$0 { restoreMessage = nil } })) {
                Button(T("common.done")) { restoreMessage = nil }
            }
        }
        .onAppear {
            freistellungText = freistellung.betragsEingabe
            depotgebuehrText = depotgebuehr.betragsEingabe
            exportErstellen()
        }
        .onChange(of: fokus) { alt, neu in
            // Beim Bearbeiten ohne Tausenderzeichen: Aus „1.000“ wird sonst beim Löschen „1.00“. Danach steht wieder da, was gilt.
            if neu == .freistellung { freistellungText = Eingabe.ungruppiert(freistellungText) }
            if neu == .depotgebuehr { depotgebuehrText = Eingabe.ungruppiert(depotgebuehrText) }
            if alt == .freistellung, DepotEinstellung.betrag(ausFeld: freistellungText) != nil { freistellungText = freistellung.betragsEingabe }
            if alt == .depotgebuehr, DepotEinstellung.betrag(ausFeld: depotgebuehrText) != nil { depotgebuehrText = depotgebuehr.betragsEingabe }
        }
        .onChange(of: buchungen.count) { _, _ in exportErstellen() }
        .onChange(of: positionen.count) { _, _ in exportErstellen() }
    }

    /// Was die App gespeichert hat und wo. Die Belege zählen nach derselben Regel wie auf dem Depot.
    private var bestand: some View {
        Text(Self.bestandsSatz(positionen: positionen, buchungen: buchungen))
            .font(stil.zeile).foregroundStyle(stil.gedaempft)
            .fixedSize(horizontal: false, vertical: true)
            .nebenbei()
    }

    static func bestandsSatz(positionen: [Position], buchungen: [Buchung]) -> String {
        T("profile.data.line", Anzahl.text(positionen.count, "count.positions"),
          Anzahl.text(DepotView.quellen(positionen: positionen, buchungen: buchungen).belege, "count.slips"),
          Anzahl.text(buchungen.filter { $0.art == .ausschuettung }.count, "count.payouts"))
    }

    // MARK: Teile

    private var depotTeil: some View {
        teil(T("profile.section.depot"), nil) {
            auswahl(T("profile.country"), $landRaw, Steuerland.allCases.map(\.rawValue)) { Steuerland(rawValue: $0)?.titel ?? $0 }
            if landRaw == Steuerland.de.rawValue {
                schalter(T("profile.joint"), $gemeinsam)
                    .onChange(of: gemeinsam) { _, an in
                        // Wer den Betrag nie geändert hat, bekommt den passenden Höchstbetrag.
                        freistellung = DepotEinstellung.freistellung(nachUmschalten: an, bisher: freistellung)
                        freistellungText = freistellung.betragsEingabe
                    }
                betragsZeile(T("profile.exemption"), .freistellung, text: $freistellungText, gilt: freistellung) { freistellung = $0 }
            }
            betragsZeile(T("profile.custodyfee"), .depotgebuehr, text: $depotgebuehrText, gilt: depotgebuehr) { depotgebuehr = $0 }
            // Der Steuerhinweis steht einen Tipp entfernt statt als Kleingedrucktes darunter.
            knopf(T("profile.tax.note")) {
                erklaerung = Herkunft(titel: T("profile.tax.note"), fuss: steuerHinweis + "\n\n" + T("profile.depot.footer"))
            }
            .accessibilityIdentifier("taxNote")
        }
    }

    /// Was im gewählten Land gilt (stand früher vor dem ersten Start).
    private var steuerHinweis: String {
        switch Steuerland(rawValue: landRaw) ?? .de {
        case .de: return T("plan.tax.de")
        case .at: return T("plan.tax.at")
        case .ch: return T("plan.tax.ch")
        }
    }

    private var appTeil: some View {
        teil(T("profile.section.app"), nil) {
            if zeigtSperre { schalter(T("profile.lock"), unter: T("profile.lock.sub"), $sperre) }
            auswahl(T("profile.section.language"), $language, [""] + AppSprache.supported) {
                $0.isEmpty ? T("language.system") : AppSprache.nativeName($0)
            }
            if !Zugang.plus(core) {
                knopf(T("profile.export.locked")) { Kasse.shared.offen = true }
            } else if let exportURL {
                ShareLink(item: exportURL) { pfeilZeile(T("profile.export")) }.buttonStyle(.plain)
            } else if exportMisslungen {
                // Beim Tippen ein neuer Versuch; geht es wieder nicht, sagt die App, woran es liegt.
                knopf(T("profile.export")) {
                    exportErstellen()
                    if exportMisslungen { restoreMessage = T("profile.export.failed") } else { teiltExport = exportURL != nil }
                }
            } else {
                Text(T("profile.export.empty")).font(stil.reihe).foregroundStyle(stil.gedaempft).frame(minHeight: 52)
            }
            // Nur in Testversionen: bisherige oder neue Gestaltung des Depots.
            if LookVariant.isTestBuild {
                auswahl(T("look.title"), $lookRaw, LookVariant.allCases.map(\.rawValue)) { LookVariant(rawValue: $0)?.title ?? $0 }
            }
        }
    }

    /// Der Simulator der Bildschirmfotos hat keinen Gerätecode, jedes echte iPhone fast immer.
    private var zeigtSperre: Bool { AppSperre.verfuegbar || Foto.an }

    private var aboTeil: some View {
        teil(T("profile.section.sub"), nil) {
            if Zugang.plus(core) {
                zeile(T("profile.sub.active")) { Image(systemName: "checkmark").foregroundStyle(stil.akzent).accessibilityHidden(true) }
            } else {
                knopf(T("profile.sub.get")) { Kasse.shared.offen = true }
            }
            knopf(T("profile.sub.manage")) { showManage = true }
            knopf(T("profile.restore")) {
                Task {
                    let ausgang = await core.purchases.restorePurchases()
                    restoreMessage = Self.wiederherstellText(ausgang)
                }
            }
        }
    }

    /// Ohne Verbindung ist offen, ob es ein Abo gibt: Dann steht das da und nicht „Kein aktives Abo“. Abbrechen war Absicht.
    static func wiederherstellText(_ ausgang: Purchases.RestoreOutcome) -> String? {
        switch ausgang {
        case .restored: return T("profile.restore.ok")
        case .notFound: return T("profile.restore.none")
        case .unreachable: return CoreText.current("paywall.restore.unreachable")
        case .cancelled: return nil
        }
    }

    private var datenschutzTeil: some View {
        teil(T("profile.section.privacy"), T("profile.private") + " " + T("disclaimer.line")) {
            knopf(T("profile.privacy")) { openURL(core.config.legal.privacy) }
            knopf(T("profile.terms")) { openURL(core.config.legal.terms) }
            if let support = core.config.legal.support { knopf(T("profile.help")) { openURL(support) } }
            Button { confirmDelete = true } label: {
                Text(T("profile.delete")).font(stil.reihe).foregroundStyle(stil.minus)
                    .frame(maxWidth: .infinity, minHeight: 52, alignment: .leading)
            }
            .buttonStyle(.plain)
        }
    }

    // MARK: Bausteine

    private func teil<Inhalt: View>(_ titel: String?, _ fuss: String?, @ViewBuilder _ inhalt: () -> Inhalt) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            if let titel { Marke(titel).padding(.bottom, 10) }
            Linie()
            inhalt()
            if let fuss {
                Text(fuss).font(stil.notiz).foregroundStyle(stil.gedaempft).fixedSize(horizontal: false, vertical: true).nebenbei().padding(.top, 10)
            }
        }
    }

    /// Beschriftung links, Wert rechts; passt das nicht nebeneinander, steht der Wert darunter.
    private func zeilenInhalt<Wert: View>(_ titel: String, @ViewBuilder _ wert: () -> Wert) -> some View {
        let anordnung = schriftgroesse.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4))
                                                           : AnyLayout(HStackLayout(spacing: 12))
        return VStack(spacing: 0) {
            anordnung {
                Text(titel).font(stil.reihe).foregroundStyle(stil.tinte).multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                wert()
            }
            .padding(.vertical, 6)
            .frame(minHeight: 51)
            Linie()
        }
        .contentShape(Rectangle())
    }

    private func zeile<Wert: View>(_ titel: String, @ViewBuilder _ wert: () -> Wert) -> some View { zeilenInhalt(titel, wert) }

    private func knopf(_ titel: String, aktion: @escaping () -> Void) -> some View {
        Button(action: aktion) { pfeilZeile(titel) }.buttonStyle(.plain)
    }

    /// Der Pfeil bleibt in jeder Schriftgröße rechts neben dem Text.
    private func pfeilZeile(_ titel: String) -> some View {
        VStack(spacing: 0) {
            HStack(spacing: 8) {
                Text(titel).font(stil.reihe).foregroundStyle(stil.tinte).multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true).frame(maxWidth: .infinity, alignment: .leading)
                Pfeil()
            }
            .padding(.vertical, 6)
            .frame(minHeight: 51)
            Linie()
        }
        .contentShape(Rectangle())
    }

    /// Auswahl, deren Wert auch bei sehr großer Schrift ganz dasteht.
    private func auswahl(_ titel: String, _ wahl: Binding<String>, _ werte: [String], name: @escaping (String) -> String) -> some View {
        zeile(titel) {
            Menu {
                Picker(titel, selection: wahl) { ForEach(werte, id: \.self) { Text(name($0)).tag($0) } }
            } label: {
                HStack(spacing: schriftgroesse.isAccessibilitySize ? 12 : 6) {
                    Text(name(wahl.wrappedValue)).font(stil.reihe).multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
                    Image(systemName: "chevron.up.chevron.down")
                        .font(.system(size: schriftgroesse.isAccessibilitySize ? 20 : 12, weight: .semibold))
                }
                .foregroundStyle(stil.akzent)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            // Die Tippfläche darf in den Zeilenrand reichen, damit alle Zeilen gleich hoch bleiben.
            .padding(.vertical, -3)
            .accessibilityLabel(titel)
            .accessibilityValue(name(wahl.wrappedValue))
        }
    }

    /// Der Schalter steht in jeder Schriftgröße rechts neben dem Text.
    private func schalter(_ titel: String, unter: String? = nil, _ an: Binding<Bool>) -> some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(titel).font(stil.reihe).foregroundStyle(stil.tinte)
                    if let unter { Text(unter).font(stil.notiz).foregroundStyle(stil.gedaempft).nebenbei() }
                }
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                // Der Schalter von iOS ragt sonst zwei Punkte über die Linie hinaus.
                Toggle(titel, isOn: an).labelsHidden().padding(.trailing, 2).accessibilityHint(unter ?? "")
            }
            .padding(.vertical, 6)
            .frame(minHeight: unter == nil ? 51 : 61)
            Linie()
        }
        .contentShape(Rectangle())
    }

    /// Leer heißt 0. Was sich nicht lesen lässt, steht farbig da, mit dem Betrag, der so lange weiter gilt.
    private func betragsZeile(_ titel: String, _ feld: Feld, text: Binding<String>, gilt: Double, speichern: @escaping (Double) -> Void) -> some View {
        let lesbar = DepotEinstellung.betrag(ausFeld: text.wrappedValue) != nil
        return VStack(alignment: .leading, spacing: 0) {
            zeile(titel) { betragsFeld(titel, feld, text: text, lesbar: lesbar, speichern: speichern) }
            if !lesbar {
                Text(T("input.unreadable", gilt.geldImmer)).font(stil.notiz).foregroundStyle(stil.pruefen)
                    .fixedSize(horizontal: false, vertical: true).nebenbei().padding(.vertical, 6)
            }
        }
    }

    private func betragsFeld(_ titel: String, _ feld: Feld, text: Binding<String>, lesbar: Bool, speichern: @escaping (Double) -> Void) -> some View {
        HStack(spacing: schriftgroesse.isAccessibilitySize ? 8 : 4) {
            TextField("0", text: text)
                .keyboardType(.decimalPad)
                .multilineTextAlignment(schriftgroesse.isAccessibilitySize ? .leading : .trailing)
                // Große Schrift: Das Feld ist so breit wie die Zahl, damit das Zeichen direkt dahinter steht.
                .frame(width: schriftgroesse.isAccessibilitySize ? nil : 90)
                .fixedSize(horizontal: schriftgroesse.isAccessibilitySize, vertical: false)
                .focused($fokus, equals: feld)
                .foregroundStyle(lesbar ? stil.tinte : stil.pruefen)
                .accessibilityLabel(titel)
                .onChange(of: text.wrappedValue) { _, neu in
                    if let wert = DepotEinstellung.betrag(ausFeld: neu) { speichern(wert) }
                }
            Text(Steuerland.aktuell.waehrung == "CHF" ? "CHF" : "€").foregroundStyle(stil.gedaempft)
        }
        .font(stil.reihe)
        .monospacedDigit()
        .foregroundStyle(stil.tinte)
    }

    private func exportErstellen() {
        exportMisslungen = false
        let positionen = positionen.filter { !$0.beispiel }, buchungen = buchungen.filter { !$0.beispiel }
        guard !positionen.isEmpty || !buchungen.isEmpty else {
            exportURL = nil
            return
        }
        var namen: [String: String] = [:]
        for position in positionen { namen[position.isin] = position.name }
        for buchung in buchungen where namen[buchung.isin] == nil { namen[buchung.isin] = buchung.name }
        let text = Rechner.csv(positionen: positionen.map(\.daten), buchungen: buchungen.map(\.daten), namen: namen)
        exportURL = Self.schreibe(text, nach: Eingang.app.export)
        exportMisslungen = exportURL == nil
    }

    /// `nil`: Die Datei ließ sich nicht schreiben.
    static func schreibe(_ csv: String, nach url: URL) -> URL? {
        do {
            try tabellenDatei(csv).write(to: url, options: .atomic)
            return url
        } catch {
            return nil
        }
    }

    /// Mit der Kennung für UTF-8 am Anfang: Ohne sie zeigt Excel „MÃ¼nchener“ statt „Münchener“.
    static func tabellenDatei(_ csv: String) -> Data { Data([0xEF, 0xBB, 0xBF]) + Data(TableRegion.adapted(csv).utf8) }

    private func allesLoeschen() {
        // Einzeln, damit offene Listen jede Löschung mitbekommen.
        for b in buchungen { context.delete(b) }
        for p in positionen { context.delete(p) }
        // Misslingt es, bleibt alles, auch die Einstellungen: Die App sagt es und beginnt nicht halb von vorn.
        guard context.sichere() else { return }
        Zuruecknahme.shared.vergiss()
        exportURL = nil
        Eingang.app.leere()
        // Land, Freistellungsauftrag, Gebühr, Sprache und Sperre gehören auch dazu. Danach beginnt die App wieder bei der Begrüßung;
        // kurz warten, damit sich die Nachfrage erst schließt.
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 500_000_000)
            DepotEinstellung.loesche()
            OnboardingStore.save(OnboardingAnswers())
            UserDefaults.standard.set(0, forKey: "core.stage")
        }
    }
}
