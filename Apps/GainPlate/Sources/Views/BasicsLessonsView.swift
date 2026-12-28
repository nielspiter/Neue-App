import SwiftUI
import SwiftData
import PhotoCore

// Paket P8 (Nr. 42, 44): Lernseiten „Grundlagen“ und das Angebot „Apple Health verbinden“ nach dem Fragebogen.
// Regeln ohne Ansicht stehen in `BasicsLessons.swift` (`P8Start`, `BasicsLesson`).

// MARK: - Schritte zwischen Fragebogen und Plan

/// Steht im Plan-Schritt des Kerns vor dem Plan, ohne den Kern zu ändern: erst die Grundlagen (überspringbar), dann
/// einmal das Health-Angebot (nur ohne Schutzfall, nur mit Tippen), dann der Plan wie bisher.
struct P8StartSteps<Content: View>: View {
    @Environment(PlanStore.self) private var planStore
    @AppStorage(P8Start.basicsSeenKey) private var basicsSeen = false
    @AppStorage(P8Start.healthAskedKey) private var healthAsked = false
    /// Einmal festgehalten: Nach „Verbinden“ ist Health eingeschaltet, die Seite soll trotzdem ihr Ergebnis zeigen.
    @State private var healthOffered: Bool? = nil
    @ViewBuilder let content: () -> Content

    private var offeredNow: Bool {
        P8Start.offersHealth(plan: planStore.plan, available: HealthBridge.isAvailable, anyOn: HealthSettings.anyOn)
    }

    var body: some View {
        let offered: Bool = healthOffered ?? offeredNow
        let step: P8Start.Step = P8Start.step(basicsSeen: basicsSeen, healthAsked: healthAsked, healthOffered: offered,
                                              screenshotRun: P8Start.screenshotRun, shot: P8Start.shot,
                                              basicsLater: Z2StartTrim.hides(stage2: Z2Start.isOn()))
        Group {
            switch step {
            case .basics:
                BasicsLessonsView(mode: .start, onDone: {
                    withAnimation(.easeInOut) { basicsSeen = true }
                })
                .transition(.opacity)
            case .health:
                HealthStartOfferView(onDone: {
                    withAnimation(.easeInOut) { healthAsked = true }
                }, autoConnect: NewQuestionnaire.connectsHealthRightAway(OnboardingStore.load()))
                .transition(.opacity)
            case .plan:
                content()
            }
        }
        .onAppear {
            if healthOffered == nil { healthOffered = offeredNow }
        }
    }
}

// MARK: - Grundlagen nach der ersten Mahlzeit

/// Zeile auf „Heute“: öffnet die Grundlagen einmal nach der ersten Mahlzeit; „Schließen“ nimmt sie weg.
/// Sie bleiben unter „Hilfe und Kontakt“ erreichbar.
struct BasicsAfterMealRow: View {
    @AppStorage(P8Start.basicsSeenKey) private var basicsSeen = false
    @State private var showsBasics = false

    var body: some View {
        HStack(spacing: SurfaceStyle.current.spacing.m) {
            Button {
                showsBasics = true
            } label: {
                Label(T("p8.basics.title"), systemImage: "book")
                    .font(.subheadline.weight(.semibold))
                    .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                    .contentShape(Rectangle())
            }
            Button(T("common.close")) { basicsSeen = true }
                .font(.footnote.weight(.semibold))
                .frame(minHeight: 44)
        }
        .buttonStyle(.borderless)
        .surfaceCard()
        .sheet(isPresented: $showsBasics, onDismiss: { basicsSeen = true }) {
            NavigationStack {
                BasicsLessonsView(mode: .start, onDone: { showsBasics = false })
            }
        }
    }
}

/// Zeile auf „Heute“ nach der ersten Mahlzeit, auch ohne Foto: öffnet die Seite „Erinnerungen“; „Schließen“ nimmt sie weg.
struct RemindersAfterMealRow: View {
    @AppStorage(Z2StartReminders.askedKey) private var asked = false
    @State private var showsPage = false

