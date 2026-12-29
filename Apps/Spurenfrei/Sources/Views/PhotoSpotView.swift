import SwiftUI
import Vision
import PhotoCore

/// Sucht ein Wort im Foto mit der Texterkennung des iPhones (läuft auf dem Gerät, nichts wird gesendet).
enum PhotoSpot {
    /// Lauf 12 (L10): Fundstelle mit dem gelesenen Text der Zeile(n), der unter dem Ausschnitt steht.
    struct Match: Equatable {
        /// Rechteck als Anteil des Bildes (0 bis 1, oben links = 0,0).
        let rect: CGRect
        /// Text der Zeile(n), wie die Texterkennung sie gelesen hat.
        let text: String
        /// Lage des gesuchten Worts in der Zeile (nil = unbekannt, z. B. Wortgruppe über zwei Zeilen).
        var word: CGRect? = nil
    }

    /// Rechteck der Zeile, in der das Wort steht, als Anteil des Bildes (0 bis 1, oben links = 0,0). `nil` = nicht gefunden.
    static func locate(_ term: String, in image: UIImage) async -> CGRect? {
        await find(term, in: image)?.rect
    }

    /// Lauf 12 (Y4, L10): sucht auch Wortgruppen über einen Zeilenumbruch („frutta a“ / „guscio“) und gibt den
    /// gelesenen Text mit.
    /// Lauf 14 (AB2): Das Aufrichten des Fotos läuft mit der Texterkennung abseits des Hauptthreads.
    static func find(_ term: String, in image: UIImage) async -> Match? {
        guard !Matching.key(term).isEmpty else { return nil }
        return await Task.detached(priority: .userInitiated) { () -> Match? in
            guard let cgImage = PhotoSpot.searchImage(image) else { return nil }
            let request = VNRecognizeTextRequest()
            request.recognitionLevel = .accurate
            request.usesLanguageCorrection = false
            let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
            do { try handler.perform([request]) } catch { return nil }
            var lines: [String] = []
            var boxes: [CGRect] = []
            var candidates: [VNRecognizedText] = []
            for observation in request.results ?? [] {
                guard let candidate = observation.topCandidates(1).first else { continue }
                let box = observation.boundingBox
                lines.append(candidate.string)
                candidates.append(candidate)
                boxes.append(PhotoSpot.flipped(box))
            }
            guard let range = PhotoSpot.match(term, in: lines) else { return nil }
            var rect = boxes[range.lowerBound]
            for index in range { rect = rect.union(boxes[index]) }
            // Lauf 12 (L10): Lage des Worts selbst in der Zeile, damit der Ausschnitt 2- bis 3-fach vergrößert.
            var word: CGRect?
            if range.count == 1 {
                let candidate = candidates[range.lowerBound]
                if let found = candidate.string.range(of: term, options: [.caseInsensitive, .diacriticInsensitive]),
                   let box = try? candidate.boundingBox(for: found) {
                    word = PhotoSpot.flipped(box.boundingBox)
                }
            }
            return Match(rect: rect, text: PhotoSpot.readText(lines: lines, range: range), word: word)
        }.value
    }

    /// Lauf 19 (T2, Sicherheit): Text unter dem Foto. Endet die gefundene Zeile mitten in einer Klammer oder Aufzählung
    /// („Fruchtmischung (Erdbeere,“), kommt die nächste gelesene Zeile dazu. Geht der Satz davor oder danach weiter,
    /// steht „…“ – nie ein stiller Abbruch.
    static func readText(lines: [String], range: ClosedRange<Int>) -> String {
        guard !lines.isEmpty, range.lowerBound >= 0, range.upperBound < lines.count else { return "" }
        var end = range.upperBound
        var text = (range.lowerBound...end).map { lines[$0] }.joined(separator: " ")
        while end + 1 < lines.count, end - range.upperBound < maxExtraLines, continues(text) {
            end += 1
            text += " " + lines[end]
        }
        text = text.trimmingCharacters(in: .whitespaces)
        let before = range.lowerBound > 0 && !endsSentence(lines[range.lowerBound - 1])
        let after = !endsSentence(text) && (end + 1 < lines.count || continues(text))
        return (before ? ellipsis + " " : "") + text + (after ? " " + ellipsis : "")
    }

    /// Lauf 19 (T2): höchstens so viele Zeilen kommen hinzu, um eine offene Klammer oder Aufzählung zu schließen.
    static let maxExtraLines = 2
    static let ellipsis = "…"

