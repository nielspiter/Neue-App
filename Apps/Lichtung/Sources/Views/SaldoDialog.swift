import SwiftUI
import PhotoCore

/// Eine Antwort in `SaldoDialog`.
struct DialogChoice {
    let title: String
    var kind: LButtonStyle.Kind = .filled
    var action: () -> Void = {}
}

/// Rückfrage oder Meldung auf deckendem Papier statt als durchscheinender Alarm: Überschrift, ein Satz, bei Bedarf die betroffenen
/// Bilder, darunter die Antworten. So hoch wie sein Inhalt.
struct SaldoDialog: View {
    let title: String
    let message: String
    var pictures: [LibItem] = []
    let choices: [DialogChoice]
    @Environment(\.dismiss) private var dismiss
    @State private var height: CGFloat = 300

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text(title).lFont(.head(22)).foregroundStyle(LStyle.fg).fixedSize(horizontal: false, vertical: true)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                    .accessibilityAddTraits(.isHeader)
                Text(message).textRole(.body).foregroundStyle(LStyle.fg).fixedSize(horizontal: false, vertical: true).padding(.top, 8)
                if !pictures.isEmpty {
                    HStack(spacing: 8) {
                        ForEach(pictures.prefix(4)) { item in
                            AssetThumb(item: item).frame(width: 72, height: 72).lEdge(radius: LStyle.thumbRadius)
                        }
                    }
                    .padding(.top, 14)
                }
                DashRule().padding(.vertical, 18)
                VStack(spacing: 10) {
                    ForEach(Array(choices.enumerated()), id: \.offset) { index, choice in
                        Button {
                            dismiss()
                            choice.action()
                        } label: {
                            Text(choice.title).frame(maxWidth: .infinity)
                        }
                        .buttonStyle(LButtonStyle(kind: choice.kind))
                        .accessibilityIdentifier("dialog.\(index)")
                    }
                }
            }
            .padding(.horizontal, LStyle.gutter)
            .padding(.top, 30)
            .padding(.bottom, 12)
            .background {
                GeometryReader { geo in
                    Color.clear
                        .onAppear { height = geo.size.height }
                        .onChange(of: geo.size.height) { _, new in height = new }
                }
            }
        }
        .scrollBounceBehavior(.basedOnSize)
        .presentationDetents([.height(height)])
        .presentationDragIndicator(.visible)
        .presentationBackground(LStyle.card)
    }
}

extension View {
    /// Meldung oder Rückfrage. Ohne `choices` steht nur „OK“ da.
    func saldoDialog(_ isPresented: Binding<Bool>, title: String, message: String, choices: [DialogChoice] = []) -> some View {
        sheet(isPresented: isPresented) {
            SaldoDialog(title: title, message: message, choices: choices.isEmpty ? [DialogChoice(title: T("action.ok"))] : choices)
        }
    }
}
