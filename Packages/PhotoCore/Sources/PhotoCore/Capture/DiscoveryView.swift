import SwiftUI

/// Der Entdecken-Moment, während das Foto ausgewertet wird. Aussehen je nach `theme.layout.discovery`:
/// Scan-Strahl, kreisender Ring oder eine Liste, die Punkt für Punkt abgehakt wird.
struct DiscoveryView: View {
    @Environment(\.theme) private var theme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let image: UIImage
    let steps: [String]
    /// Was die Auswertung schon fertig gemeldet hat; mit `partialContent` erscheint es statt der Sätze.
    let partial: PartialAnalysis?
    let partialContent: ((PartialAnalysis) -> AnyView)?
    let onCancel: () -> Void

    @State private var stepIndex = 0
    @State private var animating = false
    @State private var appeared = false
    @State private var showCancel = false

    var body: some View {
        ZStack {
            // Das Hintergrundbild liegt als Auflage auf einer Fläche in Bildschirmgröße. So kann ein
            // breites Foto die Ansicht nicht breiter als den Bildschirm machen (sonst wird Text links abgeschnitten).
            Color.black
                .overlay {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .blur(radius: 30)
                        .opacity(0.45)
                }
                .clipped()
                .ignoresSafeArea()

            VStack(spacing: 30) {
                Spacer()
                if let partial, !partial.isEmpty, let partialContent {
                    building(partialContent(partial))
                        .transition(.opacity)
                } else {
                    switch theme.layout.discovery {
                    case .beam:
                        beamFrame
                        stepText
                    case .rings:
                        ringFrame
                        stepText
                    case .checklist:
                        checklist
                    case .calm:
                        calm
                    }
                }
                Spacer()
                Button(L("discovery.cancel"), action: onCancel)
                    .font(theme.font(.subheadline, weight: .medium))
                    .foregroundStyle(.white.opacity(0.8))
                    .padding(.horizontal, 18)
                    .padding(.vertical, 10)
                    .background(.ultraThinMaterial, in: Capsule())
                    .opacity(showCancel ? 1 : 0)
                    .animation(.easeInOut, value: showCancel)
                    .padding(.bottom, 12)
            }
            .padding(.horizontal, 28)
        }
        .animation(reduceMotion ? nil : .easeInOut(duration: Motion.select), value: partial?.isEmpty == false)
        .accessibilityElement(children: .contain)
        .accessibilityLabel(L("discovery.accessibility"))
        .onAppear {
            withAnimation(reduceMotion ? .easeInOut(duration: Motion.select) : .spring(response: 0.6, dampingFraction: 0.7)) { appeared = true }
            guard !reduceMotion else { return }
            withAnimation(.easeInOut(duration: 1.3).repeatForever(autoreverses: true)) { animating = true }
        }
        .task {
            for index in steps.indices.dropFirst() {
                try? await Task.sleep(nanoseconds: 1_000_000_000)
                if Task.isCancelled { return }
                Haptics.tick()
                withAnimation(reduceMotion ? nil : .easeInOut(duration: Motion.select)) { stepIndex = index }
            }
            // Abbrechen erst anbieten, wenn es spürbar länger dauert.
            try? await Task.sleep(nanoseconds: 5_000_000_000)
            if !Task.isCancelled { showCancel = true }
        }
    }

    private var stepText: some View {
        VStack(spacing: 14) {
            Text(steps.isEmpty ? "" : steps[min(stepIndex, steps.count - 1)])
                .font(theme.font(.title3, weight: .semibold))
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
                .id(stepIndex)
                .transition(.asymmetric(insertion: .move(edge: .bottom).combined(with: .opacity), removal: .opacity))
            HStack(spacing: 8) {
                ForEach(steps.indices, id: \.self) { index in
                    Capsule()
                        .fill(index <= stepIndex ? AnyShapeStyle(theme.gradient) : AnyShapeStyle(Color.white.opacity(0.25)))
                        .frame(width: index == stepIndex ? 26 : 8, height: 8)
                }
            }
            .animation(.spring, value: stepIndex)
        }
        .frame(height: 90)
    }

    // MARK: Aufbau aus Teil-Ergebnissen

