import SwiftUI
import SwiftData
import PhotoCore

/// Ergebnis direkt nach dem Foto: speichern, mit der letzten Prüfung desselben Produkts vergleichen, zeigen.
struct CheckResultView: View {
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
    @State private var previous: Check?
    private let household = HouseholdState()

    /// Gelesener Stand: berichtigt, sonst so wie von der KI gelesen.
    private var current: AllergenAnalysis { corrected ?? analysis }

    var body: some View {
        Group {
            if current.isUsable {
                ReportScreen(
                    analysis: current, mode: .fresh(isDemo: isDemo), photos: images, check: check, previous: previous,
                    onClose: onDone, onScan: onRetake, onShowCard: onShowCard,
                    onCorrected: { new in
                        corrected = new
                        check?.update(new)
                        try? context.save()
                    }
                )
            } else {
                unusable
            }
        }
        .onAppear(perform: save)
    }

    /// Kein Lebensmittel oder die Vorderseite der Packung: zählt nicht als Prüfung.
    private var unusable: some View {
        NavigationStack {
            Page {
                VStack(alignment: .leading, spacing: 10) {
                    Big(current.isWrongSide ? T("result.wrongside.title") : T("result.none.title"), 34).accessibilityAddTraits(.isHeader)
                    Text(current.isWrongSide ? T("result.wrongside.body") : (analysis.tip.isEmpty ? T("result.none.body") : analysis.tip))
                        .font(.body)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.horizontal, sideMargin)
                .padding(.top, 8)
            } actions: {
                Button(action: onRetake) { Label(T("result.retake"), systemImage: "camera") }.buttonStyle(.ink)
            }
            .pageBar(onBerry: false)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(action: onDone) { Image(systemName: "xmark").foregroundStyle(Palette.ink) }
                        .accessibilityLabel(T("common.close"))
                }
            }
        }
    }

    private func save() {
        guard check == nil, analysis.isUsable else { return }
        let new = Check(analysis: analysis, photo: images.first.flatMap { ImagePrep.thumbnailJPEG($0) })
        context.insert(new)
        let all = (try? context.fetch(FetchDescriptor<Check>())) ?? []
        let last = ShelfInsights.previous(of: new, in: all)
        // Die Merkliste gehört zum Produkt: Eine neue Prüfung behält den Stern.
        if let last { new.takeFavorites(from: last) }
        try? context.save()
        check = new
        previous = last
        let verdict = AllergenCheck.verdict(for: analysis, profile: household.profile)
        if ReportPage(verdict, profile: household.profile) == .nothingFound { core.notePositiveMoment() }
        Achievements.evaluate(checks: all, badges: badges)
    }
}

/// Eine gespeicherte Prüfung, neu bewertet mit dem heutigen Profil. Frühere Prüfungen desselben Produkts stehen darunter.
struct CheckDetailView: View {
    @Environment(\.modelContext) private var context
    @Query private var all: [Check]
    let first: Check
    let onClose: () -> Void
    let onScan: () -> Void
    let onShowCard: () -> Void

    @State private var older: Check?
    @State private var photo: UIImage?

    init(check: Check, onClose: @escaping () -> Void, onScan: @escaping () -> Void, onShowCard: @escaping () -> Void) {
        first = check
        self.onClose = onClose
        self.onScan = onScan
        self.onShowCard = onShowCard
    }

    private var check: Check { older ?? first }

    var body: some View {
        let check = self.check
        let age = ShelfInsights.daysSince(check.date)
        Group {
            if let analysis = check.analysis {
                ReportScreen(
                    analysis: analysis,
                    mode: .saved(isDue: check.kind == .label && age >= ShelfInsights.recheckDays),
                    photos: photo.map { [$0] } ?? [], check: check,
                    previous: ShelfInsights.previous(of: check, in: all),
                    earlier: ShelfInsights.earlier(than: check, in: all),
                    onClose: onClose, onScan: onScan, onShowCard: onShowCard,
                    onCorrected: { new in
                        check.update(new)
                        try? context.save()
                    },
                    onOpenEarlier: { older = $0 },
                    onDelete: { delete(check) }
                )
                .id(ObjectIdentifier(check))
            } else {
                Color.clear.onAppear(perform: onClose)
            }
        }
        .task(id: ObjectIdentifier(check)) { photo = check.photo.flatMap(UIImage.init(data:)) }
    }

    /// Erst schließen, dann löschen: Die Seite liest die Prüfung noch, solange sie zu sehen ist.
    private func delete(_ check: Check) {
        onClose()
        let context = self.context
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 600_000_000)
            context.delete(check)
            try? context.save()
        }
    }
}