    /// Lauf 19 (T2): Endet der Text mitten in etwas (offene Klammer, Komma, Doppelpunkt, Bindestrich)?
    static func continues(_ text: String) -> Bool {
        let trimmed = text.trimmingCharacters(in: .whitespaces)
        let open = trimmed.filter { $0 == "(" || $0 == "[" }.count
        let close = trimmed.filter { $0 == ")" || $0 == "]" }.count
        if open > close { return true }
        guard let last = trimmed.last else { return false }
        let marks: [Character] = [",", ";", ":", "-", "‐", "–"]
        return marks.contains(last)
    }

    /// Lauf 19 (T2): Endet der Text mit einem Satzende?
    static func endsSentence(_ text: String) -> Bool {
        guard let last = text.trimmingCharacters(in: .whitespaces).last else { return true }
        let marks: [Character] = [".", "!", "?"]
        return marks.contains(last)
    }

    /// Lauf 14 (AB2): Bild für die Texterkennung: das Foto aufrecht in voller Auflösung (nie das verkleinerte
    /// Anzeigebild), damit Kleingedrucktes lesbar bleibt.
    static func searchImage(_ image: UIImage) -> CGImage? {
        normalized(image).cgImage
    }

    /// Vision zählt von unten links, die Anzeige von oben links.
    static func flipped(_ box: CGRect) -> CGRect {
        CGRect(x: box.minX, y: 1 - box.maxY, width: box.width, height: box.height)
    }

    /// Lauf 12 (L10): Ausschnitt (Anteil des Bildes) um die Fundstelle: so breit, dass er `factor`-fach vergrößert
    /// erscheint (mindestens das Wort mit etwas Rand), mittig auf dem Wort, oben/unten die Zeile mit wenig Rand.
    /// Ohne Wortlage die ganze Zeile.
    static func zoomRect(line: CGRect, word: CGRect?, factor: CGFloat = zoomFactor) -> CGRect {
        let margin = line.height * cropLineMargin
        let top = max(0, line.minY - margin)
        let bottom = min(1, line.maxY + margin)
        guard let word else {
            let side = line.width * cropSideMargin
            let left = max(0, line.minX - side), right = min(1, line.maxX + side)
            return CGRect(x: left, y: top, width: right - left, height: bottom - top)
        }
        // Lauf 15 (O9): Der Ausschnitt bleibt innerhalb der gelesenen Zeile (plus etwas Rand) und mittig auf dem Wort.
        // Vorher reichte er bis an den Bildrand, und links stand ein 60-px-Block der roten Packung im Ausschnitt.
        let side = line.height * cropLineSide
        let low = max(0, min(line.minX - side, word.minX))
        let high = min(1, max(line.maxX + side, word.maxX))
        let width = min(high - low, max(1 / factor, word.width * 1.4))
        let left = min(max(low, word.midX - width / 2), high - width)
        return CGRect(x: left, y: top, width: width, height: bottom - top)
    }

    /// Lauf 12 (L10): Vergrößerung des Ausschnitts gegenüber dem ganzen Foto.
    static let zoomFactor: CGFloat = 2.5
    /// Lauf 12 (L10): Rand um die Zeile: links/rechts (Anteil der Zeilenbreite, ohne Wortlage) und oben/unten
    /// (Anteil der Zeilenhöhe), damit Nachbarzeilen nicht halb hineinragen (vorher 4 % der Bildbreite, 60 % der Höhe).
    static let cropSideMargin: CGFloat = 0.06
    static let cropLineMargin: CGFloat = 0.25
    /// Lauf 15 (O9): Rand links/rechts der Zeile beim Wort-Ausschnitt (Anteil der Zeilenhöhe).
    static let cropLineSide: CGFloat = 0.5

    /// Lauf 12 (Y4): Welche Zeilen enthalten den Suchbegriff? Zuerst eine Zeile allein, dann zwei aufeinander folgende
    /// Zeilen zusammen (Wortgruppe über den Umbruch), zuletzt das längste Wort der Gruppe (ab 4 Buchstaben) allein.
    static func match(_ term: String, in lines: [String]) -> ClosedRange<Int>? {
        let wanted = Matching.key(term)
        guard !wanted.isEmpty else { return nil }
        let keys = lines.map { Matching.key($0) }
        if let index = keys.firstIndex(where: { $0.contains(wanted) }) { return index...index }
        if keys.count > 1 {
            for index in 0..<(keys.count - 1) where (keys[index] + " " + keys[index + 1]).contains(wanted) {
                return index...(index + 1)
            }
        }
        let words = wanted.split(separator: " ").map(String.init)
        guard words.count > 1, let longest = words.max(by: { $0.count < $1.count }), longest.count >= 4 else { return nil }
        if let index = keys.firstIndex(where: { $0.contains(longest) }) { return index...index }
        return nil
    }

