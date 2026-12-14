import SwiftUI

/// Wörterbuch: Begriffe aus den eigenen Unterlagen kurz erklärt. Allgemeine Erklärungen, keine Empfehlung.
struct WissenView: View {
    struct Begriff: Identifiable {
        let titel: String
        let text: String
        var id: String { titel }
    }

    @State private var offen: Set<String> = []

    private var begriffe: [Begriff] {
        [
            Begriff(titel: T("glossary.etf.t"), text: T("glossary.etf.x")),
            Begriff(titel: T("glossary.ter.t"), text: T("glossary.ter.x")),
            Begriff(titel: T("glossary.acc.t"), text: T("glossary.acc.x")),
            Begriff(titel: T("glossary.dist.t"), text: T("glossary.dist.x")),
            Begriff(titel: T("glossary.prepay.t"), text: T("glossary.prepay.x")),
            Begriff(titel: T("glossary.exemption.t"), text: T("glossary.exemption.x")),
            Begriff(titel: T("glossary.orderfee.t"), text: T("glossary.orderfee.x")),
            Begriff(titel: T("glossary.isin.t"), text: T("glossary.isin.x")),
            Begriff(titel: T("glossary.spread.t"), text: T("glossary.spread.x"))
        ]
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    Text(T("glossary.intro"))
                        .font(stil.text)
                        .foregroundStyle(stil.gedaempft)
                        .padding(.bottom, stil.abstandAbschnitt)
                    ForEach(begriffe) { begriff in
                        VStack(alignment: .leading, spacing: 8) {
                            Button {
                                if offen.contains(begriff.id) { offen.remove(begriff.id) } else { offen.insert(begriff.id) }
                            } label: {
                                HStack(alignment: .firstTextBaseline) {
                                    Text(begriff.titel)
                                        .font(stil.abschnitt)
                                        .foregroundStyle(stil.tinte)
                                        .multilineTextAlignment(.leading)
                                    Spacer()
                                    Image(systemName: offen.contains(begriff.id) ? "minus" : "plus")
                                        .font(stil.notiz)
                                        .foregroundStyle(stil.messing)
                                }
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                            .accessibilityHint(T("glossary.hint"))
                            if offen.contains(begriff.id) {
                                Text(begriff.text)
                                    .font(stil.text)
                                    .foregroundStyle(stil.tinte)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                        .padding(.vertical, 14)
                        Divider().overlay(stil.linie)
                    }
                    Text(T("disclaimer.short"))
                        .font(stil.notiz)
                        .foregroundStyle(stil.gedaempft)
                        .padding(.top, stil.abstandAbschnitt)
                }
                .padding(stil.rand)
            }
            .papierGrund()
            .navigationTitle(T("tab.knowledge"))
        }
    }
}
