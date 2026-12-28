import SwiftUI
import PhotoCore

/// Nachprüfung 28.12. (K13): Ein Foto aus der Mediathek kann von gestern sein. Der Kern übergibt der App nur das Bild, ohne
/// Aufnahmezeit; deshalb fragt die App vor dem Eintragen, wann gegessen wurde, statt still „jetzt“ anzunehmen.
enum LibraryPhoto {
    /// Der Kern verkleinert Mediathek-Fotos auf diese lange Seite (`ImagePrep.downsampled`). Kamerafotos kommen in voller Größe.
    static let longestSide: CGFloat = 2048

    static func pixels(_ image: UIImage) -> CGFloat { max(image.size.width, image.size.height) * image.scale }

    /// Alle Fotos aus der Mediathek? Ist eines eben mit der Kamera gemacht, gilt jetzt.
    static func isFromLibrary(sides: [CGFloat]) -> Bool {
        !sides.isEmpty && sides.allSatisfy { $0 <= longestSide }
    }

    @MainActor
    static func asks(_ images: [UIImage]) -> Bool {
        !isAutomated && isFromLibrary(sides: images.map(pixels))
    }

    /// Nur Bildschirmfotos und Bedien-Tests (Debug): Das Beispielfoto ist klein, kommt aber nicht aus der Mediathek.
    static var isAutomated: Bool {
        #if DEBUG
        let defaults = UserDefaults.standard
        // `-qaAsksWhen YES` (K18): Der Bedien-Test behandelt das Beispielfoto wie eines aus der Mediathek.
        if defaults.bool(forKey: "qaAsksWhen") { return false }
        return ["shotScan", "shotCameraPreview", "qaShutter", "seedDemo"].contains { defaults.bool(forKey: $0) }
            || defaults.string(forKey: "qaPhoto") != nil || defaults.string(forKey: "shotPhoto") != nil
        #else
        return false
        #endif
    }
}

/// Was nach der Antwort auf „Wann hast du das gegessen?“ weitergeht.
enum LibraryPhotoNext { case book, plate }

extension View {
    /// Rückfrage vor dem Eintragen: der vorgeschlagene Zeitpunkt oder Tag, Mahlzeit und Uhrzeit selbst wählen.
    func libraryPhotoQuestion(_ next: Binding<LibraryPhotoNext?>, target: String, onKeep: @escaping (LibraryPhotoNext) -> Void,
                              onChoose: @escaping () -> Void) -> some View {
        let shown = Binding<Bool>(get: { next.wrappedValue != nil }, set: { if !$0 { next.wrappedValue = nil } })
        return confirmationDialog(T("gp409.photo.when"), isPresented: shown, titleVisibility: .visible,
                                  presenting: next.wrappedValue) { action in
            Button(target) { onKeep(action) }
            Button(T("gp409.photo.other")) { onChoose() }
            Button(T("common.cancel"), role: .cancel) {}
        } message: { _ in
            Text(T("gp409.photo.when.d"))
        }
    }
}
