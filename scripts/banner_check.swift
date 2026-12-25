// Prüft, ob oben auf einem Bildschirmfoto eine Systemmeldung des Simulators liegt
// (z. B. "Ready for Apple Intelligence"). Aufruf: banner_check <Bild.png>
// Ende mit 0: Meldung gefunden. Ende mit 1: keine Meldung.
import Foundation
import Vision
import ImageIO

let arguments = CommandLine.arguments
guard arguments.count > 1,
      let source = CGImageSourceCreateWithURL(URL(fileURLWithPath: arguments[1]) as CFURL, nil),
      let image = CGImageSourceCreateImageAtIndex(source, 0, nil) else { exit(1) }

let request = VNRecognizeTextRequest()
request.recognitionLevel = .fast
// Nur das obere Fünftel ansehen (Vision zählt von unten).
request.regionOfInterest = CGRect(x: 0, y: 0.8, width: 1, height: 0.2)
do {
    try VNImageRequestHandler(cgImage: image, options: [:]).perform([request])
} catch {
    exit(1)
}
let words = ["apple intelligence"]
for observation in request.results ?? [] {
    guard let text = observation.topCandidates(1).first?.string.lowercased() else { continue }
    if words.contains(where: { text.contains($0) }) { exit(0) }
}
exit(1)