    /// Lauf 13 (Z2): längste Seite des gezeigten Fotos in Pixeln. Das 12-MP-Kamerafoto wurde vorher bei jedem
    /// Neuzeichnen und jedem Pinch auf dem Hauptthread aufrecht gezeichnet und zugeschnitten.
    static let displayMaxSide: CGFloat = 2048

    /// Lauf 13 (Z2): Zielgröße in Pixeln, längste Seite höchstens `maxSide`; kleinere Fotos bleiben, wie sie sind.
    static func targetPixels(_ pixels: CGSize, maxSide: CGFloat) -> CGSize {
        let longest = max(pixels.width, pixels.height)
        guard longest > maxSide, longest > 0 else { return pixels }
        let factor = maxSide / longest
        return CGSize(width: (pixels.width * factor).rounded(), height: (pixels.height * factor).rounded())
    }

    /// Lauf 13 (Z2): Foto in einem Zug aufrecht und verkleinert (Maßstab 1, Größe in Pixeln). Koordinaten als Anteil
    /// des Bildes bleiben gleich. Lauf 14 (AB2): Die Texterkennung arbeitet auf dem Original (`searchImage`).
    static func prepared(_ image: UIImage, maxSide: CGFloat) -> UIImage {
        let pixels = CGSize(width: image.size.width * image.scale, height: image.size.height * image.scale)
        let target = targetPixels(pixels, maxSide: maxSide)
        guard image.imageOrientation != .up || target != pixels else { return image }
        let format = UIGraphicsImageRendererFormat.default()
        format.scale = 1
        return UIGraphicsImageRenderer(size: target, format: format).image { _ in
            image.draw(in: CGRect(origin: .zero, size: target))
        }
    }

    /// Lauf 13 (Z2): `prepared` abseits des Hauptthreads.
    static func preparedInBackground(_ image: UIImage) async -> UIImage {
        let side = displayMaxSide
        return await Task.detached(priority: .userInitiated) { () -> UIImage in
            PhotoSpot.prepared(image, maxSide: side)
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
    /// Lauf 17 (R7): Begründung unter dem Foto („Treffer für Nüsse: enthalten“); nil = keine Zeile.
    var reason: String? = nil

    @State private var match: PhotoSpot.Match?
    @State private var searching = true
    /// Lauf 13 (Z2): einmal in `.task` berechnet (aufrecht, höchstens 2048 px), nicht bei jedem Neuzeichnen.
    @State private var upright: UIImage?
    /// Lauf 12 (L10): Pinch-Zoom auf dem ganzen Foto (1- bis 4-fach).
    @State private var zoom: CGFloat = 1
    @GestureState private var pinch: CGFloat = 1

    private var spot: CGRect? { match?.rect }

    /// Lauf 12 (L10): Reihenfolge von oben: vergrößerte Fundstelle, gelesene Zeile als Text, Hinweis, ganzes Foto.
    /// Lauf 17 (R7): ohne den vergrößerten Streifen (`zoom` wird nicht mehr gezeigt) – die Fundstelle stand dreifach
    /// da (Streifen, Text, Rahmen im Foto), und der Streifen-Rahmen war links angeschnitten. Jetzt: Hinweis beim Suchen,
    /// das Foto zuerst und groß, darunter die gelesene Zeile und die Begründung (kein leerer Unterteil mehr).
    enum Part: String, CaseIterable { case zoom, readLine, status, photo, reason }
    static let order: [Part] = [.status, .photo, .readLine, .reason]
    /// Lauf 17 (R7): Innenabstand der Seite (vorher 20), damit das Foto breiter und damit größer ist.
    static let pagePadding: CGFloat = 16

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    ForEach(PhotoSpotView.order, id: \.self) { part in
                        switch part {
                        case .status: statusLine
                        case .photo: photoPart
                        case .readLine: readLinePart
                        case .reason: reasonPart
                        case .zoom: EmptyView()
                        }
                    }
                }
                .padding(PhotoSpotView.pagePadding)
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
        // Halbe Höhe zuerst (Nebenbei, Lauf 2). Lauf 15 (O9): gleich volle Höhe, damit das ganze Foto sichtbar ist
        // (vorher unten abgeschnitten), und nur eine Schließen-Form („Schließen“ oben) – ohne Griff-Strich.
        .presentationDetents([.large])
        .presentationDragIndicator(.hidden)
        .task {
            // Lauf 13 (Z2): aufrecht und verkleinert abseits des Hauptthreads, Ausschnitt einmal danach.
            // Lauf 14 (AB2): Texterkennung auf dem Originalfoto (`PhotoSpot.searchImage`), gleichzeitig mit dem
            // Verkleinern. Auf 2048 px wurde Kleingedrucktes (x-Höhe 7–9 px) schlechter gefunden. Die Fundstelle ist
            // ein Anteil des Bildes und passt deshalb auch auf das verkleinerte Anzeigebild.
            let original = image, wanted = term
            async let search = PhotoSpot.find(wanted, in: original)
            let ready = await PhotoSpot.preparedInBackground(original)
            upright = ready
            match = await search
            searching = false
        }
    }

