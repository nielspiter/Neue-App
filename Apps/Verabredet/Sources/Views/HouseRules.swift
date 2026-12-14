import SwiftUI
import PhotoCore

/// Hausregeln (Nachbesserung nach 32 Videos, `entwuerfe/abstimmung.md`): einmal zustimmen vor dem ersten Plan oder der
/// ersten Bewerbung. Vier kurze Regeln im Stil eines Aushangs, ein Knopf. Wird lokal gemerkt.
struct HouseRulesCard: View {
    @AppStorage(Prefs.rulesKey) private var accepted = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Kicker(text: T("rules.kicker"))
            Text(T("rules.title")).font(Typo.head(24, .title2)).foregroundStyle(Palette.ink).padding(.top, 4)
            DoubleRule().padding(.top, 8)
            ForEach(1...4, id: \.self) { n in
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    Text("\(n)").font(Typo.mono(20, .title3)).foregroundStyle(Palette.accent).frame(width: 22, alignment: .leading)
                    Text(T("rules.\(n)")).font(Typo.body).foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.vertical, 10)
                Hair()
            }
            Button(T("rules.agree")) {
                Haptics.tap()
                accepted = true
            }
            .buttonStyle(.block)
            .padding(.top, 16)
            .accessibilityIdentifier("rulesAgree")
        }
        .padding(16)
        .background(Palette.card, in: RoundedRectangle(cornerRadius: Palette.radius, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: Palette.radius, style: .continuous).stroke(Palette.hair, lineWidth: 1))
    }
}

/// Hinweis oben auf dem Wochenblatt, solange der Steckbrief pausiert ist.
struct PausedBanner: View {
    @AppStorage(Prefs.pausedKey) private var paused = false

    var body: some View {
        if paused {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Image(systemName: "pause.fill").foregroundStyle(Palette.onMarker)
                Text(T("pause.banner")).font(Typo.text(14, .semibold, .subheadline)).foregroundStyle(Palette.onMarker)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                Button(T("pause.resume")) { paused = false }
                    .font(Typo.text(14, .bold, .subheadline)).foregroundStyle(Palette.onMarker)
            }
            .padding(10)
            .background(Palette.marker, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
            .padding(.top, 8)
        }
    }
}
