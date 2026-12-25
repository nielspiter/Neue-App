import SwiftUI
import SwiftData
import PhotoCore

/// Vier Stufen nebeneinander, die aktuelle gefüllt. Bei großer Schrift stehen die Wörter untereinander.
struct UrgencyScale: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let level: Urgency

    var body: some View {
        Group {
            if typeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: 8) {
                    ForEach(Urgency.allCases, id: \.self) { step in
                        HStack(alignment: .firstTextBaseline, spacing: 10) {
                            Circle().fill(step == level ? step.color : Palette.line).frame(width: 14, height: 14)
                            word(step)
                        }
                    }
                }
            } else {
                HStack(alignment: .top, spacing: 6) {
                    ForEach(Urgency.allCases, id: \.self) { step in
                        VStack(alignment: .leading, spacing: 6) {
                            Capsule().fill(step == level ? step.color : Palette.line).frame(height: 6)
                            word(step)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("urgency.a11y", level.title))
    }

    private func word(_ step: Urgency) -> some View {
        Text(step.short)
            .font(AppFont.rounded(.footnote, step == level ? .bold : .regular))
            .foregroundStyle(step == level ? Palette.ink : Palette.muted)
            .lineLimit(1)
            .minimumScaleFactor(0.75)
    }
}

/// Foto eines Checks; ohne Foto der Punkt der Stufe auf dem zarten Blau.
struct CheckThumb: View {
    let check: HealthCheck
    var size: CGFloat = 68

    var body: some View {
        Group {
            if let data = check.photo, let image = UIImage(data: data) {
                Image(uiImage: image).resizable().scaledToFill()
            } else {
                Palette.field.overlay { UrgencyDot(level: check.urgency) }
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .accessibilityHidden(true)
    }
}

/// Eigener Hinweis: ersetzt keinen Tierarzt.
struct VetDisclaimer: View {
    var body: some View {
        Text(T("disclaimer.vet"))
            .font(AppFont.rounded(.footnote))
            .foregroundStyle(Palette.muted)
            .fixedSize(horizontal: false, vertical: true)
    }
}

/// Die Namen der Tiere als große Überschrift; der gewählte dunkel, die anderen blass.
struct PetTabs: View {
    let pets: [Pet]
    let selected: UUID?
    let onSelect: (Pet) -> Void
    var onAdd: (() -> Void)?

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(alignment: .firstTextBaseline, spacing: 18) {
                ForEach(pets) { pet in
                    let isOn = pet.id == selected
                    Button {
                        Haptics.tick()
                        onSelect(pet)
                    } label: {
                        Text(pet.displayName)
                            .font(AppFont.rounded(.largeTitle, .bold))
                            .foregroundStyle(isOn ? Palette.ink : Palette.muted.opacity(0.75))
                            .lineLimit(1)
                            .frame(minHeight: 44)
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(isOn ? [.isSelected, .isHeader] : [])
                }
                if let onAdd {
                    Button(action: onAdd) {
                        Image(systemName: "plus")
                            .font(.title2.weight(.semibold))
                            .foregroundStyle(Palette.action)
                            .frame(width: 44, height: 44)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(T("pet.add"))
                    .accessibilityIdentifier("pet.add")
                }
            }
            .padding(.horizontal, 24)
        }
        // Namen sind Überschriften: ab hier bricht oder verschluckt größere Schrift nur noch Buchstaben.
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }
}

extension Pet {
    var displayName: String { name.isEmpty ? T("species.\(speciesRaw)") : name }

    /// Punkte aller Stellen auf der Körperlinie, eine je Stelle.
    func marks(_ groups: [SpotGroup]) -> [BodyMark] {
        groups.filter { $0.latest.area != .figure }.map { group in
            let check = group.relevant
            let point = check.spot ?? Spots.anchor(check.area, species)
            let name = Spots.name(area: check.area, side: check.side, point: check.spot, species: species)
            return BodyMark(id: group.id.uuidString, point: point, kind: .finding(group.urgency), label: "\(name), \(group.urgency.short)")
        }
    }
}

/// Zwei große Knöpfe für den Notfall: eigene Praxis und Notdienst in der Nähe. Der sicherste Weg ist gefüllt.
struct EmergencyActions: View {
    @Environment(\.openURL) private var openURL
    @AppStorage(Contact.phoneKey) private var vetPhone = ""
    @AppStorage(Contact.nameKey) private var vetName = ""

    var body: some View {
        VStack(spacing: 10) {
            if let url = Contact.phoneURL(vetPhone) {
                Button { openURL(url) } label: {
                    Text(vetName.isEmpty ? T("emergency.callVet") : T("emergency.callNamed", vetName))
                }
                .buttonStyle(AlarmButtonStyle())
                Button { openURL(Contact.emergencyMapURL) } label: { Text(T("emergency.find")) }
                    .buttonStyle(AlarmButtonStyle(filled: false))
            } else {
                Button { openURL(Contact.emergencyMapURL) } label: { Text(T("emergency.find")) }
                    .buttonStyle(AlarmButtonStyle())
            }
        }
    }
}

enum Contact {
    static let phoneKey = "pfote.vetPhone"
    static let nameKey = "pfote.vetName"

    /// Nur Ziffern und ein führendes Plus. „+49 (0) 221 …“ verliert die eingeklammerte Null, sonst klingelt es nirgends.
    static func clean(_ raw: String) -> String {
        var text = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        if text.hasPrefix("+") || text.hasPrefix("00") { text = text.replacingOccurrences(of: "(0)", with: "") }
        let digits = text.filter { $0.isASCII && $0.isNumber }
        return (text.hasPrefix("+") ? "+" : "") + digits
    }

    static func phoneURL(_ raw: String) -> URL? {
        let number = clean(raw)
        guard number.count >= 5 else { return nil }
        return URL(string: "tel:" + number)
    }

    /// Karten-App mit der Suche nach einem tierärztlichen Notdienst in der Nähe.
    static var emergencyMapURL: URL { mapURL(T("emergency.mapQuery")) }
    static var practiceMapURL: URL { mapURL(T("vet.mapQuery")) }

    private static func mapURL(_ query: String) -> URL {
        var parts = URLComponents(string: "https://maps.apple.com/")
        parts?.queryItems = [URLQueryItem(name: "q", value: query)]
        return parts?.url ?? URL(string: "https://maps.apple.com/")!
    }
}

/// Quelle unter einem Fachabschnitt.
struct SourceLink: View {
    let title: String
    let url: URL

    var body: some View {
        Link(destination: url) {
            Text(title).underline().font(AppFont.rounded(.footnote)).foregroundStyle(Palette.muted)
                .multilineTextAlignment(.leading)
                .frame(minHeight: 44, alignment: .leading)
        }
    }
}
