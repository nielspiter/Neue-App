import SwiftUI
import PhotoCore

/// Nach dem Fragebogen: Der markierte Kurswert läuft vom Beleg ins Depot. Der Steuerhinweis zum Land steht im Bereich „Ich“.
struct StartplanView: View {
    let answers: OnboardingAnswers
    let onContinue: () -> Void

    var body: some View {
        RollSeite {
            VStack(alignment: .leading, spacing: 0) {
                Titel(T("plan.title"))
                Text(T("plan.line"))
                    .font(stil.reihe)
                    .foregroundStyle(stil.gedaempft)
                    .textGrenze()
                    .padding(.top, 8)
                BelegWirdDepot().padding(.top, Geraet.klein ? 20 : 32)
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, stil.rand)
            .padding(.top, Geraet.klein ? 12 : 24).padding(.bottom, 20)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            VStack(spacing: 0) {
                Button(T("plan.start.first")) {
                    UserDefaults.standard.set(true, forKey: StartplanView.gleichErfassenKey)
                    onContinue()
                }
                .buttonStyle(HauptTaste())
                .accessibilityIdentifier("firstStatement")
                Button(action: onContinue) {
                    Text(T("plan.start")).font(stil.reiheStark).foregroundStyle(stil.akzent)
                        .frame(maxWidth: .infinity, minHeight: 48).contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            .seitenFuss(linie: false)
        }
        .grundFlaeche()
        .fotoBreite()
    }

    /// Merker: nach dem Start gleich „Erfassen“ öffnen.
    static let gleichErfassenKey = "depot.gleichErfassen"
}

/// Das Band von einer Zeile des Belegs um die Blätter herum bis unter ihr Ziel: eine einzige gefüllte Form ohne Naht und Überdeckung.
/// Eine Form für alle Orte: senkrecht 14 breit, außen mit 16, innen mit 6 gerundet. Die Vorgaben gehören zum Startplan.
struct Belegband: Shape {
    /// Oben liegt es hinter der ganzen Zeile (24 hoch), ab der Kurve ist es so breit wie der Strich unter dem Ziel.
    var oben = (127.0, 151.0), senkrecht = (339.0, 353.0), unten = (268.0, 282.0)
    /// Linker Anfang oben und linkes Ende unten.
    var links = 11.0, linksUnten = 11.0
    var aussen = 16.0, innen = 6.0

    /// So breit muss der Pinsel sein, der es aufdeckt.
    var breite: CGFloat { CGFloat(max(30, oben.1 - oben.0 + 6, unten.1 - unten.0 + 6)) }

    /// Das schmale Band im Seitenrand: 12 breit, 4 neben den Blättern, deren rechte Kante bei `rand` liegt. Es überdeckt nie Text.
    static func imRand(von zeile: CGRect, nach ziel: CGRect, rand: CGFloat) -> Belegband {
        let rechts = Double(rand) + 16
        return Belegband(oben: (Double(zeile.minY), Double(zeile.maxY)), senkrecht: (rechts - 12, rechts), unten: (Double(ziel.minY), Double(ziel.maxY)),
                         links: Double(zeile.minX), linksUnten: Double(ziel.minX), aussen: 12, innen: 4)
    }

    /// Neben schmaleren Blättern, die rechts Platz lassen: Seine Außenkante liegt bei `aussen`.
    static func neben(von zeile: CGRect, nach ziel: CGRect, aussen: CGFloat, breite: CGFloat) -> Belegband {
        let schmal = breite < 14
        return Belegband(oben: (Double(zeile.minY), Double(zeile.maxY)), senkrecht: (Double(aussen - breite), Double(aussen)), unten: (Double(ziel.minY), Double(ziel.maxY)),
                         links: Double(zeile.minX), linksUnten: Double(ziel.minX), aussen: schmal ? 12 : 16, innen: schmal ? 4 : 6)
    }

    func path(in rect: CGRect) -> Path {
        let (o1, o2) = oben, (s1, s2) = senkrecht, (u1, u2) = unten
        let neigung = Double(Markerstrich.neigung)
        func punkt(_ x: Double, _ y: Double) -> CGPoint { CGPoint(x: rect.minX + CGFloat(x), y: rect.minY + CGFloat(y)) }
        var p = Path()
        p.move(to: punkt(links + (o2 - o1) * neigung, o1))
        p.addArc(tangent1End: punkt(s2, o1), tangent2End: punkt(s2, u2), radius: CGFloat(aussen))
        p.addArc(tangent1End: punkt(s2, u2), tangent2End: punkt(linksUnten, u2), radius: CGFloat(aussen))
        p.addLine(to: punkt(linksUnten, u2))
        p.addLine(to: punkt(linksUnten + (u2 - u1) * neigung, u1))
        p.addArc(tangent1End: punkt(s1, u1), tangent2End: punkt(s1, o2), radius: CGFloat(innen))
        p.addArc(tangent1End: punkt(s1, o2), tangent2End: punkt(links, o2), radius: CGFloat(innen))
        p.addLine(to: punkt(links, o2))
        p.closeSubpath()
        return p
    }
}

/// Mittellinie des Bands, an der es sich einmal entlangzieht.
struct BandWeg: Shape {
    var band = Belegband()

    func path(in rect: CGRect) -> Path {
        func punkt(_ x: Double, _ y: Double) -> CGPoint { CGPoint(x: rect.minX + CGFloat(x), y: rect.minY + CGFloat(y)) }
        let oben = (band.oben.0 + band.oben.1) / 2, unten = (band.unten.0 + band.unten.1) / 2, x = (band.senkrecht.0 + band.senkrecht.1) / 2
        var p = Path()
        p.addLines([punkt(band.links - 6, oben), punkt(x, oben), punkt(x, unten), punkt(band.linksUnten - 6, unten)])
        return p
    }
}

/// Blätter und das Band zwischen ihnen, von hinten nach vorn: Flächen, Ränder, Band. So läuft keine Linie durch das Band. Der Text liegt darüber.
struct Blattband: View {
    let blaetter: [CGRect]
    let band: Belegband?
    /// Wie weit das Band gezogen ist (0 bis 1).
    var gezogen: CGFloat = 1

    var body: some View {
        let form = RoundedRectangle(cornerRadius: stil.radiusPapier, style: .continuous)
        return ZStack(alignment: .topLeading) {
            ForEach(Array(blaetter.enumerated()), id: \.offset) { _, r in
                form.fill(stil.papier).overlay(form.strokeBorder(stil.papierRand, lineWidth: 1))
                    .frame(width: r.width, height: r.height).offset(x: r.minX, y: r.minY)
            }
            if let band {
                band.fill(stil.markeBand)
                    .mask { BandWeg(band: band).trim(from: 0, to: gezogen).stroke(style: StrokeStyle(lineWidth: band.breite, lineJoin: .miter)) }
            }
        }
    }
}

/// Zwei Blätter: oben der Beleg, unten „Ihr Depot“ mit der Zeile, die daraus wird. Reihenfolge: Flächen, Ränder, Band, Text.
struct BelegWirdDepot: View {
    /// Feste Maße des Bildes in Punkten; auf niedrigen iPhones nur zwei Zeilen Beleg und keine Position.
    struct Mass: Equatable {
        let zeilen: Int
        let mitPosition: Bool

        static let voll = Mass(zeilen: 4, mitPosition: true), kurz = Mass(zeilen: 2, mitPosition: false)
        static let breite: CGFloat = 353, blatt: CGFloat = 321, reihe: CGFloat = 36

        /// Vier Zeilen zu 36, oben und unten je 13.
        var beleg: CGFloat { CGFloat(zeilen) * Self.reihe + 26 }
        var depotOben: CGFloat { beleg + (mitPosition ? 32 : 24) }
        /// Oberkante der großen Zahl.
        var zahl: CGFloat { depotOben + 36 }
        var depot: CGFloat { mitPosition ? 150 : 106 }
        var hoehe: CGFloat { depotOben + depot }

        /// Vom Kurswert, der letzten Zeile des Belegs, bis unter die große Zahl.
        var band: Belegband {
            let mitte = Double(13 + (CGFloat(zeilen) - 0.5) * Self.reihe), strich = Markerlage.rahmen(zeile: 44 * 1.26, breite: 100)
            return Belegband(oben: (mitte - 12, mitte + 12), unten: (Double(zahl + strich.minY), Double(zahl + strich.maxY)))
        }
    }

    @State private var gezogen: CGFloat = 0
    @Environment(\.accessibilityReduceMotion) private var ruhig
    @Environment(\.dynamicTypeSize) private var schriftgroesse

    private var mass: Mass { Geraet.klein ? .kurz : .voll }
    private var massstab: CGFloat { min(1, (Geraet.breite - 2 * stil.rand) / Mass.breite) }

    var body: some View {
        Group {
            if schriftgroesse.isAccessibilitySize { gross } else { bild }
        }
        .accessibilityHidden(true)
        .task {
            guard !ruhig, !Foto.an else {
                gezogen = 1
                return
            }
            withAnimation(.easeInOut(duration: 0.9).delay(0.2)) { gezogen = 1 }
        }
    }

    private var bild: some View {
        let m = mass
        return ZStack(alignment: .topLeading) {
            flaeche(m.beleg)
            flaeche(m.depot).offset(y: m.depotOben)
            rand(m.beleg)
            rand(m.depot).offset(y: m.depotOben)
            m.band.fill(stil.markeBand)
                .mask { BandWeg(band: m.band).trim(from: 0, to: gezogen).stroke(style: StrokeStyle(lineWidth: 30, lineJoin: .miter)) }
            VStack(spacing: 0) {
                zeile(T("booking.buy"), Beispielbeleg.tag)
                if m.zeilen > 2 {
                    zeile(T("field.pieces"), Beispielbeleg.stueck.eingabe)
                    zeile(T("field.price"), Beispielbeleg.kurs.geldImmer)
                }
                zeile(T("field.amount"), Beispielbeleg.kurswert.geldImmer, stark: true)
            }
            .offset(y: 13)
            VStack(alignment: .leading, spacing: 0) {
                Text(T("plan.depot")).font(stil.zeile).foregroundStyle(stil.gedaempft).frame(height: 18)
                Text(Beispielbeleg.kurswert.geldImmer).font(stil.depotwert).foregroundStyle(stil.tinte).lineLimit(1).fixedSize()
            }
            .offset(x: 17, y: m.depotOben + 18)
            if m.mitPosition {
                Linie().frame(width: Mass.blatt - 34).offset(x: 17, y: m.depotOben + 104)
                position.offset(x: 17, y: m.depotOben + 118)
            }
        }
        .frame(width: Mass.breite, height: m.hoehe, alignment: .topLeading)
        .overlay(alignment: .topTrailing) { BeispielWort().padding(.trailing, Mass.breite - Mass.blatt).offset(y: -20) }
        // Auf schmalen iPhones etwas kleiner, sonst schöbe das Bild die ganze Seite aus ihrem Rand.
        .scaleEffect(massstab, anchor: .topLeading)
        .frame(width: Mass.breite * massstab, height: m.hoehe * massstab, alignment: .topLeading)
        // Ein Bild mit festen Maßen: Die Schrift darin wächst nicht mit.
        .dynamicTypeSize(.large)
    }

    /// Bei sehr großer Schrift nur zwei Zeilen; das Band läuft schmal im Seitenrand.
    private var gross: some View {
        VStack(alignment: .leading, spacing: 0) {
            BeispielWort().nebenbei().padding(.bottom, 4)
            PapierZeile(links: T("field.amount"), rechts: Beispielbeleg.kurswert.geldImmer, markiert: true, ohneMarke: true)
                .anchorPreference(key: Musteranker.self, value: .bounds) { [.zeile: $0] }
                .padding(.vertical, 8)
                .transformAnchorPreference(key: Musteranker.self, value: .bounds) { $0[.beleg] = $1 }
            VStack(alignment: .leading, spacing: 0) {
                Text(T("plan.depot")).font(stil.zeile).foregroundStyle(stil.gedaempft)
                Text(Beispielbeleg.kurswert.geldImmer).font(stil.depotwert).foregroundStyle(stil.tinte).lineLimit(1).minimumScaleFactor(0.4)
                    .anchorPreference(key: Musteranker.self, value: .bounds) { [.zahl: $0] }
            }
            .padding(17)
            .frame(maxWidth: .infinity, alignment: .leading)
            .transformAnchorPreference(key: Musteranker.self, value: .bounds) { $0[.depot] = $1 }
            .padding(.top, 24)
        }
        .nebenbei()
        .backgroundPreferenceValue(Musteranker.self) { anker in
            GeometryReader { geo in
                if let beleg = anker[.beleg], let zeile = anker[.zeile], let depot = anker[.depot], let zahl = anker[.zahl] {
                    let z = geo[zahl]
                    // Die Zeile bringt seitlich 17 und oben und unten 9 Luft mit.
                    let band = Belegband.imRand(von: geo[zeile].insetBy(dx: 11, dy: 6), nach: Markerlage.rahmen(zeile: z.height, breite: z.width).offsetBy(dx: z.minX, dy: z.minY),
                                                rand: geo[depot].maxX)
                    Blattband(blaetter: [geo[beleg], geo[depot]], band: band, gezogen: gezogen)
                }
            }
        }
    }

    private func flaeche(_ hoehe: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: stil.radiusPapier, style: .continuous).fill(stil.papier).frame(width: Mass.blatt, height: hoehe)
    }

    private func rand(_ hoehe: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: stil.radiusPapier, style: .continuous).strokeBorder(stil.papierRand, lineWidth: 1)
            .frame(width: Mass.blatt, height: hoehe)
    }

