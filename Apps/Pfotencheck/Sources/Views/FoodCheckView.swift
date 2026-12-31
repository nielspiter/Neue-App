import SwiftUI
import SwiftData
import PhotoCore

/// „Darf mein Tier das?“: eintippen (sofort, ohne Netz, feste Gift-Liste) oder Etikett fotografieren (KI liest die Zutaten).
struct FoodCheckView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(CoreServices.self) private var core
    @Query(filter: #Predicate<Pet> { $0.passedAt == nil }, sort: \Pet.createdAt) private var pets: [Pet]

    @State private var petID: UUID?
    @State private var speciesChoice: Species = .dog
    @State private var typed = ""
    @State private var ateAlready = false
    @State private var showScan = false
    @State private var result: FoodCheckResult?
    @State private var isDemo = false
    @FocusState private var typing: Bool
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    /// Neue Gestaltung: „Angaben ändern“ zeigt wieder das Eingabefeld.
    @State private var isEditing = false

    init(petID: UUID?) {
        _petID = State(initialValue: petID)
    }

    private var pet: Pet? { pets.first { $0.id == petID } ?? pets.first }
    private var species: Species { pet?.species ?? speciesChoice }
    private var typedText: String { typed.trimmingCharacters(in: .whitespacesAndNewlines) }
    private var verdict: FoodVerdict { FoodVerdict.make(result: result, typed: typed, species: species) }
    private var hasInput: Bool { result != nil || !typedText.isEmpty }

    var body: some View {
        NavigationStack {
            Group {
                if callsFirst {
                    FoodCallPage(pet: pet, species: species, food: typedText) { showScan = true }
                } else {
                    form
                }
            }
            .background(Palette.page.ignoresSafeArea())
            .closeBar(T("common.close")) { dismiss() }
            .overlay(alignment: .topTrailing) {
                if callsFirst {
                    Button(T("food.call.edit"), action: edit).buttonStyle(QuietButtonStyle())
                        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                        .padding(.trailing, 24)
                        .padding(.top, 14)
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .fullScreenCover(isPresented: $showScan) { scanFlow }
            // Neu eingetippt: Das alte Foto-Urteil gehört nicht zu diesem Futter.
            .onChange(of: typed) { _, _ in result = nil }
            .onChange(of: typing) { _, isTyping in if !isTyping { isEditing = false } }
            // Neue Gestaltung: „Hat schon davon gefressen“ schließt die Tastatur und führt gleich zum Anruf.
            .onChange(of: ateAlready) { _, ate in
                if ate, !typedText.isEmpty, LookVariant.shown(lookRaw) == .bold { typing = false }
            }
            .onAppear {
                // Bildschirmfoto (`-shotFood YES`): eingetippt, schon gefressen, die feste Liste schlägt an.
                if UserDefaults.standard.bool(forKey: "shotFood"), typed.isEmpty {
                    // `-shotFoodText unknown`: etwas, das auf keiner Liste steht.
                    typed = T(UserDefaults.standard.string(forKey: "shotFoodText") == "unknown" ? "food.shot.unknown" : "food.shot.example")
                    ateAlready = true
                }
            }
        }
    }

    /// Neue Gestaltung: schon gefressen, eingetippt und nicht auf der Liste. Während des Tippens bleibt das Feld stehen.
    private var callsFirst: Bool {
        LookVariant.shown(lookRaw) == .bold && !typing && !isEditing
            && Self.isOpenCase(typed: typedText, ateAlready: ateAlready, hasPhotoAnswer: result != nil, species: species)
    }

    /// Nur wenn weder Liste noch Foto etwas sagen; ein erkanntes Gift behält seine eigene Antwort.
    static func isOpenCase(typed: String, ateAlready: Bool, hasPhotoAnswer: Bool, species: Species) -> Bool {
        guard ateAlready, !hasPhotoAnswer, !typed.isEmpty else { return false }
        return FoodSafety.matches(in: [typed], species: species).isEmpty
    }

    private func edit() {
        isEditing = true
        // Das Feld muss erst wieder da sein.
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 100_000_000)
            typing = true
        }
    }

    private var form: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text(T("food.title")).font(AppFont.title).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                who
                what
                if hasInput {
                    answer
                } else if ateAlready {
                    // Noch nichts eingegeben, aber schon gefressen: trotzdem sofort sagen, was zu tun ist.
                    ate(verdict)
                }
                VStack(alignment: .leading, spacing: 4) {
                    if hasInput { hint.padding(.bottom, 8) }
                    VetDisclaimer()
                    // Der Notfallknopf steht immer da, auch bevor etwas eingetippt ist.
                    if !(ateAlready && verdict.adviceKey != "watch") { EmergencyActions().padding(.vertical, 12) }
                    SourceLink(title: T("food.source"), url: FoodSafety.sourceURL)
                }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 24)
        }
        .scrollDismissesKeyboard(.interactively)
        .bottomAction {
            Button(T("food.camera")) {
                typing = false
                showScan = true
            }
            .buttonStyle(.primary)
        }
    }

    // MARK: Foto

    private var scanFlow: some View {
        ScanFlowView<FoodCheckResult, FoodHandBack>(
            config: AppRecipe.foodConfig(context: FoodChecker.context(
                species: species, weightKg: pet?.weightKg ?? 0, ateAlready: ateAlready, description: typed)),
            countsAsScan: { $0.isReadable },
            rejection: { output in
                // Im Foto-Modus (`ScreenshotSupport`) kommt die Antwort aus einer Datei, siehe unten.
                output.isReadable || core.analysis.isDemo ? nil : ScanRejection(tip: T("food.unreadable"))
            },
            onClose: { showScan = false }
        ) { scan in
            // Der eingetippte Text bleibt stehen und zählt mit: Ein Foto darf ein erkanntes Gift nie verschwinden lassen.
            FoodHandBack {
                isDemo = scan.isDemo
                result = scan.isDemo ? FoodChecker.demo() : scan.output.withoutDoses
                scan.close()
            }
        }
    }

    // MARK: Wer und was

    @ViewBuilder
    private var who: some View {
        if pets.isEmpty {
            WordQuestion(title: T("food.species"),
                         options: Species.allCases.map { WordOption(id: $0.rawValue, title: T("species.\($0.rawValue)")) },
                         selection: Binding(get: { speciesChoice.rawValue }, set: { choose(Species(raw: $0)) }))
        } else if pets.count > 1 {
            FlowLayout(spacing: 8) {
                ForEach(pets) { item in
                    WordChip(title: item.displayName, selected: item.id == pet?.id) {
                        // Das Foto-Urteil galt für das andere Tier; Eingetipptes prüft die Liste sofort neu.
                        if item.species != species { result = nil }
                        petID = item.id
                    }
                }
            }
        }
    }

    private func choose(_ new: Species) {
        if new != speciesChoice { result = nil }
        speciesChoice = new
    }

    private var what: some View {
        VStack(alignment: .leading, spacing: 18) {
            VStack(alignment: .leading, spacing: 6) {
                TextField(T("food.typed"), text: $typed, axis: .vertical)
                    .font(AppFont.text(.title3))
                    .focused($typing)
                    .lineLimit(1...4)
                    .padding(.vertical, 12)
                    .overlay(alignment: .bottom) { Rectangle().fill(typing ? Palette.action : Palette.muted).frame(height: typing ? 2 : 1) }
                    .accessibilityIdentifier("food.typed")
                // Mit einer Antwort rückt der Hinweis ans Ende, damit Urteil, Gift und Knöpfe ohne Rollen zu sehen sind.
                if !hasInput { hint }
            }
            Toggle(isOn: $ateAlready) {
                Text(T("food.ate")).font(AppFont.strong).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .tint(Palette.toggle)
        }
    }

    private var hint: some View {
        Text(T("food.sub")).font(AppFont.text(.footnote)).foregroundStyle(Palette.muted)
            .fixedSize(horizontal: false, vertical: true)
    }

    // MARK: Antwort

    private var answer: some View {
        let verdict = self.verdict
        return VStack(alignment: .leading, spacing: 16) {
            Hairline()
            VStack(alignment: .leading, spacing: 8) {
                if let product = result?.product, !product.isEmpty {
                    Text(product).font(AppFont.small).foregroundStyle(Palette.muted)
                }
                DotLine(level: verdict.level.dot, text: verdict.level.title, font: AppFont.text(.title2, .semibold))
                    .accessibilityAddTraits(.isHeader)
                // Schon gefressen: Der Anruf steht vor der Erklärung, das Gift wird trotzdem gleich genannt.
                if ateAlready, !verdict.listHits.isEmpty {
                    Text(verdict.listHits.map(\.title).joined(separator: ", ")).font(AppFont.strong).foregroundStyle(Palette.ink)
                }
                if let summary = result?.summary, !summary.isEmpty, verdict.listHits.isEmpty || result?.verdict == "dangerous" {
                    Text(summary).font(AppFont.body).foregroundStyle(Palette.ink)
                }
                if result == nil, verdict.listHits.isEmpty {
                    Text(T("food.typed.noHit")).font(AppFont.body).foregroundStyle(Palette.ink)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            if ateAlready { ate(verdict) }
            dangers(verdict)
            if let result, !result.ingredientsRead.isEmpty {
                TextSection(title: T("food.ingredients", result.ingredientsRead.count)) {
                    Text(result.ingredientsRead.joined(separator: ", ")).font(AppFont.small).foregroundStyle(Palette.muted)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            if let note = result?.note, !note.isEmpty {
                Text(note).font(AppFont.small).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true)
            }
            if isDemo, result != nil {
                Text(T("result.demo")).font(AppFont.text(.footnote, .semibold)).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    /// Schon gefressen: immer sagen, was jetzt zu tun ist, auch wenn die Liste nichts findet.
    private func ate(_ verdict: FoodVerdict) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(T("food.ate.\(verdict.adviceKey)")).font(AppFont.strong).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
            if verdict.adviceKey != "watch" { EmergencyActions() }
            if verdict.urgency == .emergency || verdict.adviceKey == "unclear" { PoisonHelpRow() }
            Text(T("food.listNote")).font(AppFont.small).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    @ViewBuilder
    private func dangers(_ verdict: FoodVerdict) -> some View {
        let others = (result?.dangers ?? []).filter { danger in
            // Was schon aus der festen Liste kommt, steht nicht doppelt da.
            FoodSafety.matches(in: [danger.ingredient], species: species).isEmpty
        }
        ForEach(verdict.listHits) { toxin in
            danger(toxin.title, toxin.why)
        }
        ForEach(others, id: \.self) { item in
            danger(item.ingredient, item.why)
        }
    }

    private func danger(_ title: String, _ why: String) -> some View {
        TextSection(title: title) {
            Text(why).font(AppFont.body).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true)
        }
    }
}

/// Gibt das Ergebnis an das Blatt zurück; zu sehen ist davon nichts.
struct FoodHandBack: View {
    let action: () -> Void

    var body: some View {
        Palette.page.ignoresSafeArea().onAppear(perform: action)
    }
}

extension FoodVerdict {
    /// Text-Schlüssel für „schon gefressen“: unklar heißt anrufen, nur bei „nichts gefunden“ reicht Beobachten.
    var adviceKey: String {
        if let urgency, urgency >= .today { return urgency.rawValue }
        switch level {
        case .dangerous: return "today"
        case .fine: return "watch"
        case .unclear, .caution: return "unclear"
        }
    }
}

extension FoodVerdict.Level {
    /// Punkt neben dem Urteil. „Nichts gefunden“ ist grün, unklar gelb.
    var dot: Urgency {
        switch self {
        case .fine: return .watch
        case .unclear, .caution: return .soon
        case .dangerous: return .emergency
        }
    }
}
