import SwiftUI
import SwiftData
import PhotoCore

/// Start „Typ“: oben der eigene Farbfächer, darunter Name, Stand, ein Satz und genau ein Knopf.
/// Wer weiter scrollt, findet den nächsten Schritt und den Nachbartyp.
struct TypeView: View {
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Environment(CoreServices.self) private var core
    @Query(sort: \TypeReading.date, order: .reverse) private var readings: [TypeReading]
    @State private var showManual = false

    let onScan: () -> Void
    let onCheck: () -> Void
    let onTest: () -> Void
    let onShow: (SeasonTab) -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Ink.gap) {
                if let reading = readings.first {
                    header(reading)
                    nextStep(reading.type)
                    if let analysis = ColorInsights.latestAnalysis(readings), let other = analysis.runnerUpType, other != reading.type {
                        neighbour(other, difference: analysis.runnerUpDifference)
                    }
                    Text(T("honest.note")).quietText(13)
                } else {
                    welcome
                }
            }
            .padding(.horizontal, Ink.margin)
            .padding(.top, 8)
            .padding(.bottom, Ink.gap)
        }
        .clockGuard()
        .inkGround()
        .sheet(isPresented: $showManual) {
            ManualTypePicker { type in
                context.insert(TypeReading(manual: type))
                try? context.save()
                Achievements.evaluate(context: context, badges: badges)
                showManual = false
            }
        }
    }

    // MARK: Noch kein Farbtyp

    private var welcome: some View {
        VStack(alignment: .leading, spacing: 14) {
            CoverFan(colors: SeasonType.overview)
            Text(T("welcome.title")).heroText()
            Text(T("welcome.sub")).bodyText(Ink.quiet)
            Button(T("welcome.start"), action: onScan).buttonStyle(InkButtonStyle()).padding(.top, 8)
            if !core.purchases.hasAccess {
                Text(T("welcome.free", core.gate.freeScansLeft)).quietText().frame(maxWidth: .infinity)
            }
            Button(T("test.entry.new"), action: onTest).linkText().frame(maxWidth: .infinity).padding(.top, 6)
            Button(T("welcome.manual")) { showManual = true }.linkText().frame(maxWidth: .infinity)
        }
    }

    // MARK: Mit Farbtyp

    private func header(_ reading: TypeReading) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            InteractiveFan(colors: reading.type.palette).id(reading.type)
            Text(reading.type.title).heroText(44)
            Text(reading.type.short).bodyText()
            StatusLine(readings: readings)
            Button(T("check.title"), action: onCheck).buttonStyle(InkButtonStyle()).padding(.top, 12)
        }
    }

    @ViewBuilder
    private func nextStep(_ type: SeasonType) -> some View {
        let confirmations = ColorInsights.confirmations(readings, for: type)
        let step = ColorInsights.nextStep(confirmations: confirmations, hasPhoto: readings.contains { $0.photo != nil })
        VStack(alignment: .leading, spacing: 6) {
            Text(step.title).sectionText()
            Text(step.detail).bodyText(Ink.quiet)
            switch step {
            case .confirm:
                Button(T("next.confirm.go"), action: onScan).linkText()
                Button(T("test.entry"), action: onTest).linkText()
                ReminderRow()
            case .drape:
                Button(T("next.drape.go")) { onShow(.drape) }.linkText()
            case .colors:
                Button(T("next.colors.go")) { onShow(.palette) }.linkText()
            }
        }
    }

    private func neighbour(_ other: SeasonType, difference: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(T("reading.neighbour", other.title)).sectionText()
            if !difference.isEmpty { Text(SeasonType.localized(difference)).bodyText(Ink.quiet) }
            Button(T("neighbour.compare")) { onShow(.drape) }.linkText()
        }
    }
}

/// „Bestätigt · Sicherheit mittel · 27. Nov.“ in einer Zeile; wird es eng, fällt das Datum weg.
struct StatusLine: View {
    let readings: [TypeReading]

    var body: some View {
        let status = ColorInsights.shortStatus(readings)
        ViewThatFits(in: .horizontal) {
            if let date = readings.first?.date {
                Text("\(status) · \(date.dayMonth)").quietText().lineLimit(1).fixedSize()
            }
            Text(status).quietText().lineLimit(1).fixedSize()
            Text(status).quietText()
        }
    }
}

/// Wer seinen Typ schon kennt, wählt ihn ohne Foto.
struct ManualTypePicker: View {
    @Environment(\.dismiss) private var dismiss
    let onPick: (SeasonType) -> Void

    var body: some View {
        NavigationStack {
            List {
                ForEach(Season.allCases) { season in
                    Section(season.title) {
                        ForEach(SeasonType.allCases.filter { $0.season == season }) { type in
                            Button { onPick(type) } label: { row(type) }
                        }
                    }
                }
            }
            .listStyle(.plain)
            .navigationTitle(T("manual.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
            }
        }
        .tint(Ink.text)
    }

    private func row(_ type: SeasonType) -> some View {
        HStack(spacing: 14) {
            ColorFan(colors: type.palette, opens: false).frame(width: 76).allowsHitTesting(false).accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(type.title).bodyText(weight: .semibold)
                Text(type.short).quietText(14)
            }
        }
    }
}

/// Erinnerung an das Bestätigungs-Selfie. Zeigt nur dann „geplant“, wenn iOS die Mitteilung wirklich vorgemerkt hat.
struct ReminderRow: View {
    @Environment(\.openURL) private var openURL
    @Environment(\.scenePhase) private var scenePhase
    @State private var state: ConfirmReminder.State = .none

    var body: some View {
        Group {
            switch state {
            case .none:
                Button(T("next.remind")) { Task { state = await ConfirmReminder.schedule() } }.linkText()
            case .planned(let date):
                VStack(alignment: .leading, spacing: 0) {
                    Text(T("next.remind.on", date.dayMonth)).quietText()
                    Button(T("next.remind.off")) {
                        ConfirmReminder.cancel()
                        state = .none
                    }
                    .linkText()
                }
            case .denied:
                VStack(alignment: .leading, spacing: 0) {
                    Text(T("next.remind.denied")).quietText()
                    Button(T("settings.open")) {
                        if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                    }
                    .linkText()
                }
            }
        }
        .task { state = await ConfirmReminder.current() }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { Task { state = await ConfirmReminder.current() } }
        }
    }
}