    private func zeile(_ links: String, _ rechts: String, stark: Bool = false) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text(links).lineLimit(1)
            Spacer(minLength: 0)
            Text(rechts).monospacedDigit().fixedSize()
        }
        .font(stark ? stil.zeileStark : stil.zeile)
        .foregroundStyle(stark ? stil.tinte : stil.gedaempft)
        .padding(.horizontal, 17)
        .frame(width: Mass.blatt, height: Mass.reihe)
    }

    /// „Vanguard FTSE All-World   5 × 126,10 €“: So steht der Beleg gleich im Depot.
    private var position: some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text(Kurzname.teile(Beispielbeleg.name).name.festeStriche).font(stil.zeile).lineLimit(1).minimumScaleFactor(0.8)
            Spacer(minLength: 0)
            Text(Beispielbeleg.stueck.eingabe + " × " + Beispielbeleg.kurs.geldImmer).font(stil.zeileStark).monospacedDigit().fixedSize()
        }
        .foregroundStyle(stil.tinte)
        .frame(width: Mass.blatt - 34)
    }
}

/// Lage von Beleg, erklärter Zeile und Frage.
private enum Musterstelle: Hashable { case beleg, zeile, frage, depot, zahl }

private struct Musteranker: PreferenceKey {
    static let defaultValue: [Musterstelle: Anchor<CGRect>] = [:]
    static func reduce(value: inout [Musterstelle: Anchor<CGRect>], nextValue: () -> [Musterstelle: Anchor<CGRect>]) {
        value.merge(nextValue()) { $1 }
    }
}

