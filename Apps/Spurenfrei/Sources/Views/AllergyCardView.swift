import SwiftUI
import SwiftData
import PhotoCore

/// Reiter „Karte“: die Allergie-Karte aufrecht zum Vorbereiten. „Dem Gegenüber zeigen“ dreht sie zum Personal hin.
struct AllergyCardScreen: View {
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @AppStorage(Keys.cardLanguage) private var languageCode = CardLanguage.deviceDefault.code
    private let household = HouseholdState()

    @Environment(\.dynamicTypeSize) private var typeSize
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
            // Kompakt, damit auch die englische Zeile ganz über den Knöpfen steht.
            CardContent(profile: profile, name: name, language: language, compact: true)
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
            if typeSize.isAccessibilitySize {
                LanguageMenu()
                faceButton
            } else {
                HStack(spacing: 10) {
                    LanguageMenu().frame(width: 120)
                    faceButton
                }
            }
        }
    }

    private var faceButton: some View {
        Button {
            fullScreen = true
            Achievements.noteCardShown(context: context, badges: badges)
        } label: { Text(T("card.face")) }
        .buttonStyle(.ink)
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
    /// Etwas dichter, wenn die Karte sonst nicht ganz ins Bild passt. Der Wortlaut ist derselbe.
    var compact = false

    /// Viele Einträge werden kleiner, aber nie kleiner als 24 pt: Das Personal liest mit Abstand.
    private var size: CGFloat {
        if profile.count > 7 { return 24 }
        if profile.count > 4 { return compact ? 26 : 30 }
        return compact ? 32 : 38
    }

    private var edge: Crumbs.Recipe {
        compact ? Crumbs.Recipe(fall: 32, seed: 13, cell: 8, keep: 0.8, drop: 6) : Crumbs.Recipe(fall: 46, seed: 13, cell: 9, keep: 0.8, drop: 8)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 4) {
                if let name { Big(name, 28) }
                Text(language.opening(for: profile.severity)).font(.title3.weight(.semibold)).padding(.bottom, compact ? 6 : 10)
                ForEach(profile.allergens) { allergen in
                    let label = language.parts(for: allergen)
                    Big(label.name, size)
                    if let examples = label.examples { Text(examples).font(.subheadline).padding(.bottom, 4) }
                }
                ForEach(profile.custom, id: \.self) { Big($0, size) }
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, sideMargin)
            .padding(.top, compact ? 8 : 12)
            .padding(.bottom, compact ? 12 : 18)
            .berryPlane()
            CrumbleEdge(recipe: edge)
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

/// Wo auf dem ganzen Bildschirm Kartentext stehen darf: immer unter der Kameraaussparung und über dem unteren Rand.
/// Der Abstand ist nie null. Berührt eine Rollfläche den Sicherheitsrand, zeichnet das System sie sonst bis unter die Kamera weiter.
struct CardRoom: Equatable {
    /// Höhe des ganzen Bildschirms mit beiden Rändern.
    let screen: CGFloat
    let safeTop: CGFloat
    let safeBottom: CGFloat

    static let gapTop: CGFloat = 12
    static let gapBottom: CGFloat = 4

    var top: CGFloat { safeTop + Self.gapTop }
    var bottom: CGFloat { screen - safeBottom - Self.gapBottom }
    var height: CGFloat { max(0, bottom - top) }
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
    private static let cardStart = "cardStart"

    private var language: CardLanguage { CardLanguage.find(languageCode) ?? .english }

    var body: some View {
        GeometryReader { geo in
            let safe = geo.safeAreaInsets
            let room = CardRoom(screen: geo.size.height + safe.top + safe.bottom, safeTop: safe.top, safeBottom: safe.bottom)
            cardAndControls
                .frame(width: geo.size.width, height: room.height)
                .padding(.top, room.top - safe.top)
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

    @ViewBuilder
    private var cardAndControls: some View {
        if typeSize.isAccessibilitySize {
            // Größte Schrift: Karte und Knöpfe rollen zusammen. Für das Gegenüber steht zuerst der Anfang der Karte da, die Allergie und die
            // Zutaten; darunter schaut die Überschrift der Knöpfe hervor.
            ScrollViewReader { reader in
                ScrollView {
                    VStack(spacing: 24) {
                        turned(compact: false)
                        controls.background(alignment: .top) { Color.clear.frame(height: 64).id(Self.cardStart) }
                    }
                }
                .onChange(of: facing, initial: true) { _, now in
                    guard now else { return }
                    DispatchQueue.main.async { reader.scrollTo(Self.cardStart, anchor: .bottom) }
                }
            }
        } else {
            VStack(spacing: 0) {
                // Passt die Karte nicht ganz, wird sie erst dichter gesetzt und rollt erst dann.
                ViewThatFits(in: .vertical) {
                    turned(compact: false).frame(maxHeight: .infinity, alignment: nearEdge)
                    turned(compact: true).frame(maxHeight: .infinity, alignment: nearEdge)
                    rolling
                }
                .frame(maxHeight: .infinity)
                controls
            }
        }
    }

    /// Für das Gegenüber beginnt die Karte an unserer Unterkante.
    private var nearEdge: Alignment { facing ? .bottom : .top }

    /// Sehr viele Einträge: Die Karte rollt. Der weiche Rand zeigt, dass es weitergeht, und liegt am Ende neben dem Text.
    private var rolling: some View {
        ScrollView {
            turned(compact: true).padding(facing ? .top : .bottom, 20)
        }
        .defaultScrollAnchor(facing ? .bottom : .top)
        .scrollIndicatorsFlash(onAppear: true)
        .id(facing)
        .overlay(alignment: facing ? .top : .bottom) {
            LinearGradient(colors: [Palette.page, Palette.page.opacity(0)], startPoint: facing ? .top : .bottom, endPoint: facing ? .bottom : .top)
                .frame(height: 20)
                .allowsHitTesting(false)
        }
    }

    private func turned(compact: Bool) -> some View {
        CardContent(profile: profile, name: name, language: language, compact: compact)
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
                doneButton
            } else {
                // Eine Reihe: So bleibt der Platz der Karte.
                HStack(spacing: 10) {
                    LanguageMenu()
                    turnButton
                    doneButton
                }
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.horizontal, sideMargin)
        .padding(.top, 14)
        .padding(.bottom, 8)
        .background(Palette.page)
    }

    private var doneButton: some View {
        Button(action: onClose) { Text(T("result.done")).lineLimit(1).minimumScaleFactor(0.7) }.buttonStyle(.ink)
    }

    private var turnButton: some View {
        Button {
            Haptics.tap()
            facing.toggle()
        } label: {
            Text(T("card.turn")).lineLimit(1).minimumScaleFactor(0.7)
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
