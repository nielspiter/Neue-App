import SwiftUI
import PhotoCore

/// Nach dem Fragebogen: Aus einer Zeile des Belegs wird eine Zeile im Depot, sonst nichts. Der Steuerhinweis zum Land steht im Bereich „Ich“.
struct StartplanView: View {
    let answers: OnboardingAnswers
    let onContinue: () -> Void

    var body: some View {
        ViewThatFits(in: .vertical) {
            inhalt(gestreckt: true)
            ScrollView { inhalt(gestreckt: false) }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: 10) {
                Text(T("disclaimer.line"))
                    .font(stil.notiz)
                    .foregroundStyle(stil.gedaempft)
                    .fixedSize(horizontal: false, vertical: true)
                Button(T("plan.start.first")) {
                    UserDefaults.standard.set(true, forKey: StartplanView.gleichErfassenKey)
                    onContinue()
                }
                .buttonStyle(HauptTaste())
                .accessibilityIdentifier("firstStatement")
                Button(T("plan.start"), action: onContinue)
                    .font(stil.textStark)
                    .foregroundStyle(stil.akzent)
                    .frame(minHeight: 44)
            }
            .padding(.horizontal, stil.rand)
            .padding(.vertical, 10)
            .background(stil.grund)
        }
        .grundFlaeche()
    }

    private func inhalt(gestreckt: Bool) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("plan.title"))
                .font(Stil.schrift(.sora, .semibold, 28, .title))
                .foregroundStyle(stil.tinte)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            Text(T("plan.line"))
                .font(Stil.schrift(.figtree, .regular, 17, .body))
                .foregroundStyle(stil.gedaempft)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 10)
            // Auf großen iPhones steht das Bild in der Mitte des freien Platzes.
            BelegWirdDepot(weg: gestreckt ? 72 : 44).padding(.vertical, 28).frame(maxHeight: gestreckt ? .infinity : nil)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, stil.rand)
        .padding(.top, 28).padding(.bottom, 20)
    }

    /// Merker: nach dem Start gleich „Erfassen“ öffnen.
    static let gleichErfassenKey = "depot.gleichErfassen"
}

/// Der markierte Kurswert läuft an einer Linie hinunter und steht dort als Position im Depot.
struct BelegWirdDepot: View {
    /// Länge der Linie vom Beleg zum Depot.
    var weg: CGFloat = 52

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(spacing: 0) {
                PapierZeile(links: T("field.pieces"), rechts: 10.0.eingabe, blass: true)
                PapierZeile(links: T("field.price"), rechts: 296.05.geldImmer, blass: true)
                PapierZeile(links: T("field.amount"), rechts: 2960.5.geldImmer, markiert: true)
            }
            .padding(.vertical, 6)
            .papier()
            Rectangle().fill(stil.akzent).frame(width: 2, height: weg)
                .frame(maxWidth: .infinity, alignment: .trailing).padding(.trailing, 48)
            HStack(alignment: .top, spacing: 12) {
                Capsule().fill(stil.band[0]).frame(width: 3, height: 36)
                VStack(alignment: .leading, spacing: 3) {
                    Text(verbatim: "Allianz SE").font(stil.text).foregroundStyle(stil.tinte)
                    Text(T("position.pieces", 10.0.eingabe)).font(stil.notiz).foregroundStyle(stil.gedaempft)
                }
                Spacer(minLength: 8)
                Text(2960.5.geldImmer).font(stil.textStark).monospacedDigit().foregroundStyle(stil.tinte)
            }
            .padding(.horizontal, 16).padding(.top, 8)
        }
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .accessibilityHidden(true)
    }
}

/// Eine Abrechnung mit vier Beispielzeilen: zeigt, welche Zeile Belego sucht.
struct MusterBeleg: View {
    /// Auf großen iPhones mehr Luft zwischen den Zeilen.
    private var luft: CGFloat { max(4, (UIScreen.main.bounds.height - 667) / 14) }

    var body: some View {
        VStack(alignment: .leading, spacing: luft) {
            Text(T("booking.buy")).font(stil.marke).foregroundStyle(stil.tinte).padding(.horizontal, 16)
            PapierZeile(links: T("field.pieces"), rechts: 10.0.eingabe)
            PapierZeile(links: T("field.price"), rechts: 296.05.geldImmer)
            PapierZeile(links: T("field.amount"), rechts: 2960.5.geldImmer, markiert: true)
            PapierZeile(links: T("field.fees"), rechts: 4.9.geldImmer)
        }
        .padding(.vertical, 18)
        .papier()
        .dynamicTypeSize(...DynamicTypeSize.accessibility3)
        .accessibilityHidden(true)
    }
}

/// Noch kein Beleg: ein leeres Formular, der Marker liegt schon auf der Zeile, die gebraucht wird.
struct LeererBeleg: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            ForEach(["field.pieces", "field.price", "field.amount", "field.fees"], id: \.self) { wort in
                PapierZeile(links: T(wort), rechts: "", markiert: wort == "field.amount", leer: true)
            }
        }
        .padding(.vertical, 14)
        .papier()
        .frame(maxWidth: 300)
        .frame(maxWidth: .infinity)
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .accessibilityHidden(true)
    }
}