    /// Kleines Foto und darunter, was die Auswertung schon fertig hat (Ansicht der App). Kein Fortschrittsbalken:
    /// Was fehlt, sieht man daran, dass es noch nicht da ist.
    private func building(_ content: AnyView) -> some View {
        VStack(spacing: 20) {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .frame(width: 112, height: 140)
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                .shadow(color: .black.opacity(0.35), radius: 16, y: 8)
                .accessibilityHidden(true)
            ScrollView {
                content
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .scrollBounceBehavior(.basedOnSize)
            .frame(maxHeight: 420)
        }
    }

    // MARK: Ruhig

    /// Foto, ein Satz, ein schmaler Balken. Der Balken füllt sich mit den Schritten und bleibt kurz vor
    /// dem Ende stehen, bis das Ergebnis da ist; er verspricht keine Zeit, die niemand kennt.
    private var calm: some View {
        let count = max(steps.count, 1)
        let progress = min(0.92, Double(stepIndex + 1) / Double(count + 1) + 0.08)
        return VStack(spacing: 28) {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .frame(width: 232, height: 290)
                .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
                .shadow(color: .black.opacity(0.35), radius: 24, y: 12)
                .scaleEffect(appeared ? 1 : 0.94)
                .opacity(appeared ? 1 : 0)
            VStack(spacing: 14) {
                Text(steps.isEmpty ? "" : steps[min(stepIndex, steps.count - 1)])
                    .font(theme.font(.headline, weight: .semibold))
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .id(stepIndex)
                    .transition(.opacity)
                GeometryReader { proxy in
                    ZStack(alignment: .leading) {
                        Capsule().fill(.white.opacity(0.2))
                        Capsule().fill(.white).frame(width: proxy.size.width * progress)
                    }
                }
                .frame(width: 180, height: 4)
                .animation(.easeInOut(duration: 0.9), value: stepIndex)
            }
        }
    }

    // MARK: Scan-Strahl

    private var beamFrame: some View {
        let side: CGFloat = 260
        return ZStack(alignment: .top) {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .frame(width: side, height: side)
                .clipped()
            LinearGradient(colors: [theme.accent.opacity(0), theme.accent.opacity(0.55), theme.accentSecondary.opacity(0)], startPoint: .top, endPoint: .bottom)
                .frame(height: 70)
                .overlay(alignment: .center) {
                    Rectangle().fill(.white.opacity(0.9)).frame(height: 2).shadow(color: theme.accent, radius: 8)
                }
                .offset(y: animating ? side - 70 : 0)
                .blendMode(.screen)
        }
        .frame(width: side, height: side)
        .clipShape(RoundedRectangle(cornerRadius: 34, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 34, style: .continuous)
                .strokeBorder(theme.gradient, lineWidth: 4)
                .shadow(color: theme.accent.opacity(animating ? 0.9 : 0.3), radius: animating ? 22 : 8)
        }
        .scaleEffect(appeared ? 1 : 0.7)
        .rotationEffect(.degrees(appeared ? 0 : -6))
        .opacity(appeared ? 1 : 0)
    }

    // MARK: Kreisender Ring

    private var ringFrame: some View {
        let side: CGFloat = 220
        return ZStack {
            Circle()
                .stroke(Color.white.opacity(0.12), lineWidth: 6)
                .frame(width: side + 44, height: side + 44)
            SpinningArc(color: theme.accent, secondary: theme.accentSecondary, reduceMotion: reduceMotion)
                .frame(width: side + 44, height: side + 44)
            Circle()
                .stroke(theme.accent.opacity(animating ? 0 : 0.5), lineWidth: 2)
                .frame(width: side + 44, height: side + 44)
                .scaleEffect(animating ? 1.25 : 1)
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .frame(width: side, height: side)
                .clipShape(Circle())
        }
        .scaleEffect(appeared ? 1 : 0.7)
        .opacity(appeared ? 1 : 0)
    }

    // MARK: Liste zum Abhaken

    private var checklist: some View {
        VStack(spacing: 22) {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .frame(width: 150, height: 190)
                .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: 22, style: .continuous).strokeBorder(.white.opacity(0.6), lineWidth: 2)
                }
                .rotationEffect(.degrees(appeared ? -3 : 0))
                .shadow(color: .black.opacity(0.4), radius: 18, y: 10)
            VStack(alignment: .leading, spacing: 14) {
                ForEach(Array(steps.enumerated()), id: \.offset) { index, step in
                    HStack(spacing: 12) {
                        ZStack {
                            if index < stepIndex {
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.title3)
                                    .foregroundStyle(theme.accent)
                                    .transition(.opacity)
                            } else if index == stepIndex {
                                ProgressView().tint(.white)
                            } else {
                                Image(systemName: "circle")
                                    .font(.title3)
                                    .foregroundStyle(.white.opacity(0.3))
                            }
                        }
                        .frame(width: 26, height: 26)
                        Text(step)
                            // Gleiche Stärke in jeder Zeile: Ein Wechsel auf fett würde den Umbruch ändern und die Liste springen lassen.
                            .font(theme.font(.body))
                            .foregroundStyle(.white.opacity(index <= stepIndex ? 1 : 0.45))
                            .fixedSize(horizontal: false, vertical: true)
                        Spacer(minLength: 0)
                    }
                }
            }
            .padding(20)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
            .environment(\.colorScheme, .dark)
        }
        .scaleEffect(appeared ? 1 : 0.9)
        .opacity(appeared ? 1 : 0)
    }
}

/// Bogen, der gleichmäßig im Kreis läuft.
private struct SpinningArc: View {
    let color: Color
    let secondary: Color
    let reduceMotion: Bool
    @State private var spinning = false

    var body: some View {
        Circle()
            .trim(from: 0, to: 0.3)
            .stroke(
                AngularGradient(colors: [color.opacity(0), color, secondary], center: .center, startAngle: .degrees(0), endAngle: .degrees(108)),
                style: StrokeStyle(lineWidth: 6, lineCap: .round)
            )
            .rotationEffect(.degrees(spinning ? 360 : 0))
            .onAppear {
                guard !reduceMotion else { return }
                withAnimation(.linear(duration: 1.4).repeatForever(autoreverses: false)) { spinning = true }
            }
    }
}
