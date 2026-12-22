import SwiftUI
import PhotoCore

/// Nach dem Fragebogen: was Belego für dieses Land und Ziel zeigt, dazu der Pflicht-Hinweis.
struct StartplanView: View {
    let answers: OnboardingAnswers
    let onContinue: () -> Void

    private var land: Steuerland { Steuerland(rawValue: answers["land"] ?? "") ?? .de }

    private var steuerZeile: String {
        switch land {
        case .de: return T("plan.tax.de")
        case .at: return T("plan.tax.at")
        case .ch: return T("plan.tax.ch")
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text(T("plan.title"))
                    .font(stil.titel)
                    .foregroundStyle(stil.tinte)
                    .accessibilityAddTraits(.isHeader)
                MusterBeleg()
                Text(T("plan.step1"))
                    .font(stil.abschnitt)
                    .foregroundStyle(stil.tinte)
                    .fixedSize(horizontal: false, vertical: true)
                Text(steuerZeile)
                    .font(stil.notiz)
                    .foregroundStyle(stil.gedaempft)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(stil.rand)
        }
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

    /// Merker: nach dem Start gleich „Erfassen“ öffnen.
    static let gleichErfassenKey = "depot.gleichErfassen"
}

/// Stilisierte Abrechnung mit einer markierten Zeile: zeigt ohne Worte, was die App liest (Design-Abnahme D4).
struct MusterBeleg: View {
    var hoehe: CGFloat = 220

    var body: some View {
        VStack(alignment: .leading, spacing: 13) {
            strich(110, stark: true)
            strich(190)
            strich(150)
            PapierZeile(links: T("field.amount"), rechts: 2960.5.geldImmer, markiert: true)
            strich(170)
            strich(120)
            if hoehe > 250 {
                strich(200)
                strich(90)
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, minHeight: hoehe, alignment: .topLeading)
        .background(stil.grund, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(stil.linie, lineWidth: 1))
        .accessibilityHidden(true)
    }

    private func strich(_ breite: CGFloat, stark: Bool = false) -> some View {
        Capsule().fill(stark ? stil.gedaempft.opacity(0.5) : stil.linie).frame(width: breite, height: stark ? 10 : 7)
    }
}
