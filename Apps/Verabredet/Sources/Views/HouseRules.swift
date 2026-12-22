import SwiftUI
import PhotoCore

/// Hausregeln (Nachbesserung nach 32 Videos, `entwuerfe/abstimmung.md`): einmal zustimmen vor dem ersten Plan oder der
/// ersten Bewerbung. Vier kurze Regeln im Stil eines Aushangs, ein Knopf. Wird lokal gemerkt.
struct HouseRulesCard: View {
    @AppStorage(Prefs.rulesKey) private var accepted = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Kicker(text: T("rules.kicker"))
            Text(T("rules.title")).font(Typo.head(24, .title2)).foregroundStyle(Palette.ink).padding(.top, 4).padding(.bottom, 6)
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
    }
}

/// Hinweis oben, solange pausiert ist: Vorschlagen und Bewerben ruhen, bis man fortsetzt.
struct PausedBanner: View {
    @Environment(ActiveDatingService.self) private var dating

    var body: some View {
        if dating.paused {
            VStack(alignment: .leading, spacing: 8) {
                Label(T("pause.banner"), systemImage: "pause.circle")
                    .font(Typo.text(15, .medium, .subheadline)).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                Button(T("pause.resume")) { dating.setPaused(false) }
                    .buttonStyle(.plain)
                    .font(Typo.text(15, .semibold, .subheadline)).foregroundStyle(Palette.accent)
                    .frame(minHeight: 32)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(14)
            .background(Palette.soft, in: RoundedRectangle(cornerRadius: Palette.radius, style: .continuous))
            .padding(.top, 14)
        }
    }
}

/// Einmaliger Hinweis, wenn die gespeicherten Daten nicht lesbar waren (sie liegen beiseite und werden nicht überschrieben).
struct DamageNotice: View {
    @Environment(ActiveDatingService.self) private var dating

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(T("damage.notice"), systemImage: "exclamationmark.triangle")
                .font(Typo.text(15, .medium, .subheadline)).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
            Button(T("common.understood")) { dating.dismissDamageNotice() }
                .buttonStyle(.plain)
                .font(Typo.text(15, .semibold, .subheadline)).foregroundStyle(Palette.accent)
                .frame(minHeight: 32)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(Palette.tint, in: RoundedRectangle(cornerRadius: Palette.radius, style: .continuous))
    }
}
