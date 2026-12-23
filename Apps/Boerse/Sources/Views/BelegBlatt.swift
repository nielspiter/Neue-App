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
    /// Überschrift des Blatts, z. B. „Kauf vom 18.11.2026“.
    var titel: String? = nil
    /// Kleine Zeile darunter: Wertpapier oder Stand der Kurse.
    var kopf: String? = nil
    /// Die Zeile, in der genau diese Zahl steht.
    var markiert: Int?
    var fuss = ""
    /// Vor dieser Zeile steht eine Linie wie unter einer Rechnung.
    var summenlinie: Int? = nil
    /// Wie sich die markierte Zahl ergibt, z. B. „5 × 126,10 € = 630,50 €“.
    var rechnung: String? = nil

    /// Herkunft eines Betrags aus einer Buchung. Handeingaben und alte Belege ohne gespeicherte Zeilen bekommen nie ein nachgemachtes Papier.
    static func von(_ buchung: Buchung, wert: Double) -> Herkunft {
        let tag = buchung.datum.local(date: .numeric, time: .omitted)
        let name: String? = buchung.name.isEmpty ? nil : buchung.name
        guard buchung.quelle == .dokument else { return Herkunft(titel: buchung.art.titel, kopf: name, fuss: T("source.hand", tag)) }
        let texte = buchung.belegZeilen.components(separatedBy: "\n").filter { !$0.isEmpty }
        guard !texte.isEmpty else { return Herkunft(titel: buchung.art.titel, kopf: name, fuss: T("source.old", buchung.art.titel, tag)) }
        return Herkunft(zeilen: texte.map(teile), titel: T(buchung.beispiel ? "source.demo" : "source.from", buchung.art.titel, tag), kopf: name,
                        markiert: index(von: wert, in: texte), rechnung: rechnung(buchung, wert: wert))
    }

    /// Nur wenn die gezeigte Zahl wirklich Stück × Kurs ist; gerundete oder umgerechnete Beträge bekommen keine Rechnung.
    static func rechnung(_ buchung: Buchung, wert: Double) -> String? {
        guard buchung.stueck > 0, buchung.kurs > 0, abs(buchung.betrag - wert) < 0.005,
              abs(buchung.stueck * buchung.kurs - wert) < 0.005 else { return nil }
        let kurs = (buchung.kurs * 100).rounded() / 100
        // Ein Kurs mit mehr als zwei Nachkommastellen sähe als „126,10 €“ falsch aus.
        guard abs(kurs - buchung.kurs) < 0.000_01 else { return nil }
        return buchung.stueck.eingabe + " × " + kurs.geld + " = " + wert.geld
    }

    /// Der Depotwert steht auf keinem Beleg: gezeigt wird die Rechnung Stück × Kurs je Position.
    static func summe(_ positionen: [Position]) -> Herkunft {
        let sortiert = positionen.sorted { $0.wert > $1.wert }
        // Der Stand steht einmal oben; nur wo er abweicht, noch einmal in der Zeile.
        let tage = sortiert.map { $0.kursStand.local(date: .numeric, time: .omitted) }
        let stand = Dictionary(grouping: tage) { $0 }.max { ($0.value.count, $0.key) < ($1.value.count, $1.key) }?.key ?? ""
        let namen = Depotblatt.namen(sortiert)
        var zeilen = zip(sortiert, tage).map { p, tag in
            Zeile(links: namen[p.isin.uppercased()] ?? p.name, rechts: p.wert.geld, klein: p.stueck.eingabe + " × " + p.letzterKurs.geld + (tag == stand ? "" : "\u{00A0}· " + tag))
        }
        zeilen.append(Zeile(links: T("depot.value.title"), rechts: positionen.reduce(0) { $0 + $1.wert }.geld))
        return Herkunft(zeilen: zeilen, titel: T("depot.value.title"), kopf: stand.isEmpty ? nil : T("source.asof", stand), markiert: zeilen.count - 1,
                        summenlinie: zeilen.count - 1)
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

/// Eine Zeile des Papiers; die gesuchte trägt den Marker, das Markenzeichen von Belego. Beträge stehen immer rechts untereinander.
struct PapierZeile: View {
    let links: String
    let rechts: String
    var klein: String? = nil
    var markiert = false
    var blass = false
    /// Formular ohne Werte.
    var leer = false
    @Environment(\.dynamicTypeSize) private var schriftgroesse

    var body: some View {
        Group {
            if schriftgroesse.isAccessibilitySize {
                VStack(alignment: .leading, spacing: 2) { beschriftung; betrag.fixedSize(horizontal: false, vertical: true) }
                    .frame(maxWidth: .infinity, alignment: .leading)
            } else if rechts.count <= 18 {
                // Bricht die Beschriftung der markierten Zeile um, steht der Betrag mit ihrer letzten Zeile auf dem Strich.
                HStack(alignment: markiert ? .lastTextBaseline : .firstTextBaseline, spacing: 12) { beschriftung; Spacer(minLength: 0); betrag.lineLimit(1).fixedSize() }
            } else {
                // Lange Angaben vom Beleg (Kennung, ganzer Satz): darunter, wenn sie daneben nicht passen.
                ViewThatFits(in: .horizontal) {
                    HStack(alignment: .firstTextBaseline, spacing: 12) { beschriftung; Spacer(minLength: 0); betrag.fixedSize() }
                    VStack(alignment: .leading, spacing: 2) { beschriftung; betrag.fixedSize(horizontal: false, vertical: true) }
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
        }
        .foregroundStyle(leer ? stil.leerWort : blass ? stil.gedaempft : stil.tinte)
        // Der Strich liegt an der Grundlinie auf dem Papier, je Seite 5 länger als der Text.
        .background(alignment: Alignment(horizontal: .center, vertical: .lastTextBaseline)) {
            if markiert {
                MarkenZug().padding(.horizontal, -Markerlage.ueberstand).alignmentGuide(.lastTextBaseline) { $0[.bottom] - 1 }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 9)
    }

    private var beschriftung: some View {
        VStack(alignment: .leading, spacing: 2) {
            // Lange Fondsnamen brechen um, damit die Anteilsklasse am Ende lesbar bleibt.
            Text(links).fixedSize(horizontal: false, vertical: true)
            if let klein { Text(klein).font(stil.notiz).monospacedDigit().foregroundStyle(stil.gedaempft).nebenbei() }
        }
        .font(markiert ? stil.zeileStark : stil.zeile)
    }

    private var betrag: some View { Text(rechts).font(markiert ? stil.zeileStark : stil.zeile).monospacedDigit() }
}

/// Der Marker einer Zeile wird von links nach rechts gezogen, 6 hoch. „Bewegung reduzieren“: nur einblenden.
struct MarkenZug: View {
    @State private var da = false
    @ScaledMetric(relativeTo: .subheadline) private var dicke: CGFloat = 6
    @Environment(\.accessibilityReduceMotion) private var ruhig

    var body: some View {
        Markerstrich().fill(stil.markeFlaeche)
            .frame(height: dicke)
            .scaleEffect(x: da || ruhig ? 1 : 0.02, anchor: .leading)
            .opacity(da ? 1 : 0)
            .onAppear { withAnimation(ruhig ? .easeOut(duration: 0.2) : .easeOut(duration: 0.45).delay(0.15)) { da = true } }
            .accessibilityHidden(true)
    }
}

/// „Belegzeile“: Tipp auf einen Betrag öffnet von unten den Ausschnitt, aus dem er stammt.
/// Das Blatt ist so hoch wie sein Inhalt, damit nichts angeschnitten beginnt.
struct BelegBlatt: View {
    let herkunft: Herkunft
    @State private var hoehe: CGFloat

    init(herkunft: Herkunft) {
        self.herkunft = herkunft
        _hoehe = State(initialValue: herkunft.zeilen.isEmpty ? 220 : 200 + CGFloat(herkunft.zeilen.count) * 40)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                if herkunft.titel != nil || herkunft.kopf != nil {
                    VStack(alignment: .leading, spacing: 4) {
                        if let titel = herkunft.titel {
                            Text(titel).font(stil.kopf).nebenbei().foregroundStyle(stil.tinte)
                                .accessibilityAddTraits(.isHeader)
                        }
                        if let kopf = herkunft.kopf { Text(kopf).font(stil.zeile).foregroundStyle(stil.gedaempft).nebenbei() }
                    }
                    .fixedSize(horizontal: false, vertical: true)
                }
                if !herkunft.zeilen.isEmpty {
                    VStack(alignment: .leading, spacing: 0) {
                        ForEach(Array(herkunft.zeilen.enumerated()), id: \.offset) { index, zeile in
                            if index == herkunft.summenlinie { Linie(farbe: stil.blattRand).padding(.horizontal, 16).padding(.vertical, 4) }
                            PapierZeile(links: zeile.links,
                                        // „Beträge ausblenden“ gilt auch hier.
                                        rechts: BetraegeAusblenden.aktiv && !zeile.rechts.isEmpty ? BetraegeAusblenden.platzhalter : zeile.rechts,
                                        klein: zeile.klein,
                                        markiert: index == herkunft.markiert,
                                        blass: zeile.klein == nil && herkunft.markiert != nil && index != herkunft.markiert)
                        }
                    }
                    .padding(.vertical, 8)
                    .papier(imBlatt: true)
                }
                if let rechnung = herkunft.rechnung, !BetraegeAusblenden.aktiv {
                    Text(rechnung).font(stil.abschnitt).monospacedDigit().foregroundStyle(stil.tinte).fixedSize(horizontal: false, vertical: true)
                }
                if !herkunft.fuss.isEmpty {
                    Text(herkunft.fuss).font(stil.text).foregroundStyle(stil.tinte).fixedSize(horizontal: false, vertical: true)
                }
            }
            .textGrenze()
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, stil.rand)
            .padding(.top, 34)
            .padding(.bottom, 16)
            .background {
                GeometryReader { geo in
                    Color.clear.onChange(of: geo.size.height, initial: true) { _, neu in hoehe = max(180, neu) }
                }
            }
        }
        .scrollBounceBehavior(.basedOnSize)
        .background(stil.blattGrund.ignoresSafeArea())
        .presentationDetents([.height(hoehe), .large])
        .presentationDragIndicator(.visible)
    }
}

/// Der Strich wächst zum Blatt (Übergang von iOS ab 18, davor das gewöhnliche Blatt; „Bewegung reduzieren“ beachtet iOS selbst).
extension View {
    @ViewBuilder func markenQuelle(_ name: String?, in raum: Namespace.ID?) -> some View {
        if #available(iOS 18.0, *), let name, let raum { matchedTransitionSource(id: name, in: raum) } else { self }
    }

    @ViewBuilder func markenZiel(_ name: String, in raum: Namespace.ID) -> some View {
        if #available(iOS 18.0, *) { navigationTransition(.zoom(sourceID: name, in: raum)) } else { self }
    }
}

extension View {
    /// Macht einen Betrag antippbar: zeigt, aus welchem Beleg er stammt.
    func herkunftAntippbar(hinweis: String = T("source.hint"), _ aktion: @escaping () -> Void) -> some View {
        Button(action: aktion) { contentShape(Rectangle()) }
            .buttonStyle(.plain)
            .accessibilityHint(hinweis)
    }
}
