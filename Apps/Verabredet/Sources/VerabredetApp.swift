import SwiftUI
import UIKit
import PhotoCore

@main
struct VerabredetApp: App {
    @State private var core: CoreServices
    @State private var dating = ActiveDatingService.live()
    /// Sprachauswahl im Profil: Wechsel zeichnet die ganze App neu, ohne Neustart.
    @AppStorage(AppLang.key) private var language = ""

    init() {
        let demo = Bundle.main.url(forResource: "DemoCheck", withExtension: "json").flatMap { try? Data(contentsOf: $0) }
        _core = State(initialValue: CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall, demoResult: demo))
    }

    var body: some Scene {
        WindowGroup {
            CoreRoot(
                questions: AppRecipe.questions,
                finishTitle: T("q.finish"),
                onAnswers: { answers in
                    dating.applyOnboarding(cityID: answers["city"], intent: answers["intent"])
                },
                plan: { _, next in Color.clear.onAppear(perform: next) },
                main: { RootView() }
            )
            .environment(core)
            .environment(dating)
            .environment(\.theme, AppRecipe.theme)
            .environment(\.locale, AppLang.locale)
            .id(language)
            .onChange(of: language) { _, _ in
                core.paywall = AppRecipe.paywall
            }
        }
    }
}

/// Einstellungen der App (nur lokal).
enum Prefs {
    static let appearanceKey = "verabredet.appearance"
    static let checkInKey = "verabredet.checkins"
    static let rulesKey = "verabredet.rulesAccepted"
    static let pausedKey = "verabredet.paused"
}

/// Navigation zwischen den Reitern.
@MainActor
@Observable
final class AppNav {
    enum Tab: String, CaseIterable { case plans, mine, meetings, me }
    var tab: Tab = .plans
    var showPropose = false
}

/// Eigene Profilfotos: JPEG-Dateien in „Application Support/Profilfotos“ (nur dieses iPhone, bis der Server kommt).
enum PhotoStore {
    static var folder: URL {
        let base = (try? FileManager.default.url(for: .applicationSupportDirectory, in: .userDomainMask,
                                                 appropriateFor: nil, create: true)) ?? FileManager.default.temporaryDirectory
        let dir = base.appendingPathComponent("Profilfotos", isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir
    }

    /// Speichert ein Foto verkleinert (längste Seite 1600 px) und gibt den Dateinamen zurück.
    static func save(_ data: Data) -> String? {
        guard let image = UIImage(data: data) else { return nil }
        let scaled = downscale(image, maxSide: 1_600)
        guard let jpeg = scaled.jpegData(compressionQuality: 0.85) else { return nil }
        let name = UUID().uuidString + ".jpg"
        do {
            try jpeg.write(to: folder.appendingPathComponent(name), options: .atomic)
            return name
        } catch {
            return nil
        }
    }

    static func load(_ name: String) -> UIImage? {
        UIImage(contentsOfFile: folder.appendingPathComponent(name).path)
    }

    static func delete(_ name: String) {
        try? FileManager.default.removeItem(at: folder.appendingPathComponent(name))
    }

    static func deleteAll() {
        try? FileManager.default.removeItem(at: folder)
    }

    static func downscale(_ image: UIImage, maxSide: CGFloat) -> UIImage {
        let side = max(image.size.width, image.size.height)
        guard side > maxSide else { return image }
        let factor = maxSide / side
        let size = CGSize(width: image.size.width * factor, height: image.size.height * factor)
        let format = UIGraphicsImageRendererFormat.default()
        format.scale = 1
        return UIGraphicsImageRenderer(size: size, format: format).image { _ in
            image.draw(in: CGRect(origin: .zero, size: size))
        }
    }
}

/// Treffen-Begleiter: Rückmelde-Erinnerung je Treffen (an/aus nur auf dem iPhone) und Text zum Teilen.
enum Companion {
    static func isOn(_ meeting: Meeting) -> Bool {
        let ids = UserDefaults.standard.stringArray(forKey: Prefs.checkInKey) ?? []
        return ids.contains(meeting.id.uuidString)
    }

    @MainActor
    static func set(_ on: Bool, for meeting: Meeting, partnerName: String) async {
        var ids = UserDefaults.standard.stringArray(forKey: Prefs.checkInKey) ?? []
        ids.removeAll { $0 == meeting.id.uuidString }
        Reminders.cancel([CheckIn.id(for: meeting)])
        if on {
            guard await Reminders.requestPermission() else {
                UserDefaults.standard.set(ids, forKey: Prefs.checkInKey)
                return
            }
            ids.append(meeting.id.uuidString)
            if CheckIn.shouldSchedule(meeting, now: .now) {
                await Reminders.scheduleOnce(id: CheckIn.id(for: meeting), at: CheckIn.date(for: meeting),
                                             title: T("checkin.title"), body: T("checkin.body", partnerName))
            }
        }
        UserDefaults.standard.set(ids, forKey: Prefs.checkInKey)
    }

    /// Nachricht an die Vertrauensperson (über das Teilen-Menü, ohne Konto der Vertrauensperson). Nur Stadtteil, Zeit,
    /// Vorname und Alter, die Rückmeldezeit; nie ein genauer Ort, den die App gar nicht kennt.
    static func shareText(meeting: Meeting, plan: DatePlan?, partner: Person?) -> String {
        let name = partner.map { "\($0.firstName) (\($0.age))" } ?? "–"
        let what = plan?.what ?? ""
        let place = plan.map { "\($0.district), \(Cities.city($0.cityID).name)" } ?? ""
        return T("share.text", name, meeting.start.shortDayTime, what, place, CheckIn.date(for: meeting).timeText)
    }
}
