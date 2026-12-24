import SwiftUI
import PhotoCore

/// Nach dem Fragebogen: Der markierte Kurswert läuft vom Beleg ins Depot, sonst nichts. Der Steuerhinweis zum Land steht im Bereich „Ich“.
struct StartplanView: View {
    let answers: OnboardingAnswers
    let onContinue: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text(T("plan.title"))
                    .font(Stil.schrift(.sora, .semibold, 30, .title))
                    .foregroundStyle(stil.tinte)
                    .nebenbei()
                    .accessibilityAddTraits(.isHeader)
                Text(T("plan.line"))
                    .font(stil.reihe)
                    .foregroundStyle(stil.gedaempft)
                    .textGrenze()
                    .padding(.top, 8)
                BelegWirdDepot().padding(.top, 32)
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, stil.rand)
            .padding(.top, Geraet.klein ? 8 : 24).padding(.bottom, 20)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: 4) {
                Button(T("plan.start.first")) {
                    UserDefaults.standard.set(true, forKey: StartplanView.gleichErfassenKey)
                    onContinue()
                }
                .buttonStyle(HauptTaste())
                .accessibilityIdentifier("firstStatement")
                Button(action: onContinue) {
                    Text(T("plan.start")).font(stil.reiheStark).foregroundStyle(stil.akzent).textGrenze()
                        .frame(maxWidth: .infinity, minHeight: 48).contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, stil.rand)
            .padding(.vertical, 10)
            .background(stil.grund)
        }
        .grundFlaeche()
    }

    /// Merker: nach dem Start gleich „Erfassen“ öffnen.
    static let gleichErfassenKey = "depot.gleichErfassen"
}

/// Das Band von einer Zeile des Belegs um die Blätter herum bis unter ihr Ziel: eine einzige gefüllte Form ohne Naht und Überdeckung.
/// Die Vorgaben gehören zum Startplan; die Begrüßung misst ihre Zeilen selbst.
struct Belegband: Shape {
    /// Oben liegt es hinter der ganzen Zeile (22 hoch), ab der Kurve ist es so breit wie der Strich unter dem Ziel.
    var oben = (53.0, 75.0), senkrecht = (339.0, 353.0), unten = (193.0, 207.0)
    /// Linker Anfang oben und linkes Ende unten.
    var links = 10.0, linksUnten = 10.0
    var aussen = 24.0, innen = 10.0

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
private struct BandWeg: Shape {
    var band = Belegband()

    func path(in rect: CGRect) -> Path {
        func punkt(_ x: Double, _ y: Double) -> CGPoint { CGPoint(x: rect.minX + CGFloat(x), y: rect.minY + CGFloat(y)) }
        let oben = (band.oben.0 + band.oben.1) / 2, unten = (band.unten.0 + band.unten.1) / 2, x = (band.senkrecht.0 + band.senkrecht.1) / 2
        var p = Path()
        p.addLines([punkt(band.links - 6, oben), punkt(x, oben), punkt(x, unten), punkt(band.linksUnten - 6, unten)])
        return p
    }
}

/// Zwei Blätter: oben der Beleg, unten „Ihr Depot“. Reihenfolge: Flächen, Band, Ränder, Text.
struct BelegWirdDepot: View {
    @State private var gezogen: CGFloat = 0
    @Environment(\.accessibilityReduceMotion) private var ruhig

    private static var massstab: CGFloat { min(1, (UIScreen.main.bounds.width - 2 * stil.rand) / 353) }
    private static let breite: CGFloat = 331, beleg: CGFloat = 92, depotOben: CGFloat = 128, depot: CGFloat = 100

