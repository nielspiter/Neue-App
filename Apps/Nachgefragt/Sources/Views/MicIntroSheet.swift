import SwiftUI

/// Eigene Erklärseite vor Apples Abfrage für Mikrofon und Spracherkennung (Video-Abgleich, Empfehlung 8:
/// Ältere erschrecken vor der Systemabfrage). Sagt in einfachen Worten, wozu das Mikrofon dient und dass die
/// Aufnahme auf dem iPhone bleibt. Erscheint nur, solange noch nicht gefragt wurde.
struct MicIntroSheet: View {
    let onContinue: () -> Void
    let onCancel: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: Look.gap) {
                    Text(T("mic.intro.title"))
                        .font(Look.noteTitle)
                        .foregroundStyle(Look.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)
                    point(T("mic.intro.why.title"), T("mic.intro.why.text"))
                    point(T("mic.intro.stays.title"), T("mic.intro.stays.text"))
                    SideBarBox(bar: Look.highlight, fill: Look.card, framed: false) {
                        Text(T("mic.intro.next.hint"))
                            .font(Look.body)
                            .foregroundStyle(Look.ink)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .padding(Look.gutter)
            }
            VStack(spacing: Look.tight) {
                Button(T("mic.intro.continue"), action: onContinue)
                    .buttonStyle(.word)
                Button(T("mic.intro.later"), action: onCancel)
                    .buttonStyle(.wordOutlined)
            }
            .padding(Look.gutter)
            .overlay(alignment: .top) { Rectangle().fill(Look.rule).frame(height: Look.border) }
        }
        .background(Look.paper.ignoresSafeArea())
    }

    private func point(_ title: String, _ text: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(Look.sectionTitle)
                .foregroundStyle(Look.ink)
                .fixedSize(horizontal: false, vertical: true)
            Text(text)
                .font(Look.lead)
                .foregroundStyle(Look.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
    }
}
