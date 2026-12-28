import SwiftUI
import PhotoCore

/// Eine Antwort in `SaldoDialog`.
struct DialogChoice {
    let title: String
    var kind: LButtonStyle.Kind = .filled
    var action: () -> Void = {}
}

/// Rückfrage oder Meldung auf deckendem Grund statt als durchscheinender Alarm: Überschrift, ein Satz, bei Bedarf die betroffenen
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
                Text(title).lFont(.section).foregroundStyle(LStyle.fg).fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                Text(message).lFont(.body).foregroundStyle(LStyle.fg).fixedSize(horizontal: false, vertical: true).padding(.top, 8)
                if !pictures.isEmpty {
                    HStack(spacing: 6) {
                        ForEach(pictures.prefix(4)) { Tile(item: $0).frame(width: 72, height: 72).verdict(.stays, size: 22) }
                    }
                    .padding(.top, 14)
                }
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
                .padding(.top, 24)
            }
            .padding(.horizontal, LStyle.gutter)
            .padding(.top, 30)
            .padding(.bottom, 12)
            .background { HeightReader { height = $0 } }
        }
        .scrollBounceBehavior(.basedOnSize)
        .shotReady(.dialog)
        .presentationDetents([.height(height)])
        .presentationDragIndicator(.visible)
        .presentationBackground(LStyle.bg)
        // Blätter übernehmen die Obergrenze der App nicht überall von selbst.
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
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
