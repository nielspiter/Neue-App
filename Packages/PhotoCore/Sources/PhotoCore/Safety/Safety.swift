import SwiftUI

/// Altersprüfung über das selbst angegebene Geburtsjahr.
public enum AgeGate {
    public static func age(birthYear: Int, now: Date = .now, calendar: Calendar = .current) -> Int {
        calendar.component(.year, from: now) - birthYear
    }

    /// Selbstauskunft: Wer im laufenden Jahr das Mindestalter erreicht, wird zugelassen.
    public static func isOldEnough(birthYear: Int, minimumAge: Int, now: Date = .now) -> Bool {
        age(birthYear: birthYear, now: now) >= minimumAge
    }
}

/// Hilfe-Adressen bei Essstörungen, je nach Land des Nutzers.
public struct HelpResource: Identifiable, Sendable {
    public let id: String
    public let name: String
    public let detail: String
    public let phone: String?
    public let url: URL?
}

public enum HelpResources {
    public static func eatingDisorder(regionCode: String? = Locale.current.region?.identifier) -> [HelpResource] {
        switch regionCode {
        case "DE", "AT", "CH":
            return [
                HelpResource(id: "bzga", name: "BIÖG (früher BZgA): Infotelefon Essstörungen", detail: L("help.bzga.detail"),
                             phone: "0221 892031", url: URL(string: "https://www.bzga-essstoerungen.de")),
                HelpResource(id: "anad", name: "ANAD e. V.", detail: L("help.anad.detail"),
                             phone: nil, url: URL(string: "https://www.anad.de")),
                HelpResource(id: "ts", name: "TelefonSeelsorge", detail: L("help.ts.detail"),
                             phone: "0800 1110111", url: URL(string: "https://www.telefonseelsorge.de"))
            ]
        case "GB":
            return [
                HelpResource(id: "beat", name: "Beat", detail: L("help.beat.detail"),
                             phone: "0808 801 0677", url: URL(string: "https://www.beateatingdisorders.org.uk"))
            ]
        default:
            return [
                HelpResource(id: "anad-us", name: "ANAD Helpline", detail: L("help.anadus.detail"),
                             phone: "+1 888 375 7767", url: URL(string: "https://anad.org")),
                HelpResource(id: "988", name: "988 Lifeline", detail: L("help.988.detail"),
                             phone: "988", url: URL(string: "https://988lifeline.org"))
            ]
        }
    }
}

/// Liste der Hilfe-Adressen mit Anruf- und Web-Knopf.
public struct HelpResourcesView: View {
    @Environment(\.theme) private var theme
    @Environment(\.openURL) private var openURL

    let onClose: (() -> Void)?

    /// - Parameter onClose: Wenn die Ansicht als Blatt geöffnet wird: zeigt oben einen Schließen-Knopf.
    ///   Die Ansicht muss dafür in einem `NavigationStack` liegen.
    public init(onClose: (() -> Void)? = nil) {
        self.onClose = onClose
    }

    public var body: some View {
        List {
            Section {
                Text(L("help.intro"))
                    .font(theme.font(.body))
                    .foregroundStyle(.secondary)
            }
            Section {
                ForEach(HelpResources.eatingDisorder()) { resource in
                    VStack(alignment: .leading, spacing: 8) {
                        Text(resource.name).font(theme.font(.headline, weight: .semibold))
                        Text(resource.detail).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                        HStack(spacing: 12) {
                            if let phone = resource.phone,
                               let url = URL(string: "tel:" + phone.filter { $0.isNumber || $0 == "+" }) {
                                Button { openURL(url) } label: { Label(phone, systemImage: "phone.fill") }
                                    .buttonStyle(.bordered)
                            }
                            if let url = resource.url {
                                Button { openURL(url) } label: { Label(L("help.website"), systemImage: "safari") }
                                    .buttonStyle(.bordered)
                            }
                        }
                        .font(.subheadline)
                        .tint(theme.accent)
                    }
                    .padding(.vertical, 4)
                }
            }
            Section {
                Text(L("help.emergency")).font(theme.font(.footnote)).foregroundStyle(.secondary)
            }
        }
        .navigationTitle(L("help.title"))
        .toolbar {
            if let onClose {
                ToolbarItem(placement: .cancellationAction) {
                    Button(L("common.close"), action: onClose)
                }
            }
        }
    }
}

/// "Keine medizinische Beratung"-Hinweis.
public struct MedicalDisclaimer: View {
    @Environment(\.theme) private var theme

    let text: String?

    /// - Parameter text: eigener Hinweis der App (z. B. "ersetzt keinen Tierarzt"); ohne Angabe der allgemeine Text.
    public init(text: String? = nil) {
        self.text = text
    }

    public var body: some View {
        Label(text ?? L("disclaimer.medical"), systemImage: "info.circle")
            .font(theme.font(.footnote))
            .foregroundStyle(.secondary)
    }
}

/// Bildschirm, wenn jemand unter dem Mindestalter ist.
public struct AgeBlockedView: View {
    @Environment(\.theme) private var theme
    let minimumAge: Int
    let onBack: () -> Void

    public init(minimumAge: Int, onBack: @escaping () -> Void) {
        self.minimumAge = minimumAge
        self.onBack = onBack
    }

    public var body: some View {
        VStack(spacing: 18) {
            Spacer()
            Image(systemName: "hand.raised.fill")
                .font(.system(size: 54))
                .foregroundStyle(theme.gradient)
            Text(L("age.blocked.title", minimumAge))
                .font(theme.font(.title2, weight: .bold))
                .multilineTextAlignment(.center)
            Text(L("age.blocked.body"))
                .font(theme.font(.body))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            Spacer()
            Button(L("age.blocked.back"), action: onBack).buttonStyle(.secondary)
        }
        .padding(28)
    }
}