    var body: some View {
        ZStack(alignment: .topLeading) {
            flaeche(Self.beleg)
            flaeche(Self.depot).offset(y: Self.depotOben)
            Belegband().fill(stil.markeFlaeche)
                .mask { BandWeg().trim(from: 0, to: gezogen).stroke(style: StrokeStyle(lineWidth: 30, lineJoin: .miter)) }
            rand(Self.beleg)
            rand(Self.depot).offset(y: Self.depotOben)
            zeile(T("booking.buy"), Beispielbeleg.tag, stark: false).offset(y: 17)
            zeile(T("field.amount"), Beispielbeleg.kurswert.geldImmer, stark: true).offset(y: 55)
            zeile(T("plan.depot"), "", stark: false).offset(y: 143)
            Text(Beispielbeleg.kurswert.geldImmer).font(stil.depotwert).monospacedDigit().foregroundStyle(stil.tinte)
                .lineLimit(1).fixedSize().offset(x: 16, y: 163)
        }
        .frame(width: 353, height: 230, alignment: .topLeading)
        // Auf schmalen iPhones etwas kleiner, sonst schöbe das Bild die ganze Seite aus ihrem Rand.
        .scaleEffect(Self.massstab, anchor: .topLeading)
        .frame(width: 353 * Self.massstab, height: 230 * Self.massstab, alignment: .topLeading)
        // Ein Bild mit festen Maßen: Die Schrift darin wächst nicht mit.
        .dynamicTypeSize(.large)
        .accessibilityHidden(true)
        .task {
            guard !ruhig, !Foto.an else {
                gezogen = 1
                return
            }
            withAnimation(.easeInOut(duration: 0.9).delay(0.2)) { gezogen = 1 }
        }
    }

    private func flaeche(_ hoehe: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: stil.radiusPapier, style: .continuous).fill(stil.papier).frame(width: Self.breite, height: hoehe)
    }

    private func rand(_ hoehe: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: stil.radiusPapier, style: .continuous).strokeBorder(stil.papierRand, lineWidth: 1)
            .frame(width: Self.breite, height: hoehe)
    }

    private func zeile(_ links: String, _ rechts: String, stark: Bool) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text(links).lineLimit(1)
            Spacer(minLength: 0)
            Text(rechts).monospacedDigit().fixedSize()
        }
        .font(stark ? stil.zeileStark : stil.zeile)
        .foregroundStyle(stark ? stil.tinte : stil.gedaempft)
        .frame(width: Self.breite - 32)
        .offset(x: 16)
    }
}

/// Lage von Beleg, erklärter Zeile und Frage auf der Begrüßung.
private enum Musterstelle: Hashable { case beleg, zeile, frage }

private struct Musteranker: PreferenceKey {
    static let defaultValue: [Musterstelle: Anchor<CGRect>] = [:]
    static func reduce(value: inout [Musterstelle: Anchor<CGRect>], nextValue: () -> [Musterstelle: Anchor<CGRect>]) {
        value.merge(nextValue()) { $1 }
    }
}

/// Der Beispielbeleg und die Frage zu seiner markierten Zeile, verbunden durch das Band. Ab den Bedienungshilfen-Größen stehen nur die zwei
/// Zeilen da, um die es geht, mit dem gewöhnlichen Marker: So bleibt die Frage ohne Rollen zu sehen.
struct MusterBeleg: View {
    @State private var gezogen: CGFloat = 0
    @Environment(\.dynamicTypeSize) private var schriftgroesse
    @Environment(\.accessibilityReduceMotion) private var ruhig

    /// So viel Platz bleibt rechts neben Beleg und Frage für das Band.
    static let platz: CGFloat = 32

