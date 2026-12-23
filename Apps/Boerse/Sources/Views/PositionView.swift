import SwiftUI
import SwiftData

/// Eine Position (Runde 3, astra-y „Stückgeschichte“): Kopf mit Art und ISIN, „Was ist das?“, „Was habe ich?“ mit der
/// Entstehung des Bestands aus den eigenen Buchungen, „Was habe ich bezahlt?“ ohne Renditeprozente.
/// Angaben zum Nachtragen und die Buchungsliste liegen eine Ebene tiefer.
struct PositionView: View {
    @AppStorage(BetraegeAusblenden.key) private var betraegeAus = false
    @Bindable var position: Position
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Buchung.datum, order: .reverse) private var alleBuchungen: [Buchung]
    @State private var loeschenFragen = false
    @State private var herkunft: Herkunft?

    private var buchungsDaten: [BuchungsDaten] { alleBuchungen.map(\.daten) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: stil.abstandAbschnitt) {
                kopf
                wasIstDas
                wasHabeIch
                wasHabeIchBezahlt
                NavigationLink {
                    PositionAngabenView(position: position, onLeer: { dismiss() })
                } label: {
                    DepotZeile(titel: T("position.more"))
                }
                .buttonStyle(.plain)
                Button { loeschenFragen = true } label: {
                    Text(T("position.delete")).font(stil.text).foregroundStyle(stil.minus)
                        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading).contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            .padding(stil.rand)
        }
        .grundFlaeche()
        .sheet(item: $herkunft) { BelegBlatt(herkunft: $0) }
        .navigationBarTitleDisplayMode(.inline)
        .confirmationDialog(T("position.delete.confirm"), isPresented: $loeschenFragen, titleVisibility: .visible) {
            Button(T("position.delete"), role: .destructive) {
                let weg = position
                dismiss()
                // Erst nach dem Zurückgehen löschen, damit die Ansicht nichts Gelöschtes mehr liest.
                Task { @MainActor in
                    try? await Task.sleep(nanoseconds: 600_000_000)
                    Verbuchung.loesche(weg, in: context)
                }
            }
        }
    }

    // MARK: Teile

    private var kopf: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(position.name)
                .font(stil.titel)
                .foregroundStyle(stil.tinte)
                .fixedSize(horizontal: false, vertical: true)
            Text(T("position.header", position.art.titel, position.isin))
                .font(stil.notiz)
                .foregroundStyle(stil.gedaempft)
        }
        .accessibilityElement(children: .combine)
    }

    private var wasIstDas: some View {
        let ausschuettend = Rechner.ausschuettend(name: position.name, art: position.art, isin: position.isin, buchungen: buchungsDaten)
        return VStack(alignment: .leading, spacing: 8) {
            Marke(T("position.what.title"))
            Text(position.art.erklaerung)
                .font(stil.text)
                .foregroundStyle(stil.tinte)
                .fixedSize(horizontal: false, vertical: true)
            if ausschuettend {
                Text(T("position.distributing"))
                    .font(stil.text)
                    .foregroundStyle(stil.tinte)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        // Ohne Kasten: Der Text steht auf derselben Kante wie alles andere.
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// „Was habe ich?“: Stückzahl groß, darunter die Zeitleiste aus Käufen, Verkäufen und Kapitalmaßnahmen.
    private var wasHabeIch: some View {
        let verlauf = Rechner.bestandsEntstehung(buchungsDaten, isin: position.isin)
        let abweichung = abs(position.stueck - verlauf.bestand) > 0.000_1
        return VStack(alignment: .leading, spacing: 6) {
            Marke(T("position.have.title"))
            Text(T("position.pieces", position.stueck.eingabe))
                .font(stil.gesamtwert)
                .monospacedDigit()
                .foregroundStyle(stil.tinte)
            Text(T("position.history.title"))
                .font(stil.notiz)
                .foregroundStyle(stil.gedaempft)
                .padding(.bottom, 14)
            if let fehlt = Rechner.fehlendeKaeufe(buchungsDaten)[position.isin.uppercased()] {
                Label(T("holding.missing", position.name, fehlt.eingabe), systemImage: "exclamationmark.circle")
                    .font(stil.text)
                    .foregroundStyle(stil.pruefen)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.bottom, 10)
            }
            if verlauf.schritte.isEmpty {
                Text(T("position.history.none"))
                    .font(stil.notiz)
                    .foregroundStyle(stil.gedaempft)
                    .padding(.bottom, 10)
            }
            VStack(alignment: .leading, spacing: 0) {
                ForEach(Array(verlauf.schritte.enumerated()), id: \.offset) { eintrag in
                    ZeitleistenPunkt(letzter: false) {
                        BestandsSchrittZeile(schritt: eintrag.element)
                            .herkunftAntippbar { zeige(eintrag.element) }
                    }
                }
                ZeitleistenPunkt(letzter: true) {
                    FlexZeile {
                        VStack(alignment: .leading, spacing: 3) {
                            Text(T("position.history.now"))
                                .font(stil.text)
                                .foregroundStyle(stil.tinte)
                            Text(T("position.history.now.note"))
                                .font(stil.notiz)
                                .foregroundStyle(stil.gedaempft)
                            if abweichung {
                                Text(T("position.history.gap", verlauf.bestand.eingabe))
                                    .font(stil.notiz)
                                    .foregroundStyle(stil.gedaempft)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                        FlexLuecke()
                        Text(T("position.pieces", position.stueck.eingabe))
                            .font(stil.textStark)
                            .monospacedDigit()
                            .foregroundStyle(stil.tinte)
                    }
                    .accessibilityElement(children: .combine)
                }
            }
        }
    }

    /// „Was habe ich bezahlt?“: Anschaffungswert mit Gebühren, Wert laut Unterlage, Unterschied nachrangig, Ausschüttungen.
    private var wasHabeIchBezahlt: some View {
        let verlauf = Rechner.bestandsEntstehung(buchungsDaten, isin: position.isin)
        let unterschied = position.wert - position.einstand
        let erhalten = Rechner.erhalteneAusschuettungen(buchungsDaten, isin: position.isin)
        return VStack(alignment: .leading, spacing: 0) {
            Marke(T("position.paid.title"))
                .padding(.bottom, 4)
            betragsZeile(T("position.cost"),
                         verlauf.gebuehrenImEinstand > 0 ? T("position.paid.fees", verlauf.gebuehrenImEinstand.geld) : nil,
                         position.einstand.geld)
            betragsZeile(T("position.value.asof", position.kursStand.local(date: .numeric, time: .omitted)), nil, position.wert.geld)
                .herkunftAntippbar { herkunft = kursHerkunft }
            betragsZeile(T("position.diff"), T("position.diff.note"),
                         (unterschied >= 0 ? "+ " : "− ") + abs(unterschied).geld, nachrangig: true)
            if erhalten.anzahl > 0, let von = erhalten.von, let bis = erhalten.bis {
                betragsZeile(T("position.payouts.received"),
                             T("position.payouts.period", von.local(date: .numeric, time: .omitted),
                               bis.local(date: .numeric, time: .omitted)),
                             erhalten.netto.geld)
            }
        }
    }

    /// Buchung zu einem Schritt der Entstehung.
    private func zeige(_ schritt: Rechner.BestandsSchritt) {
        guard let buchung = alleBuchungen.first(where: {
            $0.isin.uppercased() == position.isin.uppercased() && $0.art == schritt.art && $0.datum == schritt.datum
                && (schritt.art == .kapitalmassnahme || abs($0.stueck - abs(schritt.aenderung)) < 0.000_01)
        }) else { return }
        herkunft = .von(buchung, wert: schritt.betrag)
    }

    /// Der Wert ist Stück × Kurs: gezeigt wird, woher der Kurs stammt.
    private var kursHerkunft: Herkunft {
        let tag = position.kursStand.local(date: .numeric, time: .omitted)
        if !position.kursVonHand, let buchung = alleBuchungen.first(where: {
            $0.isin.uppercased() == position.isin.uppercased() && $0.art.bewegtStuecke && $0.datum == position.kursStand
        }) { return .von(buchung, wert: position.letzterKurs) }
        return Herkunft(fuss: T("source.price.hand", position.letzterKurs.geld, tag))
    }

    private func betragsZeile(_ titel: String, _ zusatz: String?, _ wert: String, nachrangig: Bool = false) -> some View {
        VStack(spacing: 0) {
            FlexZeile {
                VStack(alignment: .leading, spacing: 2) {
                    Text(titel)
                        .font(nachrangig ? stil.notiz : stil.text)
                        .foregroundStyle(nachrangig ? stil.gedaempft : stil.tinte)
                        .fixedSize(horizontal: false, vertical: true)
                    if let zusatz {
                        Text(zusatz)
                            .font(stil.notiz)
                            .foregroundStyle(stil.gedaempft)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                FlexLuecke()
                Text(wert)
                    .font(nachrangig ? stil.notiz : stil.textStark)
                    .monospacedDigit()
                    .foregroundStyle(nachrangig ? stil.gedaempft : stil.tinte)
            }
            .padding(.vertical, 12)
            Rectangle().fill(stil.linie).frame(height: stil.linieFein)
        }
        .accessibilityElement(children: .combine)
    }
}

/// Ein Punkt der senkrechten Zeitleiste: feine Linie links mit Querstrich, Inhalt rechts daneben.
struct ZeitleistenPunkt<Inhalt: View>: View {
    let letzter: Bool
    let inhalt: Inhalt

    init(letzter: Bool, @ViewBuilder inhalt: () -> Inhalt) {
        self.letzter = letzter
        self.inhalt = inhalt()
    }

    var body: some View {
        inhalt
            .padding(.leading, 28)
            .padding(.bottom, letzter ? 0 : 22)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(alignment: .topLeading) {
                ZStack(alignment: .topLeading) {
                    Rectangle()
                        .fill(stil.akzent)
                        .frame(width: 1.5, height: letzter ? CGFloat(11) : nil)
                        .frame(maxHeight: .infinity, alignment: .top)
                        .padding(.leading, 6)
                    Rectangle()
                        .fill(stil.akzent)
                        .frame(width: 13, height: 1.5)
                        .padding(.top, 10)
                }
                .accessibilityHidden(true)
            }
    }
}

/// Ein Schritt der Bestandsentstehung: Datum, „Stück × Kurs“, Stückänderung, Betrag und Gebühr.
struct BestandsSchrittZeile: View {
    let schritt: Rechner.BestandsSchritt
    @Environment(\.dynamicTypeSize) private var schriftgroesse

    private var links: String {
        let handel = schritt.kurs > 0 ? abs(schritt.aenderung).eingabe + " × " + schritt.kurs.geld : ""
        switch schritt.art {
        case .kauf:
            return handel.isEmpty ? schritt.art.titel : handel
        case .verkauf:
            return handel.isEmpty ? schritt.art.titel : schritt.art.titel + " · " + handel
        default:
            return schritt.art.titel + " · " + T("field.pieces.after") + " " + schritt.bestand.eingabe
        }
    }

    var body: some View {
        FlexZeile {
            VStack(alignment: .leading, spacing: 3) {
                Text(schritt.datum.local(date: .numeric, time: .omitted))
                    .font(stil.text)
                    .monospacedDigit()
                    .foregroundStyle(stil.tinte)
                Text(links)
                    .font(stil.notiz)
                    .monospacedDigit()
                    .foregroundStyle(stil.gedaempft)
                    .fixedSize(horizontal: false, vertical: true)
            }
            FlexLuecke()
            VStack(alignment: schriftgroesse.isAccessibilitySize ? .leading : .trailing, spacing: 3) {
                Text(T("position.pieces", (schritt.aenderung >= 0 ? "+ " : "− ") + abs(schritt.aenderung).eingabe))
                    .font(stil.textStark)
                    .monospacedDigit()
                    .foregroundStyle(stil.tinte)
                if schritt.betrag > 0 {
                    Text(schritt.betrag.geld)
                        .font(stil.notiz)
                        .monospacedDigit()
                        .foregroundStyle(stil.gedaempft)
                }
                if schritt.gebuehr > 0 {
                    Text(schritt.art == .verkauf ? T("position.history.fee.out", schritt.gebuehr.geld)
                                                 : T("position.history.fee.in", schritt.gebuehr.geld))
                        .font(stil.notiz)
                        .monospacedDigit()
                        .foregroundStyle(stil.gedaempft)
                }
            }
        }
        .accessibilityElement(children: .combine)
    }
}

/// Angaben zum Nachtragen (Kurs, Art, TER, Land, Branche, Anbieter) und alle Buchungen dieser Position (löschbar).
struct PositionAngabenView: View {
    @Bindable var position: Position
    /// Wird gerufen, wenn mit der letzten Buchung auch die Position verschwindet.
    var onLeer: () -> Void = {}
    @Environment(\.modelContext) private var context
    @Query(sort: \Buchung.datum, order: .reverse) private var alleBuchungen: [Buchung]
    @State private var korrektur: Buchung?
    @Environment(\.dynamicTypeSize) private var schriftgroesse
    @State private var kursText = ""
    @State private var nameText = ""
    @State private var terText = ""

    private var buchungen: [Buchung] { alleBuchungen.filter { $0.isin == position.isin } }

    var body: some View {
        List {
            Section {
                VStack(alignment: .leading, spacing: 2) {
                    Text(T("field.name")).font(stil.notiz).foregroundStyle(stil.gedaempft)
                    TextField(T("field.name"), text: $nameText, axis: .vertical)
                        .font(stil.zahl)
                        .autocorrectionDisabled()
                }
                FlexZeile {
                    Text(T("position.price"))
                    FlexLuecke()
                    TextField("0", text: $kursText, prompt: blass("0"))
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(schriftgroesse.isAccessibilitySize ? .leading : .trailing)
                        .font(stil.zahl)
                        .onSubmit(kursUebernehmen)
                }
                Picker(T("position.type"), selection: Binding(get: { position.art }, set: { position.art = $0 })) {
                    ForEach(PapierArt.allCases) { art in
                        Text(art.titel).tag(art)
                    }
                }
                FlexZeile {
                    Text(T("position.ter"))
                    FlexLuecke()
                    TextField("0,20", text: $terText, prompt: blass("0,20"))
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(schriftgroesse.isAccessibilitySize ? .leading : .trailing)
                        .font(stil.zahl)
                }
                FlexZeile {
                    Text(T("position.country"))
                    FlexLuecke()
                    TextField("DE", text: Binding(get: { position.land ?? "" },
                                                  set: { position.land = $0.isEmpty ? nil : String($0.uppercased().prefix(3)) }), prompt: blass("DE"))
                        .multilineTextAlignment(schriftgroesse.isAccessibilitySize ? .leading : .trailing)
                        .textInputAutocapitalization(.characters)
                        .autocorrectionDisabled()
                }
                Picker(T("position.sector"), selection: Binding(get: { position.branche ?? "" },
                                                                set: { position.branche = $0.isEmpty ? nil : $0 })) {
                    Text(T("common.unknown")).tag("")
                    ForEach(Branche.allCases) { branche in
                        Text(branche.titel).tag(branche.rawValue)
                    }
                }
                FlexZeile {
                    Text(T("position.provider"))
                    FlexLuecke()
                    TextField("Vanguard", text: Binding(get: { position.anbieter ?? "" },
                                                        set: { position.anbieter = $0.isEmpty ? nil : $0 }), prompt: blass("Vanguard"))
                        .multilineTextAlignment(schriftgroesse.isAccessibilitySize ? .leading : .trailing)
                        .autocorrectionDisabled()
                }
                Button(T("common.save"), action: speichern)
            } header: {
                Text(T("position.edit"))
            } footer: {
                Text(T("position.edit.footer"))
            }
            Section {
                if buchungen.isEmpty {
                    Text(T("position.bookings.none")).foregroundStyle(stil.gedaempft)
                }
                ForEach(buchungen) { buchung in
                    Button { korrektur = buchung } label: { BuchungsZeile(buchung: buchung).contentShape(Rectangle()) }
                        .buttonStyle(.plain)
                        .accessibilityHint(T("position.booking.edit"))
                }
                .onDelete { indizes in
                    let liste = buchungen
                    entferne(indizes.filter { $0 < liste.count }.map { liste[$0] })
                }
            } header: {
                Text(T("position.bookings"))
            } footer: {
                if !buchungen.isEmpty { Text(T("position.bookings.footer")) }
            }
        }
        .scrollContentBackground(.hidden)
        .grundFlaeche()
        .navigationTitle(T("position.more"))
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: $korrektur) { buchung in
            BuchungKorrektur(buchung: buchung, isin: position.isin, papierArt: position.art, onLeer: onLeer)
        }
        .onAppear {
            kursText = position.letzterKurs.eingabe
            nameText = position.name
            terText = position.laufendeKostenProzent?.eingabe ?? ""
        }
    }

    /// Platzhalter mit genug Kontrast (der von iOS ist zu hell).
    private func blass(_ text: String) -> Text { Text(verbatim: text).foregroundStyle(stil.gedaempft) }

    private func entferne(_ weg: [Buchung]) {
        if Verbuchung.bleibtBestand(position.isin, ohne: weg, in: context) {
            Verbuchung.loesche(weg, in: context)
        } else {
            onLeer()
            Task { @MainActor in
                try? await Task.sleep(nanoseconds: 600_000_000)
                Verbuchung.loesche(weg, in: context)
            }
        }
    }

    private func kursUebernehmen() {
        if let kurs = DokumentLeser.zahl(kursText), kurs > 0, kurs != position.letzterKurs {
            position.letzterKurs = kurs
            position.kursStand = .now
            position.kursVonHand = true
        }
    }

    private func speichern() {
        kursUebernehmen()
        if nameText.trimmingCharacters(in: .whitespaces) != position.name { Verbuchung.benenne(position, nameText, in: context) }
        let ter = DokumentLeser.zahl(terText)
        position.laufendeKostenProzent = (ter ?? 0) > 0 ? ter : nil
        try? context.save()
    }
}

/// Gespeicherte Buchung korrigieren; der Bestand wird danach neu gerechnet.
struct BuchungKorrektur: View {
    let buchung: Buchung
    let isin: String
    let papierArt: PapierArt
    let onLeer: () -> Void
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var entwurf: Entwurf

    init(buchung: Buchung, isin: String, papierArt: PapierArt, onLeer: @escaping () -> Void) {
        self.buchung = buchung
        self.isin = isin
        self.onLeer = onLeer
        self.papierArt = papierArt
        _entwurf = State(initialValue: Entwurf(buchung: buchung, papierArt: papierArt))
    }

    var body: some View {
        NavigationStack {
            EntwurfFormular(entwurf: $entwurf, korrektur: true, onSpeichern: { fertig, _ in
                let bleibt = Verbuchung.bleibtBestand(isin, ohne: [buchung], dafuer: fertig.buchung, in: context)
                dismiss()
                if bleibt {
                    Verbuchung.aendere(buchung, auf: fertig.buchung, name: fertig.name, papierArt: fertig.papierArt, in: context)
                } else {
                    onLeer()
                    Task { @MainActor in
                        try? await Task.sleep(nanoseconds: 900_000_000)
                        Verbuchung.aendere(buchung, auf: fertig.buchung, name: fertig.name, papierArt: fertig.papierArt, in: context)
                    }
                }
            }, onVerwerfen: { dismiss() })
            .grundFlaeche()
            .navigationTitle(T("position.booking.edit"))
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

/// Eine Buchung in Listen: Art, Datum, Betrag.
struct BuchungsZeile: View {
    let buchung: Buchung
    @Environment(\.dynamicTypeSize) private var schriftgroesse

    var body: some View {
        FlexZeile {
            VStack(alignment: .leading, spacing: 2) {
                Text(buchung.art.titel)
                    .font(stil.textStark)
                    .foregroundStyle(stil.tinte)
                Text(buchung.datum.local(date: .abbreviated, time: .omitted)
                     + (buchung.art == .kapitalmassnahme ? " · " + T("field.pieces.after") + " " + buchung.stueck.eingabe
                        : buchung.stueck > 0 ? " · " + T("position.pieces", buchung.stueck.eingabe) : ""))
                    .font(stil.notiz)
                    .foregroundStyle(stil.gedaempft)
            }
            FlexLuecke()
            VStack(alignment: schriftgroesse.isAccessibilitySize ? .leading : .trailing, spacing: 2) {
                Text(buchung.art == .kapitalmassnahme && buchung.betrag == 0 ? "–" : buchung.betrag.geld)
                    .font(stil.zahl)
                    .monospacedDigit()
                    .foregroundStyle(stil.tinte)
                if buchung.gebuehren > 0 || buchung.steuern + buchung.quellensteuer > 0 {
                    Text(T("booking.fees.taxes", buchung.gebuehren.geld, (buchung.steuern + buchung.quellensteuer).geld))
                        .font(stil.notiz)
                        .foregroundStyle(stil.gedaempft)
                }
            }
        }
    }
}
