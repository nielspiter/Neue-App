import SwiftUI
import SwiftData

/// Eine Position: Wert, Rechnung und Anteil, dann die Belege, aus denen der Bestand entstand, und was bezahlt wurde.
/// Was für ein Wertpapier das ist und die Angaben zum Nachtragen folgen am Ende.
struct PositionView: View {
    @AppStorage(BetraegeAusblenden.key) private var betraegeAus = false
    @Bindable var position: Position
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var schriftgroesse
    @Query(sort: \Buchung.datum, order: .reverse) private var alleBuchungen: [Buchung]
    @Query private var positionen: [Position]
    @State private var loeschenFragen = false
    @State private var herkunft: Herkunft?
    @State private var ganzErklaert = false
    @State private var alleBelege = false

    private var buchungsDaten: [BuchungsDaten] { alleBuchungen.map(\.daten) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                kopf
                entstehung.padding(.top, 24)
                wasHabeIchBezahlt.padding(.top, 24)
                wasIstDas.padding(.top, stil.abstandAbschnitt)
                VStack(alignment: .leading, spacing: 0) {
                    NavigationLink {
                        PositionAngabenView(position: position, onLeer: { dismiss() })
                    } label: {
                        DepotZeile(titel: T("position.more"))
                    }
                    .buttonStyle(.plain)
                    Linie()
                    Button { loeschenFragen = true } label: {
                        Text(T("position.delete")).font(stil.reihe).foregroundStyle(stil.minus)
                            .frame(maxWidth: .infinity, minHeight: 52, alignment: .leading).contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
                .padding(.top, stil.abstandAbschnitt)
            }
            .textGrenze()
            .padding(.horizontal, stil.rand)
            .padding(.bottom, 24)
        }
        .grundFlaeche()
        .unterseite()
        .sheet(item: $herkunft) { BelegBlatt(herkunft: $0) }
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
        let kurz = Kurzname.teile(position.name).name
        let gesamt = Rechner.depotwert(positionen.map(\.daten))
        return VStack(alignment: .leading, spacing: 0) {
            Text(kurz)
                .font(stil.kopf)
                .foregroundStyle(stil.tinte)
                .fixedSize(horizontal: false, vertical: true)
                .nebenbei()
                .accessibilityAddTraits(.isHeader)
            // Bei größter Schrift bleibt oben Platz für den Bestand; die Kennung steht dann unter „Angaben und Buchungen“.
            if !schriftgroesse.isAccessibilitySize {
                Text((Kurzname.zusatz(position.name) ?? position.art.titel) + "\u{00A0}· " + position.isin)
                    .font(stil.zeile)
                    .foregroundStyle(stil.gedaempft)
                    .fixedSize(horizontal: false, vertical: true)
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(position.wert.geld)
                    .font(stil.depotwert)
                    .monospacedDigit()
                    .foregroundStyle(stil.tinte)
                    .lineLimit(1)
                    .minimumScaleFactor(0.4)
                    .markerStreifen(da: herkunft == nil)
                FlexZeile(abstand: 6) {
                    Text(T("position.pieces", position.stueck.eingabe) + " × " + position.letzterKurs.geld)
                    FlexLuecke()
                    Text(T("depot.asof", position.kursStand.local(date: .numeric, time: .omitted)))
                }
                .font(stil.zeile)
                .monospacedDigit()
                .foregroundStyle(stil.gedaempft)
                .nebenbei()
            }
            .accessibilityElement(children: .combine)
            .herkunftAntippbar(hinweis: T("depot.sum.hint")) { herkunft = kursHerkunft }
            .padding(.top, 16)
            if gesamt > 0 {
                Text(T("position.share", (position.wert * 100 / gesamt).prozent))
                    .font(stil.zeile)
                    .monospacedDigit()
                    .foregroundStyle(stil.gedaempft)
                    .nebenbei()
            }
        }
    }

