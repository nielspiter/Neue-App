import SwiftUI
import SwiftData
import PhotoCore

@main
struct PfotencheckApp: App {
    @State private var core: CoreServices
    @State private var badges = BadgeStore(badges: AppRecipe.badges)
    @State private var tab = "home"
    /// Sprachauswahl im Profil: Ein Wechsel zeichnet die ganze App neu, ohne Neustart.
    @AppStorage(AppLang.key) private var language = ""

    @MainActor init() {
        _core = State(initialValue: AppRecipe.services())
    }

    var body: some Scene {
        WindowGroup {
            CoreRoot(
                questions: AppRecipe.questions,
                finishTitle: T("q.finish"),
                onAnswers: { _ in },
                plan: { answers, next in
                    PetSetupView(answers: answers, onContinue: next)
                },
                main: { RootView(tab: $tab) }
            )
            .environment(core)
            .environment(badges)
            .environment(\.theme, AppRecipe.theme)
            .environment(\.onboardingHero, AnyView(WelcomeFigure()))
            .environment(\.paywallHero, AnyView(PaywallFigure()))
            .environment(\.locale, AppLang.locale)
            .id(language)
            .onChange(of: language) { _, new in
                // Auch Fenster von iOS (Kauf, Kamera-Frage) folgen ab dem nächsten Start der gewählten Sprache.
                if new.isEmpty {
                    UserDefaults.standard.removeObject(forKey: "AppleLanguages")
                } else {
                    UserDefaults.standard.set([new], forKey: "AppleLanguages")
                }
                // Der Kern liest seine Texte nur beim Anlegen: Dienste mit den Texten der neuen Sprache neu erzeugen.
                core = AppRecipe.services()
                badges = BadgeStore(badges: AppRecipe.badges)
            }
        }
        .modelContainer(for: [Pet.self, HealthCheck.self])
    }
}

/// Begrüßung: ein Hund mit drei Stellen in drei Stufen und den Wörtern dazu. Zeigt, was die App tut, ohne es zu erklären.
struct WelcomeFigure: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            BodyFigure(species: .dog, coat: .ginger, marks: [
                BodyMark(id: "ear", point: Spots.anchor(.ear, .dog), kind: .finding(.watch)),
                BodyMark(id: "skin", point: Spots.anchor(.skin, .dog), kind: .finding(.soon)),
                BodyMark(id: "paw", point: Spots.anchor(.paw, .dog), kind: .finding(.today))
            ])
            .padding(.horizontal, 18)
            .padding(.top, 22)
            .background(Palette.field, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            VStack(alignment: .leading, spacing: 10) {
                DotLine(level: .watch, text: T("welcome.ear"))
                DotLine(level: .soon, text: T("welcome.skin"))
                DotLine(level: .today, text: T("welcome.paw"))
            }
            Text(T("welcome.privacy")).font(AppFont.rounded(.footnote)).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Bezahlseite: das eigene Tier mit den Stellen, die man im Blick behält.
struct PaywallFigure: View {
    @Query(sort: \Pet.createdAt) private var pets: [Pet]
    @AppStorage("pfote.selectedPet") private var selectedRaw = ""

    var body: some View {
        let pet = pets.first { $0.id.uuidString == selectedRaw } ?? pets.first
        let species = pet?.species ?? .dog
        BodyFigure(species: species, coat: pet?.coat ?? .ginger, marks: [
            BodyMark(id: "ear", point: Spots.anchor(.ear, species), kind: .finding(.watch)),
            BodyMark(id: "skin", point: Spots.anchor(.skin, species), kind: .finding(.soon)),
            BodyMark(id: "paw", point: Spots.anchor(.paw, species), kind: .finding(.watch))
        ])
        .frame(maxWidth: 200)
    }
}

/// Abzeichen. Belohnt Vorsorge und Nachkontrolle, nie "viele Probleme".
@MainActor
enum Achievements {
    static func evaluate(context: ModelContext, badges: BadgeStore) {
        let checks = (try? context.fetch(FetchDescriptor<HealthCheck>())) ?? []
        let pets = (try? context.fetch(FetchDescriptor<Pet>())) ?? []
        badges.evaluate("first_check", when: !checks.isEmpty)
        badges.evaluate("follow_up", when: checks.contains { $0.followUpOfID != nil || $0.followUpDone })
        let allRound = pets.contains { pet in Set(checks.filter { $0.petID == pet.id }.map(\.areaRaw)).count >= 4 }
        badges.evaluate("all_round", when: allRound)
        badges.evaluate("checkup", when: pets.contains { pet in
            guard let last = pet.lastCheckup else { return false }
            return last > pet.createdAt.addingTimeInterval(-60)
        })
        badges.evaluate("checks_10", when: checks.count >= 10)
        badges.evaluate("family", when: pets.count >= 2)
        // Keine Feier über einem Ergebnis: Die Abzeichen stehen still im Profil.
        badges.justUnlocked = nil
    }
}
