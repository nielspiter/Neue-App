import SwiftUI
import SwiftData

/// Etwas ließ sich nicht sichern (meist ist der Speicher des iPhones voll). `RootView` sagt es, gleich auf welcher Seite.
@MainActor
@Observable
final class Sicherungsmeldung {
    static let shared = Sicherungsmeldung()
    var zeigt = false
}

extension ModelContext {
    /// Der eine Weg zu sichern. Geht es nicht, steht alles wieder wie davor, und die App sagt es: Nichts sieht gespeichert aus, das es nicht ist.
    /// `meldet`: Blätter über `RootView` sagen es selbst (`sicherungsHinweis`) und bleiben mit den Angaben offen.
    @MainActor
    @discardableResult
    func sichere(meldet: Bool = true, mit schreiben: ((ModelContext) throws -> Void)? = nil) -> Bool {
        do {
            if let schreiben { try schreiben(self) } else { try save() }
            return true
        } catch {
            rollback()
            if meldet { Sicherungsmeldung.shared.zeigt = true }
            return false
        }
    }
}

private struct Meldungsblatt: ViewModifier {
    @Bindable var meldung: Sicherungsmeldung

    func body(content: Content) -> some View { content.sicherungsHinweis($meldung.zeigt) }
}

extension View {
    /// „Nicht gespeichert“ mit dem, was zu tun ist.
    func sicherungsHinweis(_ zeigt: Binding<Bool>) -> some View {
        alert(T("save.failed.title"), isPresented: zeigt) {
            Button(T("common.done"), role: .cancel) {}
        } message: {
            Text(T("save.failed.text"))
        }
    }

    @MainActor
    func meldetSicherung() -> some View { modifier(Meldungsblatt(meldung: Sicherungsmeldung.shared)) }
}

/// Angaben zu einem Wertpapier, die auf keinem Beleg stehen (Art, laufende Kosten, Land, Branche, Anbieter, eigener Kurs). Fällt der Bestand auf null,
/// liegen sie als Text an seinen Buchungen: Wer einen falschen Verkauf löscht oder später nachkauft, muss nichts noch einmal eintragen.
struct PapierAngaben: Codable, Equatable {
    var art: String
    var ter: Double?
    var land: String?
    var branche: String?
    var anbieter: String?
    var vorschlaege: String
    var kurs: Double?
    var kursStand: Date?

    @MainActor
    init(_ p: Position) {
        art = p.artRaw
        ter = p.laufendeKostenProzent
        land = p.land
        branche = p.branche
        anbieter = p.anbieter
        vorschlaege = p.vorschlaege
        kurs = p.kursVonHand ? p.letzterKurs : nil
        kursStand = p.kursVonHand ? p.kursStand : nil
    }

    init?(text: String) {
        guard !text.isEmpty, let gelesen = try? JSONDecoder().decode(PapierAngaben.self, from: Data(text.utf8)) else { return nil }
        self = gelesen
    }

    var text: String { (try? JSONEncoder().encode(self)).map { String(decoding: $0, as: UTF8.self) } ?? "" }

    @MainActor
    func trageEin(in p: Position) {
        p.laufendeKostenProzent = ter
        p.land = land
        p.branche = branche
        p.anbieter = anbieter
        p.vorschlaege = vorschlaege
        // Ein eigener Kurs gilt nur, solange kein Beleg einen neueren nennt.
        if let kurs, let kursStand, kursStand >= p.kursStand {
            p.letzterKurs = kurs
            p.kursStand = kursStand
            p.kursVonHand = true
        }
    }
}

/// Alles, was eine gelöschte Buchung braucht, um genau so wieder dazustehen.
struct BuchungsKopie: Equatable {
    var daten: BuchungsDaten
    var name: String
    var quelle: Erfassung
    var beispiel: Bool
    var belegZeilen: String
    var angaben: String

    @MainActor
    init(_ b: Buchung, angaben: String? = nil) {
        daten = b.daten
        name = b.name
        quelle = b.quelle
        beispiel = b.beispiel
        belegZeilen = b.belegZeilen
        self.angaben = angaben ?? b.angaben
    }

    @MainActor
    func neu() -> Buchung {
        let b = Buchung(datum: daten.datum, art: daten.art, isin: daten.isin, name: name, stueck: daten.stueck, kurs: daten.kurs, betrag: daten.betrag,
                        gebuehren: daten.gebuehren, steuern: daten.steuern, quellensteuer: daten.quellensteuer, quelle: quelle)
        b.mitUhrzeit = daten.mitUhrzeit
        b.beispiel = beispiel
        b.belegZeilen = belegZeilen
        b.angaben = angaben
        return b
    }
}

/// Was zuletzt gelöscht wurde, bis der Nutzer es zurückholt, wegtippt oder woanders weitermacht. Läuft nicht ab. Nur im Speicher.
@MainActor
@Observable
final class Zuruecknahme {
    static let shared = Zuruecknahme()

    struct Angebot: Identifiable {
        let id = UUID()
        let text: String
        let buchungen: [BuchungsKopie]
    }

    private(set) var angebot: Angebot?

    func biete(_ text: String, _ buchungen: [BuchungsKopie]) {
        angebot = buchungen.isEmpty ? nil : Angebot(text: text, buchungen: buchungen)
    }

    func vergiss() { angebot = nil }

    /// Misslingt das Sichern, bleibt das Angebot stehen.
    func holeZurueck(in context: ModelContext) {
        guard let angebot, Verbuchung.stelleWiederHer(angebot.buchungen, in: context) else { return }
        self.angebot = nil
    }
}

/// Über der Leiste: was gerade gelöscht wurde und „Rückgängig“; das Kreuz nimmt es weg.
struct ZuruecknahmeLeiste: View {
    let angebot: Zuruecknahme.Angebot
    @Environment(\.modelContext) private var context

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 12) {
                satz.lineLimit(1)
                Spacer(minLength: 0)
                taste
                kreuz
            }
            VStack(alignment: .leading, spacing: 0) {
                satz.fixedSize(horizontal: false, vertical: true).padding(.top, 8)
                HStack(spacing: 12) {
                    taste
                    Spacer(minLength: 0)
                    kreuz
                }
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        .padding(.leading, stil.rand)
        .padding(.trailing, 8)
        .padding(.vertical, 4)
        .frame(maxWidth: 640, alignment: .leading)
        .frame(maxWidth: .infinity)
        .background(stil.karte)
        .overlay(alignment: .top) { Linie() }
        .onAppear { UIAccessibility.post(notification: .announcement, argument: angebot.text + ". " + T("undo.action")) }
    }

    private var satz: some View { Text(angebot.text).font(stil.reihe).foregroundStyle(stil.tinte) }

    private var taste: some View {
        Button { Zuruecknahme.shared.holeZurueck(in: context) } label: {
            Text(T("undo.action")).font(stil.reiheStark).foregroundStyle(stil.akzent).frame(minHeight: 44).contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("rueckgaengig")
    }

    private var kreuz: some View {
        Button { Zuruecknahme.shared.vergiss() } label: {
            Image(systemName: "xmark").font(.system(size: 15, weight: .medium)).foregroundStyle(stil.gedaempft)
                .frame(width: 44, height: 44).contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("common.close"))
    }
}
