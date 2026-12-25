import SwiftUI
import SwiftData
import PhotoCore

/// Reiter „Karte“: die Allergie-Karte aufrecht zum Vorbereiten. „Dem Gegenüber zeigen“ dreht sie zum Personal hin.
struct AllergyCardScreen: View {
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @AppStorage(Keys.cardLanguage) private var languageCode = CardLanguage.deviceDefault.code
    private let household = HouseholdState()

    @State private var fullScreen = false
    @State private var reading = false
    @State private var choosing = false

    private var language: CardLanguage { CardLanguage.find(languageCode) ?? .english }

    var body: some View {
        let profile = household.profile
        let name = household.person.isMe ? nil : household.person.name
        NavigationStack {
            Group {
                if profile.isEmpty { empty } else { card(profile, name: name) }
            }
            .pageBar(onBerry: !profile.isEmpty)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) { PersonMenu(household: household, onBerry: !profile.isEmpty) }.withoutCapsule()
            }
        }
        .fullScreenCover(isPresented: $fullScreen) {
            FullCardView(profile: profile, name: name) { fullScreen = false }
        }
        .sheet(isPresented: $reading) { CardReadingView(profile: profile, name: name) }
        .sheet(isPresented: $choosing) { PersonEditorSheet(personID: household.person.id) }
        .onAppear {
            // Nur für Bildschirmfotos: `-shotCard YES` öffnet gleich die gedrehte Karte.
            if UserDefaults.standard.bool(forKey: "shotCard") { fullScreen = true }
        }
    }

    private var empty: some View {
        Page {
            VStack(alignment: .leading, spacing: 8) {
                Big(T("home.profile.empty"), 34).accessibilityAddTraits(.isHeader)
                Text(T("card.empty.body")).font(.body).foregroundStyle(Palette.soft).fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, sideMargin)
            .padding(.top, 8)
        } actions: {
            Button(T("home.choose")) { choosing = true }.buttonStyle(.ink)
        }
    }

    private func card(_ profile: AllergyProfile, name: String?) -> some View {
        Page {
            CardContent(profile: profile, name: name, language: language)
            VStack(alignment: .leading, spacing: 14) {
                HairLine()
                Text(T("card.intro")).font(.subheadline).foregroundStyle(Palette.soft)
                if !profile.custom.isEmpty { Text(T("card.custom.hint")).font(.subheadline).foregroundStyle(Palette.soft) }
                if language != .appLanguage {
                    Button(T("card.read")) { reading = true }.buttonStyle(.textLink)
                }
                Text(T("card.disclaimer")).font(.footnote).foregroundStyle(Palette.soft)
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, sideMargin)
            .padding(.top, 8)
        } actions: {
            LanguageMenu()
            Button {
                fullScreen = true
                Achievements.noteCardShown(context: context, badges: badges)
            } label: { Text(T("card.face")) }
            .buttonStyle(.ink)
        }
    }
}

/// Sprache der Karte wählen (neun Sprachen, fest in der App).
private struct LanguageMenu: View {
    @AppStorage(Keys.cardLanguage) private var languageCode = CardLanguage.deviceDefault.code

    var body: some View {
        let current = CardLanguage.find(languageCode) ?? .english
        Menu {
            ForEach(CardLanguage.all) { entry in
                Button {
                    Haptics.tick()
                    languageCode = entry.code
                } label: {
                    if entry == current { Label(entry.name, systemImage: "checkmark") } else { Text(entry.name) }
                }
            }
        } label: {
            HStack(spacing: 8) {
                Text(current.name).lineLimit(1).minimumScaleFactor(0.7)
                Image(systemName: "chevron.down").font(.footnote.weight(.semibold)).accessibilityHidden(true)
            }
            .font(.body.weight(.semibold))
            .foregroundStyle(Palette.ink)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity, minHeight: 56)
            .background(Palette.quiet, in: Capsule())
            .contentShape(Capsule())
        }
        .accessibilityLabel(T("card.language", current.name))
    }
}

/// Inhalt der Karte: Allergene groß auf der Fläche, darunter Spuren-Satz, Frage und der englische Rückfall.
struct CardContent: View {
    let profile: AllergyProfile
    /// Name, wenn die Karte nicht für einen selbst ist (z. B. für das Kind).
    let name: String?
    let language: CardLanguage

