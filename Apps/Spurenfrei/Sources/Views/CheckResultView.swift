import SwiftUI
import SwiftData
import PhotoCore

/// Ergebnis direkt nach dem Foto: Prüfbericht, darunter genau ein klarer nächster Schritt.
struct CheckResultView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Environment(CoreServices.self) private var core

    let images: [UIImage]
    let analysis: AllergenAnalysis
    let isDemo: Bool
    let onRetake: () -> Void
    let onShowCard: () -> Void
    let onDone: () -> Void

    @State private var check: Check?
    @State private var corrected: AllergenAnalysis?
    @State private var correcting = false

    /// Gelesener Stand: berichtigt, sonst so wie von der KI gelesen.
    private var current: AllergenAnalysis { corrected ?? analysis }
    @State private var previous: Check?
    @AppStorage(AllergyProfile.storageKey) private var answersData = Data()
    @AppStorage(Household.extrasKey) private var extrasData = Data()
    @AppStorage(Household.activeKey) private var activeID = Person.meID
    private var people: [Person] { Household.people(answersData: answersData, extrasData: extrasData) }
    private var person: Person { Household.active(people, id: activeID) }
    private var profile: AllergyProfile { person.profile }

    var body: some View {
        NavigationStack {
            Group {
                if current.isUsable {
                    content
                } else {
                    EmptyStateView(systemImage: current.isWrongSide ? "arrow.uturn.backward.circle" : "text.viewfinder",
                                   title: current.isWrongSide ? T("result.wrongside.title") : T("result.none.title"),
                                   message: current.isWrongSide ? T("result.wrongside.body")
                                       : (analysis.tip.isEmpty ? T("result.none.body") : analysis.tip),
                                   actionTitle: T("result.retake"), action: onRetake)
                }
            }
            .screenBackground()
            .navigationTitle(T("result.title"))
            .navigationBarTitleDisplayMode(.inline)
            // Leiste mit Hintergrund, damit gescrollter Text nicht unter der Uhr durchscheint (Design-Prüfung Lauf 2).
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.close"), action: onDone)
                }
                if let check {
                    ToolbarItem(placement: .primaryAction) { FavoriteButton(check: check) }
                }
            }
        }
        .onAppear(perform: save)
        .sheet(isPresented: $correcting) {
            CorrectionView(photo: images.first, analysis: current) { new in
                corrected = new
                check?.update(new)
                try? context.save()
            }
        }
    }

    private var content: some View {
        ScrollViewReader { proxy in
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                PersonPicker(people: people, activeID: $activeID)
                CheckReport(
                    analysis: current, profile: profile,
                    productName: current.product.name, brand: current.product.brand,
                    photos: images,
                    changes: previous.flatMap { $0.analysis }.map { ShelfInsights.changes(from: $0, to: current, custom: profile.custom) },
                    previousDate: previous?.date,
                    personName: person.isMe ? nil : person.name,
                    onCorrect: current.kind == .label ? { correcting = true } : nil
                )
                if isDemo { DemoPill() }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .onAppear {
            // Nur für Bildschirmfotos: `-shotIngredients YES` zeigt die gelesene Zutatenliste (Beleg für B2.1).
            if UserDefaults.standard.bool(forKey: "shotIngredients") {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { proxy.scrollTo(CheckReport.ingredientsID, anchor: .top) }
            }
        }
        }
        .safeAreaInset(edge: .bottom) { actions }
    }

    private var actions: some View {
        VStack(spacing: 10) {
            switch current.kind {
            case .dish, .menu:
                Button(action: onShowCard) { Label(T("result.card"), systemImage: "person.text.rectangle.fill") }
                    .buttonStyle(.primary)
                Button(T("result.done"), action: onDone).buttonStyle(.secondary)
            default:
                if current.listReadable != .full {
                    Button(action: onRetake) { Label(T("result.retakeBetter"), systemImage: "camera.fill") }
                        .buttonStyle(.primary)
                    Button(T("result.done"), action: onDone).buttonStyle(.secondary)
                } else {
                    Button(T("result.done"), action: onDone).buttonStyle(.primary)
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 10)
        .background(.bar)
    }

    private func save() {
        guard check == nil, analysis.isUsable else { return }
        let new = Check(analysis: analysis, photo: images.first.flatMap { ImagePrep.thumbnailJPEG($0) })
        context.insert(new)
        try? context.save()
        check = new
        let all = (try? context.fetch(FetchDescriptor<Check>())) ?? []
        previous = ShelfInsights.previous(of: new, in: all)
        if AllergenCheck.verdict(for: analysis, profile: profile).level == .nothingFound { core.notePositiveMoment() }
        Achievements.evaluate(checks: all, badges: badges)
    }
}
