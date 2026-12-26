import SwiftUI
import Vision
import PhotoCore

/// Sucht ein Wort im Foto mit der Texterkennung des iPhones (läuft auf dem Gerät, nichts wird gesendet).
enum PhotoSpot {
    /// Rechteck der Zeile, in der das Wort steht, als Anteil des Bildes (0 bis 1, oben links = 0,0). `nil` = nicht gefunden.
    static func locate(_ term: String, in image: UIImage) async -> CGRect? {
        let wanted = Matching.key(term)
        guard !wanted.isEmpty else { return nil }
        let upright = normalized(image)
        guard let cgImage = upright.cgImage else { return nil }
        return await Task.detached(priority: .userInitiated) { () -> CGRect? in
            let request = VNRecognizeTextRequest()
            request.recognitionLevel = .accurate
            request.usesLanguageCorrection = false
            let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
            do { try handler.perform([request]) } catch { return nil }
            let observations = request.results ?? []
            for observation in observations {
                guard let text = observation.topCandidates(1).first?.string else { continue }
                if Matching.key(text).contains(wanted) {
                    let box = observation.boundingBox
                    return CGRect(x: box.minX, y: 1 - box.maxY, width: box.width, height: box.height)
                }
            }
            return nil
        }.value
    }

    /// Foto aufrecht zeichnen, damit die Koordinaten der Texterkennung zum gezeigten Bild passen.
    static func normalized(_ image: UIImage) -> UIImage {
        guard image.imageOrientation != .up else { return image }
        let format = UIGraphicsImageRendererFormat.default()
        format.scale = image.scale
        return UIGraphicsImageRenderer(size: image.size, format: format).image { _ in
            image.draw(in: CGRect(origin: .zero, size: image.size))
        }
    }
}

/// Blatt "Stelle im Foto": das Foto mit einem roten Rahmen um die Zeile, in der der Treffer steht.
struct PhotoSpotView: View {
    @Environment(\.theme) private var theme
    @Environment(\.dismiss) private var dismiss
    let image: UIImage
    let term: String

    @State private var spot: CGRect?
    @State private var searching = true

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    let upright = PhotoSpot.normalized(image)
                    Image(uiImage: upright)
                        .resizable()
                        .scaledToFit()
                        .overlay {
                            GeometryReader { proxy in
                                if let spot {
                                    let w = proxy.size.width, h = proxy.size.height
                                    RoundedRectangle(cornerRadius: 4, style: .continuous)
                                        .stroke(Palette.red, lineWidth: 3)
                                        .frame(width: spot.width * w + 12, height: spot.height * h + 10)
                                        .position(x: spot.midX * w, y: spot.midY * h)
                                }
                            }
                        }
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .accessibilityLabel(T("spot.photo.a11y", term))
                    Group {
                        if searching {
                            Label(T("spot.searching"), systemImage: "text.magnifyingglass")
                        } else if spot != nil {
                            Label(T("spot.found", term), systemImage: "viewfinder")
                        } else {
                            Label(T("spot.notfound", term), systemImage: "eye")
                        }
                    }
                    .font(theme.font(.subheadline))
                    .foregroundStyle(Color.readableSecondary)
                }
                .padding(20)
            }
            .screenBackground()
            .navigationTitle(term)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.close")) { dismiss() }
                }
            }
        }
        // Halbe Höhe zuerst (Nebenbei, Lauf 2): Das Foto füllt das Blatt, statt unten eine leere Fläche zu lassen.
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
        .task {
            spot = await PhotoSpot.locate(term, in: image)
            searching = false
        }
    }
}
