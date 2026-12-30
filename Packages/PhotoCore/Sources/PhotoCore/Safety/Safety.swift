import SwiftUI

/// Altersprüfung über das selbst angegebene Geburtsjahr.
public enum AgeGate {
    public static func age(birthYear: Int, now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> Int {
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

/// Nummern gelten nur im eigenen Land. Maßgeblich ist die Region des iPhones, nicht die Sprache.
/// Quellen, alle nur aus Suchauszügen vom 28.12.2026 (die Seiten selbst waren gesperrt), vor dem Hochladen nachsehen:
/// - DE: 0221 892031 bundesgesundheitsministerium.de; 0800 1110111 familienportal.de, hannover.de
/// - AT: 0800 20 11 20 sozialministerium.gv.at, wien.gv.at; 142 gesundheit.gv.at (Notrufnummern)
/// - CH: 143 zh.ch (Dargebotene Hand); Arbeitsgemeinschaft Ess-Störungen aes.ch, dort keine aktuelle Nummer belegt
/// - FR: 09 69 325 900 helloasso.com (FFAB), findahelpline.com; IT: 800 180 969 ilfattoalimentare.it, findahelpline.com
/// - BE: 106 und 107 brussels.be, findahelpline.com (allgemeine Gesprächstelefone, kein eigenes Telefon für Essstörungen belegt)
/// - PL: 116 123 gov.pl (Erwachsene in seelischer Krise); PT: 808 24 24 24, Taste 4 portugal.gov.pt, rtp.pt
/// - GB: 0808 801 0677 nhs.uk; IE: 01 210 7906 bodywhys.ie; US: 1 888 375 7767 anad.org, womenshealth.gov; 988 samhsa.gov
/// - ES, NL: keine landesweite Nummer sicher belegt, deshalb wie alle übrigen Länder nur findahelpline.com, bewusst ohne Nummer
/// - Kostenlos und rund um die Uhr: 142 dsp.at, vaticannews.va; 0800 1110111 betanet.de; 106/107 brussels.be; 116 123 gov.pl.
///   143 kostet laut ch.ch 20 bis 70 Rappen je Anruf. Bei FR, IE, PT ist „kostenlos“ nicht belegt und steht deshalb nicht da.
/// - Zeiten: 0221 892031 bundesgesundheitsministerium.de; 0800 20 11 20 saferinternet.at; 09 69 325 900 cespharm.fr, findahelpline.com.
///   Bodywhys, Beat und ANAD: Quellen nennen verschiedene Uhrzeiten, deshalb nur der Verweis auf die Website.
public enum HelpResources {
    public static func eatingDisorder(regionCode: String? = Locale.current.region?.identifier) -> [HelpResource] {
        switch regionCode?.uppercased() {
        case "DE":
            return [
                HelpResource(id: "bzga", name: "BIÖG (früher BZgA): Infotelefon Essstörungen", detail: L("help.bzga.detail"),
                             phone: "0221 892031", url: URL(string: "https://www.bzga-essstoerungen.de")),
                HelpResource(id: "anad", name: "ANAD e. V.", detail: L("help.anad.detail"),
                             phone: nil, url: URL(string: "https://www.anad.de")),
                HelpResource(id: "ts", name: "TelefonSeelsorge", detail: L("help.ts.detail"),
                             phone: "0800 1110111", url: URL(string: "https://www.telefonseelsorge.de"))
            ]
        case "AT":
            return [
                HelpResource(id: "at-ed", name: "Hotline für Essstörungen", detail: L("help.at.detail"), phone: "0800 201120", url: nil),
                HelpResource(id: "at-142", name: "Telefonseelsorge", detail: L("help.ts.detail"),
                             phone: "142", url: URL(string: "https://www.telefonseelsorge.at"))
            ]
        case "CH":
            return [
                HelpResource(id: "ch-aes", name: "Arbeitsgemeinschaft Ess-Störungen (AES)", detail: L("help.aes.detail"),
                             phone: nil, url: URL(string: "https://www.aes.ch")),
                HelpResource(id: "ch-143", name: "Die Dargebotene Hand, La Main Tendue, Telefono Amico", detail: L("help.143.detail"),
                             phone: "143", url: URL(string: "https://www.143.ch"))
            ]
        case "FR":
            return [
                HelpResource(id: "fr-ffab", name: "Anorexie Boulimie Info Écoute", detail: L("help.fr.detail"),
                             phone: "09 69 325 900", url: URL(string: "https://www.ffab.fr"))
            ]
        case "IT":
            return [
                HelpResource(id: "it-sos", name: "SOS Disturbi Alimentari", detail: L("help.it.detail"),
                             phone: "800 180 969", url: URL(string: "https://www.disturbialimentarionline.it"))
            ]
        case "BE":
            return [
                HelpResource(id: "be-106", name: "Tele-Onthaal (Nederlands)", detail: L("help.ts.detail"),
                             phone: "106", url: URL(string: "https://www.tele-onthaal.be")),
                HelpResource(id: "be-107", name: "Télé-Accueil (français)", detail: L("help.ts.detail"),
                             phone: "107", url: URL(string: "https://www.tele-accueil-bruxelles.be"))
            ]
        case "PL":
            return [
                HelpResource(id: "pl-116123", name: "116 123, 116sos.pl", detail: L("help.pl.detail"),
                             phone: "116 123", url: URL(string: "https://116sos.pl"))
            ]
        case "PT":
            return [
                HelpResource(id: "pt-sns24", name: "SNS 24, Aconselhamento Psicológico", detail: L("help.pt.detail"),
                             phone: "808 24 24 24", url: URL(string: "https://www.sns24.gov.pt"))
            ]
        case "IE":
            return [
                HelpResource(id: "ie-bodywhys", name: "Bodywhys", detail: L("help.ie.detail"),
                             phone: "01 210 7906", url: URL(string: "https://www.bodywhys.ie"))
            ]
        case "GB":
            return [
                HelpResource(id: "beat", name: "Beat", detail: L("help.beat.detail"),
                             phone: "0808 801 0677", url: URL(string: "https://www.beateatingdisorders.org.uk"))
            ]
        case "US":
            return [
                HelpResource(id: "anad-us", name: "ANAD Helpline", detail: L("help.anadus.detail"),
                             phone: "+1 888 375 7767", url: URL(string: "https://anad.org")),
                HelpResource(id: "988", name: "988 Lifeline", detail: L("help.988.detail"),
                             phone: "988", url: URL(string: "https://988lifeline.org"))
            ]
        default:
            // Kein belegter Eintrag für dieses Land: nur das Verzeichnis, nie die Nummer eines anderen Landes.
            return [
                HelpResource(id: "directory", name: "Find A Helpline", detail: L("help.directory.detail"),
                             phone: nil, url: URL(string: "https://findahelpline.com"))
            ]
        }
    }
}

/// Notrufnummer nach der Region des iPhones, nicht nach der Sprache der App.
/// Quellen, nur Suchauszüge vom 28.12.2026: europa.eu und eena.org (112 in der EU, Island, Norwegen, Liechtenstein, Schweiz),
/// ch.ch und bs.ch (144), gov.uk (999 und 112), 112.ie (112 und 999), fcc.gov und alberta.ca (911 in den USA und Kanada).
public enum EmergencyNumbers {
    private static let only112: Set<String> = [
        "AT", "BE", "BG", "CY", "CZ", "DE", "DK", "EE", "ES", "FI", "FR", "GR", "HR", "HU", "IT", "LT", "LU", "LV", "MT", "NL",
        "PL", "PT", "RO", "SE", "SI", "SK", "IS", "LI"
    ]

    /// Leer, wenn für das Land nichts belegt ist: Dann nennt der Satz keine Nummer.
    public static func numbers(regionCode: String? = Locale.current.region?.identifier) -> [String] {
        switch regionCode?.uppercased() {
        case "US", "CA": return ["911"]
        case "GB": return ["999", "112"]
        case "IE": return ["112", "999"]
        case "CH": return ["144", "112"]
        // 112 ist dort die Polizei, der Rettungsdienst hat 113.
        case "NO": return ["113", "112"]
        case let region?: return only112.contains(region) ? ["112"] : []
        case nil: return []
        }
    }

    /// Fertiger Satz in der Sprache der App.
    public static func sentence(regionCode: String? = Locale.current.region?.identifier) -> String {
        let numbers = Self.numbers(regionCode: regionCode)
        switch numbers.count {
        case 0: return L("help.emergency")
        case 1: return L("help.emergency.one", numbers[0])
        default: return L("help.emergency.two", numbers[0], numbers[1])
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
                Text(EmergencyNumbers.sentence()).font(theme.font(.footnote)).foregroundStyle(.secondary)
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
