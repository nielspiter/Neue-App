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

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                SeitenKopf(T("tab.me"))
                ScrollView {
                    VStack(alignment: .leading, spacing: 32) {
                        Text(bestand).font(stil.abschnitt).foregroundStyle(stil.tinte).fixedSize(horizontal: false, vertical: true)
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

    /// Was die App gespeichert hat, in einem Satz.
    private var bestand: String {
        T("profile.data.line", String(positionen.count), String(buchungen.filter { $0.quelle == .dokument }.count))
    }

    // MARK: Teile

    private var depotTeil: some View {
        teil(T("profile.section.depot"), T("profile.depot.footer")) {
            zeile(T("profile.country")) {
                Picker(T("profile.country"), selection: $landRaw) {
                    ForEach(Steuerland.allCases) { land in Text(land.titel).tag(land.rawValue) }
                }
                .labelsHidden()
            }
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
        }
    }

    private var sperrTeil: some View {
        teil(nil, T("profile.lock.footer")) { schalter(T("profile.lock"), $sperre) }
    }

    private var spracheTeil: some View {
        teil(nil, nil) {
            zeile(T("profile.section.language")) {
                Picker(T("profile.section.language"), selection: $language) {
                    Text(T("language.system")).tag("")
                    ForEach(AppSprache.supported, id: \.self) { code in Text(AppSprache.nativeName(code)).tag(code) }
                }
                .labelsHidden()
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
                ShareLink(item: exportURL) { zeilenInhalt(T("profile.export")) { pfeil } }.buttonStyle(.plain)
            } else {
                Text(T("profile.export.empty")).font(stil.text).foregroundStyle(stil.gedaempft).frame(minHeight: 52)
            }
        }
    }

    private var datenschutzTeil: some View {
        teil(T("profile.section.privacy"), T("profile.private") + " " + T("disclaimer.first")) {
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
        Button(action: aktion) { zeilenInhalt(titel) { pfeil } }.buttonStyle(.plain)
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
                    .frame(width: schriftgroesse.isAccessibilitySize ? 180 : 90)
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
        try? context.delete(model: Buchung.self)
        try? context.delete(model: Position.self)
        try? context.save()
        exportURL = nil
        Eingang.app.leere()
    }
}
