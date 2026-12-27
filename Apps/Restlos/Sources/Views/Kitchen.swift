import SwiftUI
import UIKit
import PhotoCore

/// Farben und Maße der App (Design-Prüfung D1, D10): ein Grund überall (hell Weiß), weiße Flächen mit feiner Glaslinie
/// wie die Böden im Kühlschrank, Nachtblau für Schrift und Knopf, Orange nur für „heute“.
enum Kitchen {
    private static func dynamic(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(uiColor: UIColor { traits in
            let hex = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255,
                           blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
        })
    }

    /// D10: ein einziger Grund, hell reines Weiß (wie `theme.backdrop = .plain`).
    static let background = dynamic(0xFFFFFF, 0x0D1014)
    /// Fläche hinter den Zeichnungen auf Rezeptkarten ohne Foto (bleibt kühl getönt, damit die Karte ein Bild hat).
    static let pictureGround = dynamic(0xF4F8FB, 0x0D1014)
    static let surface = dynamic(0xFFFFFF, 0x171B21)
    static let glass = dynamic(0xCFE0EC, 0x2B3642)
    /// „Heute“: Orange #C2500A (Weiß darauf 4,6:1), dunkel heller.
    static let today = dynamic(0xC2500A, 0xFF9A5C)
    static let ink = dynamic(0x12355B, 0xA9C8EA)
    /// D10: Hauptknopf hell Nachtblau mit Weiß (12:1), dunkel Hellblau mit fast Schwarz (über 7:1, getestet).
    static let buttonFill = dynamic(0x12355B, 0xA9C8EA)
    static let buttonText = dynamic(0xFFFFFF, 0x0D1014)
    static let fridgeRadius: CGFloat = 28
    static let figure: CGFloat = 56
}

/// Hauptknopf 56 pt, Pillenform, Nachtblau (dunkel Hellblau mit dunkler Schrift).
struct KitchenPrimaryButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(.body, weight: .semibold))
            .foregroundStyle(Kitchen.buttonText)
            .frame(maxWidth: .infinity, minHeight: 56)
            .padding(.horizontal, 20)
            .background(Kitchen.buttonFill.opacity(isEnabled ? (configuration.isPressed ? 0.85 : 1) : 0.4), in: Capsule())
            .contentShape(Capsule())
    }
}

/// Ein Fach im Kühlschrank.
struct FridgeShelf: Identifiable {
    let id: String
    let title: String
    let items: [PantryItem]
    let isToday: Bool

    /// Lauf 4, D15: Der unterste Boden („Hat Zeit“) bekommt keine Glaslinie; unten schließt der Rahmen ab.
    var hasFloor: Bool { id != "later" }

    /// Oben „Heute“ (auch schon drüber), Mitte „Morgen und übermorgen“, unten „Hat Zeit“.
    static func shelves(_ open: [PantryItem], now: Date = .now) -> [FridgeShelf] {
        func pick(_ urgencies: [Pantry.Urgency]) -> [PantryItem] {
            open.filter { urgencies.contains(Pantry.urgency(daysLeft: $0.daysLeft(now: now))) }.sorted { $0.useBy < $1.useBy }
        }
        return [
            FridgeShelf(id: "today", title: T("fridge.shelf.today"), items: pick([.expired, .today]), isToday: true),
            FridgeShelf(id: "soon", title: T("fridge.shelf.soon"), items: pick([.soon]), isToday: false),
            FridgeShelf(id: "later", title: T("fridge.shelf.later"), items: pick([.fine]), isToday: false)
        ]
    }
}

/// Markenzeichen: der offene Kühlschrank. Weißer Innenraum mit feinem Rahmen, drei Glasböden; die Lebensmittel stehen
/// auf dem Boden, der zu ihrer Haltbarkeit passt. Gegessenes verschwindet, der Platz wird leer.
/// D6: ohne Knopf „+“ in der Ecke (Foto über „Daraus etwas kochen“, Ergänzen im Fuß), alle Böden gleich lang.
struct FridgeView: View {
    let items: [PantryItem]
    var onSelect: (PantryItem) -> Void = { _ in }
    var onUsed: (PantryItem) -> Void = { _ in }
    var onWasted: (PantryItem) -> Void = { _ in }
    var onExtend: (PantryItem) -> Void = { _ in }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(FridgeShelf.shelves(items)) { shelf in
                shelfView(shelf)
            }
        }
        .padding(.bottom, 18)
        .background(Kitchen.surface, in: RoundedRectangle(cornerRadius: Kitchen.fridgeRadius, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: Kitchen.fridgeRadius, style: .continuous).strokeBorder(Kitchen.glass, lineWidth: 1.5)
        }
    }

    private func shelfView(_ shelf: FridgeShelf) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(shelf.title)
                .font(.footnote.weight(.semibold))
                .foregroundStyle(shelf.isToday ? Kitchen.today : Color.readableSecondary)
                .accessibilityAddTraits(.isHeader)
            if shelf.items.isEmpty {
                Text(T("fridge.shelf.empty"))
                    .font(.footnote)
                    .foregroundStyle(Color.readableSecondary.opacity(0.8))
                    .frame(maxWidth: .infinity, minHeight: 60, alignment: .leading)
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    // D15: Figuren oben ausgerichtet, damit zweizeilige Namen die Zeichnungen nicht verschieben.
                    HStack(alignment: .top, spacing: 12) {
                        ForEach(shelf.items) { item in
                            Button { onSelect(item) } label: {
                                FoodFigure(name: item.name, category: item.category,
                                           note: daysText(item.daysLeft()), tint: shelf.isToday ? Kitchen.today : Kitchen.ink)
                            }
                            .buttonStyle(.plain)
                            .accessibilityHint(T("fridge.item.hint"))
                            .accessibilityAction(named: T("pantry.used")) { onUsed(item) }
                            .accessibilityAction(named: T("pantry.wasted")) { onWasted(item) }
                            .accessibilityAction(named: T("pantry.extend")) { onExtend(item) }
                            .contextMenu {
                                Button { onUsed(item) } label: { Label(T("pantry.used"), systemImage: "checkmark") }
                                Button { onExtend(item) } label: { Label(T("pantry.extend"), systemImage: "calendar.badge.plus") }
                                Button(role: .destructive) { onWasted(item) } label: { Label(T("pantry.wasted"), systemImage: "trash") }
                            }
                            .transition(.opacity.combined(with: .move(edge: .top)))
                        }
                    }
                    .padding(.trailing, 4)
                }
            }
            // Glasboden, auf jedem Fach gleich lang; der unterste fehlt (D15).
            if shelf.hasFloor {
                Capsule().fill(Kitchen.glass).frame(maxWidth: .infinity).frame(height: 2)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 18)
        .padding(.top, 16)
    }

    private func daysText(_ days: Int) -> String {
        switch Pantry.urgency(daysLeft: days) {
        case .expired: return T("days.over")
        case .today: return T("days.today")
        default: return days == 1 ? T("days.one") : T("days.n", days)
        }
    }
}

