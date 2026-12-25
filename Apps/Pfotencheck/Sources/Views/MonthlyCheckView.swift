import SwiftUI
import SwiftData
import PhotoCore

/// Monatsblick: drei Fragen zum Antippen, auf Wunsch das Gewicht. Bleibt auf dem iPhone.
struct MonthlyCheckView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @AppStorage(Contact.phoneKey) private var vetPhone = ""
    @Environment(\.openURL) private var openURL
    @Bindable var pet: Pet

    @State private var appetite = "normal"
    @State private var drinking = "normal"
    @State private var energy = "normal"
    @State private var weight = ""
    @State private var saved: [String]?

    /// Leer ist erlaubt; ein unmögliches Gewicht wird gesagt statt still verworfen.
    private var weightIsUsable: Bool { weight.trimmingCharacters(in: .whitespaces).isEmpty || Weight.parse(weight) != nil }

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
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(saved == nil ? T("common.cancel") : T("common.close")) { dismiss() }
                }
            }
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
        WordQuestion(title: T("checkin.appetite"), options: options(["less", "normal", "more"], prefix: "checkin.amount."), selection: $appetite)
        WordQuestion(title: T("checkin.drinking"), options: options(["less", "normal", "more"], prefix: "checkin.amount."), selection: $drinking)
        WordQuestion(title: T("checkin.energy"), options: options(["calmer", "normal", "restless"], prefix: "checkin.energy."), selection: $energy)
        VStack(alignment: .leading, spacing: 6) {
            Text(T("checkin.weight")).font(AppFont.section).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                TextField(pet.weightKg > 0 ? Weight.text(pet.weightKg) : T("pet.weight.placeholder"), text: $weight)
                    .keyboardType(.decimalPad)
                    .font(AppFont.rounded(.title3))
                Text(verbatim: "kg").font(AppFont.rounded(.title3)).foregroundStyle(Palette.muted)
            }
            .padding(.vertical, 10)
            .overlay(alignment: .bottom) { Rectangle().fill(weightIsUsable ? Palette.muted : Palette.alarm).frame(height: 1) }
            if !weightIsUsable {
                Text(T("pet.weight.invalid")).font(AppFont.small).foregroundStyle(Palette.alarm)
                    .fixedSize(horizontal: false, vertical: true)
            }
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
            Text(T(findings.contains("checkin.find.fragile") ? "checkin.noticed.now" : "checkin.noticed.next"))
                .font(AppFont.strong).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
            if let url = Contact.phoneURL(vetPhone) {
                Button(T("emergency.callVet")) { openURL(url) }.buttonStyle(.secondary)
            } else {
                Button(T("vet.find")) { openURL(Contact.practiceMapURL) }.buttonStyle(.secondary)
            }
        }
    }

    private func save() {
        let kilos = Weight.parse(weight) ?? 0
        let entry = CheckIn(date: .now, appetite: appetite, drinking: drinking, energy: energy, weightKg: kilos)
        let all = MonthlyCheck.adding(entry, to: pet.checkIns)
        pet.checkIns = all
        if kilos > 0 { pet.weightKg = kilos }
        try? context.save()
        CareReminders.refresh(context)
        Haptics.success()
        withAnimation(.easeOut(duration: 0.2)) { saved = MonthlyCheck.findings(all, fragile: pet.species.isFragile) }
    }
}
