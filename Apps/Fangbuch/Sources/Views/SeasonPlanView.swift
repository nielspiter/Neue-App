import SwiftUI
import PhotoCore

/// Nach dem Fragebogen: "Dein Fangbuch ist bereit". Zeigt, ob die Regeln des Bundeslands geprüft sind,
/// den heutigen Stand der Zielfische (Schonzeit oder frei, Schonmaß), Schonzeit-Erinnerungen und den Ablauf.
/// Danach geht es direkt in die App (Bezahlseite erst nach den Gratis-Fängen).
struct SeasonPlanView: View {
    @Environment(\.theme) private var theme
    @AppStorage(SeasonReminders.enabledKey) private var remindersOn = false
    let profile: AnglerProfile
    let onContinue: () -> Void

    @State private var appeared = false
    private let now = Date.now

    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                hero
                regionCard
                if !profile.targets.isEmpty { targetsCard }
                howCard
                privacyCard
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .screenBackground()
        .safeAreaInset(edge: .bottom) {
            Button(T("plan.cta"), action: onContinue)
                .buttonStyle(.primary)
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
                .background(.bar)
        }
        .onAppear { withAnimation(.spring(response: 0.7, dampingFraction: 0.8)) { appeared = true } }
    }

    private var hero: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle().stroke(theme.accent.opacity(0.15), lineWidth: 2).frame(width: 130, height: 130)
                Circle().stroke(theme.accent.opacity(0.25), lineWidth: 2).frame(width: 96, height: 96)
                    .scaleEffect(appeared ? 1 : 0.6)
                Image(systemName: "fish.fill")
                    .font(.system(size: 40, weight: .semibold))
                    .foregroundStyle(theme.gradient)
                    .offset(x: appeared ? 0 : -40)
            }
            .accessibilityHidden(true)
            Text(T("plan.title")).font(theme.heading(.largeTitle)).multilineTextAlignment(.center)
            Text(profile.region == .other ? T("plan.subtitle.other") : T("plan.subtitle", profile.region.title))
                .font(theme.font(.title3))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(.top, 20)
    }

    private var regionCard: some View {
        Card {
            VStack(alignment: .leading, spacing: 10) {
                Label(profile.region.isVerified ? T("plan.region.verified") : T("plan.region.notVerified"),
                      systemImage: profile.region.isVerified ? "checkmark.seal.fill" : "doc.text.magnifyingglass")
                    .font(theme.font(.headline, weight: .semibold))
                    .foregroundStyle(profile.region.isVerified ? theme.accent : .orange)
                if let table = RulesTables.table(for: profile.region) {
                    Text(T("rules.source", table.source, table.version, table.checked, table.reviewBy))
                        .font(theme.font(.caption)).foregroundStyle(.secondary)
                } else {
                    Text(T("rules.notVerified", profile.region.phrase)).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                    Label(T("plan.unverified.still"), systemImage: "checkmark.circle")
                        .font(theme.font(.subheadline, weight: .medium))
                }
            }
        }
    }

    private var targetsCard: some View {
        Card {
            VStack(alignment: .leading, spacing: 12) {
                Text(T("plan.today")).font(theme.heading(.headline))
                ForEach(profile.targets) { species in
                    let outcome = RuleCheck.evaluate(species: species, region: profile.region, date: now, length: .unknown, club: ClubRules.rule(for: species))
                    HStack(spacing: 10) {
                        Image(systemName: statusSymbol(outcome))
                            .foregroundStyle(statusTint(outcome))
                            .frame(width: 22)
                        Text(species.title).font(theme.font(.subheadline, weight: .semibold))
                        Spacer()
                        Text(statusText(outcome)).font(theme.font(.caption)).foregroundStyle(.secondary)
                            .multilineTextAlignment(.trailing)
                    }
                    .accessibilityElement(children: .combine)
                }
                if profile.region.isVerified {
                    Toggle(isOn: $remindersOn) {
                        Label(T("plan.reminders"), systemImage: "bell.badge")
                            .font(theme.font(.subheadline, weight: .semibold))
                    }
                    .tint(theme.accent)
                    .onChange(of: remindersOn) { _, _ in
                        Task { await SeasonReminders.reschedule(profile: profile) }
                    }
                }
            }
        }
    }

    private func statusSymbol(_ outcome: RuleOutcome) -> String {
        switch outcome.verdict {
        case .protected, .closedSeason: return "calendar.badge.exclamationmark"
        case .notVerified: return "questionmark.circle"
        default: return "checkmark.circle"
        }
    }

    private func statusTint(_ outcome: RuleOutcome) -> Color {
        switch outcome.verdict {
        case .protected, .closedSeason: return .red
        case .notVerified, .checkArea: return .secondary
        default: return theme.accent
        }
    }

    private func statusText(_ outcome: RuleOutcome) -> String {
        switch outcome.verdict {
        case .protected: return T("plan.status.protected")
        case .closedSeason: return T("plan.status.closed")
        case .notVerified: return T("plan.status.unknown")
        default:
            if let min = outcome.rule?.minSizeCm {
                if let max = outcome.rule?.maxSizeCm {
                    return T("plan.status.open.min", T("rules.window", min.whole, CatchInsights.cm(max)))
                }
                return T("plan.status.open.min", CatchInsights.cm(min))
            }
            return T("plan.status.open")
        }
    }

    private var howCard: some View {
        Card {
            VStack(alignment: .leading, spacing: 14) {
                Text(T("plan.how")).font(theme.heading(.headline))
                step(1, T("plan.how.1"), "camera.fill")
                step(2, T("plan.how.2"), "ruler.fill")
                step(3, T("plan.how.3"), "book.closed.fill")
            }
        }
    }

    private func step(_ number: Int, _ text: String, _ symbol: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Text("\(number)")
                .font(theme.font(.subheadline, weight: .bold))
                .foregroundStyle(theme.onAccent)
                .frame(width: 28, height: 28)
                .background(theme.gradient, in: RoundedRectangle(cornerRadius: 6, style: .continuous))
            Text(text).font(theme.font(.subheadline))
            Spacer(minLength: 0)
            Image(systemName: symbol).foregroundStyle(theme.accent.opacity(0.6))
        }
        .accessibilityElement(children: .combine)
    }

    private var privacyCard: some View {
        Label(T("plan.privacy"), systemImage: "lock.fill")
            .font(theme.font(.footnote))
            .foregroundStyle(.secondary)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}
