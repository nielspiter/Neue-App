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

/// Bild auf der ersten Seite: die gemessene Wand und darunter, was daraus wird. 4,80 × 2,50 m sind 12 m², mal 78 € sind
/// 936 € netto, dazu 19 % MwSt. Alles auf dem Bild ist ein Beispiel.
struct WelcomeSheet: View {
    private static let net = 93_600
    private static let gross = 111_384

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            WallSketch(walls: [CGSize(width: 4.8, height: 2.5)], quantityMilli: 12_000, background: Palette.canvas)
                .frame(height: 196)
            VStack(alignment: .leading, spacing: 0) {
                line(T("sample.tiles"), Self.net, detail: ("12 " + DocumentPDF.unitText(.squareMetre) + " × " + 7_800.euro).unbroken)
                HStack(alignment: .firstTextBaseline) {
                    Text(T("sum.vat", "19", Self.net.euro.unbroken)).lineLimit(1).minimumScaleFactor(0.8)
                    Spacer(minLength: 8)
                    Text((Self.gross - Self.net).euro).monospacedDigit()
                }
                .font(.appFixed(14))
                .foregroundStyle(Palette.muted)
                .padding(.top, 8)
                Rectangle().fill(Palette.line).frame(height: 1).padding(.vertical, 10)
                HStack(alignment: .firstTextBaseline) {
                    Text(T("sum.offerTotal")).font(.appFixed(15)).foregroundStyle(Palette.muted)
                    Spacer(minLength: 8)
                    Text(Self.gross.euro).font(.appFixed(30, .light)).monospacedDigit()
                }
            }
            .foregroundStyle(Palette.ink)
            .padding(.horizontal, 20)
        }
        .frame(maxWidth: 340)
        .accessibilityHidden(true)
    }

    private func line(_ title: String, _ cents: Int, detail: String) -> some View {
        HStack(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: 1) {
                Text(title).font(.appFixed(16, .medium)).lineLimit(1).minimumScaleFactor(0.8)
                Text(detail).font(.appFixed(14)).foregroundStyle(Palette.muted)
            }
            Spacer(minLength: 8)
            Text(cents.euro).font(.appFixed(16)).monospacedDigit()
        }
    }
}
