import SwiftUI
import SwiftData
import PhotoCore

/// Depotauszug prüfen: jede Zeile mit Stück und Kurs, einzeln abwählbar und änderbar, dann alles mit einem Tipp übernehmen. Was nicht sicher zu
/// lesen war, ist leer und wird erst mit eigenen Angaben übernommen.
struct AuszugBlatt: View {
    let auszug: Depotauszug
    /// Was mit anderen Dateien desselben Durchgangs war.
    var hinweis: String?
    let onSpeichern: ([Auszugsposten], Date) -> Void
    let onVerwerfen: () -> Void

    @Environment(CoreServices.self) private var core
    @Query private var buchungen: [Buchung]
    @Query private var positionen: [Position]
    @State private var eintraege: [Eintrag]
    @State private var tag: Date?
    @State private var waehltTag = false
    @Environment(\.jetzt) private var jetzt

    init(auszug: Depotauszug, hinweis: String?, onSpeichern: @escaping ([Auszugsposten], Date) -> Void, onVerwerfen: @escaping () -> Void) {
        self.auszug = auszug
        self.hinweis = hinweis
        self.onSpeichern = onSpeichern
        self.onVerwerfen = onVerwerfen
        _eintraege = State(initialValue: auszug.zeilen.map { Eintrag($0) })
        _tag = State(initialValue: auszug.tag)
    }

    /// Eine Zeile mit dem, was der Nutzer daran geändert hat.
    struct Eintrag: Identifiable, Equatable {
        let zeile: Depotauszug.Zeile
        var stueckText: String
        var kursText: String
        var art: PapierArt
        /// `nil`, solange der Nutzer nichts angetippt hat.
        var gewaehlt: Bool?
        var id: String { zeile.isin }

        init(_ zeile: Depotauszug.Zeile) {
            self.zeile = zeile
            stueckText = zeile.stueck?.genau ?? ""
            kursText = zeile.kurs?.feld(2...8) ?? ""
            var gelesen = ErkannteAbrechnung()
            gelesen.isin = zeile.isin
            gelesen.name = zeile.name
            art = gelesen.papierArt
        }

        var stueck: Double? { Self.wert(stueckText, gelesen: zeile.stueck, wie: zeile.stueck?.genau) }
        var kurs: Double? { Self.wert(kursText, gelesen: zeile.kurs, wie: zeile.kurs?.feld(2...8)) }

        /// Unverändert gilt die gelesene Zahl; Getipptes nur, wenn es eindeutig ist.
        private static func wert(_ text: String, gelesen: Double?, wie: String?) -> Double? {
            if let gelesen, text == wie { return gelesen }
            guard Eingabe.inOrdnung(text), Eingabe.deutungen(text).isEmpty, let zahl = Eingabe.zahl(text), zahl > 0 else { return nil }
            return zahl
        }

        /// Neue Papiere und solche, deren Belege dazu passen, sind von selbst dabei. Alles andere erst mit einem Tipp.
        func dabei(_ lage: Verbuchung.Auszugslage) -> Bool {
            guard lage != .erfasst, stueck != nil, kurs != nil else { return false }
            return gewaehlt ?? (lage == .neu || lage == .gleich)
        }

        var posten: Auszugsposten? {
            guard let stueck, let kurs else { return nil }
            return Auszugsposten(isin: zeile.isin, name: zeile.name, art: art, stueck: stueck, kurs: kurs, beleg: zeile.beleg)
        }
    }

    private var daten: [BuchungsDaten] { buchungen.filter { !$0.beispiel }.map(\.daten) }

    private func lage(_ e: Eintrag, _ bisher: [BuchungsDaten]) -> Verbuchung.Auszugslage {
        Verbuchung.lage(isin: e.zeile.isin, stueck: e.stueck ?? 0, tag: tag ?? .now, buchungen: bisher)
    }

