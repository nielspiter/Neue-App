import SwiftUI
import PhotoCore

/// Nach dem Fragebogen: kurze Zusammenfassung des Betriebs und die drei ersten Schritte.
struct BusinessPlanView: View {
    @Environment(\.theme) private var theme
    let answers: OnboardingAnswers
    let onContinue: () -> Void
    /// Der Kreis um die Schrittnummer wächst mit der eingestellten Textgröße.
    @ScaledMetric(relativeTo: .headline) private var badgeSize: CGFloat = 30

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text(T("plan.title"))
                    .font(.largeTitle.weight(.bold))
                Card {
                    VStack(alignment: .leading, spacing: 10) {
                        KeyValueRow(T("plan.row.trade"), value: Self.tradeText(answers), systemImage: "wrench.and.screwdriver.fill")
                        KeyValueRow(T("plan.row.tax"), value: Self.taxText(answers), systemImage: "percent")
                        KeyValueRow(T("plan.row.clients"), value: Self.clientsText(answers), systemImage: "person.2.fill")
                    }
                }
                VStack(alignment: .leading, spacing: 14) {
                    Text(T("plan.steps")).font(.headline)
                    step(1, T("plan.step.1"), T("plan.step.1.sub"))
                    step(2, T("plan.step.2"), T("plan.step.2.sub"))
                    step(3, T("plan.step.3"), T("plan.step.3.sub"))
                }
                if answers["clients"] != "private" {
                    Label(T("plan.einvoice"), systemImage: "checkmark.seal.fill")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                Button(T("plan.start"), action: onContinue)
                    .buttonStyle(.primary)
                    .padding(.top, 8)
            }
            .padding(20)
        }
        .background(Color(.systemGroupedBackground))
    }

    private func step(_ number: Int, _ title: String, _ detail: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Text("\(number)")
                .font(.headline)
                .foregroundStyle(theme.onAccent)
                .frame(width: badgeSize, height: badgeSize)
                .background(theme.accent, in: Circle())
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.body.weight(.semibold))
                Text(detail).font(.subheadline).foregroundStyle(.secondary)
            }
        }
        .accessibilityElement(children: .combine)
    }

    static func tradeText(_ answers: OnboardingAnswers) -> String {
        guard let trade = answers["trade"] else { return T("plan.unknown") }
        return T("q.trade.\(trade)")
    }

    static func taxText(_ answers: OnboardingAnswers) -> String {
        switch answers["smallBusiness"] {
        case "yes": T("plan.tax.small")
        case "no": T("plan.tax.regular")
        default: T("plan.tax.unsure")
        }
    }

    static func clientsText(_ answers: OnboardingAnswers) -> String {
        guard let clients = answers["clients"] else { return T("plan.unknown") }
        return T("q.clients.\(clients)")
    }
}
