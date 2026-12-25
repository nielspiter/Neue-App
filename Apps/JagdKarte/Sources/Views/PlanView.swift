import SwiftUI
import PhotoCore

/// Seite nach der Begrüßung: Das Beispiel-Revier entsteht in vier Schritten vor den Augen, so wie man es gleich selbst anlegt
/// (Grenze, Sitze, Wind, Strecke). Jeder Schritt lässt sich antippen; die Zeile und das Bild gehören zusammen.
struct PlanView: View {
    let onContinue: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var step = 1

    private let steps = ["plan.s1", "plan.s2", "plan.s3", "plan.s4"]  // Unterzeile je Schritt: <Schlüssel>.d (Lauf 4, D23)

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text(T("plan.title")).font(JKFont.heading(34)).foregroundStyle(AppRecipe.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, 24)
                    .padding(.top, 28)
                    .padding(.bottom, 20)
                    .accessibilityAddTraits(.isHeader)
                // Jeder Schritt ist ein eigenes Bild, das weich ins nächste übergeht.
                ZStack { picture.id(step).transition(.opacity) }
                    .frame(height: typeSize.isAccessibilitySize ? 200 : 270)
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(Array(steps.enumerated()), id: \.offset) { item in
                        row(item.offset + 1, item.element)
                        if item.offset < steps.count - 1 { Rectangle().fill(AppRecipe.hairline).frame(height: 1) }
                    }
                }
                .padding(.horizontal, 24)
                .padding(.top, 8)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.bottom, 24)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom) {
            VStack(alignment: .leading, spacing: 12) {
                Text(T("plan.privacy")).font(JKFont.note).foregroundStyle(Color.readableSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                Button(T("plan.go"), action: onContinue).buttonStyle(.jkPrimary)
            }
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .padding(.horizontal, 24)
            .padding(.vertical, 12)
            .jkFooter()
        }
        .jkCoversStatusBar()
        .background(AppRecipe.page.ignoresSafeArea())
        .task { await play() }
    }

    private var picture: some View {
        RevierPicture(boundary: RevierPicture.sampleBoundary,
                      seats: step >= 2 ? RevierPicture.sampleSeats : [],
                      wind: step >= 3 ? .sw : nil,
                      spots: step >= 4 ? [Coord(lat: DemoData.center.lat + 0.0061, lon: DemoData.center.lon - 0.0030)] : nil,
                      keepsSeats: true,
                      markRadius: 13)
    }

    private func row(_ number: Int, _ key: String) -> some View {
        let isShown = number <= step
        return Button { show(number) } label: {
            HStack(alignment: .firstTextBaseline, spacing: 16) {
                Text("\(number)").font(JKFont.heading(22)).monospacedDigit()
                    .frame(minWidth: 20, alignment: .leading)
                VStack(alignment: .leading, spacing: 1) {
                    Text(T(key)).font(JKFont.bodyStrong)
                    Text(T(key + ".d")).font(JKFont.sub).foregroundStyle(Color.readableSecondary)
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
            }
            .foregroundStyle(isShown ? AppRecipe.ink : Color.readableSecondary)
            .padding(.vertical, 9)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
    }

    private func show(_ number: Int) {
        if reduceMotion { step = number } else { withAnimation(.easeInOut(duration: 0.35)) { step = number } }
    }

    /// Spielt die Schritte einmal ab. Bei „Bewegung reduzieren“ und auf Bildschirmfotos steht gleich das fertige Bild.
    private func play() async {
        guard !reduceMotion, UserDefaults.standard.object(forKey: "shotStage") == nil else { step = 4; return }
        for next in 2...4 {
            try? await Task.sleep(for: .seconds(1.1))
            // Wer selbst tippt oder schon weiter ist, wird nicht unterbrochen.
            guard !Task.isCancelled, step == next - 1 else { return }
            show(next)
        }
    }
}

/// Bild der Begrüßung: ein Beispiel-Revier, wie es später auf der eigenen Karte aussieht. Man sieht das Ergebnis der App, bevor man etwas tut.
struct WelcomeHero: View {
    var body: some View {
        VStack(spacing: 12) {
            RevierPicture(boundary: RevierPicture.sampleBoundary, seats: RevierPicture.sampleSeats, wind: .sw,
                          showsNames: true, markRadius: 15, padding: 34)
                .frame(height: 360)
                .padding(.horizontal, -24)
            Text(T("q.hero")).font(JKFont.note).foregroundStyle(Color.readableSecondary)
                .multilineTextAlignment(.center)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("q.hero"))
    }
}
