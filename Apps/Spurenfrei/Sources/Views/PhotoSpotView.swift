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
                                    // Lauf 9 (Mangel F13): Rahmen nur 4 pt um die Zeile (vorher 12/10, schnitt
                                    // Nachbarzeilen), der Rest des Fotos abgedunkelt.
                                    let box = PhotoSpotView.frameRect(spot, in: proxy.size)
                                    PhotoSpotView.shade(around: box, in: proxy.size)
                                        .fill(Color.black.opacity(PhotoSpotView.shadeOpacity), style: FillStyle(eoFill: true))
                                    RoundedRectangle(cornerRadius: 4, style: .continuous)
                                        .stroke(Palette.red, lineWidth: 3)
                                        .frame(width: box.width, height: box.height)
                                        .position(x: spot.midX * w, y: spot.midY * h)
                                }
                            }
                        }
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .accessibilityLabel(T("spot.photo.a11y", term))
                    // Lauf 9 (F13): die gefundene Zeile vergrößert darunter.
                    if let spot, let zoom = PhotoSpotView.crop(upright, to: spot) {
                        Image(uiImage: zoom)
                            .resizable()
                            .scaledToFit()
                            .frame(maxWidth: .infinity)
                            .padding(8)
                            .background(Palette.paper, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).strokeBorder(Palette.red, lineWidth: 2))
                            .accessibilityHidden(true)
                    }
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
            .linenBackground()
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

    /// Lauf 9 (F13): 4 pt Innenabstand um die gefundene Zeile.
    static let framePadding: CGFloat = 4
    static let shadeOpacity: Double = 0.45

    /// Rahmen um die Zeile in Punkten der Anzeige.
    static func frameRect(_ spot: CGRect, in size: CGSize) -> CGRect {
        CGRect(x: spot.minX * size.width, y: spot.minY * size.height,
               width: spot.width * size.width, height: spot.height * size.height)
            .insetBy(dx: -framePadding, dy: -framePadding)
    }

    /// Fläche außerhalb des Rahmens (mit gerader/ungerader Füllregel füllen).
    static func shade(around box: CGRect, in size: CGSize) -> Path {
        var path = Path(CGRect(origin: .zero, size: size))
        path.addRoundedRect(in: box, cornerSize: CGSize(width: 4, height: 4))
        return path
    }

    /// Ausschnitt des Fotos um die Zeile (etwas Rand), für die Vergrößerung.
    static func crop(_ image: UIImage, to spot: CGRect) -> UIImage? {
        guard let cgImage = image.cgImage else { return nil }
        let width = CGFloat(cgImage.width), height = CGFloat(cgImage.height)
        let rect = CGRect(x: spot.minX * width, y: spot.minY * height, width: spot.width * width, height: spot.height * height)
            .insetBy(dx: -0.04 * width, dy: -spot.height * height * 0.6)
            .intersection(CGRect(x: 0, y: 0, width: width, height: height))
        guard !rect.isNull, rect.width > 1, rect.height > 1, let cropped = cgImage.cropping(to: rect.integral) else { return nil }
        return UIImage(cgImage: cropped, scale: image.scale, orientation: .up)
    }
}
