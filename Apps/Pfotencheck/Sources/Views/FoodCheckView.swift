import PhotosUI
import SwiftData
import SwiftUI
import UIKit
import PhotoCore

/// „Darf mein Tier das?“: eintippen (sofort, ohne Netz, feste Gift-Liste) oder Etikett fotografieren (KI liest die Zutaten).
struct FoodCheckView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.theme) private var theme
    @Environment(CoreServices.self) private var core
    @Query(sort: \Pet.createdAt) private var pets: [Pet]

    @State private var petID: UUID?
    @State private var speciesChoice: Species = .dog
    @State private var typed = ""
    @State private var ateAlready = false
    @State private var showCamera = false
    @State private var pickerItem: PhotosPickerItem?
    @State private var isReading = false
    @State private var readError: String?
    @State private var result: FoodCheckResult?

    private var pet: Pet? { pets.first { $0.id == petID } ?? (pets.count == 1 ? pets.first : nil) }
    private var species: Species { pet?.species ?? speciesChoice }
    private var verdict: FoodVerdict { FoodVerdict.make(result: result, typed: typed, species: species) }
    private var hasInput: Bool { result != nil || !typed.trimmingCharacters(in: .whitespaces).isEmpty }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text(T("food.sub")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                    whoCard
                    inputCard
                    if isReading {
                        HStack(spacing: 12) { ProgressView(); Text(T("food.reading")).foregroundStyle(.secondary) }
                    }
                    if let readError {
                        Label(readError, systemImage: "exclamationmark.triangle.fill")
                            .font(theme.font(.footnote)).foregroundStyle(.orange)
                    }
                    if hasInput { verdictCard }
                    if ateAlready, let urgency = verdict.urgency, urgency >= .today { EmergencyActions() }
                    if let result, !result.ingredientsRead.isEmpty { ingredientsCard(result) }
                    VetDisclaimer()
                }
                .padding(20)
            }
            .screenBackground()
            .navigationTitle(T("food.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.close")) { dismiss() } }
            }
            .sheet(isPresented: $showCamera) {
                CameraPicker { image in
                    showCamera = false
                    if let image, let jpeg = ImagePrep.uploadJPEG(image) { Task { await read(jpeg) } }
                }
                .ignoresSafeArea()
            }
            .onChange(of: pickerItem) { _, item in
                guard let item else { return }
                Task {
                    pickerItem = nil
                    if let raw = try? await item.loadTransferable(type: Data.self),
                       let image = ImagePrep.downsampled(data: raw), let jpeg = ImagePrep.uploadJPEG(image) {
                        await read(jpeg)
                    }
                }
            }
            .onAppear {
                if petID == nil { petID = pets.first?.id }
                // Bildschirmfoto (`-shotFood YES`): eingetippt, schon gefressen, die feste Liste schlägt an.
                if UserDefaults.standard.bool(forKey: "shotFood"), typed.isEmpty {
                    typed = T("food.shot.example")
                    ateAlready = true
                }
            }
        }
    }

    // MARK: Wer und was

    private var whoCard: some View {
        Card {
            VStack(alignment: .leading, spacing: 12) {
                if pets.isEmpty {
                    Picker(T("food.species"), selection: $speciesChoice) {
                        ForEach(Species.allCases) { Text(T("species.\($0.rawValue)")).tag($0) }
                    }
                    .tint(theme.accent)
                } else if pets.count > 1 {
                    Picker(T("food.pet"), selection: $petID) {
                        ForEach(pets) { Text($0.name.isEmpty ? T("species.\($0.speciesRaw)") : $0.name).tag(Optional($0.id)) }
                    }
                    .tint(theme.accent)
                } else if let pet {
                    Label(pet.name.isEmpty ? T("species.\(pet.speciesRaw)") : pet.name, systemImage: pet.species.symbol)
                        .font(theme.font(.headline))
                }
                Toggle(T("food.ate"), isOn: $ateAlready).tint(theme.accent)
            }
        }
    }

    private var inputCard: some View {
        Card {
            VStack(alignment: .leading, spacing: 12) {
                TextField(T("food.typed"), text: $typed, axis: .vertical)
                    .textInputAutocapitalization(.sentences)
                    .submitLabel(.done)
                HStack(spacing: 10) {
                    Button { startCamera() } label: {
                        Label(T("food.camera"), systemImage: "camera.fill").frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.primary)
                    PhotosPicker(selection: $pickerItem, matching: .images) {
                        Image(systemName: "photo.on.rectangle").font(.title3).frame(width: 52, height: 52)
                            .background(theme.accent.opacity(0.12), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }
                    .accessibilityLabel(T("food.library"))
                }
                Text(T("food.privacy")).font(theme.font(.caption)).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    // MARK: Ergebnis

    private var verdictCard: some View {
        let v = verdict
        let tint = color(for: v.level)
        return Card {
            VStack(alignment: .leading, spacing: 10) {
                Label(v.level.title, systemImage: symbol(for: v.level))
                    .font(theme.heading(.title3))
                    .foregroundStyle(tint)
                if let product = result?.product, !product.isEmpty {
                    Text(product).font(theme.font(.subheadline, weight: .semibold))
                }
                if let summary = result?.summary, !summary.isEmpty {
                    Text(summary).font(theme.font(.body))
                } else if result == nil, v.listHits.isEmpty {
                    Text(T("food.typed.noHit")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                }
                if ateAlready, let urgency = v.urgency {
                    Label(T("food.ate.\(urgency.rawValue)"), systemImage: "clock.badge.exclamationmark")
                        .font(theme.font(.subheadline, weight: .semibold))
                        .foregroundStyle(urgency.color)
                }
                ForEach(v.listHits) { toxin in
                    VStack(alignment: .leading, spacing: 2) {
                        Label(toxin.title, systemImage: "exclamationmark.octagon.fill")
                            .font(theme.font(.subheadline, weight: .semibold)).foregroundStyle(toxin.urgency.color)
                        Text(toxin.why).font(theme.font(.footnote)).foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                ForEach(aiOnlyDangers, id: \.self) { danger in
                    VStack(alignment: .leading, spacing: 2) {
                        Label(danger.ingredient, systemImage: "exclamationmark.triangle.fill")
                            .font(theme.font(.subheadline, weight: .semibold)).foregroundStyle(Urgency(raw: danger.urgency).color)
                        Text(danger.why).font(theme.font(.footnote)).foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                if !v.listHits.isEmpty {
                    Text(T("food.listNote")).font(theme.font(.caption)).foregroundStyle(.secondary)
                }
            }
        }
    }

    /// Gefahren, die nur die KI nennt (die feste Liste hat sie oben schon gezeigt).
    private var aiOnlyDangers: [FoodCheckResult.Danger] {
        guard let result else { return [] }
        let hits = verdict.listHits
        return result.dangers.filter { danger in
            !FoodSafety.matches(in: [danger.ingredient], species: species).contains { hits.contains($0) }
        }
    }

    private func ingredientsCard(_ result: FoodCheckResult) -> some View {
        Card {
            DisclosureGroup {
                Text(result.ingredientsRead.joined(separator: ", "))
                    .font(theme.font(.footnote)).foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.top, 6)
            } label: {
                Text(T("food.ingredients", result.ingredientsRead.count)).font(theme.font(.subheadline, weight: .semibold))
            }
            .tint(theme.accent)
        }
    }

    private func color(for level: FoodVerdict.Level) -> Color {
        switch level {
        case .dangerous: return Urgency.emergency.color
        case .caution: return Urgency.soon.color
        case .fine: return .green
        case .unclear: return .secondary
        }
    }

    private func symbol(for level: FoodVerdict.Level) -> String {
        switch level {
        case .dangerous: return "xmark.octagon.fill"
        case .caution: return "exclamationmark.triangle.fill"
        case .fine: return "checkmark.seal.fill"
        case .unclear: return "questionmark.circle.fill"
        }
    }

    // MARK: Lesen lassen

    private func startCamera() {
        guard UIImagePickerController.isSourceTypeAvailable(.camera) else {
            readError = T("food.noCamera")
            return
        }
        showCamera = true
    }

    private func read(_ jpeg: Data) async {
        guard core.hasAIConsent else {
            readError = T("food.consent")
            return
        }
        guard core.gate.canScan else {
            dismiss()
            core.isPaywallPresented = true
            return
        }
        isReading = true
        readError = nil
        defer { isReading = false }
        let context = FoodChecker.context(species: species, weightKg: pet?.weightKg ?? 0, ateAlready: ateAlready, description: typed)
        do {
            let answer = try await FoodChecker.client.analyze(FoodCheckResult.self, imageJPEG: jpeg, context: context)
            guard answer.isReadable else {
                readError = answer.note.isEmpty ? T("food.unreadable") : answer.note
                return
            }
            if !FoodChecker.client.isDemo { core.gate.recordSuccessfulScan() }
            Haptics.success()
            withAnimation { result = answer }
        } catch {
            readError = (error as? LocalizedError)?.errorDescription ?? T("food.failed")
        }
    }
}

/// Kamera des Systems für ein einzelnes Foto (Etikett).
struct CameraPicker: UIViewControllerRepresentable {
    let onDone: (UIImage?) -> Void

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = .camera
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator(onDone: onDone) }

    final class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let onDone: (UIImage?) -> Void
        init(onDone: @escaping (UIImage?) -> Void) { self.onDone = onDone }

        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            onDone(info[.originalImage] as? UIImage)
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) { onDone(nil) }
    }
}
