import SwiftUI
import SwiftData
import PhotosUI
import UIKit
import PhotoCore

// Eigenes Foto je Rezept: aus der Fotomediathek gewählt, verkleinert und nur auf diesem iPhone im Rezept gespeichert.
// Der Bildwähler läuft außerhalb der App: Sie sieht nur das gewählte Bild und braucht keine Freigabe.

private struct FotoWahl: ViewModifier {
    let recipe: SavedRecipe
    @Binding var isPresented: Bool
    @Binding var removing: Bool
    @Environment(\.modelContext) private var context
    @State private var item: PhotosPickerItem?
    @State private var failed = false
    /// Das gewählte Foto kam nicht an (z. B. nur in iCloud und kein Internet). Gespeichert ist dann nichts.
    @State private var notLoaded = false

    func body(content: Content) -> some View {
        content
            .photosPicker(isPresented: $isPresented, selection: $item, matching: .images)
            .onChange(of: item) { _, picked in
                guard let picked else { return }
                Task { await use(picked) }
            }
            // Das Foto liegt nur hier: Nach dem Entfernen ließe es sich nicht zurückholen.
            .confirmationDialog(T("photo.remove"), isPresented: $removing, titleVisibility: .visible) {
                Button(T("photo.remove"), role: .destructive) {
                    recipe.imageData = nil
                    if !context.sichern() { failed = true }
                }
                Button(T("common.cancel"), role: .cancel) {}
            }
            .saveFailedAlert(isPresented: $failed)
            .alert(T(recipe.imageData == nil ? "photo.add" : "photo.change"), isPresented: $notLoaded) {
                Button(T("common.close"), role: .cancel) {}
            } message: {
                Text(T("photo.failed"))
            }
    }

    @MainActor
    private func use(_ picked: PhotosPickerItem) async {
        let raw = try? await picked.loadTransferable(type: Data.self)
        item = nil
        guard let data = raw.flatMap({ RezeptFoto.prepared($0) }) else {
            notLoaded = true
            return
        }
        recipe.imageData = data
        if !context.sichern() { failed = true }
    }
}

enum RezeptFoto {
    /// Bilddaten der Mediathek klein genug für die Ablage im Rezept (JPEG, längste Seite 1200).
    static func prepared(_ data: Data) -> Data? {
        UIImage(data: data).flatMap { Importer.shrink($0) }
    }

    /// Alle gewählten Bilder oder `nil`, wenn eines nicht ankam: Ein Rezept, dem still eine Seite fehlt, hilft niemandem.
    static func complete(_ loaded: [Data?]) -> [UIImage]? {
        let images: [UIImage] = loaded.compactMap { data in data.flatMap { UIImage(data: $0) } }
        return images.count == loaded.count ? images : nil
    }
}

extension View {
    /// Bildwähler für das Foto eines Rezepts.
    func fotoWahl(for recipe: SavedRecipe, isPresented: Binding<Bool>, removing: Binding<Bool>) -> some View {
        modifier(FotoWahl(recipe: recipe, isPresented: isPresented, removing: removing))
    }
}

/// „Foto hinzufügen“ bzw. „Foto ändern“ und „Foto entfernen“: Einträge für Menüs.
struct FotoMenuItems: View {
    let recipe: SavedRecipe
    let onPick: () -> Void
    let onRemove: () -> Void

    var body: some View {
        Button(action: onPick) {
            Label(recipe.imageData == nil ? T("photo.add") : T("photo.change"), systemImage: "photo")
        }
        if recipe.imageData != nil {
            Button(role: .destructive, action: onRemove) {
                Label(T("photo.remove"), systemImage: "photo.badge.minus")
            }
        }
    }
}
