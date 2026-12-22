import SwiftUI
import PhotoCore

/// Nach dem Fragebogen: drei Schritte, sonst nichts. Der Steuerhinweis zum Land steht im Bereich „Ich“.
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
                .padding(.bottom, 12)
            ForEach(["plan.a", "plan.b", "plan.c"], id: \.self) { schritt in
                VStack(alignment: .leading, spacing: 4) {
                    Text(T(schritt)).font(Stil.schrift(.sora, .regular, 20, .title3)).foregroundStyle(stil.tinte)
                    Text(T(schritt + ".sub")).font(stil.text).foregroundStyle(stil.gedaempft)
                }
                .fixedSize(horizontal: false, vertical: true)
                .padding(.vertical, 20)
                .frame(maxWidth: .infinity, maxHeight: gestreckt ? 150 : nil, alignment: .leading)
                .overlay(alignment: .top) { Rectangle().fill(stil.linie).frame(height: stil.linieFein) }
            }
        }
        .padding(stil.rand)
    }

    /// Merker: nach dem Start gleich „Erfassen“ öffnen.
    static let gleichErfassenKey = "depot.gleichErfassen"
}

/// Eine Abrechnung mit vier Beispielzeilen: zeigt, welche Zeile Belego sucht.
struct MusterBeleg: View {
    /// Auf großen iPhones mehr Luft zwischen den Zeilen.
    private var luft: CGFloat { max(4, (UIScreen.main.bounds.height - 667) / 14) }

    var body: some View {
        VStack(alignment: .leading, spacing: luft) {
            Text(T("booking.buy")).font(stil.marke).foregroundStyle(stil.tinte).padding(.horizontal, 6)
            PapierZeile(links: T("field.pieces"), rechts: 10.0.eingabe)
            PapierZeile(links: T("field.price"), rechts: 296.05.geldImmer)
            PapierZeile(links: T("field.amount"), rechts: 2960.5.geldImmer, markiert: true)
            PapierZeile(links: T("field.fees"), rechts: 4.9.geldImmer)
        }
        .padding(.horizontal, 14).padding(.vertical, 18)
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .background(stil.grund, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(stil.linie, lineWidth: 1))
        .dynamicTypeSize(...DynamicTypeSize.accessibility3)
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
