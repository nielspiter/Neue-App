import SwiftUI
import SwiftData
import StoreKit
import PhotoCore

/// „Ich“: Land, Freistellungsauftrag, Depotgebühr, Sprache, Abo, Export, Daten löschen, Hinweise.
/// Eigene Liste statt `CoreSettingsView`, weil dessen Datenschutz-Teil eine Foto-Übertragung an einen KI-Dienst beschreibt,
/// die es in Belego nicht gibt (Texterkennung auf dem Gerät).
struct ProfilView: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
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
            List {
                Section {
                    datenBestand
                } header: {
                    Text(T("profile.data.title"))
                } footer: {
                    Text(T("profile.data.footer"))
                }
                Section {
                    Picker(selection: $landRaw) {
                        ForEach(Steuerland.allCases) { land in
                            Text(land.titel).tag(land.rawValue)
                        }
                    } label: {
                        Label(T("profile.country"), systemImage: "globe.europe.africa")
                    }
                    if landRaw == Steuerland.de.rawValue {
                        Toggle(isOn: $gemeinsam) {
                            Label(T("profile.joint"), systemImage: "person.2")
                        }
                        .onChange(of: gemeinsam) { _, an in
                            // Wer den Betrag nie geändert hat, bekommt den passenden Höchstbetrag.
                            freistellung = DepotEinstellung.freistellung(nachUmschalten: an, bisher: freistellung)
                            freistellungText = freistellung.betragsEingabe
                        }
                        betragsZeile(T("profile.exemption"), symbol: "doc.text", text: $freistellungText) { wert in
                            freistellung = wert
                        }
                    }
                    betragsZeile(T("profile.custodyfee"), symbol: "building.columns", text: $depotgebuehrText) { wert in
                        depotgebuehr = wert
                    }
                } header: {
                    Text(T("profile.section.depot"))
                } footer: {
                    Text(T("profile.depot.footer"))
                }
                if AppSperre.verfuegbar {
                    Section {
                        Toggle(isOn: $sperre) {
                            Label(T("profile.lock"), systemImage: "lock")
                        }
                    } footer: {
                        Text(T("profile.lock.footer"))
                    }
                }
                Section {
                    Picker(selection: $language) {
                        Text(T("language.system")).tag("")
                        ForEach(AppSprache.supported, id: \.self) { code in
                            Text(AppSprache.nativeName(code)).tag(code)
                        }
                    } label: {
                        Label(T("profile.section.language"), systemImage: "character.bubble")
                    }
                } header: {
                    Text(T("profile.section.language"))
                }
                Section {
                    if core.purchases.isPremium {
                        Label(T("profile.sub.active"), systemImage: "checkmark.seal").foregroundStyle(stil.plus)
                    } else {
                        Button { core.isPaywallPresented = true } label: {
                            Label(T("profile.sub.get"), systemImage: "doc.text.magnifyingglass")
                        }
                    }
                    Button { showManage = true } label: {
                        Label(T("profile.sub.manage"), systemImage: "creditcard")
                    }
                    Button {
                        Task {
                            let ok = await core.purchases.restore()
                            restoreMessage = ok ? T("profile.restore.ok") : T("profile.restore.none")
                        }
                    } label: {
                        Label(T("profile.restore"), systemImage: "arrow.clockwise")
                    }
                } header: {
                    Text(T("profile.section.sub"))
                } footer: {
                    Text(T("profile.sub.footer"))
                }
                Section {
                    if Zugang.plus(core) {
                        if let exportURL {
                            ShareLink(item: exportURL) {
                                Label(T("profile.export"), systemImage: "square.and.arrow.up")
                            }
                        } else {
                            Text(T("profile.export.empty")).foregroundStyle(stil.gedaempft)
                        }
                    } else {
                        Button { core.isPaywallPresented = true } label: {
                            Label(T("profile.export.locked"), systemImage: "lock")
                        }
                    }
                } header: {
                    Text(T("profile.section.export"))
                } footer: {
                    Text(T("profile.export.footer"))
                }
                Section {
                    Label(T("profile.private"), systemImage: "lock.shield")
                        .foregroundStyle(stil.gedaempft)
                    Button { openURL(core.config.legal.privacy) } label: {
                        Label(T("profile.privacy"), systemImage: "hand.raised")
                    }
                    Button { openURL(core.config.legal.terms) } label: {
                        Label(T("profile.terms"), systemImage: "doc.plaintext")
                    }
                    if let support = core.config.legal.support {
                        Button { openURL(support) } label: {
                            Label(T("profile.help"), systemImage: "questionmark.circle")
                        }
                    }
                    Button(role: .destructive) { confirmDelete = true } label: {
                        Label(T("profile.delete"), systemImage: "trash")
                    }
                } header: {
                    Text(T("profile.section.privacy"))
                } footer: {
                    Text(T("disclaimer.first"))
                }
            }
            .scrollContentBackground(.hidden)
            .contentMargins(.horizontal, stil.rand, for: .scrollContent)
            }
            .grundFlaeche()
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

    private func betragsZeile(_ titel: String, symbol: String, text: Binding<String>, speichern: @escaping (Double) -> Void) -> some View {
        HStack {
            Label(titel, systemImage: symbol)
            Spacer()
            TextField("0", text: text)
                .keyboardType(.decimalPad)
                .multilineTextAlignment(.trailing)
                .font(stil.zahl)
                .frame(maxWidth: 120)
                .onChange(of: text.wrappedValue) { _, neu in
                    if let wert = DokumentLeser.zahl(neu), wert >= 0 { speichern(wert) }
                }
            Text(Steuerland.aktuell.waehrung == "CHF" ? "CHF" : "€").font(stil.zahl).foregroundStyle(stil.gedaempft)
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
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("Belego.csv")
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
    }
}

extension ProfilView {
    /// „Was die App von Ihnen weiß“ (Platz 1 Bildschirm 7, v4): drei Zahlen statt Profilbild.
    var datenBestand: some View {
        let belege = buchungen.filter { $0.quelle == .dokument }.count
        return HStack(spacing: 0) {
            zaehler(positionen.count, T("profile.data.positions"))
            Rectangle().fill(stil.linie).frame(width: stil.linieFein, height: 40)
            zaehler(belege, T("profile.data.documents"))
            Rectangle().fill(stil.linie).frame(width: stil.linieFein, height: 40)
            zaehler(buchungen.count, T("profile.data.bookings"))
        }
        .padding(.vertical, 6)
        .accessibilityElement(children: .combine)
    }

    private func zaehler(_ zahl: Int, _ titel: String) -> some View {
        VStack(spacing: 4) {
            Text(String(zahl))
                .font(stil.zaehlwerk)
                .monospacedDigit()
                .foregroundStyle(stil.tinte)
            Text(titel)
                .font(stil.notiz)
                .foregroundStyle(stil.gedaempft)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity)
    }
}