/// Begrüßung: der Beispielbeleg und die Frage zu seiner Gebühr.
struct MusterBeleg: View {
    private static var zeilen: [Herkunft.Zeile] {
        let kauf = Herkunft.Zeile(links: T("booking.buy"), rechts: Beispielbeleg.tag)
        let wert = Herkunft.Zeile(links: T("field.amount"), rechts: Beispielbeleg.kurswert.geldImmer)
        let gebuehr = Herkunft.Zeile(links: T("glossary.orderfee.t"), rechts: Beispielbeleg.gebuehr.geldImmer)
        guard !Geraet.klein else { return [kauf, wert, gebuehr] }
        return [kauf, Herkunft.Zeile(links: T("field.pieces"), rechts: Beispielbeleg.stueck.eingabe),
                Herkunft.Zeile(links: T("field.price"), rechts: Beispielbeleg.kurs.geldImmer), wert, gebuehr]
    }

    var body: some View {
        let zeilen = Self.zeilen
        BelegFrage(zeilen: zeilen, markiert: zeilen.count - 1, frage: T("glossary.own.fee.q", Beispielbeleg.gebuehr.geldImmer), beispiel: true, weit: true)
    }
}

/// Ein Beleg und die Frage zu seiner markierten Zeile, verbunden durch das Band: der Beispielbeleg auf der Begrüßung, der eigene in „Wissen“.
/// Ab den Bedienungshilfen-Größen stehen nur zwei Zeilen da (das Beispiel auf dem kleinen iPhone: eine), und das Band läuft schmal im Seitenrand: So bleibt die Frage ohne Rollen zu sehen.
struct BelegFrage: View {
    let zeilen: [Herkunft.Zeile]
    let markiert: Int
    let frage: String
    /// Nicht der eigene Beleg: Das steht klein darüber, VoiceOver liest nur Frage und Antwort.
    var beispiel = false
    /// Größere Zeilen und Frage: Auf der Begrüßung ist der Beleg das Bild der Seite.
    var weit = false
    /// Öffnet den ganzen Beleg.
    var tippen: (() -> Void)?

