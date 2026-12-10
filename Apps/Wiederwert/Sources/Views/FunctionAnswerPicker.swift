import SwiftUI
import PhotoCore

/// WW-0276: Drei Antworten auf die Angabe „Funktion“ eines Geräts (`FunctionAnswer`): funktioniert (selbst geprüft),
/// funktioniert nicht / Mangel (mit eigenem Text, der als Mangel ins Inserat kommt) und nicht geprüft. Nochmals Tippen
/// auf die gewählte Antwort nimmt sie zurück. Gespeichert wird beim Aufrufer (in `confirmed`).
struct FunctionAnswerPicker: View {
    @Environment(\.theme) private var theme
    @Binding var answer: FunctionAnswer?
    @Binding var flaw: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            ForEach(FunctionAnswer.allCases) { option in
                optionRow(option)
            }
            if answer == .broken {
                TextField(T("check.function.flaw.label"), text: $flaw,
                          prompt: Text(T("check.function.flaw.prompt")), axis: .vertical)
                    .lineLimit(1...4)
                    .font(theme.font(.body))
                    .textFieldStyle(.roundedBorder)
            }
        }
    }

    private func optionRow(_ option: FunctionAnswer) -> some View {
        let isOn = answer == option
        return Button {
            Haptics.tick()
            answer = isOn ? nil : option
        } label: {
            HStack(alignment: .top, spacing: 8) {
                Image(systemName: isOn ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(isOn ? Color.goodText : Color.secondary)
                    .accessibilityHidden(true)
                Text(option.label).font(theme.font(.body)).foregroundStyle(Color.primary)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
            }
            .frame(minHeight: PremiumMetrics.tapTarget)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }
}
