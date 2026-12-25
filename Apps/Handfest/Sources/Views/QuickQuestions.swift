import SwiftUI
import PhotoCore

/// Zwei Fragen zum Antippen vor dem Foto, die den Preis wirklich bewegen (Umfang, Eile).
/// Beide sind freiwillig; die zweite Antwort startet sofort die Kamera.
struct QuickAnswers: Equatable {
    var scope: String?
    var timing: String?

    /// Was die KI zusätzlich erfährt; leer, wenn übersprungen.
    var context: [String: String] {
        var result: [String: String] = [:]
        switch scope {
        case "spot": result["scope"] = "one small spot or single part"
        case "area": result["scope"] = "a larger area (for example a whole wall, floor or several parts)"
        case "rooms": result["scope"] = "several rooms or the whole home"
        default: break
        }
        switch timing {
        case "now": result["timing"] = "needed immediately, also evenings or weekends (emergency service surcharge likely)"
        case "week": result["timing"] = "within this week"
        case "later": result["timing"] = "can wait, flexible date"
        default: break
        }
        return result
    }

    static let scopes = ["spot", "area", "rooms"]
    static let timings = ["now", "week", "later"]
}

struct QuickQuestionsSheet: View {
    @Environment(\.theme) private var theme
    @State private var answers = QuickAnswers()
    let onStart: (QuickAnswers) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text(T("quick.title"))
                .font(theme.font(.title3, weight: .bold))
            Text(T("quick.sub"))
                .font(theme.font(.subheadline))
                .foregroundStyle(.secondary)

            question(T("quick.scope"), options: QuickAnswers.scopes, prefix: "quick.scope.", selection: answers.scope) {
                answers.scope = $0
                if answers.timing != nil { onStart(answers) }
            }
            question(T("quick.timing"), options: QuickAnswers.timings, prefix: "quick.timing.", selection: answers.timing) {
                answers.timing = $0
                if answers.scope != nil { onStart(answers) }
            }

            Spacer(minLength: 0)
            Button(T("quick.skip")) { onStart(answers) }
                .buttonStyle(PrimaryButtonStyle())
        }
        .padding(20)
        .presentationDetents([.medium])
        .presentationDragIndicator(.visible)
    }

    private func question(_ title: String, options: [String], prefix: String, selection: String?,
                          pick: @escaping (String) -> Void) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title).font(theme.font(.headline))
            HStack(spacing: 8) {
                ForEach(options, id: \.self) { option in
                    let selected = selection == option
                    Button { pick(option) } label: {
                        Text(T(prefix + option))
                            .font(theme.font(.subheadline, weight: selected ? .semibold : .regular))
                            .multilineTextAlignment(.center)
                            .frame(maxWidth: .infinity, minHeight: 44)
                            .padding(.horizontal, 6)
                            .background(selected ? theme.accent.opacity(0.22) : Color.secondary.opacity(0.1),
                                        in: RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous)
                                    .stroke(selected ? theme.accent : .clear, lineWidth: 1.5)
                            )
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(selected ? .isSelected : [])
                }
            }
        }
    }
}
