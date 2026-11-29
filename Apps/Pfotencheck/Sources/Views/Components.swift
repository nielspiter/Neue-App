import SwiftUI
import PhotoCore

extension Urgency {
    var color: Color {
        switch self {
        case .emergency: return Color(hex: 0xE5383B)
        case .today: return Color(hex: 0xF07C1E)
        case .soon: return Color(hex: 0xD9A400)
        case .watch: return Color(hex: 0x2BA86A)
        }
    }

    var symbol: String {
        switch self {
        case .emergency: return "light.beacon.max.fill"
        case .today: return "clock.badge.exclamationmark.fill"
        case .soon: return "calendar.badge.clock"
        case .watch: return "eye.fill"
        }
    }

    var title: String { T("urgency.\(rawValue)") }
    var short: String { T("urgency.\(rawValue).short") }
    var advice: String { T("urgency.\(rawValue).advice") }
}

/// Die "Ampel" mit vier Stufen. Die aktuelle Stufe ist hervorgehoben.
struct UrgencyScale: View {
    @Environment(\.theme) private var theme
    let level: Urgency

    var body: some View {
        HStack(spacing: 6) {
            ForEach(Urgency.allCases, id: \.self) { step in
                VStack(spacing: 6) {
                    Capsule()
                        .fill(step == level ? step.color : step.color.opacity(0.22))
                        .frame(height: step == level ? 10 : 6)
                    Text(step.short)
                        .font(.system(size: 10.5, weight: step == level ? .bold : .medium, design: theme.fontDesign))
                        .foregroundStyle(step == level ? step.color : .secondary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
                .frame(maxWidth: .infinity)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("urgency.a11y", level.title))
    }
}

/// Kleines Abzeichen mit Farbe und Text der Dringlichkeit.
struct UrgencyBadge: View {
    @Environment(\.theme) private var theme
    let level: Urgency

    var body: some View {
        Label(level.short, systemImage: level.symbol)
            .font(theme.font(.caption, weight: .bold))
            .foregroundStyle(level.color)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(level.color.opacity(0.14), in: Capsule())
    }
}

/// Rundes Bild eines Tiers: Symbol der Tierart in der Akzentfarbe.
struct PetAvatar: View {
    @Environment(\.theme) private var theme
    let species: Species
    var size: CGFloat = 56
    var status: Urgency?

    var body: some View {
        ZStack {
            Circle().fill(theme.accent.opacity(0.14))
            Image(systemName: species.symbol)
                .font(.system(size: size * 0.42, weight: .semibold))
                .foregroundStyle(theme.accent)
        }
        .frame(width: size, height: size)
        .overlay(alignment: .bottomTrailing) {
            if let status {
                Circle()
                    .fill(status.color)
                    .frame(width: size * 0.26, height: size * 0.26)
                    .overlay(Circle().stroke(Color(uiColor: .systemBackground), lineWidth: 2.5))
            }
        }
        .accessibilityHidden(true)
    }
}

/// Foto eines Checks oder ein Platzhalter mit dem Symbol des Körperbereichs.
struct CheckThumb: View {
    @Environment(\.theme) private var theme
    let check: HealthCheck
    var size: CGFloat = 56

    var body: some View {
        Group {
            if let data = check.photo, let image = UIImage(data: data) {
                Image(uiImage: image).resizable().scaledToFill()
            } else {
                ZStack {
                    check.urgency.color.opacity(0.14)
                    Image(systemName: check.area.symbol).foregroundStyle(check.urgency.color)
                }
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .accessibilityHidden(true)
    }
}

/// Eine Zeile im Verlauf.
struct CheckRow: View {
    @Environment(\.theme) private var theme
    let check: HealthCheck
    var showPet = true

    var body: some View {
        Card(padding: 12) {
            HStack(spacing: 14) {
                CheckThumb(check: check)
                VStack(alignment: .leading, spacing: 4) {
                    Text(check.headline).font(theme.font(.subheadline, weight: .semibold)).lineLimit(2)
                    Text(meta).font(.caption).foregroundStyle(.secondary)
                    HStack(spacing: 6) {
                        UrgencyBadge(level: check.urgency)
                        if check.confidence != .high {
                            ConfidenceBadge(check.confidence, style: .pill)
                        }
                    }
                }
                Spacer(minLength: 0)
                if check.isOpen {
                    Image(systemName: "circle.dashed").foregroundStyle(check.urgency.color)
                        .accessibilityLabel(T("history.open"))
                } else {
                    Image(systemName: "checkmark.circle.fill").foregroundStyle(theme.accent)
                        .accessibilityLabel(T("history.done"))
                }
            }
        }
    }

    private var meta: String {
        let date = check.date.formatted(.dateTime.day().month(.abbreviated))
        let area = T("area.\(check.areaRaw)")
        return showPet && !check.petName.isEmpty ? "\(check.petName) · \(area) · \(date)" : "\(area) · \(date)"
    }
}

/// Eigener Hinweis: ersetzt keinen Tierarzt.
struct VetDisclaimer: View {
    @Environment(\.theme) private var theme

    var body: some View {
        Label(T("disclaimer.vet"), systemImage: "info.circle")
            .font(theme.font(.footnote))
            .foregroundStyle(.secondary)
    }
}

/// Knöpfe für den Notfall: eigene Praxis anrufen, Notdienst in der Nähe suchen.
struct EmergencyActions: View {
    @Environment(\.theme) private var theme
    @Environment(\.openURL) private var openURL
    @AppStorage("pfote.vetPhone") private var vetPhone = ""
    @AppStorage("pfote.vetName") private var vetName = ""

    var body: some View {
        VStack(spacing: 10) {
            if let url = Contact.phoneURL(vetPhone) {
                Button { openURL(url) } label: {
                    Label(vetName.isEmpty ? T("emergency.callVet") : T("emergency.callNamed", vetName), systemImage: "phone.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(EmergencyButtonStyle())
            }
            Button { openURL(Contact.emergencyMapURL) } label: {
                Label(T("emergency.find"), systemImage: "map.fill").frame(maxWidth: .infinity)
            }
            .buttonStyle(EmergencyButtonStyle(filled: Contact.phoneURL(vetPhone) == nil))
        }
    }
}

struct EmergencyButtonStyle: ButtonStyle {
    @Environment(\.theme) private var theme
    var filled = true

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(theme.font(.headline, weight: .bold))
            .foregroundStyle(filled ? .white : Urgency.emergency.color)
            .padding(.vertical, 16)
            .background(
                filled ? AnyShapeStyle(Urgency.emergency.color) : AnyShapeStyle(Urgency.emergency.color.opacity(0.12)),
                in: Capsule()
            )
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.spring(response: 0.25), value: configuration.isPressed)
    }
}

enum Contact {
    static func phoneURL(_ raw: String) -> URL? {
        let digits = raw.filter { $0.isNumber || $0 == "+" }
        guard digits.count >= 5 else { return nil }
        return URL(string: "tel:" + digits)
    }

    /// Karten-App mit der Suche nach einem tierärztlichen Notdienst in der Nähe.
    static var emergencyMapURL: URL {
        let query = T("emergency.mapQuery").addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? "vet"
        return URL(string: "https://maps.apple.com/?q=\(query)")!
    }
}
