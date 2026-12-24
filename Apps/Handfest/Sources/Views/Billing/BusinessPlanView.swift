import SwiftUI
import PhotoCore

/// Nach dem Fragebogen: die Angaben zum Betrieb wie auf einem Blatt, darunter, was als Nächstes zu tun ist.
struct BusinessPlanView: View {
    let answers: OnboardingAnswers
    let onContinue: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text(T("plan.title"))
                    .font(.app(.largeTitle, .bold))
                    .foregroundStyle(Palette.ink)
                    .accessibilityAddTraits(.isHeader)
                sheet.padding(.top, 20)
                Text(T("plan.steps"))
                    .font(.app(.title3, .semibold))
                    .foregroundStyle(Palette.ink)
                    .padding(.top, 32)
                    .accessibilityAddTraits(.isHeader)
                step(T("plan.step.1"), T("plan.step.1.sub"))
                step(T("plan.step.2"), T("plan.step.2.sub"))
                step(T("plan.step.3"), T("plan.step.3.sub"), isLast: true)
                if answers["clients"] != "private" {
                    Text(T("plan.einvoice"))
                        .font(.app(.subheadline))
                        .foregroundStyle(Palette.muted)
                        .padding(.top, 8)
                }
            }
            .padding(20)
        }
        .coversStatusBar()
        .background(Palette.canvas.ignoresSafeArea())
        .safeAreaInset(edge: .bottom, spacing: 0) {
            ActionBar { Button(T("plan.start"), action: onContinue).buttonStyle(InkPillStyle()) }
        }
    }

    private var sheet: some View {
        VStack(alignment: .leading, spacing: 0) {
            row(T("plan.row.trade"), Self.tradeText(answers))
            row(T("plan.row.clients"), Self.clientsText(answers))
            row(T("plan.row.tax"), Self.taxText(answers))
            RulerLine().padding(.top, 6)
        }
        .padding(20)
        .background(Palette.card, in: RoundedRectangle(cornerRadius: 4, style: .continuous))
        .shadow(color: .black.opacity(0.08), radius: 8, y: 2)
    }

    private func row(_ title: String, _ value: String) -> some View {
        SideBySide(alignment: .firstTextBaseline) {
            Text(title).foregroundStyle(Palette.muted)
        } trailing: {
            Text(value).foregroundStyle(Palette.ink)
        }
        .font(.app(.body))
        .padding(.vertical, 8)
        .accessibilityElement(children: .combine)
    }

    private func step(_ title: String, _ detail: String, isLast: Bool = false) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title).font(.app(.body, .medium)).foregroundStyle(Palette.ink)
            Text(detail).font(.app(.subheadline)).foregroundStyle(Palette.muted)
            if !isLast { Rectangle().fill(Palette.line).frame(height: 1).padding(.top, 14) }
        }
        .padding(.top, 14)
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

/// Bild auf der ersten Seite des Fragebogens: ein kleines Rechnungsblatt mit dem Zollstock unter der Summe,
/// so wie es die App später zeigt. Alles auf dem Blatt ist ein Beispiel.
struct WelcomeSheet: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("pdf.title.invoice")).font(.appFixed(17, .semibold))
            Rectangle().fill(Palette.ink).frame(height: 1).padding(.top, 8)
            line(T("sample.labour"), 16_250)
            line(T("sample.tap"), 18_900)
            line(T("sample.travel"), 3_500)
            HStack(alignment: .firstTextBaseline) {
                Text(T("sum.net")).font(.appFixed(12)).foregroundStyle(Palette.muted)
                Spacer(minLength: 8)
                Text(38_650.euro).font(.appFixed(22, .semibold)).monospacedDigit()
            }
            .padding(.top, 16)
            RulerLine(height: 3).padding(.top, 4)
        }
        .foregroundStyle(Palette.ink)
        .padding(18)
        .frame(width: 250)
        .background(Palette.card, in: RoundedRectangle(cornerRadius: 4, style: .continuous))
        .shadow(color: .black.opacity(0.10), radius: 10, y: 3)
        .environment(\.colorScheme, .light)
        .rotationEffect(.degrees(-2))
        .accessibilityHidden(true)
    }

    private func line(_ title: String, _ cents: Int) -> some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title).lineLimit(1)
            Spacer(minLength: 8)
            Text(cents.euro).monospacedDigit()
        }
        .font(.appFixed(12))
        .padding(.top, 8)
    }
}
