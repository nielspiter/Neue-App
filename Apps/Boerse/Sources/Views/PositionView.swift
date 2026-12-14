import SwiftUI
import SwiftData

/// Eine Position: Wert, Einstand, Kosten, Ausschüttungen, „Was ist das?“, Buchungen und Angaben zum Nachtragen.
struct PositionView: View {
    @AppStorage(BetraegeAusblenden.key) private var betraegeAus = false
    @Bindable var position: Position
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Buchung.datum, order: .reverse) private var alleBuchungen: [Buchung]
    @State private var kursText = ""
    @State private var terText = ""
    @State private var loeschenFragen = false

    private var buchungen: [Buchung] { alleBuchungen.filter { $0.isin == position.isin } }
    private var ausschuettungen: Double {
        buchungen.filter { $0.art == .ausschuettung }.reduce(0.0) { $0 + $1.betrag }
    }
    private var kostenImJahr: Double {
        Rechner.kostenImJahr(positionen: [position.daten], buchungen: buchungen.map(\.daten), depotgebuehr: 0, stichtag: .now).laufend
    }

    var body: some View {
        List {
            Section {
                VStack(alignment: .leading, spacing: 6) {
                    Text(position.wert.geld)
                        .font(stil.gesamtwert)
                        .monospacedDigit()
                        .foregroundStyle(stil.tinte)
                        .minimumScaleFactor(0.6)
                        .lineLimit(1)
                    Text(T("depot.asof", position.kursStand.local(date: .abbreviated, time: .omitted)))
                        .font(stil.notiz)
                        .foregroundStyle(stil.gedaempft)
                }
                .padding(.vertical, 4)
                zeile(T("position.pieces.title"), position.stueck.eingabe)
                zeile(T("position.cost"), position.einstand.geld)
                zeile(T("depot.sincebuy"), ((position.wert - position.einstand) >= 0 ? "+" : "−") + abs(position.wert - position.einstand).geld)
                zeile(T("position.costs.year"), kostenImJahr.geld)
                zeile(T("position.payouts"), ausschuettungen.geld)
                zeile("ISIN", position.isin)
            }
            Section {
                Text(position.art.erklaerung)
                    .font(stil.text)
                    .foregroundStyle(stil.tinte)
            } header: {
                Text(T("position.what", position.art.titel))
            }
            Section {
                HStack {
                    Text(T("position.price"))
                    Spacer()
                    TextField("0", text: $kursText)
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.trailing)
                        .font(stil.zahl)
                        .onSubmit(kursUebernehmen)
                }
                Picker(T("position.type"), selection: Binding(get: { position.art }, set: { position.art = $0 })) {
                    ForEach(PapierArt.allCases) { art in
                        Text(art.titel).tag(art)
                    }
                }
                HStack {
                    Text(T("position.ter"))
                    Spacer()
                    TextField("0,20", text: $terText)
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.trailing)
                        .font(stil.zahl)
                }
                HStack {
                    Text(T("position.country"))
                    Spacer()
                    TextField("DE", text: Binding(get: { position.land ?? "" },
                                                  set: { position.land = $0.isEmpty ? nil : String($0.uppercased().prefix(3)) }))
                        .multilineTextAlignment(.trailing)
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
                HStack {
                    Text(T("position.provider"))
                    Spacer()
                    TextField("Vanguard", text: Binding(get: { position.anbieter ?? "" },
                                                        set: { position.anbieter = $0.isEmpty ? nil : $0 }))
                        .multilineTextAlignment(.trailing)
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
                    BuchungsZeile(buchung: buchung)
                }
                .onDelete { indizes in
                    for index in indizes { context.delete(buchungen[index]) }
                    try? context.save()
                }
            } header: {
                Text(T("position.bookings"))
            }
            Section {
                Button(T("position.delete"), role: .destructive) { loeschenFragen = true }
            }
        }
        .scrollContentBackground(.hidden)
        .grundFlaeche()
        .navigationTitle(position.name)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            kursText = position.letzterKurs.eingabe
            terText = position.laufendeKostenProzent?.eingabe ?? ""
        }
        .confirmationDialog(T("position.delete.confirm"), isPresented: $loeschenFragen, titleVisibility: .visible) {
            Button(T("position.delete"), role: .destructive) {
                context.delete(position)
                try? context.save()
                dismiss()
            }
        }
    }

    private func zeile(_ titel: String, _ wert: String) -> some View {
        HStack {
            Text(titel).foregroundStyle(stil.gedaempft)
            Spacer()
            Text(wert).font(stil.zahl).foregroundStyle(stil.tinte)
        }
    }

    private func kursUebernehmen() {
        if let kurs = DokumentLeser.zahl(kursText), kurs > 0, kurs != position.letzterKurs {
            position.letzterKurs = kurs
            position.kursStand = .now
        }
    }

    private func speichern() {
        kursUebernehmen()
        let ter = DokumentLeser.zahl(terText)
        position.laufendeKostenProzent = (ter ?? 0) > 0 ? ter : nil
        try? context.save()
    }
}

/// Eine Buchung in Listen: Art, Datum, Betrag.
struct BuchungsZeile: View {
    let buchung: Buchung

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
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
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                Text(buchung.art == .kapitalmassnahme && buchung.betrag == 0 ? "–" : buchung.betrag.geld)
                    .font(stil.zahl)
                    .foregroundStyle(stil.tinte)
                if buchung.gebuehren > 0 || buchung.steuern > 0 {
                    Text(T("booking.fees.taxes", buchung.gebuehren.geld, buchung.steuern.geld))
                        .font(stil.notiz)
                        .foregroundStyle(stil.gedaempft)
                }
            }
        }
    }
}