    /// Viele Einträge werden kleiner, aber nie kleiner als 24 pt: Das Personal liest mit Abstand.
    private var size: CGFloat { profile.count <= 4 ? 38 : (profile.count <= 7 ? 30 : 24) }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 4) {
                if let name { Big(name, 28) }
                Text(language.opening(for: profile.severity)).font(.title3.weight(.semibold)).padding(.bottom, 10)
                ForEach(profile.allergens) { allergen in
                    let label = language.parts(for: allergen)
                    Big(label.name, size)
                    if let examples = label.examples { Text(examples).font(.subheadline).padding(.bottom, 4) }
                }
                ForEach(profile.custom, id: \.self) { Big($0, size) }
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, sideMargin)
            .padding(.top, 12)
            .padding(.bottom, 18)
            .berryPlane()
            CrumbleEdge(recipe: Crumbs.Recipe(fall: 46, seed: 13, cell: 9, keep: 0.8, drop: 8))
            VStack(alignment: .leading, spacing: 10) {
                if profile.severity.tracesMatter { Text(language.severe).font(.body.weight(.semibold)) }
                Text(language.ask).font(.subheadline)
                if language != .english {
                    // Schutz: Versteht jemand die Landessprache nicht, hilft meist Englisch.
                    Text(CardLanguage.englishFallback(for: profile)).font(.footnote).foregroundStyle(Palette.soft)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, sideMargin)
            .padding(.vertical, 8)
        }
        .foregroundStyle(Palette.ink)
        .accessibilityElement(children: .combine)
    }
}

/// Die Karte für den Tisch: Sie steht für das Gegenüber richtig herum. Der Bildschirm wird hell und geht nicht aus.
struct FullCardView: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @AppStorage(Keys.cardLanguage) private var languageCode = CardLanguage.deviceDefault.code
    @AppStorage(Keys.cardFacing) private var facing = true
    let profile: AllergyProfile
    let name: String?
    let onClose: () -> Void

    @State private var savedBrightness: CGFloat?
    @State private var reading = false

    private var language: CardLanguage { CardLanguage.find(languageCode) ?? .english }

    var body: some View {
        Group {
            if typeSize.isAccessibilitySize {
                // Größte Schrift: Karte und Knöpfe rollen zusammen.
                ScrollView {
                    VStack(spacing: 24) {
                        turned
                        controls
                    }
                }
            } else {
                VStack(spacing: 0) {
                    GeometryReader { geo in
                        ScrollView {
                            turned.frame(minHeight: geo.size.height, alignment: facing ? .bottom : .top)
                        }
                        .scrollBounceBehavior(.basedOnSize)
                        // Für das Gegenüber beginnt die Karte an unserer Unterkante.
                        .defaultScrollAnchor(facing ? .bottom : .top)
                        .id(facing)
                    }
                    controls
                }
            }
        }
        .background(Palette.page.ignoresSafeArea())
        .foregroundStyle(Palette.ink)
        // Immer hell, damit das Personal sie bei jedem Licht lesen kann.
        .environment(\.colorScheme, .light)
        .statusBarHidden()
        .sheet(isPresented: $reading) { CardReadingView(profile: profile, name: name) }
        .onAppear(perform: brighten)
        .onDisappear(perform: restoreScreen)
    }

    private var turned: some View {
        CardContent(profile: profile, name: name, language: language)
            // Die Fläche ist nach oben verlängert und darf nicht über die Karte hinausreichen.
            .clipped()
            .rotationEffect(.degrees(facing ? 180 : 0))
    }

    private var controls: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(facing ? T("card.table") : T("card.upright")).font(.title3.weight(.semibold))
            Text(T("card.table.d", language.localizedName)).font(.subheadline).foregroundStyle(Palette.soft)
            if language != .appLanguage {
                Button(T("card.read")) { reading = true }.buttonStyle(.textLink)
            }
            if typeSize.isAccessibilitySize {
                LanguageMenu()
                turnButton
            } else {
                HStack(spacing: 10) {
                    LanguageMenu()
                    turnButton
                }
            }
            Button(T("result.done"), action: onClose).buttonStyle(.ink)
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.horizontal, sideMargin)
        .padding(.top, 14)
        .padding(.bottom, 12)
        .background(Palette.page)
    }

    private var turnButton: some View {
        Button {
            Haptics.tap()
            facing.toggle()
        } label: {
            Label(T("card.turn"), systemImage: "arrow.triangle.2.circlepath").lineLimit(1).minimumScaleFactor(0.7)
        }
        .buttonStyle(.quiet)
    }

    private func brighten() {
        Haptics.tap()
        UIApplication.shared.isIdleTimerDisabled = true
        if !ProcessInfo.processInfo.arguments.contains("-shotStage") {
            savedBrightness = currentScreen?.brightness
            currentScreen?.brightness = 1
        }
    }

    private func restoreScreen() {
        UIApplication.shared.isIdleTimerDisabled = false
        if let savedBrightness { currentScreen?.brightness = savedBrightness }
    }

    private var currentScreen: UIScreen? {
        (UIApplication.shared.connectedScenes.first as? UIWindowScene)?.screen
    }
}

/// Dieselbe Karte in der Sprache der App, zum Nachlesen, was da steht.
private struct CardReadingView: View {
    @Environment(\.dismiss) private var dismiss
    let profile: AllergyProfile
    let name: String?

    var body: some View {
        NavigationStack {
            Page { CardContent(profile: profile, name: name, language: .appLanguage) }
                .pageBar(onBerry: true)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button { dismiss() } label: { Image(systemName: "xmark").foregroundStyle(.white) }
                            .accessibilityLabel(T("common.close"))
                    }
                }
        }
    }
}
