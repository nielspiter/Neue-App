import CoreGraphics
import UIKit
import Vision
import PhotoCore

/// Verdeckt den Kopf auf dem iPhone, bevor ein Foto zur Auswertung geht. Die gespeicherten und gezeigten Fotos bleiben, wie sie sind.
enum FaceCover {
    enum Outcome {
        /// Kopien mit schwarzer Fläche über dem Kopf, in derselben Reihenfolge.
        case ready([UIImage])
        /// Foto Nummer `index` lässt sich nicht sicher verdecken: Dann wird gar nichts gesendet.
        case refused(index: Int, problem: HeadProblem)
    }

    static func cover(_ images: [UIImage]) async -> Outcome {
        var result: [UIImage] = []
        for (index, image) in images.enumerated() {
            guard let found = await look(at: image) else { return .refused(index: index, problem: .unsure) }
            let line = await OutlineVision.outline(from: image)
            switch HeadRule.check(faces: found.faces, bodies: found.bodies, people: found.people, outline: line, aspect: found.aspect) {
            case .refused(let problem):
                return .refused(index: index, problem: problem)
            case .covered(let area):
                let painted = Redaction.apply([area], to: image)
                // Gegenprobe: Auf der Kopie darf kein Gesicht mehr zu finden sein.
                guard let rest = await look(at: painted), rest.faces.isEmpty else { return .refused(index: index, problem: .unsure) }
                result.append(painted)
            }
        }
        return .ready(result)
    }

    struct Sight {
        var faces: [CGRect]
        var bodies: [BodyMarks]
        var people: Int
        var aspect: Double
    }

    private static let joints: [(VNHumanBodyPoseObservation.JointName, BodyMarks.Joint)] = [
        (.nose, .nose), (.leftEye, .leftEye), (.rightEye, .rightEye), (.leftEar, .leftEar), (.rightEar, .rightEar), (.neck, .neck),
        (.leftShoulder, .leftShoulder), (.rightShoulder, .rightShoulder), (.leftWrist, .leftWrist), (.rightWrist, .rightWrist),
        (.leftAnkle, .leftAnkle), (.rightAnkle, .rightAnkle)
    ]

    /// Gesichter, Körperpunkte und Zahl der Personen. `nil`, wenn eine der Suchen nicht lief: Ohne sie ist nichts sicher.
    private static func look(at image: UIImage) async -> Sight? {
        // Dreht das Bild zugleich aufrecht; die Suchen laufen dann alle auf demselben Bild wie das Verdecken.
        let prepared = ImagePrep.resized(image, maxSide: 1536)
        return await Task.detached(priority: .userInitiated) { () -> Sight? in
            guard let source = prepared.cgImage, source.height > 0 else { return nil }
            let faces = VNDetectFaceRectanglesRequest(), pose = VNDetectHumanBodyPoseRequest(), people = VNDetectHumanRectanglesRequest()
            let handler = VNImageRequestHandler(cgImage: source, orientation: .up, options: [:])
            guard (try? handler.perform([faces, pose, people])) != nil,
                  let foundFaces = faces.results, let foundBodies = pose.results, let foundPeople = people.results else { return nil }
            // Vision zählt von unten links, hier oben links.
            let bodies = foundBodies.map { body -> BodyMarks in
                var result = BodyMarks()
                for (name, joint) in joints {
                    guard let point = try? body.recognizedPoint(name), point.confidence > 0 else { continue }
                    result.marks[joint] = BodyMarks.Mark(x: Double(point.location.x), y: 1 - Double(point.location.y), confidence: Double(point.confidence))
                }
                return result
            }
            return Sight(
                faces: foundFaces.map { face in
                    let box = face.boundingBox
                    return CGRect(x: box.minX, y: 1 - box.maxY, width: box.width, height: box.height)
                },
                bodies: bodies,
                people: foundPeople.filter { $0.confidence >= 0.5 }.count,
                aspect: Double(source.width) / Double(source.height)
            )
        }.value
    }
}
