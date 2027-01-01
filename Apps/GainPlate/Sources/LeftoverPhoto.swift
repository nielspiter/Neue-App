import SwiftUI
import UIKit
import PhotoCore

/// „Rest fotografieren“ (Soll G-A1, Vorbild: gegessen statt serviert): Nach dem Essen den Rest auf dem Teller
/// fotografieren; die KI schätzt den Rest, GainPlate rechnet daraus den gegessenen Anteil und stellt ihn auf die
/// nächste Stufe (Alles, ¾, ½, ¼). Nur für Foto-Schätzungen, nur mit Test oder Premium, zählt wie jede Schätzung zur
/// Tagesgrenze. Übertragen wird nur das Rest-Foto, wie bei jedem Tellerfoto (Datenblatt, Zustimmung schon gegeben).
enum LeftoverPhoto {
    /// Gegessener Anteil aus serviert und Rest, auf die Stufen von `ServedShare` gerundet; nil ohne brauchbare Werte.
    static func eatenShare(servedKcal: Double, restKcal: Double) -> Double? {
        guard servedKcal > 0, restKcal >= 0, servedKcal.isFinite, restKcal.isFinite else { return nil }
        let raw: Double = min(max(1 - restKcal / servedKcal, 0), 1)
        return ServedShare.nearest(max(raw, 0.25))
    }

    /// Kalorien des ganzen servierten Tellers eines Eintrags (unabhängig vom jetzt eingestellten Anteil).
    static func servedKcal(of meal: Meal) -> Double {
        let share: Double = meal.servedShare > 0 ? meal.servedShare : 1
        return meal.kcal / share
    }

    /// Kontext für die Auswertung: eigener Schlüssel, damit das Ergebnis nicht aus dem Zwischenspeicher kommt.
    static let context: [String: String] = ["leftover": "1"]
}

/// Abschnitt in der Einzelansicht einer Foto-Schätzung.
struct LeftoverPhotoSection: View {
    let meal: Meal
    @Environment(CoreServices.self) private var core
    @Environment(\.modelContext) private var context
    @State private var showCamera = false
    @State private var working = false
    @State private var note: String?

    var body: some View {
        Section {
            Button {
                switch PremiumGate.estimateStart(core) {
                case .allowed: showCamera = true
                case .premiumNeeded: note = T("rest6.premium")
                case .dailyCapReached: note = T("rest6.cap")
                case .notConfigured: note = T("rest6.notConfigured")
                }
            } label: {
                HStack {
                    Label(T("rest6.button"), systemImage: "camera.metering.partial")
                    if working { Spacer(); ProgressView() }
                }
            }
            .disabled(working)
        } footer: {
            Text(note ?? T("rest6.footer"))
        }
        .sheet(isPresented: $showCamera) {
            CameraPicker { image in
                showCamera = false
                if let image { Task { await estimate(image) } }
            }
            .ignoresSafeArea()
        }
    }

    @MainActor
    private func estimate(_ image: UIImage) async {
        guard let jpeg = ImagePrep.uploadJPEG(image) else {
            note = T("rest6.failed")
            return
        }
        working = true
        defer { working = false }
        let served: Double = LeftoverPhoto.servedKcal(of: meal)
        guard let rest = try? await core.analysis.analyze(MealAnalysis.self, imageJPEG: jpeg, context: LeftoverPhoto.context)
        else {
            note = T("rest6.failed")
            return
        }
        EstimateQuota.standard.record()
        let restKcal: Double = rest.isFood ? rest.total.kcal : 0
        guard let share = LeftoverPhoto.eatenShare(servedKcal: served, restKcal: restKcal) else {
            note = T("rest6.failed")
            return
        }
        ServedShare.apply(share, to: meal)
        guard SaveTrouble.save(context) else { return }
        Haptics.success()
        note = T("rest6.done", ApproxDisplay.kcalNumber(restKcal), ServedShare.title(share))
    }
}

/// Kamera des Systems für ein einzelnes Foto; ohne Kamera (Simulator) die Fotomediathek.
struct CameraPicker: UIViewControllerRepresentable {
    let onPick: (UIImage?) -> Void

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = UIImagePickerController.isSourceTypeAvailable(.camera) ? .camera : .photoLibrary
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ controller: UIImagePickerController, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator(onPick: onPick) }

    final class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let onPick: (UIImage?) -> Void
        init(onPick: @escaping (UIImage?) -> Void) { self.onPick = onPick }

        func imagePickerController(_ picker: UIImagePickerController,
                                   didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            onPick(info[.originalImage] as? UIImage)
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) { onPick(nil) }
    }
}
