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

/// Das Band von „Kurswert“ um die Blätter herum bis unter die Zahl: eine einzige gefüllte Form ohne Naht und Überdeckung.
struct Belegband: Shape {
    /// Oben liegt es hinter der ganzen Zeile „Kurswert“ (22 hoch), ab der Kurve ist es so breit wie der Strich unter der großen Zahl.
    static let oben = (53.0, 75.0), senkrecht = (339.0, 353.0), unten = (193.0, 207.0), links = 10.0
    static let aussen = 24.0, innen = 10.0

    func path(in rect: CGRect) -> Path {
        let (o1, o2) = Self.oben, (s1, s2) = Self.senkrecht, (u1, u2) = Self.unten
        let neigung = Double(Markerstrich.neigung)
        func punkt(_ x: Double, _ y: Double) -> CGPoint { CGPoint(x: rect.minX + CGFloat(x), y: rect.minY + CGFloat(y)) }
        var p = Path()
        p.move(to: punkt(Self.links + (o2 - o1) * neigung, o1))
        p.addArc(tangent1End: punkt(s2, o1), tangent2End: punkt(s2, u2), radius: Self.aussen)
        p.addArc(tangent1End: punkt(s2, u2), tangent2End: punkt(Self.links, u2), radius: Self.aussen)
        p.addLine(to: punkt(Self.links, u2))
        p.addLine(to: punkt(Self.links + (u2 - u1) * neigung, u1))
        p.addArc(tangent1End: punkt(s1, u1), tangent2End: punkt(s1, o2), radius: Self.innen)
        p.addArc(tangent1End: punkt(s1, o2), tangent2End: punkt(Self.links, o2), radius: Self.innen)
        p.addLine(to: punkt(Self.links, o2))
        p.closeSubpath()
        return p
    }
}

/// Mittellinie des Bands, an der es sich einmal entlangzieht.
private struct BandWeg: Shape {
    func path(in rect: CGRect) -> Path {
        func punkt(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: rect.minX + x, y: rect.minY + y) }
        var p = Path()
        p.addLines([punkt(4, 64), punkt(346, 64), punkt(346, 200), punkt(4, 200)])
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

/// Der Beispielbeleg mit fünf Zeilen; markiert ist die, deren Erklärung darunter steht.
struct MusterBeleg: View {
    var body: some View {
        VStack(spacing: 0) {
            PapierZeile(links: T("booking.buy"), rechts: Beispielbeleg.tag, blass: true)
            PapierZeile(links: T("field.pieces"), rechts: Beispielbeleg.stueck.eingabe, blass: true)
            PapierZeile(links: T("field.price"), rechts: Beispielbeleg.kurs.geldImmer, blass: true)
            PapierZeile(links: T("field.amount"), rechts: Beispielbeleg.kurswert.geldImmer, blass: true)
            PapierZeile(links: T("glossary.orderfee.t"), rechts: Beispielbeleg.gebuehr.geldImmer, markiert: true)
        }
        .padding(.vertical, 14)
        .papier()
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .accessibilityHidden(true)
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