    // Lauf 15 (O9): keine Bildunterschrift „… ist rot umrandet“ mehr, wenn die Stelle gefunden ist (der Rahmen zeigt
    // es). Nur beim Suchen und wenn nichts gefunden wurde, steht eine Zeile da.
    @ViewBuilder
    private var statusLine: some View {
        if PhotoSpotView.showsStatus(searching: searching, found: spot != nil) {
            Group {
                if searching {
                    Label(T("spot.searching"), systemImage: "text.magnifyingglass")
                } else {
                    Label(T("spot.notfound", term), systemImage: "eye")
                }
            }
            .font(theme.font(.subheadline))
            .foregroundStyle(Color.readableSecondary)
        }
    }

    @ViewBuilder
    private var photoPart: some View {
        if let upright {
            photo(upright)
        } else {
            ProgressView()
                .frame(maxWidth: .infinity, minHeight: 120)
        }
    }

    @ViewBuilder
    private var readLinePart: some View {
        if let text = match?.text, !text.isEmpty {
            VStack(alignment: .leading, spacing: 4) {
                Text(T("spot.read"))
                    .font(theme.font(.caption, weight: .semibold))
                    .foregroundStyle(Palette.secondaryInk)
                Text(text)
                    .font(theme.font(.body))
                    .foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .textSelection(.enabled)
            }
        }
    }

