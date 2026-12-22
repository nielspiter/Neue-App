import SwiftUI

/// Woher eine Zahl stammt: die Zeilen des Belegs, die Rechnung dahinter oder „Von Ihnen eingetragen“.
struct Herkunft: Identifiable {
    struct Zeile: Equatable {
        let links: String
        let rechts: String
        /// Zweite, kleine Zeile unter der Beschriftung, z. B. „85 × 128,40 €“.
        var klein: String? = nil
    }

    let id = UUID()
    var zeilen: [Zeile] = []
    /// Steht einmal oben, z. B. der Stand der Kurse.
    var kopf: String? = nil
    /// Die Zeile, in der genau diese Zahl steht.
    var markiert: Int?
    var fuss = ""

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
        // Der Stand steht einmal oben; nur wo er abweicht, noch einmal in der Zeile.
        let tage = sortiert.map { $0.kursStand.local(date: .numeric, time: .omitted) }
        let stand = Dictionary(grouping: tage) { $0 }.max { ($0.value.count, $0.key) < ($1.value.count, $1.key) }?.key ?? ""
        var zeilen = zip(sortiert, tage).map { p, tag in
            Zeile(links: p.name, rechts: p.wert.geld, klein: p.stueck.eingabe + " × " + p.letzterKurs.geld + (tag == stand ? "" : " · " + tag))
        }
        zeilen.append(Zeile(links: T("depot.value.title"), rechts: positionen.reduce(0) { $0 + $1.wert }.geld))
        return Herkunft(zeilen: zeilen, kopf: stand.isEmpty ? nil : T("source.asof", stand), markiert: zeilen.count - 1)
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

/// Eine Zeile des Papiers; die gesuchte liegt in der Marke, dem Markenzeichen von Belego. Beträge stehen immer rechts untereinander.
struct PapierZeile: View {
    let links: String
    let rechts: String
    var klein: String? = nil
    var markiert = false
    var blass = false
    @Environment(\.dynamicTypeSize) private var schriftgroesse

    var body: some View {
        Group {
            if schriftgroesse.isAccessibilitySize {
                VStack(alignment: .leading, spacing: 2) { beschriftung; betrag.fixedSize(horizontal: false, vertical: true) }
                    .frame(maxWidth: .infinity, alignment: .leading)
            } else if rechts.count <= 18 {
                HStack(alignment: .firstTextBaseline, spacing: 12) { beschriftung; Spacer(minLength: 0); betrag.lineLimit(1).fixedSize() }
            } else {
                // Lange Angaben vom Beleg (Kennung, ganzer Satz): darunter, wenn sie daneben nicht passen.
                ViewThatFits(in: .horizontal) {
                    HStack(alignment: .firstTextBaseline, spacing: 12) { beschriftung; Spacer(minLength: 0); betrag.fixedSize() }
                    VStack(alignment: .leading, spacing: 2) { beschriftung; betrag.fixedSize(horizontal: false, vertical: true) }
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
        }
        .foregroundStyle(blass ? stil.gedaempft : stil.tinte)
        .padding(.horizontal, 6)
        .padding(.vertical, markiert ? 9 : 6)
        .background { if markiert { Color.clear.belegMarke() } }
    }

    private var beschriftung: some View {
        VStack(alignment: .leading, spacing: 2) {
            if klein != nil, !schriftgroesse.isAccessibilitySize {
                // Lange Fondsnamen: einzeilig, in der Mitte gekürzt (vorn der Anbieter, hinten die Anteilsklasse).
                Text(links).lineLimit(1).truncationMode(.middle)
            } else {
                Text(links).fixedSize(horizontal: false, vertical: true)
            }
            if let klein { Text(klein).font(stil.notiz).monospacedDigit().foregroundStyle(stil.gedaempft) }
        }
        .font(markiert ? stil.zeileStark : stil.zeile)
    }

    private var betrag: some View { Text(rechts).font(markiert ? stil.zeileStark : stil.zeile).monospacedDigit() }
}

/// „Belegzeile“: Tipp auf einen Betrag öffnet von unten den Ausschnitt, aus dem er stammt.
/// Das Blatt ist so hoch wie sein Inhalt, damit nichts angeschnitten beginnt.
struct BelegBlatt: View {
    let herkunft: Herkunft
    @State private var hoehe: CGFloat

    init(herkunft: Herkunft) {
        self.herkunft = herkunft
        _hoehe = State(initialValue: herkunft.zeilen.isEmpty ? 220 : 560)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                if let kopf = herkunft.kopf {
                    Text(kopf).font(stil.notiz).foregroundStyle(stil.gedaempft).fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal, 6)
                }
                if !herkunft.zeilen.isEmpty {
                    VStack(alignment: .leading, spacing: 0) {
                        ForEach(Array(herkunft.zeilen.enumerated()), id: \.offset) { index, zeile in
                            PapierZeile(links: zeile.links,
                                        // „Beträge ausblenden“ gilt auch hier.
                                        rechts: BetraegeAusblenden.aktiv && !zeile.rechts.isEmpty ? BetraegeAusblenden.platzhalter : zeile.rechts,
                                        klein: zeile.klein,
                                        markiert: index == herkunft.markiert,
                                        blass: zeile.klein == nil && herkunft.markiert != nil && index != herkunft.markiert)
                                .padding(.top, zeile.klein == nil && index == herkunft.markiert && index > 0 && herkunft.zeilen[index - 1].klein != nil ? 12 : 0)
                        }
                    }
                }
                if !herkunft.fuss.isEmpty {
                    Text(herkunft.fuss)
                        .font(stil.text)
                        .foregroundStyle(stil.tinte)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal, 6)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, stil.rand - 6)
            .padding(.top, 28)
            .padding(.bottom, 24)
            .background {
                GeometryReader { geo in
                    Color.clear.onChange(of: geo.size.height, initial: true) { _, neu in hoehe = max(herkunft.zeilen.count > 3 ? 560 : 200, neu + 20) }
                }
            }
        }
        .scrollBounceBehavior(.basedOnSize)
        .background(stil.grund.ignoresSafeArea())
        .presentationDetents([.height(hoehe), .large])
        .presentationDragIndicator(.visible)
    }
}

/// Die Marke wächst aus der Zahl zum Blatt (Übergang von iOS ab 18, davor das gewöhnliche Blatt; „Bewegung reduzieren“ beachtet iOS selbst).
extension View {
    @ViewBuilder func markenQuelle(_ name: String, in raum: Namespace.ID) -> some View {
        if #available(iOS 18.0, *) { matchedTransitionSource(id: name, in: raum) } else { self }
    }

    @ViewBuilder func markenZiel(_ name: String, in raum: Namespace.ID) -> some View {
        if #available(iOS 18.0, *) { navigationTransition(.zoom(sourceID: name, in: raum)) } else { self }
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
