import SwiftUI
import PhotoCore

/// Nach dem Fragebogen: der Beleg mit der gesuchten Zeile und die drei Schritte, sonst nichts. Der Steuerhinweis zum Land steht im Bereich „Ich“.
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
                Text(T("disclaimer.first"))
                    .font(stil.notiz)
                    .foregroundStyle(stil.gedaempft)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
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
                .font(stil.titel)
                .foregroundStyle(stil.tinte)
                .accessibilityAddTraits(.isHeader)
                .padding(.bottom, 20)
            MusterBeleg(kompakt: true).padding(.bottom, gestreckt ? 14 : 8)
            ForEach(Array(["plan.a", "plan.b", "plan.c"].enumerated()), id: \.offset) { nummer, schritt in
                HStack(alignment: .firstTextBaseline, spacing: 14) {
                    Text(verbatim: "\(nummer + 1)").font(Stil.schrift(.sora, .light, 30, .title)).foregroundStyle(stil.akzent)
                        .frame(minWidth: 28, alignment: .leading)
                    VStack(alignment: .leading, spacing: 3) {
                        Text(T(schritt)).font(Stil.schrift(.sora, .regular, 19, .title3)).foregroundStyle(stil.tinte)
                        Text(T(schritt + ".sub")).font(stil.zeile).foregroundStyle(stil.gedaempft)
                    }
                    .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.vertical, 10)
                .frame(maxWidth: .infinity, minHeight: 64, maxHeight: gestreckt ? 96 : nil, alignment: .leading)
                .accessibilityElement(children: .combine)
            }
        }
        .padding(stil.rand)
    }

    /// Merker: nach dem Start gleich „Erfassen“ öffnen.
    static let gleichErfassenKey = "depot.gleichErfassen"
}

/// Eine Abrechnung mit vier Beispielzeilen: zeigt, welche Zeile Belego sucht.
struct MusterBeleg: View {
    /// Startplan: ohne Überschrift und Zwischenraum, damit die Schritte darunter Platz haben.
    var kompakt = false
    /// Auf großen iPhones mehr Luft zwischen den Zeilen.
    private var luft: CGFloat { kompakt ? 0 : max(4, (UIScreen.main.bounds.height - 667) / 14) }

    var body: some View {
        VStack(alignment: .leading, spacing: luft) {
            if !kompakt { Text(T("booking.buy")).font(stil.marke).foregroundStyle(stil.tinte).padding(.horizontal, 16) }
            PapierZeile(links: T("field.pieces"), rechts: 10.0.eingabe, blass: kompakt)
            PapierZeile(links: T("field.price"), rechts: 296.05.geldImmer, blass: kompakt)
            PapierZeile(links: T("field.amount"), rechts: 2960.5.geldImmer, markiert: true)
            PapierZeile(links: T("field.fees"), rechts: 4.9.geldImmer, blass: kompakt)
        }
        .padding(.vertical, kompakt ? 8 : 18)
        .papier()
        .padding(.horizontal, 7)
        .dynamicTypeSize(...(kompakt ? DynamicTypeSize.accessibility1 : DynamicTypeSize.accessibility3))
        .accessibilityHidden(true)
    }
}

/// Noch kein Beleg: das Depot als leeres Formular mit gestricheltem Band und drei freien Zeilen.
struct LeeresDepot: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("depot.value.title")).font(stil.marke).foregroundStyle(stil.tinte)
            Text(verbatim: "–").font(stil.gesamtwert).foregroundStyle(stil.gedaempft).padding(.top, 4)
            RoundedRectangle(cornerRadius: 5, style: .continuous)
                .stroke(stil.gedaempft, style: StrokeStyle(lineWidth: 1, dash: [4, 4]))
                .frame(height: 16).padding(.top, 24).padding(.bottom, 14)
            ForEach([150, 190, 120] as [CGFloat], id: \.self) { breite in
                HStack(spacing: 12) {
                    Capsule().fill(stil.linie).frame(width: 3, height: 32)
                    Capsule().fill(stil.linie).frame(width: breite, height: 8)
                    Spacer(minLength: 8)
                    Capsule().fill(stil.linie).frame(width: 56, height: 8)
                }
                .padding(.vertical, 10)
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .accessibilityHidden(true)
    }
}
