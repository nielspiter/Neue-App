import SwiftUI
import SwiftData
import PhotoCore

/// Foto eines Checks im Ring seiner Dringlichkeit; erledigt grau. Ohne Foto der Punkt der Stufe.
struct CheckThumb: View {
    let check: HealthCheck
    var size: CGFloat = 60

    var body: some View {
        SpotPhoto(image: PictureCache.photo(check), color: check.isOpen ? check.urgency.color : Palette.done, diameter: size, width: 3)
    }
}

/// Wie es um ein Tier steht: Farbe des Rings und das Wort dazu. Ohne Checks gibt es keinen Ring.
struct PetState {
    let color: Color
    /// Wo; leer, wenn alles erledigt ist.
    var place = ""
    let text: String
    /// Das Foto dieser Stelle; `nil`, wenn alles erledigt ist oder keins da ist.
    var photo: UIImage?

    init?(_ pet: Pet, checks: [HealthCheck]) {
        if let passed = pet.passedAt {
            color = Palette.done
            text = T("passed.on", Dates.medium(passed))
            return
        }
        let groups = SpotGroup.make(checks.filter { $0.petID == pet.id })
        if let worst = groups.filter(\.isOpen).max(by: { $0.urgency < $1.urgency }) {
            color = worst.urgency.color
            place = Spots.name(worst.relevant, species: pet.species)
            text = worst.urgency.title
            photo = PictureCache.photo(worst.latest)
        } else {
            let spots = groups.filter { $0.latest.area != .figure }
            guard !spots.isEmpty else { return nil }
            color = Palette.done
            text = SpotGroup.summary(spots)
        }
    }
}

/// Das Gesicht des Tiers im Ring seiner dringendsten offenen Stelle; grau heißt, alles ist erledigt.
struct PetStateFace: View {
    let pet: Pet
    let state: PetState?
    let diameter: CGFloat

    var body: some View {
        PetFace(pet: pet, diameter: diameter)
            // Unter dem Ring endet das Foto etwas weiter innen, sonst schaut es als dunkle Haarlinie außen hervor.
            .clipShape(Circle().inset(by: state == nil ? 0 : 2))
            .overlay {
                if let state { SpotRing(color: state.color, diameter: diameter - 5, width: diameter > 100 ? 5 : 4) }
            }
    }
}

extension RedFlag {
    /// Der volle Satz; das Stichwort darin ist fett, damit man die Liste im Ernstfall überfliegen kann. Der Wortlaut bleibt gleich.
    func text(strong: Bool = true) -> Text {
        var line = AttributedString(title)
        if strong, let range = line.range(of: T("flag.key.\(id)")) { line[range].inlinePresentationIntent = .stronglyEmphasized }
        return Text(line)
    }
}

/// Eigener Hinweis: ersetzt keinen Tierarzt.
struct VetDisclaimer: View {
    var body: some View {
        Text(T("disclaimer.vet"))
            .font(AppFont.text(.footnote))
            .foregroundStyle(Palette.muted)
            .fixedSize(horizontal: false, vertical: true)
    }
}

/// Ein Tier: nichts. Zwei Tiere: das andere als Kapsel. Ab drei: ein Menü.
struct PetSwitch: View {
    let pets: [Pet]
    let selected: UUID?
    let onSelect: (Pet) -> Void
    var onAdd: (() -> Void)?
    /// Fläche der Kapsel: auf dem Feld weiß, auf der weißen Seite grau.
    var tint: Color = Palette.page

    private var others: [Pet] { pets.filter { $0.id != selected } }

