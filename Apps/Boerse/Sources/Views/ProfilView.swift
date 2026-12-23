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
    @State private var freistellungText = ""
    @State private var depotgebuehrText = ""
    @State private var exportURL: URL?
    @State private var showManage = false
    @State private var confirmDelete = false
    @State private var restoreMessage: String?
    @State private var erklaerung: Herkunft?

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                SeitenKopf(T("tab.me"))
                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        bestand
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
            }
            .grundFlaeche()
            .tint(stil.akzent)
            .toolbar(.hidden, for: .navigationBar)
            .manageSubscriptionsSheet(isPresented: $showManage)
            .sheet(item: $erklaerung) { BelegBlatt(herkunft: $0) }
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
                betragsZeile(T("profile.exemption"), text: $freistellungText) { freistellung = $0 }
            }
            betragsZeile(T("profile.custodyfee"), text: $depotgebuehrText) { depotgebuehr = $0 }
            // Der Steuerhinweis steht einen Tipp entfernt statt als Kleingedrucktes darunter.
            knopf(T("analysis.costs.how")) {
                erklaerung = Herkunft(titel: T("profile.section.depot"), fuss: steuerHinweis + "\n\n" + T("profile.depot.footer"))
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
        teil(T("profile.section.app"), zeigtSperre ? T("profile.lock.footer") : nil) {
            if zeigtSperre { schalter(T("profile.lock"), $sperre) }
            auswahl(T("profile.section.language"), $language, [""] + AppSprache.supported) {
                $0.isEmpty ? T("language.system") : AppSprache.nativeName($0)
            }
            if !Zugang.plus(core) {
                knopf(T("profile.export.locked")) { Kasse.shared.offen = true }
            } else if let exportURL {
                ShareLink(item: exportURL) { pfeilZeile(T("profile.export")) }.buttonStyle(.plain)
            } else {
                Text(T("profile.export.empty")).font(stil.reihe).foregroundStyle(stil.gedaempft).frame(minHeight: 52)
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
                    let ok = await core.purchases.restore()
                    restoreMessage = ok ? T("profile.restore.ok") : T("profile.restore.none")
                }
            }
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
            if let titel { Marke(titel).padding(.bottom, 8) }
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
            HStack(spacing: 12) {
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
                .frame(minHeight: 40)
                .contentShape(Rectangle())
            }
            .accessibilityLabel(titel)
            .accessibilityValue(name(wahl.wrappedValue))
        }
    }

    private func schalter(_ titel: String, _ an: Binding<Bool>) -> some View {
        zeile(titel) { Toggle(titel, isOn: an).labelsHidden() }
    }

    private func betragsZeile(_ titel: String, text: Binding<String>, speichern: @escaping (Double) -> Void) -> some View {
        zeile(titel) {
            HStack(spacing: 4) {
                TextField("0", text: text)
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(schriftgroesse.isAccessibilitySize ? .leading : .trailing)
                    // Große Schrift: Das Feld ist so breit wie die Zahl, damit das Zeichen direkt dahinter steht.
                    .frame(width: schriftgroesse.isAccessibilitySize ? nil : 90)
                    .fixedSize(horizontal: schriftgroesse.isAccessibilitySize, vertical: false)
                    .accessibilityLabel(titel)
                    .onChange(of: text.wrappedValue) { _, neu in
                        if let wert = Self.betrag(neu), wert >= 0 { speichern(wert) }
                    }
                Text(Steuerland.aktuell.waehrung == "CHF" ? "CHF" : "€").foregroundStyle(stil.gedaempft)
            }
            .font(stil.reihe)
            .monospacedDigit()
            .foregroundStyle(stil.tinte)
        }
    }

    /// Eingabe eines Betrags in der Schreibweise der App: „1,000“ heißt im Englischen tausend, nicht eins.
    static func betrag(_ text: String, locale: Locale = AppSprache.locale) -> Double? {
        let trenner = locale.groupingSeparator ?? "."
        let eng = text.filter { !$0.isWhitespace }
        let muster = "^\\d{1,3}(?:" + NSRegularExpression.escapedPattern(for: trenner) + "\\d{3})+(?!\\d)"
        guard eng.range(of: muster, options: .regularExpression) != nil else { return DokumentLeser.zahl(eng) }
        let ohne = eng.replacingOccurrences(of: trenner, with: "")
        return DokumentLeser.zahl(ohne)
    }

    private func exportErstellen() {
        let positionen = positionen.filter { !$0.beispiel }, buchungen = buchungen.filter { !$0.beispiel }
        guard !positionen.isEmpty || !buchungen.isEmpty else {
            exportURL = nil
            return
        }
        var namen: [String: String] = [:]
        for position in positionen { namen[position.isin] = position.name }
        for buchung in buchungen where namen[buchung.isin] == nil { namen[buchung.isin] = buchung.name }
        let text = Rechner.csv(positionen: positionen.map(\.daten), buchungen: buchungen.map(\.daten), namen: namen)
        let url = Eingang.app.export
        do {
            try text.write(to: url, atomically: true, encoding: .utf8)
            exportURL = url
        } catch {
            exportURL = nil
        }
    }

    private func allesLoeschen() {
        // Einzeln, damit offene Listen jede Löschung mitbekommen.
        for b in buchungen { context.delete(b) }
        for p in positionen { context.delete(p) }
        try? context.save()
        exportURL = nil
        Eingang.app.leere()
    }
}