    var body: some View {
        let bisher = daten
        let dabei = eintraege.filter { $0.dabei(lage($0, bisher)) }.compactMap(\.posten)
        return RollSeite {
            VStack(alignment: .leading, spacing: 0) {
                Titel(T("statement.title"))
                if let hinweis {
                    Text(hinweis).font(stil.text).foregroundStyle(stil.tinte).fixedSize(horizontal: false, vertical: true).padding(.top, 12)
                }
                Text(T("statement.text")).font(stil.reihe).foregroundStyle(stil.gedaempft).fixedSize(horizontal: false, vertical: true).padding(.top, 8)
                stand.padding(.top, 20)
                ForEach($eintraege) { $eintrag in
                    reihe($eintrag, lage(eintrag, bisher))
                }
                Linie()
                if zuViele(dabei) {
                    Text(T("statement.limit", String(AppRecipe.gratisPositionen))).font(stil.notiz).foregroundStyle(stil.pruefen)
                        .fixedSize(horizontal: false, vertical: true).padding(.top, 16)
                }
                Button(T("statement.save", Anzahl.text(dabei.count, "count.positions"))) { if let tag { onSpeichern(dabei, tag) } }
                    .buttonStyle(HauptTaste())
                    .disabled(dabei.isEmpty || tag == nil)
                    .padding(.top, 20)
                    .accessibilityIdentifier("auszugUebernehmen")
                Button(action: onVerwerfen) {
                    Text(T("statement.discard")).font(stil.reiheStark).foregroundStyle(stil.akzent)
                        .frame(maxWidth: .infinity, minHeight: 48).contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .padding(.top, 8)
            }
            .textGrenze()
            .padding(.horizontal, stil.rand)
            .padding(.bottom, 24)
        }
    }

    private func zuViele(_ dabei: [Auszugsposten]) -> Bool {
        guard !Zugang.plus(core) else { return false }
        let eigene = Set(positionen.filter { !$0.beispiel }.map { $0.isin.uppercased() })
        let neue = dabei.filter { !eigene.contains($0.isin) }.count
        return neue > 0 && eigene.count + neue > AppRecipe.gratisPositionen
    }

    /// Der Tag des Auszugs. Steht keiner eindeutig da, wählt ihn der Nutzer, die App setzt keinen ein.
    @ViewBuilder
    private var stand: some View {
        VStack(spacing: 0) {
            Linie()
            FlexZeile(ausrichtung: .center) {
                Text(T("statement.date")).font(stil.reihe).foregroundStyle(stil.tinte).fixedSize(horizontal: false, vertical: true)
                FlexLuecke()
                if tag == nil {
                    Button { waehltTag.toggle() } label: {
                        Text(T("statement.date.pick")).font(stil.reiheStark).foregroundStyle(stil.pruefen).frame(minHeight: 44).contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                } else {
                    DatePicker(T("statement.date"), selection: Binding(get: { tag ?? .now }, set: { tag = $0 }), in: ...Date.now, displayedComponents: .date)
                        .labelsHidden()
                }
            }
            .frame(minHeight: 52)
            // Erst der angetippte Tag gilt: Ein falscher Stichtag verschöbe Bestand und Verkäufe.
            if tag == nil, waehltTag {
                DatePicker(T("statement.date"), selection: Binding(get: { jetzt }, set: { tag = $0 }), in: ...jetzt, displayedComponents: .date)
                    .datePickerStyle(.graphical)
                    .labelsHidden()
                    .tint(stil.akzent)
                    .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                Button { tag = jetzt } label: {
                    Text(T("open.today", jetzt.local(date: .numeric, time: .omitted))).font(stil.reiheStark).foregroundStyle(stil.akzent)
                        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading).contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func reihe(_ eintrag: Binding<Eintrag>, _ lage: Verbuchung.Auszugslage) -> some View {
        let e = eintrag.wrappedValue, an = e.dabei(lage), kurz = Kurzname.teile(e.zeile.name).name
        return VStack(alignment: .leading, spacing: 0) {
            Linie()
            HStack(alignment: .top, spacing: 8) {
                Button { eintrag.wrappedValue.gewaehlt = !an } label: {
                    Image(systemName: an ? "checkmark.circle.fill" : "circle")
                        .font(.system(size: 22, weight: .medium))
                        .foregroundStyle(an ? stil.akzent : stil.gedaempft)
                        .frame(width: 44, height: 44, alignment: .leading)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .disabled(e.posten == nil || lage == .erfasst)
                .accessibilityLabel(kurz)
                .accessibilityAddTraits(an ? .isSelected : [])
                VStack(alignment: .leading, spacing: 0) {
                    Text(kurz.festeStriche).font(stil.reiheStark).foregroundStyle(stil.tinte).fixedSize(horizontal: false, vertical: true)
                        .accessibilityLabel(kurz)
                    if kurz != e.zeile.isin { Text(e.zeile.isin).font(stil.notiz).foregroundStyle(stil.gedaempft).nebenbei() }
                    if lage == .erfasst {
                        zusatz(T("statement.known"), stil.gedaempft)
                    } else {
                        zahlenfeld(T("field.pieces"), eintrag.stueckText)
                        zahlenfeld(T("field.price"), eintrag.kursText)
                        artWahl(eintrag.art)
                        if e.posten == nil { zusatz(T("statement.open"), stil.pruefen) }
                        if case let .anders(bestand) = lage, e.stueck != nil { zusatz(T("statement.differs", bestand.eingabe), stil.pruefen) }
                    }
                }
                .padding(.top, 10)
            }
            .padding(.bottom, 10)
        }
    }

    private func zusatz(_ text: String, _ farbe: Color) -> some View {
        Text(text).font(stil.notiz).foregroundStyle(farbe).fixedSize(horizontal: false, vertical: true).padding(.top, 4)
    }

    private func zahlenfeld(_ titel: String, _ text: Binding<String>) -> some View {
        HStack(spacing: 12) {
            Text(titel).font(stil.reihe).foregroundStyle(stil.gedaempft)
            TextField(titel, text: text, prompt: Text(verbatim: "0").foregroundStyle(stil.gedaempft))
                .keyboardType(.decimalPad)
                .font(stil.reihe)
                .monospacedDigit()
                .foregroundStyle(stil.tinte)
                .multilineTextAlignment(.trailing)
        }
        .frame(minHeight: 44)
    }

    private func artWahl(_ art: Binding<PapierArt>) -> some View {
        HStack(spacing: 12) {
            Text(T("position.type")).font(stil.reihe).foregroundStyle(stil.gedaempft)
            Spacer(minLength: 0)
            Menu {
                Picker(T("position.type"), selection: art) { ForEach(PapierArt.allCases) { Text($0.titel).tag($0) } }
            } label: {
                HStack(spacing: 6) {
                    Text(art.wrappedValue.titel).font(stil.reihe)
                    Image(systemName: "chevron.up.chevron.down").font(.system(size: 12, weight: .semibold))
                }
                .foregroundStyle(stil.akzent)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            .accessibilityLabel(T("position.type"))
            .accessibilityValue(art.wrappedValue.titel)
        }
    }
}