/// Ein Lebensmittel als feine Linienzeichnung (ohne Kästchen), Name 13 pt darunter (höchstens zwei Zeilen).
/// D8: eigene Zeichnung nach dem Namen (`FoodArt`), sonst das Symbol der Gruppe.
struct FoodFigure: View {
    let name: String
    let category: String
    var note: String?
    var tint: Color = Kitchen.ink
    /// D6: 84 pt, breit genug für „Haferflocken“ in einer Zeile ohne Trennstrich.
    var width: CGFloat = 84
    /// Lauf 4, D15: lange Namen brechen um statt zu schrumpfen (alle Namen gleich groß).
    static let nameLines = 2

    var body: some View {
        VStack(spacing: 4) {
            picture
                .foregroundStyle(tint)
                .frame(width: Kitchen.figure, height: 40)
                .accessibilityHidden(true)
            Text(name)
                .font(.footnote)
                .foregroundStyle(.primary)
                .lineLimit(Self.nameLines)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .frame(width: width, alignment: .top)
            if let note {
                Text(note)
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(tint)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
        }
        .frame(width: width)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private var picture: some View {
        if let art = FoodArt.match(name) {
            Image(art.assetName)
                .renderingMode(.template)
                .resizable()
                .scaledToFit()
                .frame(width: 32, height: 32)
        } else {
            Image(systemName: Pantry.symbol(for: category))
                .font(.system(size: 26, weight: .light))
        }
    }
}

/// Leerer Kühlschrank: zwei leere Glasböden auf einem und zwei Dritteln der Höhe, dazwischen mittig Symbol und Satz,
/// auf Wunsch der Knopf zum Foto. Lauf 4, D16: kein Boden läuft hinter dem Satz durch.
struct EmptyFridgeView: View {
    var height: CGFloat = 320
    var message: String = T("fridge.empty")
    var onScan: (() -> Void)?

    /// Lage der Böden als Anteil der Höhe (getestet: keiner in der Mitte, wo der Satz steht).
    static let floorFractions: [CGFloat] = [1.0 / 3.0, 2.0 / 3.0]

    var body: some View {
        ZStack {
            GeometryReader { geo in
                ForEach(Self.floorFractions, id: \.self) { fraction in
                    Capsule().fill(Kitchen.glass)
                        .frame(width: max(geo.size.width - 36, 0), height: 2)
                        .position(x: geo.size.width / 2, y: geo.size.height * fraction)
                }
            }
            .accessibilityHidden(true)
            VStack(spacing: 10) {
                Image(systemName: "refrigerator")
                    .font(.system(size: 34, weight: .light))
                    .foregroundStyle(Kitchen.ink)
                    .accessibilityHidden(true)
                Text(message)
                    .font(.body)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.primary)
                    .padding(.horizontal, 28)
                if let onScan {
                    Button(T("scan.title"), action: onScan)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Kitchen.ink)
                }
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: height)
        .background(Kitchen.surface, in: RoundedRectangle(cornerRadius: Kitchen.fridgeRadius, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: Kitchen.fridgeRadius, style: .continuous).strokeBorder(Kitchen.glass, lineWidth: 1.5)
        }
    }
}

/// Namen als Satz in der Sprache des iPhones („Reis und Spinat“), höchstens drei.
enum NameList {
    static func joined(_ names: [String], limit: Int = 3) -> String {
        let shown = Array(names.prefix(limit))
        let text = ListFormatter.localizedString(byJoining: shown)
        return names.count > limit ? T("names.more", text, names.count - limit) : text
    }
}

/// Kennzeichnung „Beispieldaten“ für die automatischen Bildschirmfotos (einmal je Seite, nicht in jedem Titel).
struct SampleDataNote: View {
    var body: some View {
        if UserDefaults.standard.bool(forKey: "seedDemo") {
            Label(T("demo.note"), systemImage: "info.circle")
                .font(.caption)
                .foregroundStyle(Color.readableSecondary)
        }
    }
}
