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
                    .padding(.top, 34)
                    .padding(.bottom, 12)
                    .accessibilityAddTraits(.isHeader)
                VStack(alignment: .leading, spacing: 0) {
                    step(T("plan.step.1"), T("plan.step.1.sub"))
                    step(T("plan.step.2"), T("plan.step.2.sub"))
                    step(T("plan.step.3"), T("plan.step.3.sub"))
                }
                .background(alignment: .leading) { TapeColumn() }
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
        .paperSurface(marks: false)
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

    private func step(_ title: String, _ detail: String) -> some View {
        HStack(alignment: .top, spacing: 16) {
            Rectangle().fill(Palette.tapeInk).frame(width: TapeColumn.width, height: 4).padding(.top, 8).accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 3) {
                Text(title).font(.app(.body, .semibold)).foregroundStyle(Palette.ink)
                Text(detail).font(.app(.subheadline)).foregroundStyle(Palette.muted)
            }
            Spacer(minLength: 0)
        }
        .padding(.vertical, 13)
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

/// Bild auf der ersten Seite: die gemessene Wand und darunter das Angebot, das daraus geworden ist. 4,80 × 2,50 m sind
/// 12 m², mal 78 € sind 936 € netto. Alles auf dem Bild ist ein Beispiel.
struct WelcomeSheet: View {
    private static let net = 93_600
    private static let gross = 111_384

    var body: some View {
        VStack(spacing: 14) {
            WallSketch(walls: [CGSize(width: 4.8, height: 2.5)])
                .frame(width: 286, height: 176)
            paper
        }
        .accessibilityHidden(true)
    }

    private var paper: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("pdf.title.offer")).font(.appFixed(17, .semibold))
            Rectangle().fill(Palette.ink).frame(height: 1).padding(.top, 8)
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 1) {
                    Text(T("sample.tiles")).font(.appFixed(13, .medium)).lineLimit(1)
                    Text(("12 " + DocumentPDF.unitText(.squareMetre) + " × " + 7_800.euro).unbroken)
                        .font(.appFixed(12))
                        .foregroundStyle(Palette.muted)
                }
                Spacer(minLength: 8)
                Text(Self.net.euro).font(.appFixed(13)).monospacedDigit()
            }
            .padding(.top, 9)
            HStack(alignment: .firstTextBaseline) {
                Text(T("sum.offerTotal")).font(.appFixed(12)).foregroundStyle(Palette.muted)
                Spacer(minLength: 8)
                Text(Self.gross.euro).font(.appFixed(22, .semibold)).monospacedDigit()
            }
            .padding(.top, 14)
            RulerLine(height: 3).padding(.top, 4)
        }
        .foregroundStyle(Palette.ink)
        .padding(18)
        .frame(width: 286)
        .paperSurface(marks: false)
        .rotationEffect(.degrees(-1.5))
    }
}