    private var gross: Bool { schriftgroesse.isAccessibilitySize }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Group {
                if gross { kurz } else { ganz }
            }
            .accessibilityHidden(true)
            Text(T("glossary.own.fee.q", Beispielbeleg.gebuehr.geldImmer))
                .font(stil.kopf)
                .foregroundStyle(stil.tinte)
                .fixedSize(horizontal: false, vertical: true)
                .nebenbei()
                .anchorPreference(key: Musteranker.self, value: .bounds) { [.frage: $0] }
                .padding(.trailing, gross ? 0 : Self.platz)
                .padding(.top, gross ? 16 : 40)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .backgroundPreferenceValue(Musteranker.self) { anker in
            GeometryReader { geo in
                if let beleg = anker[.beleg], let zeile = anker[.zeile], let frage = anker[.frage] {
                    MusterBand(beleg: geo[beleg], zeile: geo[zeile], frage: geo[frage], rand: geo.size.width, gezogen: gezogen)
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

    private var ganz: some View {
        VStack(spacing: 0) {
            PapierZeile(links: T("booking.buy"), rechts: Beispielbeleg.tag, blass: true)
            PapierZeile(links: T("field.pieces"), rechts: Beispielbeleg.stueck.eingabe, blass: true)
            PapierZeile(links: T("field.price"), rechts: Beispielbeleg.kurs.geldImmer, blass: true)
            PapierZeile(links: T("field.amount"), rechts: Beispielbeleg.kurswert.geldImmer, blass: true)
            PapierZeile(links: T("glossary.orderfee.t"), rechts: Beispielbeleg.gebuehr.geldImmer, markiert: true, ohneMarke: true)
                .anchorPreference(key: Musteranker.self, value: .bounds) { [.zeile: $0] }
        }
        .padding(.vertical, 14)
        .transformAnchorPreference(key: Musteranker.self, value: .bounds) { $0[.beleg] = $1 }
        .padding(.trailing, Self.platz)
    }

    private var kurz: some View {
        // Die Zeilen bringen je 9 Luft mit; zusammen stehen sie 12 auseinander.
        VStack(spacing: -6) {
            PapierZeile(links: T("field.amount"), rechts: Beispielbeleg.kurswert.geldImmer, blass: true)
            PapierZeile(links: T("glossary.orderfee.t"), rechts: Beispielbeleg.gebuehr.geldImmer, markiert: true)
        }
        .padding(.vertical, 4)
        .papier()
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }
}

/// Hinter Beleg und Frage: Fläche des Belegs, das Band, der Rand.
private struct MusterBand: View {
    let beleg, zeile, frage: CGRect
    let rand: CGFloat
    let gezogen: CGFloat
    /// Schriftgröße der Frage: Daraus ergibt sich ihre Grundlinie.
    @ScaledMetric(relativeTo: .title2) private var schrift: CGFloat = 22

    private var band: Belegband {
        // Die Zeile bringt oben und unten 9 Luft mit, der Marker steht 2 über den Text hinaus.
        let rechts = Double(rand), grundlinie = Double(frage.maxY - schrift * 0.29)
        return Belegband(oben: (Double(zeile.minY) + 7, Double(zeile.maxY) - 7), senkrecht: (rechts - 14, rechts), unten: (grundlinie - 10, grundlinie + 4),
                         links: Double(zeile.minX) + 10, linksUnten: Double(frage.minX) - 5, aussen: 20, innen: 6)
    }

    var body: some View {
        let form = RoundedRectangle(cornerRadius: stil.radiusPapier, style: .continuous)
        let breite = max(30, zeile.height - 6)
        return ZStack(alignment: .topLeading) {
            form.fill(stil.papier).frame(width: beleg.width, height: beleg.height).offset(x: beleg.minX, y: beleg.minY)
            band.fill(stil.markeBand)
                .mask { BandWeg(band: band).trim(from: 0, to: gezogen).stroke(style: StrokeStyle(lineWidth: breite, lineJoin: .miter)) }
            form.strokeBorder(stil.papierRand, lineWidth: 1).frame(width: beleg.width, height: beleg.height).offset(x: beleg.minX, y: beleg.minY)
        }
    }
}

/// Noch kein Beleg: ein leeres, gestricheltes Blatt; der Marker liegt schon auf der Zeile, die gebraucht wird.
struct LeererBeleg: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ForEach(["field.pieces", "field.price", "field.amount", "field.fees"], id: \.self) { wort in
                PapierZeile(links: T(wort), rechts: "", markiert: wort == "field.amount", leer: true)
            }
        }
        .padding(.vertical, 14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(RoundedRectangle(cornerRadius: stil.radiusPapier, style: .continuous)
            .strokeBorder(stil.leerWort, style: StrokeStyle(lineWidth: 1, dash: [3, 3])))
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .accessibilityHidden(true)
    }
}
