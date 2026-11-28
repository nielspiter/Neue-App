import SwiftUI
import PhotoCore

/// Nach dem Fragebogen: "Dein Fangbuch ist bereit". Zeigt Region, Gewässer, Köder, den Ablauf eines Fangs
/// und was man ans Wasser mitnehmen sollte. Danach geht es direkt ins Fangbuch (Bezahlseite erst nach den Gratis-Fängen).
struct SeasonPlanView: View {
    @Environment(\.theme) private var theme
    let profile: AnglerProfile
    let onContinue: () -> Void

    @State private var appeared = false

    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                hero
                seasonCard
                howCard
                if !profile.baits.isEmpty { baitCard }
                packCard
                MedicalDisclaimer(text: T("plan.rules.note"))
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
                Circle().stroke(theme.accent.opacity(0.15), lineWidth: 2).frame(width: 150, height: 150)
                Circle().stroke(theme.accent.opacity(0.25), lineWidth: 2).frame(width: 112, height: 112)
                    .scaleEffect(appeared ? 1 : 0.6)
                Image(systemName: "fish.fill")
                    .font(.system(size: 44, weight: .semibold))
                    .foregroundStyle(theme.gradient)
                    .offset(x: appeared ? 0 : -40)
            }
            .accessibilityHidden(true)
            Text(T("plan.title")).font(theme.heading(.largeTitle)).multilineTextAlignment(.center)
            Text(T("plan.subtitle", profile.region.title))
                .font(theme.font(.title3))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(.top, 24)
    }

    private var seasonCard: some View {
        Card {
            VStack(alignment: .leading, spacing: 12) {
                Text(T("plan.season")).font(theme.heading(.headline))
                KeyValueRow(T("plan.region"), value: profile.region.title, systemImage: "mappin.circle.fill")
                if !profile.waters.isEmpty {
                    KeyValueRow(T("plan.waters"), value: profile.waters.map(\.title).joined(separator: ", "), systemImage: "water.waves")
                }
                if !profile.methods.isEmpty {
                    KeyValueRow(T("plan.methods"), value: profile.methods.map(\.title).joined(separator: ", "), systemImage: "figure.fishing")
                }
                KeyValueRow(T("plan.level"), value: profile.level.title, systemImage: profile.level.symbol)
            }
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

    private var baitCard: some View {
        Card {
            VStack(alignment: .leading, spacing: 10) {
                Text(T("plan.baits")).font(theme.heading(.headline))
                FlowLayout(spacing: 8) {
                    ForEach(profile.baits) { Chip($0.title, systemImage: $0.symbol) }
                }
                Text(T("plan.baits.d")).font(theme.font(.caption)).foregroundStyle(.secondary)
            }
        }
    }

    private var packCard: some View {
        Card {
            VStack(alignment: .leading, spacing: 10) {
                Text(T("plan.pack")).font(theme.heading(.headline))
                ForEach(["plan.pack.1", "plan.pack.2", "plan.pack.3", "plan.pack.4"], id: \.self) { key in
                    Label(T(key), systemImage: "checkmark.square")
                        .font(theme.font(.subheadline))
                        .foregroundStyle(.primary)
                }
            }
        }
    }
}