    var body: some View {
        if others.count > 1 {
            Menu {
                ForEach(others) { pet in
                    Button(pet.displayName) { choose(pet) }
                }
                if let onAdd { Button(action: onAdd) { Label(T("pet.add"), systemImage: "plus") } }
            } label: {
                HStack(spacing: 6) {
                    HStack(spacing: -10) {
                        ForEach(Array(others.prefix(2))) { PetFace(pet: $0, diameter: 36) }
                    }
                    Image(systemName: "chevron.down").font(.footnote.weight(.semibold)).foregroundStyle(Palette.muted)
                }
                .padding(.leading, 4)
                .padding(.trailing, 14)
                .frame(minHeight: 44)
                .background(tint, in: Capsule())
            }
            .accessibilityLabel(T("profile.pets"))
        } else if let other = others.first {
            Button { choose(other) } label: {
                HStack(spacing: 8) {
                    PetFace(pet: other, diameter: 36)
                    Text(other.displayName).font(AppFont.strong).foregroundStyle(Palette.ink).lineLimit(1)
                }
                .padding(.leading, 4)
                .padding(.trailing, 16)
                .frame(minHeight: 44)
                .background(tint, in: Capsule())
            }
            .buttonStyle(.plain)
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        } else if let onAdd {
            Button(action: onAdd) {
                Image(systemName: "plus").font(.system(size: 17, weight: .semibold)).foregroundStyle(Palette.ink)
                    .frame(width: 44, height: 44)
                    .background(Palette.page, in: Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("pet.add"))
            .accessibilityIdentifier("pet.add")
        }
    }

    private func choose(_ pet: Pet) {
        Haptics.tick()
        onSelect(pet)
    }
}

/// Kopf von Start und Akte: der Name groß, das andere Tier rechts.
struct PetHeader: View {
    let pet: Pet
    let pets: [Pet]
    var detail = ""
    let onSelect: (Pet) -> Void
    var onAdd: (() -> Void)?
    var tint: Color = Palette.page

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 0) {
                Text(pet.displayName).font(AppFont.text(.title, .semibold)).foregroundStyle(Palette.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                    .frame(minHeight: 44)
                    .accessibilityAddTraits(.isHeader)
                if !detail.isEmpty {
                    Text(detail).font(AppFont.small).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true)
                }
            }
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            Spacer(minLength: 0)
            PetSwitch(pets: pets, selected: pet.id, onSelect: onSelect, onAdd: onAdd, tint: tint)
        }
        .padding(.horizontal, 24)
    }
}

extension Pet {
    var displayName: String { name.isEmpty ? T("species.\(speciesRaw)") : name }

    /// Angetippter Punkt mit der Kennung des heutigen Fotos.
    func spot(at point: PhotoPoint) -> PhotoSpot? {
        anchors.map { PhotoSpot(point, portrait: portraitID, anchors: $0) }
    }

    /// Name samt „Hund, erwachsen“.
    var kind: String { "\(T("species.\(speciesRaw)")), \(T("age.\(ageGroupRaw)").lowercased(with: AppLang.locale))" }
}

extension SpotGroup {
    var ringColor: Color { isOpen ? urgency.color : Palette.done }

    /// Stand als kurzer Satz.
    var state: String {
        if isOpen { return urgency.title }
        if latest.isResting { return T("passed.kept") }
        return latest.vetVisited ? T("next.vet.done") : T("history.done")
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
                    // Der wichtigste Knopf bleibt einzeilig: Ist der Name der Praxis zu lang, steht „Meine Praxis anrufen“ da.
                    ViewThatFits(in: .horizontal) {
                        if !vetName.isEmpty { Label(T("emergency.callNamed", vetName), systemImage: "phone").lineLimit(1) }
                        Label(T("emergency.callVet"), systemImage: "phone")
                    }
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

/// Giftauskunft des Landes mit Zeiten und Kosten, wo sie belegt sind; sonst nichts (`PoisonHelp`). Die Praxis bleibt der erste Weg.
struct PoisonHelpRow: View {
    @Environment(\.openURL) private var openURL

    var body: some View {
        if let help = PoisonHelp.current(), let url = help.url {
            VStack(alignment: .leading, spacing: 2) {
                Button(T("poison.call", help.name)) { openURL(url) }.buttonStyle(QuietButtonStyle())
                Text(T(help.infoKey)).font(AppFont.text(.footnote)).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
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
            Text(title).underline().font(AppFont.text(.footnote)).foregroundStyle(Palette.muted)
                .multilineTextAlignment(.leading)
                .frame(minHeight: 44, alignment: .leading)
        }
    }
}
