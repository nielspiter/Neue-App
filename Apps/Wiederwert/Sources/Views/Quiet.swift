import SwiftUI
import PhotoCore

// Schlichte Bausteine nach dem Leitfaden (docs/design/PREMIUM_LEITFADEN.md): je Ansicht höchstens eine vollflächige
// Akzent-Taste, alles andere sind ruhige Zeilen oder Textknöpfe. Jede Tippfläche ist mindestens 44 × 44 groß.

extension View {
    /// Leitfaden Stufe B: Tippfläche mindestens 44 × 44. Gehört an das Etikett eines schlichten Knopfs
    /// (die Fläche des Etiketts ist die Tippfläche).
    func tapTarget(alignment: Alignment = .center) -> some View {
        self
            .frame(minWidth: PremiumMetrics.tapTarget, minHeight: PremiumMetrics.tapTarget, alignment: alignment)
            .contentShape(Rectangle())
    }
}

/// Schlichter Textknopf in Akzentfarbe, ohne gefüllte Fläche, mit voller Tippfläche.
/// `strong`: 17 halbfett (Rolle „betont“); sonst 13 normal (Rolle „Zusatz“).
struct TextButton: View {
    @Environment(\.theme) private var theme
    @Environment(\.isEnabled) private var isEnabled
    let title: String
    var systemImage: String?
    var strong: Bool
    let action: () -> Void

    init(_ title: String, systemImage: String? = nil, strong: Bool = true, action: @escaping () -> Void) {
        self.title = title
        self.systemImage = systemImage
        self.strong = strong
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if let systemImage {
                    Image(systemName: systemImage).accessibilityHidden(true)
                }
                Text(title)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .font(strong ? theme.font(.body, weight: .semibold) : theme.font(.footnote))
            .foregroundStyle(theme.accent)
            .opacity(isEnabled ? 1 : 0.4)
            .tapTarget(alignment: .leading)
        }
        .buttonStyle(.plain)
    }
}

/// Ruhige Zeile für einen Nebenweg („Nächstes offenes Teil“, „Verkauf weiter begleiten“): Symbol, Wort und Pfeil in
/// einer Zeile, keine gefüllte Fläche. Etikett für `Button` oder `NavigationLink` mit `.buttonStyle(.plain)`.
struct QuietRowLabel: View {
    @Environment(\.theme) private var theme
    let title: String
    let systemImage: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: systemImage)
                .frame(width: 24)
                .accessibilityHidden(true)
            Text(title)
                .font(theme.font(.body, weight: .semibold))
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
            Image(systemName: "chevron.right")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(Color.quietText)
                .accessibilityHidden(true)
        }
        .foregroundStyle(theme.accent)
        .frame(maxWidth: .infinity, minHeight: PremiumMetrics.tapTarget, alignment: .leading)
        .contentShape(Rectangle())
    }
}

/// Paket WW-0019: ruhiger Hinweis der nahen Fassung (leerer Zustand oder Fehler): Titel, ein Satz, ein Textknopf.
/// Kein Rot, keine Zähler; der Knopf ist der klare nächste Schritt.
struct QuietNoticeCard: View {
    @Environment(\.theme) private var theme
    let notice: QuietNotice
    /// WW-0054: Karte im Stil der nahen Fassung (`SurfaceStyle`) statt der Karte des Kerns. Nur mit der neuen Oberfläche setzen.
    var surfaced = false
    /// WW-0123: nur neu entstehende Hinweise (Fehler, Ergebnis) ansagen; dauernde Karten (leerer Zustand, Ladenhüter) still,
    /// sonst wiederholt VoiceOver sie bei jeder Rückkehr und jedem Scrollen.
    var announces = true
    let onAction: (QuietNotice.Action) -> Void

    var body: some View {
        Group {
            if surfaced { surfacedBody } else { plainBody }
        }
        .accessibilityElement(children: .contain)
        // WW-0104: Ein Hinweis (auch ein Fehler) wird angesagt, sobald er erscheint.
        .onAppear {
            // WW-0180: Entscheidung als reine Regel (`NoticeSpeech`), damit Tests das Verhalten prüfen statt Quelltext.
            switch NoticeSpeech.decide(notice: notice, announces: announces) {
            case .silent: break
            case .now(let text): Announce.say(text)
            case .onReturn(let text):
                // WW-0170/0173: bei der Rückkehr sagen; erschien die Karte erst danach, nicht verlieren.
                ReturnSpeech.hold(text)
                ReturnSpeech.sayIfStillHere()
            }
        }
    }

    private var plainBody: some View {
        Card(padding: 16) {
            VStack(alignment: .leading, spacing: 8) {
                Text(notice.title).font(theme.font(.body, weight: .semibold))
                    .fixedSize(horizontal: false, vertical: true)
                Text(notice.body).font(theme.font(.body)).foregroundStyle(Color.quietText)
                    .fixedSize(horizontal: false, vertical: true)
                TextButton(notice.actionTitle) { onAction(notice.action) }
            }
        }
    }

    private var surfacedBody: some View {
        let style = SurfaceStyle.current
        return VStack(alignment: .leading, spacing: style.spacing.s) {
            Text(notice.title).font(theme.font(.body, weight: .semibold)).foregroundStyle(style.primaryText.color)
                .fixedSize(horizontal: false, vertical: true)
            Text(notice.body).font(theme.font(.body)).foregroundStyle(style.secondaryText.color)
                .fixedSize(horizontal: false, vertical: true)
            if !notice.actionTitle.isEmpty {
                Button { onAction(notice.action) } label: {
                    Text(notice.actionTitle).font(theme.font(.body, weight: .semibold)).foregroundStyle(style.accentText.color)
                        .multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
                        .tapTarget(alignment: .leading)
                }
                .buttonStyle(.plain)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceCard()
    }
}
