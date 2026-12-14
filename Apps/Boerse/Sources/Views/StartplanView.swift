import SwiftUI
import PhotoCore

/// Nach dem Fragebogen: was Depotlupe für dieses Land und Ziel zeigt, dazu der Pflicht-Hinweis.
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

    private var zielZeile: String {
        switch answers["ziel"] ?? "" {
        case "kosten": return T("plan.goal.costs")
        case "freibetrag": return T("plan.goal.allowance")
        case "ausschuettungen": return T("plan.goal.payouts")
        default: return T("plan.goal.overview")
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text(T("plan.title"))
                    .font(stil.titel)
                    .foregroundStyle(stil.tinte)
                    .accessibilityAddTraits(.isHeader)
                VStack(alignment: .leading, spacing: 0) {
                    zeile("1", T("plan.step1"))
                    Divider().overlay(stil.linie)
                    zeile("2", zielZeile)
                    Divider().overlay(stil.linie)
                    zeile("3", steuerZeile)
                }
                .depotKarte(innen: 4)
                Text(T("disclaimer.first"))
                    .font(stil.text)
                    .foregroundStyle(stil.tinte)
                    .depotKarte()
                Label(T("plan.private"), systemImage: "lock")
                    .font(stil.notiz)
                    .foregroundStyle(stil.gedaempft)
                Button(T("plan.start"), action: onContinue)
                    .buttonStyle(HauptTaste())
            }
            .padding(stil.rand)
        }
        .papierGrund()
    }

    private func zeile(_ nummer: String, _ text: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Text(nummer)
                .font(stil.zahl)
                .foregroundStyle(stil.messing)
                .frame(width: 22)
            Text(text)
                .font(stil.text)
                .foregroundStyle(stil.tinte)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .padding(12)
    }
}