    @State private var gezogen: CGFloat = 0
    @Environment(\.dynamicTypeSize) private var schriftgroesse
    @Environment(\.accessibilityReduceMotion) private var ruhig

    /// So viel Platz bleibt rechts neben Beleg und Frage für das Band.
    static let platz: CGFloat = 32

    private var gross: Bool { schriftgroesse.isAccessibilitySize }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Group {
                if let tippen { blatt.herkunftAntippbar(tippen) } else { blatt }
            }
            .accessibilityHidden(beispiel)
            Titel(frage, rang: weit && !gross ? .frage : .abschnitt)
                .anchorPreference(key: Musteranker.self, value: .bounds) { [.frage: $0] }
                .padding(.trailing, gross ? 0 : Self.platz)
                .padding(.top, gross ? 16 : Geraet.klein ? 24 : 40)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .backgroundPreferenceValue(Musteranker.self) { anker in
            GeometryReader { geo in
                if let beleg = anker[.beleg], let zeile = anker[.zeile], let frage = anker[.frage] {
                    MusterBand(beleg: geo[beleg], zeile: geo[zeile], frage: geo[frage], rand: geo.size.width, imRand: gross, weit: weit && !gross, gezogen: gezogen)
                        .nebenbei()
                }
            }
            .accessibilityHidden(true)
        }
        .task {
            guard !ruhig, !Foto.an else {
                gezogen = 1
                return
            }
            withAnimation(.easeInOut(duration: 0.6).delay(0.2)) { gezogen = 1 }
        }
    }

    @ViewBuilder
    private var blatt: some View {
        if gross { kurz } else { ganz }
    }

    private var ganz: some View {
        VStack(spacing: 0) {
            ForEach(Array(zeilen.enumerated()), id: \.offset) { i, zeile in
                if i == markiert {
                    PapierZeile(links: zeile.links, rechts: zeile.rechts, markiert: true, ohneMarke: true, weit: weit)
                        .anchorPreference(key: Musteranker.self, value: .bounds) { [.zeile: $0] }
                } else {
                    PapierZeile(links: zeile.links, rechts: zeile.rechts, blass: true, weit: weit)
                }
            }
        }
        .padding(.vertical, zeilen.count > 3 ? 13 : 9)
        .transformAnchorPreference(key: Musteranker.self, value: .bounds) { $0[.beleg] = $1 }
        .overlay(alignment: .topTrailing) { if beispiel { BeispielWort().offset(y: -20) } }
        .padding(.trailing, Self.platz)
    }

    /// Die erklärte Zeile und die davor; beim Beispiel auf dem kleinen iPhone nur die erklärte, sonst fiele die Frage unter den Fuß.
    private var kurz: some View {
        // Die Zeilen bringen je 9 Luft mit; zusammen stehen sie 12 auseinander.
        VStack(alignment: .leading, spacing: -6) {
            if beispiel { BeispielWort().padding(.horizontal, 17).padding(.top, 8) }
            ForEach(Array(zeilen.enumerated()).filter { $0.offset == markiert || ($0.offset == markiert - 1 && !(beispiel && Geraet.klein)) }, id: \.offset) { i, zeile in
                if i == markiert {
                    PapierZeile(links: zeile.links, rechts: zeile.rechts, markiert: true, ohneMarke: true)
                        .anchorPreference(key: Musteranker.self, value: .bounds) { [.zeile: $0] }
                } else {
                    PapierZeile(links: zeile.links, rechts: zeile.rechts, blass: true)
                }
            }
        }
        .padding(.vertical, 4)
        .frame(maxWidth: .infinity, alignment: .leading)
        .transformAnchorPreference(key: Musteranker.self, value: .bounds) { $0[.beleg] = $1 }
        .nebenbei()
    }
}

