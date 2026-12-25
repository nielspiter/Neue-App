import SwiftUI
import PhotoCore

/// Nach dem Fragebogen: die Angaben zum Betrieb als Zeilen, darunter, was als Nächstes zu tun ist.
struct BusinessPlanView: View {
    let answers: OnboardingAnswers
    let onContinue: () -> Void

    var body: some View {
        FooterPage {
            VStack(alignment: .leading, spacing: 0) {
                Text(T("plan.title"))
                    .font(.app(.largeTitle, .semibold))
                    .foregroundStyle(Palette.ink)
                    .accessibilityAddTraits(.isHeader)
                    .padding(.bottom, 10)
                row(T("plan.row.trade"), Self.tradeText(answers))
                row(T("plan.row.clients"), Self.clientsText(answers))
                row(T("plan.row.tax"), Self.taxText(answers))
                GroupTitle(title: T("plan.steps")).padding(.top, 10).padding(.bottom, 6)
                step(1, T("plan.step.1"), T("plan.step.1.sub"))
                step(2, T("plan.step.2"), T("plan.step.2.sub"))
                step(3, T("plan.step.3"), T("plan.step.3.sub"))
            }
            .padding(20)
        } footer: {
            Button(T("plan.start"), action: onContinue).buttonStyle(InkPillStyle())
        }
        .coversStatusBar()
    }

    private func row(_ title: String, _ value: String) -> some View {
        VStack(spacing: 0) {
            SideBySide(alignment: .firstTextBaseline) {
                Text(title).foregroundStyle(Palette.muted)
            } trailing: {
                Text(value).foregroundStyle(Palette.ink)
            }
            .font(.app(.body))
            .padding(.vertical, 11)
            .frame(minHeight: 53)
            Hairline()
        }
        .accessibilityElement(children: .combine)
    }

    private func step(_ number: Int, _ title: String, _ detail: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 16) {
            Text("\(number)").font(.app(.body)).monospacedDigit().foregroundStyle(Palette.muted).accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 1) {
                Text(title).font(.app(.body, .medium)).foregroundStyle(Palette.ink)
                Text(detail).font(.app(.subheadline)).foregroundStyle(Palette.muted)
            }
            Spacer(minLength: 0)
        }
        .padding(.vertical, 11)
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
