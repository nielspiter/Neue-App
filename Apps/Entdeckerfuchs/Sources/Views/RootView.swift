import SwiftUI
import SwiftData
import PhotoCore

struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @AppStorage("kids.keepPhotos") private var keepPhotos = false
    @State private var tab = "home"
    @State private var parentsUnlocked = false

    /// Was gerade über dem Hauptbereich liegt.
    enum Cover: String, Identifiable {
        case discover, consent, sleeping, paywallGate
        var id: String { rawValue }
    }
    @State private var cover: Cover?

    var body: some View {
        TabShell(
            tabs: [
                ShellTab(id: "home", title: T("tab.home"), systemImage: "house.fill") {
                    HomeView(onDiscover: discover, onOpenAlbum: { tab = "album" })
                },
                ShellTab(id: "album", title: T("tab.album"), systemImage: "books.vertical.fill") {
                    AlbumView(onDiscover: discover)
                },
                ShellTab(id: "quiz", title: T("tab.quiz"), systemImage: "questionmark.bubble.fill") {
                    QuizView(onDiscover: discover)
                },
                ShellTab(id: "parents", title: T("tab.parents"), systemImage: "lock.fill") {
                    ParentsView(unlocked: parentsUnlocked, onUnlock: { withAnimation { parentsUnlocked = true } }, onLeave: { tab = "home" })
                }
            ],
            selection: $tab,
            scanLabel: T("scan.button"),
            onScan: discover
        )
        .badgeCelebration(store: badges)
        // Elternbereich sperrt sich wieder, sobald das Kind ihn verlässt.
        .onChange(of: tab) { _, new in if new != "parents" { parentsUnlocked = false } }
        .onAppear {
            if let start = ScreenshotSupport.startTab { tab = start }
            ScreenshotSupport.seedIfRequested(context: context, badges: badges)
        }
        .fullScreenCover(item: $cover) { which in
            switch which {
            case .discover:
                DiscoverFlow(profile: FamilyProfile(answers: OnboardingStore.load()), keepPhotos: keepPhotos) { saved in
                    cover = nil
                    if saved { tab = "album" }
                }
            case .consent:
                ParentGated(reason: T("gate.reason.consent"), onCancel: { cover = nil }) {
                    ConsentView(showsLater: false) {
                        cover = ParentConsent.isGiven ? .discover : nil
                    }
                }
            case .sleeping:
                RefusalView(
                    title: T("sleep.title"), message: T("sleep.body", AppRecipe.freePerDay), sleeping: true,
                    retakeTitle: T("sleep.parents"),
                    retake: { cover = .paywallGate },
                    close: { cover = nil }
                )
            case .paywallGate:
                ParentGated(reason: T("gate.reason.paywall"), onCancel: { cover = nil }) {
                    PaywallView(content: core.paywall) { cover = nil }
                }
            }
        }
        .reviewPrompt(core: core, isBusy: cover != nil)
        // Pflicht laut Kern-Anleitung: Startargument -shotScan YES öffnet den Ablauf für Bildschirmfotos.
        .onChange(of: core.wantsImmediateScan, initial: true) { _, wants in
            guard wants else { return }
            core.wantsImmediateScan = false
            cover = UserDefaults.standard.bool(forKey: "shotConsent") ? .consent : .discover
        }
    }

    /// Entdecken: erst Zustimmung der Eltern, dann Tageskontingent, dann der Ablauf.
    private func discover() {
        if !ParentConsent.isGiven && !UserDefaults.standard.bool(forKey: "shotScan") {
            cover = .consent
        } else if !core.purchases.hasAccess && DailyAllowance.left() == 0 {
            cover = .sleeping
        } else {
            cover = .discover
        }
    }
}

/// Nur für automatische Bildschirmfotos in der CI (`-seedDemo YES -startTab album`).
@MainActor
enum ScreenshotSupport {
    static var startTab: String? { UserDefaults.standard.string(forKey: "startTab") }

    static func seedIfRequested(context: ModelContext, badges: BadgeStore) {
        let defaults = UserDefaults.standard
        guard defaults.bool(forKey: "seedDemo"),
              ((try? context.fetchCount(FetchDescriptor<Find>())) ?? 0) == 0,
              let url = Bundle.main.url(forResource: "DemoFind", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let demo = try? JSONDecoder().decode(FindAnalysis.self, from: data).cleaned else { return }
        if !ParentConsent.isGiven { ParentConsent.give(core: nil) }
        // Erfundene Beispiel-Funde: Name, Kategorie, Merkmale, Tage zurück.
        let samples: [(String, FindCategory, [String], Int)] = [
            (T("seed.excavator"), .vehicles, ["yellow", "has_wheels", "made_of_metal", "huge", "outdoors"], 0),
            (T("seed.dandelion"), .plants, ["yellow", "grows", "alive", "outdoors"], 1),
            (T("seed.snail"), .animals, ["alive", "tiny", "outdoors"], 2),
            (T("seed.cloud"), .nature, ["soft", "outdoors", "huge"], 3),
            (T("seed.whisk"), .home, ["made_of_metal", "shiny", "indoors"], 5),
            (T("seed.bridge"), .buildings, ["made_of_stone", "huge", "outdoors"], 8)
        ]
        for sample in samples {
            var analysis = demo
            analysis.name = sample.0
            analysis.displayName = sample.0
            analysis.category = sample.1.rawValue
            analysis.traits = sample.2
            analysis.subjectKind = sample.1 == .animals ? "animal" : sample.1 == .plants ? "plant" : "thing"
            analysis.parentTip = T("seed.tip.\(sample.1.rawValue)")
            // Echte, gemeinfreie Fotos, wo vorhanden (Resources/DemoPhotos, Lizenzen dort); sonst Sticker.
            let find = Find(analysis: analysis, photo: sample.1 == .plants ? DemoPhotos.jpeg("demo-pusteblume") : nil)
            find.date = Calendar.current.date(byAdding: .day, value: -sample.3, to: .now) ?? .now
            find.quizAsked = 3
            find.quizCorrect = sample.3 % 2 == 0 ? 3 : 2
            context.insert(find)
        }
        // Der Demo-Fund selbst (Marienkäfer).
        context.insert(Find(analysis: demo, photo: DemoPhotos.jpeg("demo-kaefer")))
        try? context.save()
        Achievements.evaluate(context: context, badges: badges)
        badges.justUnlocked = nil
    }
}

/// Gemeinfreie Beispielfotos, nur für Bildschirmfotos und Demo (Herkunft: Resources/DemoPhotos/LIZENZEN.md).
enum DemoPhotos {
    static func image(_ name: String) -> UIImage? {
        Bundle.main.url(forResource: name, withExtension: "jpg").flatMap { try? Data(contentsOf: $0) }.flatMap(UIImage.init(data:))
    }

    static func jpeg(_ name: String) -> Data? {
        image(name).flatMap { ImagePrep.thumbnailJPEG($0) }
    }
}
