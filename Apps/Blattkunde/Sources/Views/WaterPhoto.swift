import SwiftUI
import SwiftData
import PhotoCore

/// Foto mit Wasserstand: ein einziges durchgehendes Bild, unten in Farbe, nach oben weich ins Schwarzweiß auslaufend. Grau bis auf einen
/// schmalen farbigen Rest unten = heute gießen; der Rest zeigt, dass die Pflanze lebt und woher die Farbe beim Gießen steigt.
/// Auch grau bleibt die Pflanze deutlich zu sehen: Sie ist die Hauptsache. Schrift auf dem Foto ist deshalb immer weiß.
/// `level` kommt überall aus `Watering.waterLevel`; `nil` = kein Gießplan, das Foto steht voll in Farbe.
struct WaterPhoto: View {
    let image: UIImage?
    let level: Double?
    /// So viel der Höhe dunkelt unten ab, damit weiße Schrift lesbar ist; 0 = keine Schrift auf dem Foto.
    var shade: CGFloat = 0.6
    /// Diese Stelle des Fotos (Anteil 0…1) rückt, wenn nötig, in den Ausschnitt; `nil` = Mitte.
    var focus: CGPoint?
    /// Farbiger Rest einer fälligen Pflanze (Anteil der Höhe), deutlich unter dem Stand „morgen“ (0,4).
    private static let rest = 0.15
    @Environment(\.colorScheme) private var scheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            let filled = max(level ?? 1, Self.rest)
            ZStack(alignment: .top) {
                picture(size)
                pale(size)
                    .mask(alignment: .top) {
                        DryMask(filled: filled, height: size.height)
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
                let rect = PhotoFit.rect(image: image.size, in: size, focus: focus)
                Image(uiImage: image).resizable()
                    .frame(width: rect.width, height: rect.height)
                    .position(x: rect.midX, y: rect.midY)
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

/// Der graue Teil des Fotos: oben deckend, am Wasserstand weich auslaufend. Rechnet beim Steigen jeden Zwischenstand neu, so bleibt
/// die Grenze unterwegs weich.
private struct DryMask: View, Animatable {
    var filled: Double
    let height: CGFloat

    var animatableData: Double {
        get { filled }
        set { filled = newValue }
    }

    var body: some View {
        let share = CGFloat(min(max(filled, 0), 1))
        let wet = share * height
        let dry = height - wet
        // Halbe Höhe des Übergangs; seine Mitte liegt genau auf dem Wasserstand, darunter bleibt immer ein Stück voll in Farbe.
        let blend = min(height * 0.16, dry, wet * 0.5)
        VStack(spacing: 0) {
            Rectangle().frame(height: max(0, dry - blend))
            LinearGradient(colors: [.black, .clear], startPoint: .top, endPoint: .bottom).frame(height: max(0, blend * 2))
        }
    }
}

/// Lage eines Fotos, das eine Fläche ganz füllt. Ausschnitt und Markierung rechnen damit gleich.
enum PhotoFit {
    static func rect(image: CGSize, in box: CGSize, focus: CGPoint? = nil) -> CGRect {
        guard image.width > 0, image.height > 0, box.width > 0, box.height > 0 else { return CGRect(origin: .zero, size: box) }
        let scale = max(box.width / image.width, box.height / image.height)
        let width = image.width * scale, height = image.height * scale
        var x = (box.width - width) / 2, y = (box.height - height) / 2
        if let focus {
            // Nur so weit schieben wie nötig: Die Stelle liegt dann in der Mitte und über der Schrift am unteren Rand.
            x += shift(x + focus.x * width, into: box.width * 0.25, box.width * 0.75)
            y += shift(y + focus.y * height, into: box.height * 0.2, box.height * 0.55)
        }
        // Nie über den Rand hinaus schieben: Die Fläche bleibt ganz gefüllt.
        return CGRect(x: min(0, max(box.width - width, x)), y: min(0, max(box.height - height, y)), width: width, height: height)
    }

    private static func shift(_ value: CGFloat, into low: CGFloat, _ high: CGFloat) -> CGFloat {
        min(max(value, low), high) - value
    }
}

/// Tropfen und nächster Gießtag, auf jedem Foto gleich: „in 3 Tagen“. Ohne Gießplan kein Tropfen.
struct DropDay: View {
    let text: String
    var hasPlan = true
    /// Weiß auf dem Foto, sonst eine Schriftfarbe der Seite.
    var color: Color = .white

    var body: some View {
        HStack(spacing: 4) {
            if hasPlan { Image(systemName: "drop").accessibilityHidden(true) }
            Text(text).lineLimit(1).minimumScaleFactor(0.6)
        }
        .foregroundStyle(color)
    }
}

/// Gießen auf Start und im Garten: gemeinsamer Zustand für „eben gegossen“ und „Rückgängig“.
@MainActor
@Observable
final class WaterDesk {
    /// Eben gegossen, jüngste zuletzt. Diese Pflanzen behalten kurz ihren Platz, damit nichts unter dem Finger wegspringt.
    private(set) var recent: [PersistentIdentifier] = []
    static let undoSeconds: Double = 6
    /// So lange steigt die Farbe von unten bis oben.
    static let riseSeconds: Double = 1.0

    /// Die Farbe steigt nach „Gegossen“; mit „Bewegung reduzieren“ blendet das Foto nur um.
    static func rise(reduceMotion: Bool) -> Animation {
        reduceMotion ? .easeInOut(duration: 0.3) : .easeInOut(duration: riseSeconds)
    }

    func isRecent(_ plant: Specimen) -> Bool { recent.contains(plant.id) }

    /// `stays` nur für Bildschirmfotos: „Rückgängig“ bleibt stehen.
    func water(_ plant: Specimen, context: ModelContext, reduceMotion: Bool = false, stays: Bool = false) {
        let id = plant.id
        guard !recent.contains(id) else { return }
        withAnimation(Self.rise(reduceMotion: reduceMotion)) {
            Watering.markWatered(plant)
            recent.append(id)
        }
        if context.sichernOderMelden() { Haptics.success() }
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
        context.sichernOderMelden()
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
