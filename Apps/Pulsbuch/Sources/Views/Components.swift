import SwiftUI
import PhotoCore

/// Früherer Aprikosen-Knopf; zeigt heute den Hauptknopf des Projektstandards (Pille in Himbeere).
struct ApricotButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        ActionButtonStyle().makeBody(configuration: configuration)
    }
}

/// Kennzeichen „im Zielbereich“ / „über Ziel“. Nur gegen den eigenen Zielbereich, keine Deutung.
struct TargetPill: View {
    let inTarget: Bool

    var body: some View {
        Label(inTarget ? T("target.in") : T("target.above"), systemImage: inTarget ? "checkmark" : "arrow.up")
            .labelStyle(.titleAndIcon)
            .textRole(.note)
            .fontWeight(.semibold)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .foregroundStyle(Praxis.ink)
            .background(Praxis.soft, in: Capsule())
            .accessibilityLabel(inTarget ? T("target.in") : T("target.above"))
    }
}

/// Neutraler Hinweis bei sehr hohen Werten (kein Urteil, keine Diagnose).
struct VeryHighNotice: View {
    var body: some View {
        Label(T("veryhigh.text"), systemImage: "exclamationmark.triangle")
            .textRole(.note)
            .foregroundStyle(Praxis.ink)
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Praxis.card, in: RoundedRectangle(cornerRadius: Praxis.radius))
            .overlay(RoundedRectangle(cornerRadius: Praxis.radius).strokeBorder(Praxis.line, lineWidth: 1))
    }
}

/// Hinweis „misst nicht, ersetzt keinen Arzt“.
struct NotADoctorLine: View {
    var body: some View {
        Text(T("disclaimer.short"))
            .textRole(.note)
            .foregroundStyle(Color.readableSecondary)
            .frame(maxWidth: .infinity)
            .multilineTextAlignment(.center)
    }
}
