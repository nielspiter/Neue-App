import SwiftUI
import SwiftData
import PhotoCore

/// Foto mit Wasserstand: ein einziges durchgehendes Bild, unten in Farbe, nach oben weich ins Schwarzweiß auslaufend. Ganz grau = heute gießen.
/// Auch grau bleibt die Pflanze deutlich zu sehen: Sie ist die Hauptsache. Schrift auf dem Foto ist deshalb immer weiß.
/// `level` kommt überall aus `Watering.waterLevel`; `nil` = kein Gießplan, das Foto steht voll in Farbe.
struct WaterPhoto: View {
    let image: UIImage?
    let level: Double?
    /// So viel der Höhe dunkelt unten ab, damit weiße Schrift lesbar ist; 0 = keine Schrift auf dem Foto.
    var shade: CGFloat = 0.6
    @Environment(\.colorScheme) private var scheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            let filled = CGFloat(min(max(level ?? 1, 0), 1))
            let dry = (1 - filled) * size.height
            // Halbe Höhe des weichen Übergangs; seine Mitte liegt genau auf dem Wasserstand.
            let blend = min(size.height * 0.16, dry, size.height - dry)
            ZStack(alignment: .top) {
                picture(size)
                pale(size)
                    .mask(alignment: .top) {
                        VStack(spacing: 0) {
                            Rectangle().frame(height: max(0, dry - blend))
                            LinearGradient(colors: [.black, .clear], startPoint: .top, endPoint: .bottom).frame(height: blend * 2)
                        }
                    }
                LinearGradient(colors: [Herb.shade.opacity(0), Herb.shade.opacity(0.77)], startPoint: .top, endPoint: .bottom)
                    .frame(height: size.height * shade)
                    .frame(height: size.height, alignment: .bottom)
            }
            .frame(width: size.width, height: size.height)
            .id(reduceMotion ? filled : -1)
            .transition(.opacity)
        }
        .clipped()
        .contentShape(Rectangle())
        .accessibilityHidden(true)
    }

    private func picture(_ size: CGSize) -> some View {
        ZStack {
            if let image {
                Image(uiImage: image).resizable().scaledToFill()
            } else {
                Herb.tint
                LeafGlyph().frame(width: min(size.width * 0.5, 90), height: min(size.width * 0.6, 110))
            }
        }
        .frame(width: size.width, height: size.height)
        .clipped()
    }

    private func pale(_ size: CGSize) -> some View {
        let dark = scheme == .dark
        return picture(size)
            .saturation(0)
            .contrast(dark ? 0.85 : 0.92)
            .brightness(dark ? 0 : 0.08)
    }
}

/// Name senkrecht, von unten nach oben, für schmale Spalten. Verkleinert sich, statt abgeschnitten zu werden.
struct UprightName: View {
    let text: String
    let length: CGFloat

    var body: some View {
        Text(text)
            .herbFont(21, cap: 30)
            .lineLimit(1)
            .minimumScaleFactor(0.55)
            .frame(width: length, height: 28, alignment: .leading)
            .rotationEffect(.degrees(-90))
            .frame(width: 28, height: length)
    }
}

/// Gießen auf Start und im Garten: gemeinsamer Zustand für „eben gegossen“ und „Rückgängig“.
@MainActor
@Observable
final class WaterDesk {
    /// Eben gegossen, jüngste zuletzt. Diese Pflanzen behalten kurz ihren Platz, damit nichts unter dem Finger wegspringt.
    private(set) var recent: [PersistentIdentifier] = []
    static let undoSeconds: Double = 6

    func isRecent(_ plant: Specimen) -> Bool { recent.contains(plant.id) }

    /// `stays` nur für Bildschirmfotos: „Rückgängig“ bleibt stehen.
    func water(_ plant: Specimen, context: ModelContext, reduceMotion: Bool = false, stays: Bool = false) {
        let id = plant.id
        guard !recent.contains(id) else { return }
        withAnimation(reduceMotion ? .easeInOut(duration: 0.3) : .spring(duration: 0.9, bounce: 0.12)) {
            Watering.markWatered(plant)
            recent.append(id)
        }
        try? context.save()
        Haptics.success()
        Task {
            await Watering.scheduleAll(context: context)
            guard !stays else { return }
            try? await Task.sleep(for: .seconds(Self.undoSeconds))
            withAnimation(.easeInOut(duration: 0.3)) { recent.removeAll { $0 == id } }
        }
    }

    /// Nimmt das jüngste Gießen zurück.
    func undo(among plants: [Specimen], context: ModelContext) {
        guard let id = recent.last else { return }
        withAnimation(.easeInOut(duration: 0.3)) {
            if let plant = plants.first(where: { $0.id == id }) { Watering.undoLast(.water, plant) }
            recent.removeAll { $0 == id }
        }
        try? context.save()
        Task { await Watering.scheduleAll(context: context) }
    }

    /// Gartenpflanzen nach Gießtag; eben gegossene bleiben vorn.
    func sorted(_ plants: [Specimen], now: Date) -> [Specimen] {
        func key(_ plant: Specimen) -> Int { isRecent(plant) ? -10_000 : (Watering.daysUntilDue(plant, now: now) ?? 9_999) }
        return plants.filter(\.inGarden).sorted { (key($0), $0.number) < (key($1), $1.number) }
    }
}

/// Runder blauer Knopf „Gegossen“, klein auf dem Foto oder groß als Hauptknopf (`BlockButtonStyle(water: true)`).
struct WaterPill: View {
    let name: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Label(T("watered.mark"), systemImage: "drop")
                .font(HerbFont.scaled(17, weight: .semibold))
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .foregroundStyle(Herb.onWater)
                .padding(.horizontal, 16)
                .frame(minHeight: 44)
                .background(Capsule().fill(Herb.water))
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("start.watered.a11y", name))
    }
}
