import SwiftUI
import PhotoCore

/// Die eine Frage vor dem ersten Foto: oben das Beispielzimmer mit einem Schritt, an dem man sieht, worum es geht, darunter zwei große Flächen.
/// Antippen speichert die Antwort dort, wo sie auch der Fragebogen des Kerns ablegt, und geht weiter.
struct FrageView: View {
    let onAnswer: (String) -> Void
    @Environment(CoreServices.self) private var core
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var picked = OnboardingStore.load()["housing"]
    @State private var isLeaving = false

    /// Der Einstieg im Kern steht noch vor der Frage.
    nonisolated static func isDue(stage: Int) -> Bool { stage == 0 }

    private var isLarge: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        FotoSeite(height: isLarge ? .fixed(190) : .fills(least: 230, most: 560)) { height in
            BeispielWand(height: height, showsNote: !isLarge)
        } content: {
            VStack(alignment: .leading, spacing: 0) {
                GrundrissTitle(title: T("q.housing.title"))
                Text(T("q.housing.sub")).font(Grundriss.body).padding(.top, 8)
                    .fixedSize(horizontal: false, vertical: true)
                AdaptiveRow(alignment: .top, spacing: 12) {
                    choice("rent", title: T("q.housing.rent"), symbol: "key")
                    choice("own", title: T("q.housing.own"), symbol: "house")
                }
                .padding(.top, 20)
                // Der Preis wird schon hier genannt, nicht erst später (Messlatte A2).
                Text(priceHint).font(Grundriss.small).foregroundStyle(Grundriss.mute).padding(.top, 14)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, Grundriss.gutter)
            .padding(.top, 22)
            .padding(.bottom, 16)
        }
        .grundrissScreen()
    }

    private func choice(_ id: String, title: String, symbol: String) -> some View {
        let isOn = picked == id
        let shape = RoundedRectangle(cornerRadius: Grundriss.radius, style: .continuous)
        return Button { answer(id) } label: {
            VStack(alignment: .leading, spacing: 0) {
                Image(systemName: symbol).font(.system(size: 24, weight: .medium)).accessibilityHidden(true)
                Spacer(minLength: 10)
                Text(title).font(Grundriss.heading).lineLimit(isLarge ? 2 : 1).minimumScaleFactor(0.7)
            }
            .foregroundStyle(Grundriss.ink)
            .padding(16)
            .frame(maxWidth: .infinity, minHeight: 112, alignment: .leading)
            .background(shape.fill(Grundriss.card))
            .overlay { if isOn { shape.strokeBorder(Grundriss.ink, lineWidth: 3) } }
            .contentShape(shape)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isOn ? .isSelected : [])
        .accessibilityIdentifier("housing.\(id)")
    }

    /// Kurz stehen lassen, damit die Wahl zu sehen ist; ein zweiter Tipp zählt nicht mehr.
    private func answer(_ id: String) {
        guard !isLeaving else { return }
        isLeaving = true
        picked = id
        Haptics.tick()
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(280))
            onAnswer(id)
        }
    }

    private var priceHint: String {
        let free = core.gate.freeScans
        if let product = core.purchases.yearly {
            return Self.hint(free: free, price: product.displayPrice, trial: core.purchases.trialDays(for: product))
        }
        #if DEBUG
        // Bildschirmfotos: Ohne Antwort von Apple steht der geplante Preis da.
        if UserDefaults.standard.object(forKey: "shotStage") != nil {
            let config = core.purchases.config
            let price = config.sampleYearlyPrice.formatted(.currency(code: "EUR").locale(AppLanguage.locale))
            return Self.hint(free: free, price: price, trial: config.trialDays)
        }
        #endif
        return coreText("onboarding.price.free", free)
    }

    private static func hint(free: Int, price: String, trial: Int) -> String {
        let period = coreText("period.year")
        return trial > 0 ? coreText("onboarding.price.trial", free, price, period, trial) : coreText("onboarding.price", free, price, period)
    }
}

/// Das Beispielzimmer mit gestrichener Wand: der Schritt, bei dem Miete oder Eigentum einen Unterschied macht.
private struct BeispielWand: View {
    let height: CGFloat
    let showsNote: Bool

    var body: some View {
        let image = UIImage(named: "DemoProgress") ?? UIImage()
        RaumFoto(image: image, marks: .none, tag: T("ideas.example.label"), height: height, isUnderClock: true)
            .overlay {
                if showsNote { GeometryReader { geo in note(image: image.size, frame: geo.size) } }
            }
            .clipped()
            .accessibilityElement(children: .ignore)
            .accessibilityLabel([T("ideas.example.label"), T("q.housing.demo"), T("q.housing.demo.d")].joined(separator: ", "))
    }

    private func note(image: CGSize, frame: CGSize) -> some View {
        let point = SpotMap.position(PhotoSpot(x: 42, y: 32), image: image, frame: frame)
        // Auf kleinen iPhones liegt oben die Uhr: Dann steht das Schild unter der Stelle.
        let isAbove = point.y > 142
        let top = isAbove ? point.y - 76 : point.y + 28
        let left = min(max(point.x - 24, Grundriss.gutter), frame.width * 0.4)
        return ZStack(alignment: .topLeading) {
            Rectangle().fill(Color(hex: Grundriss.inkHex))
                .frame(width: 2, height: 36)
                .offset(x: point.x - 1, y: isAbove ? point.y - 36 : point.y)
            Circle().fill(Color(hex: Grundriss.inkHex))
                .overlay(Circle().strokeBorder(Color.white, lineWidth: 2))
                .frame(width: 11, height: 11)
                .offset(x: point.x - 5.5, y: point.y - 5.5)
            sign.frame(width: max(frame.width - left - 12, 0), alignment: .leading).offset(x: left, y: top)
        }
        .frame(width: frame.width, height: frame.height, alignment: .topLeading)
        .dynamicTypeSize(...DynamicTypeSize.large)
    }

    private var sign: some View {
        HStack(spacing: 8) {
            Text("1").font(.custom(Grundriss.strongFont, fixedSize: 13))
                .frame(width: 24, height: 24)
                .background(Circle().fill(Color(hex: 0xDFE2E9)))
            VStack(alignment: .leading, spacing: 0) {
                Text(T("q.housing.demo")).font(Grundriss.smallStrong)
                Text(T("q.housing.demo.d")).font(Grundriss.small)
            }
            .lineLimit(1)
            .minimumScaleFactor(0.7)
        }
        .foregroundStyle(Color(hex: Grundriss.inkHex))
        .padding(.leading, 9)
        .padding(.trailing, 12)
        .frame(height: 48)
        .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Color.white).shadow(color: .black.opacity(0.14), radius: 6, y: 1))
    }
}
