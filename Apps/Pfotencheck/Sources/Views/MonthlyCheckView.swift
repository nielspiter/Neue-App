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
            .closeBar(saved == nil ? T("common.cancel") : T("common.close")) { dismiss() }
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
        if let look = mouthLook {
            openSpot
            MouthQuestions(look: look, options: options(["less", "normal", "more"], prefix: "checkin.amount."),
                           appetite: $appetite, drinking: $drinking)
        } else {
            animal
            WordQuestion(title: T("checkin.appetite"), options: options(["less", "normal", "more"], prefix: "checkin.amount."), selection: $appetite)
            WordQuestion(title: T("checkin.drinking"), options: options(["less", "normal", "more"], prefix: "checkin.amount."), selection: $drinking)
        }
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

    /// Appetit und Trinken stehen am eigenen Tier, wenn sein Maul sicher erkannt ist; sonst stehen dieselben Fragen ohne Bild da.
    private var mouthLook: PetLook? {
        guard !typeSize.isAccessibilitySize, let look = PetLook(pet), look.isCutout,
              look.anchors.head != nil, look.anchors.points["mouth"] != nil else { return nil }
        return look
    }

    /// Was gerade offen ist, als Text: Das Tier steht gleich darunter.
    @ViewBuilder
    private var openSpot: some View {
        if let state = PetState(pet, checks: checks), !state.place.isEmpty {
            HStack(alignment: .firstTextBaseline, spacing: 9) {
                Circle().fill(state.color).frame(width: 12, height: 12).accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 1) {
                    Text(state.place).font(AppFont.small).foregroundStyle(Palette.muted)
                    Text(state.text.keepingVetWhole).font(AppFont.strong).foregroundStyle(Palette.ink)
                }
                .fixedSize(horizontal: false, vertical: true)
            }
            .accessibilityElement(children: .combine)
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

/// Appetit und Trinken neben dem eigenen Tier: Von beiden Wörtern läuft eine Linie zum Ring am Maul.
private struct MouthQuestions: View {
    let look: PetLook
    let options: [WordOption]
    @Binding var appetite: String
    @Binding var drinking: String
    @ScaledMetric(relativeTo: .title3) private var titleHeight: CGFloat = 25

    private static let picture: CGFloat = 132
    private static let gap: CGFloat = 12
    private static let between: CGFloat = 24

    var body: some View {
        VStack(alignment: .leading, spacing: Self.between) {
            question(T("checkin.appetite"), $appetite)
            question(T("checkin.drinking"), $drinking)
        }
        .padding(.trailing, Self.picture + Self.gap)
        .background { GeometryReader { geo in animal(geo.size) } }
    }

    /// Wie `WordQuestion`, nur geht neben dem Titel die Linie zum Tier los.
    private func question(_ title: String, _ selection: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Text(title).font(AppFont.section).foregroundStyle(Palette.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .accessibilityAddTraits(.isHeader)
                Rectangle().fill(Palette.action).frame(height: 2).accessibilityHidden(true)
            }
            .frame(height: titleHeight)
            FlowLayout(spacing: 8) {
                ForEach(options) { option in
                    WordChip(title: option.title, selected: selection.wrappedValue == option.id) { selection.wrappedValue = option.id }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .contain)
    }

    @ViewBuilder
    private func animal(_ size: CGSize) -> some View {
        let left: CGFloat = size.width - Self.picture
        let local = CGRect(x: 8, y: 26, width: Self.picture - 16, height: size.height * 0.5)
        if let stage = PhotoStage.closeUp(look.anchors, in: local), let mouth = look.anchors.points["mouth"] {
            let inside: CGPoint = stage.place(mouth)
            let ring = CGPoint(x: left + inside.x, y: inside.y)
            let start: CGFloat = left - Self.gap
            // Beide Fragen haben dieselben Antworten und sind gleich hoch.
            let first: CGFloat = titleHeight / 2
            let second: CGFloat = (size.height + Self.between) / 2 + titleHeight / 2
            ZStack(alignment: .topLeading) {
                PetPhoto(look: look, stage: stage)
                    .background(StageBackdrop())
                    .frame(width: Self.picture, height: size.height)
                    .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                    .offset(x: left)
                LinkLine(from: CGPoint(x: start, y: first), to: ring, endGap: 12, color: Palette.action)
                LinkLine(from: CGPoint(x: start, y: second), to: ring, endGap: 12, color: Palette.action)
                SpotRing(color: Palette.action, diameter: 18, width: 3, rim: 2).position(ring)
            }
            .allowsHitTesting(false)
        }
    }
}
