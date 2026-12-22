import SwiftUI

/// Woher eine Zahl stammt: die Zeilen des Belegs, die Rechnung dahinter oder „Von Ihnen eingetragen“.
struct Herkunft: Identifiable {
    struct Zeile: Equatable {
        let links: String
        let rechts: String
    }

    let id = UUID()
    var zeilen: [Zeile] = []
    /// Die Zeile, in der genau diese Zahl steht.
    var markiert: Int?
    let fuss: String

    /// Herkunft eines Betrags aus einer Buchung. Handeingaben und alte Belege ohne gespeicherte Zeilen bekommen nie ein nachgemachtes Papier.
    static func von(_ buchung: Buchung, wert: Double) -> Herkunft {
        let tag = buchung.datum.local(date: .numeric, time: .omitted)
        guard buchung.quelle == .dokument else { return Herkunft(fuss: T("source.hand", tag)) }
        let texte = buchung.belegZeilen.components(separatedBy: "\n").filter { !$0.isEmpty }
        guard !texte.isEmpty else { return Herkunft(fuss: T("source.old", buchung.art.titel, tag)) }
        return Herkunft(zeilen: texte.map(teile), markiert: index(von: wert, in: texte),
                        fuss: T(buchung.beispiel ? "source.demo" : "source.from", buchung.art.titel, tag))
    }

    /// Der Depotwert steht auf keinem Beleg: gezeigt wird die Rechnung Stück × Kurs je Position.
    static func summe(_ positionen: [Position]) -> Herkunft {
        let sortiert = positionen.sorted { $0.wert > $1.wert }
        var zeilen = sortiert.map { p in
            Zeile(links: p.name + "\n" + p.stueck.eingabe + " × " + p.letzterKurs.geld + " · " + p.kursStand.local(date: .numeric, time: .omitted), rechts: p.wert.geld)
        }
        zeilen.append(Zeile(links: T("depot.value.title"), rechts: positionen.reduce(0) { $0 + $1.wert }.geld))
        return Herkunft(zeilen: zeilen, markiert: zeilen.count - 1, fuss: T("source.sum"))
    }

    /// Zeile, in der die Zahl selbst steht. Umgerechnete Beträge stehen nicht wörtlich da: dann die Betragszeile.
    static func index(von wert: Double, in zeilen: [String]) -> Int? {
        if wert > 0, let genau = zeilen.lastIndex(where: { DokumentLeser.zahlen(in: $0).contains { abs($0 - wert) < 0.005 } }) { return genau }
        for wort in ["ausmachender", "brutto", "kurswert"] {
            if let treffer = zeilen.firstIndex(where: { $0.lowercased().contains(wort) }) { return treffer }
        }
        return nil
    }

    /// Beschriftung links, Zahl mit Währung rechts.
    static func teile(_ zeile: String) -> Zeile {
        guard let schnitt = zeile.range(of: "(?:\\b(?:EUR|USD|CHF|GBP)\\b|[€$£]|\\b[A-Z]{2}[A-Z0-9]{9}[0-9]\\b|\\d)", options: .regularExpression),
              schnitt.lowerBound > zeile.startIndex else { return Zeile(links: zeile, rechts: "") }
        return Zeile(links: zeile[..<schnitt.lowerBound].trimmingCharacters(in: .whitespaces.union(CharacterSet(charactersIn: ":"))),
                     rechts: String(zeile[schnitt.lowerBound...]))
    }
}

/// Eine Zeile des Papiers; die gesuchte liegt in der Marke, dem Markenzeichen von Belego.
struct PapierZeile: View {
    let links: String
    let rechts: String
    var markiert = false
    var blass = false

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                Text(links).fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 12)
                Text(rechts).monospacedDigit().fixedSize()
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(links).fixedSize(horizontal: false, vertical: true)
                Text(rechts).monospacedDigit().fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .font(markiert ? stil.textStark : stil.text)
        .foregroundStyle(stil.tinte)
        .opacity(blass ? 0.35 : 1)
        .padding(.horizontal, 12)
        .padding(.vertical, markiert ? 9 : 5)
        .background {
            if markiert {
                RoundedRectangle(cornerRadius: 8, style: .continuous).fill(stil.akzentHell)
                    .overlay(RoundedRectangle(cornerRadius: 8, style: .continuous).stroke(stil.akzent, lineWidth: 1.5))
            }
        }
    }
}

/// „Belegzeile“: Tipp auf einen Betrag öffnet von unten den Ausschnitt, aus dem er stammt.
struct BelegBlatt: View {
    let herkunft: Herkunft

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                if !herkunft.zeilen.isEmpty {
                    VStack(alignment: .leading, spacing: 2) {
                        ForEach(Array(herkunft.zeilen.enumerated()), id: \.offset) { index, zeile in
                            PapierZeile(links: zeile.links,
                                        // „Beträge ausblenden“ gilt auch hier.
                                        rechts: BetraegeAusblenden.aktiv && !zeile.rechts.isEmpty ? BetraegeAusblenden.platzhalter : zeile.rechts,
                                        markiert: index == herkunft.markiert,
                                        blass: herkunft.markiert != nil && index != herkunft.markiert)
                        }
                    }
                    .padding(10)
                    .background(stil.grund, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(stil.linie, lineWidth: 1))
                }
                Text(herkunft.fuss)
                    .font(stil.text)
                    .foregroundStyle(stil.tinte)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(stil.rand)
            .padding(.top, 12)
        }
        .background(stil.grund.ignoresSafeArea())
        .presentationDetents(herkunft.zeilen.isEmpty ? [.height(180), .large] : [.height(400), .large])
        .presentationDragIndicator(.visible)
    }
}

extension View {
    /// Macht einen Betrag antippbar: zeigt, aus welchem Beleg er stammt.
    func herkunftAntippbar(_ aktion: @escaping () -> Void) -> some View {
        Button(action: aktion) { contentShape(Rectangle()) }
            .buttonStyle(.plain)
            .accessibilityHint(T("source.hint"))
    }
}
