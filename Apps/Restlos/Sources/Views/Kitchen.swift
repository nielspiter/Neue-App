import SwiftUI
import UIKit
import PhotoCore

/// Farben und Maße der App (Design-Prüfung D1): kühler heller Grund, weiße Flächen, Nachtblau für Schrift und Knopf,
/// Orange nur für „heute“, feine Glaslinie wie die Böden im Kühlschrank.
enum Kitchen {
    private static func dynamic(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(uiColor: UIColor { traits in
            let hex = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255,
                           blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
        })
    }

    static let background = dynamic(0xF4F8FB, 0x0D1014)
    static let surface = dynamic(0xFFFFFF, 0x171B21)
    static let glass = dynamic(0xCFE0EC, 0x2B3642)
    /// „Heute“: Orange #C2500A (Weiß darauf 4,6:1), dunkel heller.
    static let today = dynamic(0xC2500A, 0xFF9A5C)
    static let ink = dynamic(0x12355B, 0xA9C8EA)
    static let fridgeRadius: CGFloat = 28
    static let figure: CGFloat = 56
}

/// Hauptknopf 56 pt, Pillenform, Nachtblau.
struct KitchenPrimaryButtonStyle: ButtonStyle {
    @Environment(\.theme) private var theme
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(.body, weight: .semibold))
            .foregroundStyle(theme.onAccent)
            .frame(maxWidth: .infinity, minHeight: 56)
            .padding(.horizontal, 20)
            .background(theme.accent.opacity(isEnabled ? (configuration.isPressed ? 0.85 : 1) : 0.4), in: Capsule())
            .contentShape(Capsule())
    }
}

/// Ein Fach im Kühlschrank.
struct FridgeShelf: Identifiable {
    let id: String
    let title: String
    let items: [PantryItem]
    let isToday: Bool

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
struct FridgeView: View {
    @Environment(\.theme) private var theme
    let items: [PantryItem]
    var onScan: (() -> Void)?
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
        .padding(.bottom, 14)
        .background(Kitchen.surface, in: RoundedRectangle(cornerRadius: Kitchen.fridgeRadius, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: Kitchen.fridgeRadius, style: .continuous).strokeBorder(Kitchen.glass, lineWidth: 1.5)
        }
        .overlay(alignment: .topTrailing) {
            if let onScan {
                Button(action: onScan) {
                    Image(systemName: "plus")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(theme.onAccent)
                        .frame(width: 44, height: 44)
                        .background(theme.accent, in: Circle())
                }
                .buttonStyle(.plain)
                .padding(10)
                .accessibilityLabel(T("scan.title"))
            }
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
                    HStack(alignment: .bottom, spacing: 12) {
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
            // Glasboden
            Capsule().fill(Kitchen.glass).frame(height: 2)
        }
        .padding(.horizontal, 18)
        .padding(.top, 16)
        // Platz für den Knopf „+“ oben rechts.
        .padding(.trailing, shelf.id == "today" && onScan != nil ? 44 : 0)
    }

    private func daysText(_ days: Int) -> String {
        switch Pantry.urgency(daysLeft: days) {
        case .expired: return T("days.over")
        case .today: return T("days.today")
        default: return days == 1 ? T("days.one") : T("days.n", days)
        }
    }
}

/// Ein Lebensmittel als feine Linienzeichnung (ohne Kästchen), Name 13 pt darunter.
struct FoodFigure: View {
    let name: String
    let category: String
    var note: String?
    var tint: Color = Kitchen.ink

    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: Pantry.symbol(for: category))
                .font(.system(size: 26, weight: .light))
                .foregroundStyle(tint)
                .frame(width: Kitchen.figure, height: 40)
            Text(name)
                .font(.footnote)
                .foregroundStyle(.primary)
                .lineLimit(2)
                .multilineTextAlignment(.center)
                .frame(width: 76)
                .fixedSize(horizontal: false, vertical: true)
            if let note {
                Text(note)
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(tint)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
        }
        .frame(width: 76)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

/// Leerer Kühlschrank: drei leere Glasböden, in der Mitte ein Satz und auf Wunsch der Knopf zum Foto.
struct EmptyFridgeView: View {
    var height: CGFloat = 320
    var message: String = T("fridge.empty")
    var onScan: (() -> Void)?

    var body: some View {
        ZStack {
            VStack(spacing: 0) {
                ForEach(0..<3, id: \.self) { _ in
                    Spacer(minLength: 0)
                    Capsule().fill(Kitchen.glass).frame(height: 2).padding(.horizontal, 18)
                }
                Spacer(minLength: 0).frame(height: 18)
            }
            VStack(spacing: 14) {
                Image(systemName: "refrigerator")
                    .font(.system(size: 34, weight: .light))
                    .foregroundStyle(Kitchen.ink)
                    .accessibilityHidden(true)
                Text(message)
                    .font(.body)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.primary)
                    .padding(.horizontal, 28)
                    .padding(.vertical, 6)
                    .background(Kitchen.surface)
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