    /// Kurz und zuletzt: zwei Zeilen, der Rest mit einem Tipp.
    private var wasIstDas: some View {
        let ausschuettend = Rechner.ausschuettend(name: position.name, art: position.art, isin: position.isin, buchungen: buchungsDaten)
        let text = position.art.erklaerung + (ausschuettend ? " " + T("position.distributing") : "")
        return VStack(alignment: .leading, spacing: 4) {
            Marke(T("position.what.title"))
            Text(text)
                .font(stil.text)
                .foregroundStyle(stil.tinte)
                .lineLimit(ganzErklaert ? nil : 2)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityLabel(text)
            Button(T(ganzErklaert ? "common.less" : "common.more")) { ganzErklaert.toggle() }
                .font(stil.textStark)
                .foregroundStyle(stil.akzent)
                .frame(minHeight: 44)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Käufe, Verkäufe und Kapitalmaßnahmen als Belegliste, neueste oben. Kurs und Gebühr stehen im Beleg dahinter.
    private var entstehung: some View {
        let verlauf = Rechner.bestandsEntstehung(buchungsDaten, isin: position.isin)
        let schritte = Array(verlauf.schritte.reversed())
        let sichtbar = alleBelege ? schritte : Self.zuerst(schritte)
        return VStack(alignment: .leading, spacing: 0) {
            Marke(T("position.history.title")).padding(.bottom, 12)
            if let fehlt = Rechner.fehlendeKaeufe(buchungsDaten)[position.isin.uppercased()] {
                Label(T("holding.missing", position.name, fehlt.eingabe), systemImage: "exclamationmark.circle")
                    .font(stil.text)
                    .foregroundStyle(stil.pruefen)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.bottom, 10)
            }
            if schritte.isEmpty {
                Text(T("position.history.none")).font(stil.notiz).foregroundStyle(stil.gedaempft)
            }
            ForEach(Array(sichtbar.enumerated()), id: \.offset) { eintrag in
                schrittZeile(eintrag.element)
            }
            if sichtbar.count < schritte.count {
                Linie(farbe: stil.papierRand)
                Button { alleBelege = true } label: {
                    HStack(spacing: 8) {
                        Text(T("slips.all", String(schritte.count))).font(stil.reiheStark).foregroundStyle(stil.akzent)
                        Spacer(minLength: 0)
                        Pfeil(nach: "chevron.down", farbe: stil.akzent)
                    }
                    .frame(minHeight: 48)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            if abs(position.stueck - verlauf.bestand) > 0.000_1, !schritte.isEmpty {
                Text(T("position.history.gap", verlauf.bestand.eingabe))
                    .font(stil.notiz)
                    .foregroundStyle(stil.gedaempft)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 12)
            }
        }
    }

    /// Bis vier Schritte alle, sonst die neuesten drei.
    static func zuerst<Schritt>(_ schritte: [Schritt]) -> [Schritt] { schritte.count > 4 ? Array(schritte.prefix(3)) : schritte }

    private func schrittZeile(_ schritt: Rechner.BestandsSchritt) -> some View {
        let stueck = T("position.pieces", (schritt.aenderung >= 0 ? "+ " : "− ") + abs(schritt.aenderung).eingabe)
        let tag = schritt.datum.local(date: .numeric, time: .omitted)
        let art = Self.art(schritt)
        let betrag = schritt.betrag > 0 ? schritt.betrag.geld : nil
        return BelegListenZeile(titel: stueck, zusatz: [tag, art].compactMap { $0 }.joined(separator: "\u{00A0}· "), betrag: betrag)
            .herkunftAntippbar { zeige(schritt) }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel([schritt.art.titel, schritt.datum.local(date: .long, time: .omitted), stueck, betrag].compactMap { $0 }.joined(separator: ", "))
            .accessibilityHint(T("source.hint"))
            .accessibilityAddTraits(.isButton)
            .accessibilityAction { zeige(schritt) }
    }

    /// `nil` beim gewöhnlichen Kauf: Das sagt schon das Plus.
    static func art(_ schritt: Rechner.BestandsSchritt) -> String? {
        switch schritt.art {
        case .kauf: return nil
        case .verkauf: return schritt.art.titel
        default: return schritt.art.titel + "\u{00A0}· " + T("field.pieces.after") + " " + schritt.bestand.eingabe
        }
    }

    /// „Was habe ich bezahlt?“: Anschaffungswert mit Gebühren, Unterschied zu heute, Ausschüttungen.
    private var wasHabeIchBezahlt: some View {
        let verlauf = Rechner.bestandsEntstehung(buchungsDaten, isin: position.isin)
        let erhalten = Rechner.erhalteneAusschuettungen(buchungsDaten, isin: position.isin)
        return VStack(alignment: .leading, spacing: 0) {
            Marke(T("position.paid.title")).padding(.bottom, 8)
            betragsZeile(T("position.cost"),
                         verlauf.gebuehrenImEinstand > 0 ? T("position.paid.fees", verlauf.gebuehrenImEinstand.geld) : nil,
                         position.einstand.geld)
            betragsZeile(T("position.diff"), T("position.diff.note"), VerkaufteView.mitVorzeichen(position.wert - position.einstand), leicht: true)
            if erhalten.anzahl > 0 { betragsZeile(T("position.payouts.received"), nil, erhalten.netto.geld) }
        }
    }

    /// Buchung zu einem Schritt der Entstehung.
    private func zeige(_ schritt: Rechner.BestandsSchritt) {
        guard let buchung = alleBuchungen.first(where: {
            $0.isin.uppercased() == position.isin.uppercased() && $0.art == schritt.art && $0.datum == schritt.datum
                && (schritt.art == .kapitalmassnahme || abs($0.stueck - abs(schritt.aenderung)) < 0.000_01)
        }) else { return }
        herkunft = .von(buchung, wert: buchung.betrag)
    }

    /// Der Wert ist Stück × Kurs: gezeigt wird, woher der Kurs stammt.
    private var kursHerkunft: Herkunft {
        let tag = position.kursStand.local(date: .numeric, time: .omitted)
        if !position.kursVonHand, let buchung = alleBuchungen.first(where: {
            $0.isin.uppercased() == position.isin.uppercased() && $0.art.bewegtStuecke && $0.datum == position.kursStand
        }) { return .von(buchung, wert: position.letzterKurs) }
        return Herkunft(fuss: T("source.price.hand", position.letzterKurs.geld, tag))
    }

    private func betragsZeile(_ titel: String, _ zusatz: String?, _ wert: String, leicht: Bool = false) -> some View {
        VStack(spacing: 0) {
            Linie()
            FlexZeile(ausrichtung: .center) {
                VStack(alignment: .leading, spacing: 1) {
                    Text(titel).font(stil.reihe).foregroundStyle(stil.tinte).fixedSize(horizontal: false, vertical: true)
                    if let zusatz {
                        Text(zusatz).font(stil.notiz).foregroundStyle(stil.gedaempft).fixedSize(horizontal: false, vertical: true).nebenbei()
                    }
                }
                FlexLuecke()
                Text(wert).font(leicht ? stil.reihe : stil.reiheStark).monospacedDigit().foregroundStyle(stil.tinte).fixedSize()
            }
            .padding(.vertical, 6)
            .frame(minHeight: zusatz == nil ? 51 : 59)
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
                FlexZeile {
                    Text(T("field.isin"))
                    FlexLuecke()
                    Text(position.isin).font(stil.zahl).foregroundStyle(stil.gedaempft).textSelection(.enabled)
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
                     + (buchung.art == .kapitalmassnahme ? "\u{00A0}· " + T("field.pieces.after") + " " + buchung.stueck.eingabe
                        : buchung.stueck > 0 ? "\u{00A0}· " + T("position.pieces", buchung.stueck.eingabe) : ""))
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