    var body: some View {
        HStack(spacing: SurfaceStyle.current.spacing.m) {
            Button {
                showsPage = true
            } label: {
                Label(T("z2s.rem.title"), systemImage: "bell.badge")
                    .font(.subheadline.weight(.semibold))
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                    .contentShape(Rectangle())
            }
            Button(T("common.close")) { asked = true }
                .font(.footnote.weight(.semibold))
                .frame(minHeight: 44)
        }
        .buttonStyle(.borderless)
        .surfaceCard()
        .sheet(isPresented: $showsPage) {
            Z2StartRemindersView(onDone: {
                showsPage = false
                asked = true
            })
        }
    }
}

// MARK: - Grundlagen

/// Kurze Lernseiten zum Wischen. Nach dem Fragebogen mit „Überspringen“, in der Hilfe zum Nachlesen.
struct BasicsLessonsView: View {
    enum Mode { case start, help }

    @Environment(\.theme) private var theme
    @Environment(\.dismiss) private var dismiss
    @Environment(PlanStore.self) private var planStore
    let mode: Mode
    var onDone: () -> Void = {}
    @State private var index = 0

    var body: some View {
        let pages: [BasicsLesson] = BasicsLesson.pages(plan: planStore.plan)
        TabView(selection: $index) {
            ForEach(Array(pages.enumerated()), id: \.offset) { offset, lesson in
                page(lesson, number: offset + 1, count: pages.count)
                    .tag(offset)
            }
        }
        .tabViewStyle(.page(indexDisplayMode: .never))
        .safeAreaInset(edge: .bottom) { buttons(count: pages.count) }
        .screenBackground()
        .navigationTitle(T("p8.basics.title"))
        .navigationBarTitleDisplayMode(.inline)
    }

    private func page(_ lesson: BasicsLesson, number: Int, count: Int) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text(T("p8.basics.step", number, count))
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(Color.surfaceSecondary)
                    .padding(.top, mode == .start ? 48 : 16)
                Image(systemName: lesson.symbol)
                    .font(.system(size: 44, weight: .regular))
                    .foregroundStyle(theme.accent)
                    .accessibilityHidden(true)
                Text(lesson.title)
                    .font(theme.font(.title, weight: .bold))
                    .fixedSize(horizontal: false, vertical: true)
                Text(lesson.body(plan: planStore.plan))
                    .font(.body)
                    .fixedSize(horizontal: false, vertical: true)
                if let source = lesson.source {
                    Label(source, systemImage: "text.book.closed")
                        .font(.footnote)
                        .foregroundStyle(Color.surfaceSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 24)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func buttons(count: Int) -> some View {
        let last: Bool = index >= count - 1
        let title: String
        if !last {
            title = T("p8.basics.next")
        } else {
            title = mode == .start ? T("p8.basics.finish") : T("p8.basics.close")
        }
        return VStack(spacing: 10) {
            Button(title) {
                if last {
                    finish()
                } else {
                    withAnimation(.easeInOut) { index += 1 }
                }
            }
            .surfacePrimaryButton()
            if mode == .start && !last {
                Button(T("p8.basics.skip")) { onDone() }
                    .font(.body.weight(.semibold))
                    .buttonStyle(.plain)
                    .foregroundStyle(theme.accent)
                    .padding(.vertical, 4)
            }
        }
        .padding(.horizontal, 24)
        .padding(.top, 8)
        .padding(.bottom, 12)
        .background(.bar)
    }

    private func finish() {
        switch mode {
        case .start: onDone()
        case .help: dismiss()
        }
    }
}

/// Zeile in „Hilfe und Kontakt“: die Grundlagen jederzeit wieder öffnen.
struct BasicsHelpSection: View {
    var body: some View {
        Section {
            NavigationLink {
                BasicsLessonsView(mode: .help)
            } label: {
                Label {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(T("p8.basics.row"))
                        Text(T("p8.basics.row.d"))
                            .font(.footnote)
                            .foregroundStyle(Color.surfaceSecondary)
                            .lineLimit(2)
                    }
                } icon: {
                    Image(systemName: "graduationcap")
                        .foregroundStyle(Color.surfaceSecondary)
                }
            }
        }
    }
}

