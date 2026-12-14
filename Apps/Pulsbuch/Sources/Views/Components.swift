import SwiftUI
import PhotoCore

/// Großer Aprikosen-Knopf für die Hauptaufgabe „Wert eintragen“ (Entwurf Start-A1).
struct ApricotButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .textRole(.bodyStrong)
            .foregroundStyle(Color(hex: 0x2A1A00))
            .frame(maxWidth: .infinity, minHeight: 56)
            .background(
                LinearGradient(colors: [AppRecipe.apricot, AppRecipe.apricotDeep], startPoint: .top, endPoint: .bottom),
                in: RoundedRectangle(cornerRadius: PremiumMetrics.buttonRadius, style: .continuous)
            )
            .opacity(configuration.isPressed ? 0.85 : 1)
            .animation(.easeOut(duration: Motion.release), value: configuration.isPressed)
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
            .foregroundStyle(inTarget ? Color(hex: 0x4A2259) : Color(hex: 0x7A5200))
            .background(inTarget ? Color(hex: 0xF1E8F4) : Color(hex: 0xFFF1D6),
                        in: RoundedRectangle(cornerRadius: PremiumMetrics.tagRadius, style: .continuous))
            .accessibilityLabel(inTarget ? T("target.in") : T("target.above"))
    }
}

/// Neutraler Hinweis bei sehr hohen Werten (kein Urteil, keine Diagnose).
struct VeryHighNotice: View {
    var body: some View {
        Label(T("veryhigh.text"), systemImage: "exclamationmark.triangle")
            .textRole(.note)
            .foregroundStyle(Color(hex: 0x7A5200))
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color(hex: 0xFFF1D6), in: RoundedRectangle(cornerRadius: PremiumMetrics.tagRadius, style: .continuous))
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
