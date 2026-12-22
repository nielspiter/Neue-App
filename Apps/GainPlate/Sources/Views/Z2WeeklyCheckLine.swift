import SwiftUI

/// GP-0370 (P4): „Fortschritt“ zeigte den Wochen-Abgleich nur, wenn gerade ein Vorschlag da war. Die Bezahlseite verspricht
/// ihn, darum sagt diese ruhige Zeile sonst, wann er kommt; Antippen zeigt ihn mit seinen Fakten.
struct Z2WeeklyCheckLine: View {
    var onOpen: () -> Void
    @AppStorage(WeeklyCheck.storageKey) private var weeklyHandled: Double = 0
    @AppStorage(WeeklyCheckSettings.storageKey) private var checkSettingsData = Data()
    private var style: SurfaceStyle { SurfaceStyle.current }

    var body: some View {
        Button(action: onOpen) {
            HStack(spacing: style.spacing.s) {
                VStack(alignment: .leading, spacing: style.spacing.xs) {
                    Text(T("weekly.title"))
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(style.primaryText.color)
                    Text(Self.text(settings: WeeklyCheckSettings.decode(checkSettingsData), lastHandled: weeklyHandled))
                        .font(.footnote)
                        .foregroundColor(style.secondaryText.color)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: style.spacing.s)
                Image(systemName: "chevron.down")
                    .font(.footnote.weight(.semibold))
                    .foregroundColor(style.secondaryText.color)
                    .accessibilityHidden(true)
            }
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .surfaceCard()
    }

    /// Wann der nächste Abgleich kommt; vor dem ersten und bei Pause ohne erfundenes Datum.
    static func text(settings: WeeklyCheckSettings, lastHandled: Double, now: Date = .now) -> String {
        if settings.isPaused(now: now) { return T("gp370.check.paused") }
        guard lastHandled > 0, let next = settings.nextDue(lastHandled: lastHandled) else { return T("gx.check.next.now") }
        if next <= now { return T("gx.check.next.today") }
        return T("gp370.check.next", next.formatted(.dateTime.weekday(.wide).day().month(.wide).locale(AppLanguage.locale)))
    }
}