    /// Lauf 17 (R7): Begründung unter dem Foto (Tinte, kein Rot – Farbe steht nur für das Urteil im Bericht).
    @ViewBuilder
    private var reasonPart: some View {
        if let reason, !reason.isEmpty {
            Label(reason, systemImage: "info.circle")
                .font(theme.font(.subheadline, weight: .semibold))
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// Lauf 16 (Q6): Ausschnitt oben immer die ganze gelesene Zeile (vorher mittig auf dem Wort, rechts abgeschnitten:
    /// „Fruch…“).
    static func zoomRegion(_ match: PhotoSpot.Match) -> CGRect {
        PhotoSpot.zoomRect(line: match.rect, word: zoomUsesWord ? match.word : nil)
    }
    /// Lauf 16 (Q6): kein Wort-Ausschnitt mehr (getestet).
    static let zoomUsesWord = false

    /// Das ganze Foto mit Rahmen um die Fundstelle und Pinch-Zoom.
    /// Lauf 16 (Q6): Foto ohne Farbe (Graustufen) – die rote/bordeaux Packung wirkte als große Warnfläche; rot ist
    /// nur noch der Rahmen um die Fundstelle. Der Rahmen hat oben/unten höchstens 15 % der Zeilenhöhe Luft und eine
    /// 2-pt-Linie (vorher 4 pt Luft und 3 pt Linie), damit er die nächste Zeile nicht überdeckt.
    private func photo(_ upright: UIImage) -> some View {
                    Image(uiImage: upright)
                        .resizable()
                        .scaledToFit()
                        .saturation(PhotoSpotView.photoSaturation)
                        .overlay {
                            GeometryReader { proxy in
                                if let spot {
                                    // Lauf 9 (Mangel F13): Rahmen eng um die Zeile, der Rest des Fotos abgedunkelt.
                                    let box = PhotoSpotView.frameRect(spot, in: proxy.size)
                                    PhotoSpotView.shade(around: box, in: proxy.size)
                                        .fill(Color.black.opacity(PhotoSpotView.shadeOpacity), style: FillStyle(eoFill: true))
                                    RoundedRectangle(cornerRadius: 3, style: .continuous)
                                        .stroke(Palette.red, lineWidth: PhotoSpotView.frameLine)
                                        .frame(width: box.width, height: box.height)
                                        .position(x: box.midX, y: box.midY)
                                }
                            }
                        }
                        // Lauf 12 (L10): mit zwei Fingern vergrößern (zur Fundstelle hin).
                        .scaleEffect(PhotoSpotView.clampedZoom(zoom * pinch),
                                     anchor: spot.map { UnitPoint(x: $0.midX, y: $0.midY) } ?? .center)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .gesture(
                            MagnifyGesture()
                                .updating($pinch) { value, state, _ in state = value.magnification }
                                .onEnded { value in zoom = PhotoSpotView.clampedZoom(zoom * value.magnification) }
                        )
                        .onTapGesture(count: 2) { zoom = zoom > 1 ? 1 : PhotoSpotView.doubleTapZoom }
                        .accessibilityLabel(T("spot.photo.a11y", term))
    }

    /// Lauf 12 (L10): Zoom des ganzen Fotos zwischen 1- und 4-fach; Doppeltippen 2,5-fach.
    static func clampedZoom(_ value: CGFloat) -> CGFloat { min(max(value, 1), maxZoom) }

    /// Lauf 15 (O9): Statuszeile nur beim Suchen oder ohne Fund (gefunden: keine Bildunterschrift).
    static func showsStatus(searching: Bool, found: Bool) -> Bool { searching || !found }
    static let maxZoom: CGFloat = 4
    static let doubleTapZoom: CGFloat = 2.5
    /// Lauf 12 (L10): Rahmen des Ausschnitts.
    static let zoomBorder: CGFloat = 2

    /// Lauf 9 (F13): 4 pt Innenabstand um die gefundene Zeile. Lauf 16 (Q6): gilt links/rechts; oben/unten höchstens
    /// `verticalPaddingShare` der Zeilenhöhe (bei 12-pt-Zeilen 1,8 pt), damit der Rahmen die Nachbarzeile frei lässt.
    static let framePadding: CGFloat = 4
    static let verticalPaddingShare: CGFloat = 0.15
    /// Lauf 16 (Q6): Linie des Rahmens 2 pt mittig auf der Kante (vorher 3 pt bei 4 pt Luft: 5,5 pt über der Zeile).
    static let frameLine: CGFloat = 2

    /// Lauf 16 (Q6): Wie weit der Rahmen samt Linie über/unter die gelesene Zeile reicht (Punkte).
    static func frameReach(lineHeight: CGFloat) -> CGFloat {
        verticalPadding(lineHeight: lineHeight) + frameLine / 2
    }
    static let shadeOpacity: Double = 0.45
    /// Lauf 16 (Q6): Sättigung des ganzen Fotos (0 = Graustufen, neutral statt bordeaux).
    static let photoSaturation: Double = 0

    /// Rahmen um die Zeile in Punkten der Anzeige (Innenkante; die Linie liegt außen darum).
    static func frameRect(_ spot: CGRect, in size: CGSize) -> CGRect {
        let rect = CGRect(x: spot.minX * size.width, y: spot.minY * size.height,
                          width: spot.width * size.width, height: spot.height * size.height)
        return rect.insetBy(dx: -framePadding, dy: -verticalPadding(lineHeight: rect.height))
    }

    /// Lauf 16 (Q6): Luft über/unter der Zeile in Punkten.
    static func verticalPadding(lineHeight: CGFloat) -> CGFloat {
        min(framePadding, max(0, lineHeight) * verticalPaddingShare)
    }

    /// Fläche außerhalb des Rahmens (mit gerader/ungerader Füllregel füllen).
    static func shade(around box: CGRect, in size: CGSize) -> Path {
        var path = Path(CGRect(origin: .zero, size: size))
        path.addRoundedRect(in: box, cornerSize: CGSize(width: 4, height: 4))
        return path
    }

    /// Ausschnitt des Fotos für die Vergrößerung. Lauf 12 (L10): `region` ist schon der fertige Ausschnitt
    /// (`PhotoSpot.zoomRect`, Anteil des Bildes); vorher kamen hier pauschal 4 % Bildbreite und 60 % Zeilenhöhe dazu.
    static func crop(_ image: UIImage, to region: CGRect) -> UIImage? {
        guard let cgImage = image.cgImage else { return nil }
        let width = CGFloat(cgImage.width), height = CGFloat(cgImage.height)
        let rect = CGRect(x: region.minX * width, y: region.minY * height, width: region.width * width,
                          height: region.height * height)
            .intersection(CGRect(x: 0, y: 0, width: width, height: height))
        guard !rect.isNull, rect.width > 1, rect.height > 1, let cropped = cgImage.cropping(to: rect.integral) else { return nil }
        return UIImage(cgImage: cropped, scale: image.scale, orientation: .up)
    }
}