// MARK: - Apple Health nach dem Fragebogen

/// Einmaliges Angebot direkt nach dem Fragebogen (Nr. 44). Nutzt denselben Weg wie `HealthOfferCard`: Nur „Gewicht
/// lesen“ wird eingeschaltet, Apple fragt nach der Erlaubnis, dann kommen die Wiegungen der letzten 30 Tage
/// (`HealthMerge.importDays`); eigene Einträge gehen vor. Ohne Tippen passiert nichts.
struct HealthStartOfferView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @AppStorage(HealthSettings.readWeight) private var readWeight = false
    @AppStorage(HealthOfferCard.dismissedKey) private var offerDismissed = false
    let onDone: () -> Void
    /// GP-0114: Im Fragebogen schon „Verbinden“ gewählt: Apples Abfrage startet hier ohne zweites Tippen.
    var autoConnect: Bool = false
    @State private var working = false
    @State private var imported: Int? = nil

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Image(systemName: "heart.text.square")
                    .font(.system(size: 56, weight: .regular))
                    .foregroundStyle(theme.accent)
                    .padding(.top, 48)
                    .accessibilityHidden(true)
                Text(T("p8.health.title"))
                    .font(theme.font(.largeTitle, weight: .bold))
                    .fixedSize(horizontal: false, vertical: true)
                Text(T("p8.health.body", HealthMerge.importDays))
                    .font(.body)
                    .fixedSize(horizontal: false, vertical: true)
                VStack(alignment: .leading, spacing: 10) {
                    point(T("p8.health.point.weight"), "scalemass")
                    point(T("p8.health.point.own"), "hand.raised")
                    point(T("p8.health.point.ai"), "lock.shield")
                    point(T(Stage2Wording.key("p8.health.point.later")), "gearshape")
                }
                if let imported {
                    Text(imported > 0 ? T("p8.health.done", imported) : T(Stage2Wording.key("p8.health.none")))
                        .font(.subheadline.weight(.semibold))
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .padding(.horizontal, 24)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: 10) {
                if imported == nil {
                    Button(T("p8.health.connect")) {
                        Task { await connect() }
                    }
                    .surfacePrimaryButton()
                    .disabled(working)
                    Button(T("p8.health.later")) { onDone() }
                        .font(.body.weight(.semibold))
                        .buttonStyle(.plain)
                        .foregroundStyle(theme.accent)
                        .padding(.vertical, 4)
                        .disabled(working)
                } else {
                    Button(T("p8.health.continue"), action: onDone)
                        .surfacePrimaryButton()
                }
            }
            .padding(.horizontal, 24)
            .padding(.top, 8)
            .padding(.bottom, 12)
            .background(.bar)
        }
        .screenBackground()
        .task {
            if autoConnect, imported == nil, !working { await connect() }
        }
    }

    private func point(_ text: String, _ symbol: String) -> some View {
        Label {
            Text(text)
                .font(.subheadline)
                .foregroundStyle(Color.surfaceSecondary)
                .fixedSize(horizontal: false, vertical: true)
        } icon: {
            Image(systemName: symbol)
                .foregroundStyle(Color.surfaceSecondary)
        }
    }

    private func connect() async {
        working = true
        defer { working = false }
        readWeight = true
        _ = await HealthBridge.requestAccess()
        let result: HealthSync.Result = await HealthSync.run(context: context)
        // Das Angebot im Fortschritt kommt danach nicht noch einmal.
        offerDismissed = true
        imported = result.weights
        Haptics.success()
    }
}
