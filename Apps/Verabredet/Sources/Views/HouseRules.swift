import SwiftUI
import PhotoCore

/// Hausregeln: einmal zustimmen vor dem ersten Plan oder der ersten Anfrage. Vier kurze Regeln, ein Knopf. Wird lokal gemerkt.
struct HouseRulesCard: View {
    @AppStorage(Prefs.rulesKey) private var accepted = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Txt(T("rules.kicker"), .note, Palette.sub)
            Txt(T("rules.title"), .title).padding(.top, 2).padding(.bottom, 8)
                .accessibilityAddTraits(.isHeader)
            ForEach(1...4, id: \.self) { n in
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    Txt("\(n)", .heading, Palette.accent, weight: .light)
                    Txt(T("rules.\(n)"), inset: 80)
                }
                .padding(.vertical, 11)
                .accessibilityElement(children: .combine)
                Hair()
            }
            Pill(T("rules.agree")) {
                Haptics.tap()
                accepted = true
            }
            .padding(.top, 20)
            .accessibilityIdentifier("rulesAgree")
        }
    }
}

/// Hinweis oben, solange pausiert ist: Vorschlagen und Anfragen ruhen, bis man fortsetzt.
struct PausedBanner: View {
    @Environment(ActiveDatingService.self) private var dating

    var body: some View {
        if dating.paused {
            NoticeCard(symbol: "pause.circle", text: T("pause.banner"), action: T("pause.resume")) { dating.setPaused(false) }
                .padding(.top, 14)
        }
    }
}

/// Einmaliger Hinweis, wenn die gespeicherten Daten nicht lesbar waren (sie liegen beiseite und werden nicht überschrieben).
struct DamageNotice: View {
    @Environment(ActiveDatingService.self) private var dating

    var body: some View {
        NoticeCard(symbol: "exclamationmark.triangle", text: T("damage.notice"), action: T("common.understood")) {
            dating.dismissDamageNotice()
        }
    }
}

/// Speichern ist gescheitert: sagen, was das heißt, und noch einmal versuchen lassen. Verschwindet, sobald es wieder klappt.
struct SaveNotice: View {
    @Environment(ActiveDatingService.self) private var dating

    var body: some View {
        if dating.saveFailed {
            NoticeCard(symbol: "exclamationmark.triangle", text: T("save.failed"), action: C("common.retry")) { dating.saveAgain() }
                .padding(.top, 14)
        }
    }
}

/// Hinweis auf zarter Fläche mit einer Aktion.
struct NoticeCard: View {
    let symbol: String
    let text: String
    let action: String
    let onTap: () -> Void

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            Image(systemName: symbol).font(.system(size: 17, weight: .medium)).foregroundStyle(Palette.accent)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 0) {
                Txt(text, .note, inset: 110)
                LinkButton(action, action: onTap)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, 16)
        .padding(.top, 14)
        .padding(.bottom, 2)
        .background(Palette.soft, in: RoundedRectangle(cornerRadius: Palette.cardRadius, style: .continuous))
    }
}
