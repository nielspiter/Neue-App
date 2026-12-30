import SwiftUI
import SwiftData
import PhotoCore

/// Monatsblick: drei Fragen zum Antippen, auf Wunsch das Gewicht. Bleibt auf dem iPhone.
struct MonthlyCheckView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @AppStorage(Contact.phoneKey) private var vetPhone = ""
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query(sort: \HealthCheck.date, order: .reverse) private var checks: [HealthCheck]
    @Bindable var pet: Pet

    @State private var appetite = "normal"
    @State private var drinking = "normal"
    @State private var energy = "normal"
    @State private var weight = ""
    @State private var saved: [String]?
    @State private var notSaved = false
    @State private var asksDiscard = false

    /// Leer ist erlaubt; ein unmögliches Gewicht wird gesagt statt still verworfen.
    private var weightIsUsable: Bool { weight.trimmingCharacters(in: .whitespaces).isEmpty || Weight.parse(weight) != nil }

    /// Schon etwas angetippt oder gewogen, aber noch nicht gesichert.
    private var hasDraft: Bool {
        guard saved == nil else { return false }
        return [appetite, drinking, energy].contains { $0 != "normal" } || !weight.trimmingCharacters(in: .whitespaces).isEmpty
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 28) {
                    if let saved { outcome(saved) } else { questions }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 24)
            }
            .scrollDismissesKeyboard(.interactively)
            .background(Palette.page.ignoresSafeArea())
            .bottomAction {
                if saved == nil {
                    Button(T("checkin.save"), action: save).buttonStyle(.primary).disabled(!weightIsUsable)
                } else {
                    Button(T("common.close")) { dismiss() }.buttonStyle(.primary)
                }
            }
            .closeBar(saved == nil ? T("common.cancel") : T("common.close")) {
                if hasDraft { asksDiscard = true } else { dismiss() }
            }
            .interactiveDismissDisabled(hasDraft)
            .asksToDiscard($asksDiscard) { dismiss() }
            .saveAlert($notSaved)
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    @ViewBuilder
    private var questions: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(T("checkin.title", pet.displayName)).font(AppFont.title).foregroundStyle(Palette.ink)
                .accessibilityAddTraits(.isHeader)
            Text(T("checkin.sub")).font(AppFont.body).foregroundStyle(Palette.muted)
        }
        .fixedSize(horizontal: false, vertical: true)
        animal
        WordQuestion(title: T("checkin.appetite"), options: options(["less", "normal", "more"], prefix: "checkin.amount."), selection: $appetite)
        WordQuestion(title: T("checkin.drinking"), options: options(["less", "normal", "more"], prefix: "checkin.amount."), selection: $drinking)
        WordQuestion(title: T("checkin.energy"), options: options(["calmer", "normal", "restless"], prefix: "checkin.energy."), selection: $energy)
        VStack(alignment: .leading, spacing: 6) {
            Text(T("checkin.weight")).font(AppFont.section).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                TextField(pet.weightKg > 0 ? Weight.text(pet.weightKg) : T("pet.weight.placeholder"), text: $weight)
                    .keyboardType(.decimalPad)
                    .font(AppFont.text(.title3))
                Text(verbatim: "kg").font(AppFont.text(.title3)).foregroundStyle(Palette.muted)
            }
            .padding(.vertical, 10)
            .overlay(alignment: .bottom) { Rectangle().fill(weightIsUsable ? Palette.muted : Palette.alarm).frame(height: 1) }
            if !weightIsUsable {
                Text(T("pet.weight.invalid")).font(AppFont.small).foregroundStyle(Palette.alarm)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    /// Das Foto der offenen Stelle, sonst das Gesicht: Was gerade läuft, gehört zu den Antworten dazu.
    @ViewBuilder
    private var animal: some View {
        if let state = PetState(pet, checks: checks) {
            HStack(spacing: 14) {
                if !typeSize.isAccessibilitySize {
                    if let photo = state.photo {
                        SpotPhoto(image: photo, color: state.color, diameter: 72, width: 4)
                    } else {
                        PetStateFace(pet: pet, state: state, diameter: 72)
                    }
                }
                VStack(alignment: .leading, spacing: 1) {
                    if !state.place.isEmpty { Text(state.place).font(AppFont.small).foregroundStyle(Palette.muted) }
                    Text(state.text.keepingVetWhole).font(AppFont.strong).foregroundStyle(Palette.ink)
                }
                .fixedSize(horizontal: false, vertical: true)
            }
            .accessibilityElement(children: .combine)
        }
    }

    private func options(_ values: [String], prefix: String) -> [WordOption] {
        values.map { WordOption(id: $0, title: T(prefix + $0)) }
    }

    @ViewBuilder
    private func outcome(_ findings: [String]) -> some View {
        Text(findings.isEmpty ? T("checkin.allGood") : T("checkin.noticed")).font(AppFont.title).foregroundStyle(Palette.ink)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
        if findings.isEmpty {
            Text(T("checkin.allGood.body")).font(AppFont.body).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
        } else {
            Sentences(items: findings.map { T($0) })
            // „Nicht zugenommen“ sagt selbst, was zu tun ist; bei einem fast ausgewachsenen Tier wäre der Rat zum Anruf falsch.
            if findings != ["checkin.find.youngFlat"] { advice(findings) }
        }
    }

    @ViewBuilder
    private func advice(_ findings: [String]) -> some View {
        Text(T(findings.contains("checkin.find.fragile") ? "checkin.noticed.now"
               : findings.allSatisfy { MonthlyCheck.mild.contains($0) } ? "checkin.noticed.watch" : "checkin.noticed.next"))
            .font(AppFont.strong).foregroundStyle(Palette.ink)
            .fixedSize(horizontal: false, vertical: true)
        if let url = Contact.phoneURL(vetPhone) {
            Button(T("emergency.callVet")) { openURL(url) }.buttonStyle(.secondary)
        } else {
            Button(T("vet.find")) { openURL(Contact.practiceMapURL) }.buttonStyle(.secondary)
        }
    }

    private func save() {
        let kilos = Weight.parse(weight) ?? 0
        let entry = CheckIn(date: .now, appetite: appetite, drinking: drinking, energy: energy, weightKg: kilos)
        let all = MonthlyCheck.adding(entry, to: pet.checkIns)
        pet.checkIns = all
        if kilos > 0 { pet.weightKg = kilos }
        guard context.keep(tells: false) else {
            notSaved = true
            return
        }
        CareReminders.refresh(context)
        Haptics.success()
        withAnimation(.easeOut(duration: 0.2)) { saved = pet.findings(all) }
    }
}