/// Hinter Beleg und Frage: Fläche und Rand des Belegs, das Band.
private struct MusterBand: View {
    let beleg, zeile, frage: CGRect
    let rand: CGFloat
    /// Größte Schrift: Beleg und Frage brauchen die ganze Breite, das Band läuft im Seitenrand.
    let imRand: Bool
    let weit: Bool
    let gezogen: CGFloat
    /// Schriftgröße der Frage: Daraus ergibt sich ihre Grundlinie.
    @ScaledMetric(relativeTo: .title2) private var schrift: CGFloat = 22

    private var band: Belegband {
        // Der Marker steht 3 über den Text der Zeile hinaus.
        let luft = Double(PapierZeile.luft(weit: weit)) - 3
        let rechts = Double(rand), grundlinie = Double(frage.maxY - schrift * (weit ? 26.0 / 22 : 1) * 0.29)
        if imRand {
            let strich = CGRect(x: frage.minX - 6, y: CGFloat(grundlinie) - 10, width: frage.width + 6, height: 14)
            return .imRand(von: zeile.insetBy(dx: 11, dy: 6), nach: strich, rand: rand)
        }
        return Belegband(oben: (Double(zeile.minY) + luft, Double(zeile.maxY) - luft), senkrecht: (rechts - 14, rechts), unten: (grundlinie - 10, grundlinie + 4),
                         links: Double(zeile.minX) + 11, linksUnten: Double(frage.minX) - 6)
    }

    var body: some View { Blattband(blaetter: [beleg], band: band, gezogen: gezogen) }
}

/// Noch kein Beleg: ein leeres, gestricheltes Blatt; der Marker liegt schon auf der Zeile, die gebraucht wird.
struct LeererBeleg: View {
    @Environment(\.dynamicTypeSize) private var schriftgroesse

    private var worte: [String] {
        if schriftgroesse.isAccessibilitySize { return ["field.amount"] }
        return Geraet.klein ? ["field.pieces", "field.amount", "field.fees"] : ["field.pieces", "field.price", "field.amount", "field.fees"]
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            ForEach(worte, id: \.self) { wort in
                PapierZeile(links: T(wort), rechts: "", markiert: wort == "field.amount", leer: true)
            }
        }
        .padding(.vertical, schriftgroesse.isAccessibilitySize ? 8 : 14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(RoundedRectangle(cornerRadius: stil.radiusPapier, style: .continuous)
            .strokeBorder(stil.leerWort, style: StrokeStyle(lineWidth: 1, dash: [3, 3])))
        .nebenbei()
        .accessibilityHidden(true)
    }
}
