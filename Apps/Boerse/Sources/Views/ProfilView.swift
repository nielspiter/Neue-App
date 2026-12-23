import SwiftUI
import SwiftData
import StoreKit
import PhotoCore

/// „Ich“: Land, Freistellungsauftrag, Depotgebühr, Sprache, Abo, Export, Daten löschen, Hinweise.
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
                    VStack(alignment: .leading, spacing: 32) {
                        bestand
                        depotTeil
                        if AppSperre.verfuegbar { sperrTeil }
                        spracheTeil
                        aboTeil
                        exportTeil
                        datenschutzTeil
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(stil.rand)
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

    /// Was die App gespeichert hat: zwei Zahlen, darunter wo.
    private var bestand: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(Anzahl.text(positionen.count, "count.positions") + ", " + Anzahl.text(buchungen.filter { $0.quelle == .dokument }.count, "count.slips"))
                .font(Stil.schrift(.sora, .regular, 20, .body)).foregroundStyle(stil.tinte)
            Text(T("profile.data.where")).font(stil.notiz).foregroundStyle(stil.gedaempft)
        }
        .fixedSize(horizontal: false, vertical: true)
        // Höchstens rund 34 pt, damit die erste Einstellung ohne Rollen zu sehen ist.
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .accessibilityElement(children: .combine)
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

    private var sperrTeil: some View {
        teil(nil, T("profile.lock.footer")) { schalter(T("profile.lock"), $sperre) }
    }

    private var spracheTeil: some View {
        teil(nil, nil) {
            auswahl(T("profile.section.language"), $language, [""] + AppSprache.supported) {
                $0.isEmpty ? T("language.system") : AppSprache.nativeName($0)
            }
        }
    }

    private var aboTeil: some View {
        teil(T("profile.section.sub"), nil) {
            if core.purchases.isPremium {
                zeile(T("profile.sub.active")) { Image(systemName: "checkmark").foregroundStyle(stil.akzent) }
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

    private var exportTeil: some View {
        teil(T("profile.section.export"), T("profile.export.footer")) {
            if !Zugang.plus(core) {
                knopf(T("profile.export.locked")) { Kasse.shared.offen = true }
            } else if let exportURL {
                ShareLink(item: exportURL) { pfeilZeile(T("profile.export")) }.buttonStyle(.plain)
            } else {
                Text(T("profile.export.empty")).font(stil.text).foregroundStyle(stil.gedaempft).frame(minHeight: 52)
            }
        }
    }

    private var datenschutzTeil: some View {
        teil(T("profile.section.privacy"), T("profile.private") + " " + T("disclaimer.line")) {
            knopf(T("profile.privacy")) { openURL(core.config.legal.privacy) }
            knopf(T("profile.terms")) { openURL(core.config.legal.terms) }
            if let support = core.config.legal.support { knopf(T("profile.help")) { openURL(support) } }
            Button { confirmDelete = true } label: {
                Text(T("profile.delete")).font(stil.text).foregroundStyle(stil.minus)
                    .frame(maxWidth: .infinity, minHeight: 52, alignment: .leading)
            }
            .buttonStyle(.plain)
        }
    }

    // MARK: Bausteine

    private func teil<Inhalt: View>(_ titel: String?, _ fuss: String?, @ViewBuilder _ inhalt: () -> Inhalt) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            if let titel { Marke(titel).padding(.bottom, 4) }
            inhalt()
            if let fuss {
                Text(fuss).font(stil.notiz).foregroundStyle(stil.gedaempft).fixedSize(horizontal: false, vertical: true).padding(.top, 10)
            }
        }
    }

    /// Beschriftung links, Wert rechts; passt das nicht nebeneinander, steht der Wert darunter.
    private func zeilenInhalt<Wert: View>(_ titel: String, @ViewBuilder _ wert: () -> Wert) -> some View {
        let anordnung = schriftgroesse.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4))
                                                           : AnyLayout(HStackLayout(spacing: 12))
        return VStack(spacing: 0) {
            anordnung {
                Text(titel).font(stil.text).foregroundStyle(stil.tinte).multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                wert()
            }
            .padding(.vertical, 6)
            .frame(minHeight: 52)
            Rectangle().fill(stil.linie).frame(height: stil.linieFein)
        }
        .contentShape(Rectangle())
    }

    private func zeile<Wert: View>(_ titel: String, @ViewBuilder _ wert: () -> Wert) -> some View { zeilenInhalt(titel, wert) }

    private var pfeil: some View {
        Image(systemName: "chevron.right").font(.system(size: 13, weight: .semibold)).foregroundStyle(stil.gedaempft)
    }

    private func knopf(_ titel: String, aktion: @escaping () -> Void) -> some View {
        Button(action: aktion) { pfeilZeile(titel) }.buttonStyle(.plain)
    }

    /// Der Pfeil bleibt in jeder Schriftgröße rechts neben dem Text.
    private func pfeilZeile(_ titel: String) -> some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                Text(titel).font(stil.text).foregroundStyle(stil.tinte).multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true).frame(maxWidth: .infinity, alignment: .leading)
                pfeil
            }
            .padding(.vertical, 6)
            .frame(minHeight: 52)
            Rectangle().fill(stil.linie).frame(height: stil.linieFein)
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
                    Text(name(wahl.wrappedValue)).font(stil.text).multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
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
                        if let wert = DokumentLeser.zahl(neu), wert >= 0 { speichern(wert) }
                    }
                Text(Steuerland.aktuell.waehrung == "CHF" ? "CHF" : "€").foregroundStyle(stil.gedaempft)
            }
            .font(stil.zahl)
            .foregroundStyle(stil.tinte)
        }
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
