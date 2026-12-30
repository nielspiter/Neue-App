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

    /// Lauf 27 (AH7): Überschrift über dem gelesenen Text. Ist er gekürzt („…“ vorn oder hinten), steht „Im Foto
    /// gelesen – Ausschnitt“; vorher stand der Auszug ohne Hinweis (Bild 3-ergebnis-stelle-im-foto, y ≈ 750–805).
    static func readLabel(_ text: String) -> String {
        isExcerpt(text) ? T("spot.read.excerpt") : T("spot.read")
    }

    static func isExcerpt(_ text: String) -> Bool {
        let trimmed = text.trimmingCharacters(in: .whitespaces)
        return trimmed.hasPrefix(ellipsis) || trimmed.hasSuffix(ellipsis)
    }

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

/// Lauf 21 (W3): Höhe des Inhalts im Blatt „Stelle im Foto“.
struct SpotContentHeightKey: PreferenceKey {
    static let defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) { value = max(value, nextValue()) }
}

/// Blatt "Stelle im Foto": das Foto mit einem roten Rahmen um die Zeile, in der der Treffer steht.
struct PhotoSpotView: View {
    @Environment(\.theme) private var theme
    @Environment(\.dismiss) private var dismiss
    let image: UIImage
    let term: String
    /// Lauf 17 (R7): Begründung unter dem Foto („Treffer für Nüsse: enthalten“); nil = keine Zeile.
    var reason: String? = nil
    /// Lauf 20 (U3): Titel oben („Nüsse“, Oberbegriff wie im Abzeichen); nil = das gesuchte Wort.
    var title: String? = nil
    /// Lauf 26 (AG4): Stufe im Titel („Nüsse · enthalten“). Steht sie da, entfällt die Zeile „Treffer für Nüsse:
    /// enthalten“ unter dem Foto (sie wiederholte den Kopf). nil = Begründungszeile wie bisher.
    var status: String? = nil
    /// Lauf 28 (AK2, Sicherheit): Stufe des Titels – davor ihr Zeichen (⊗ / ◌ / ?), Titel in ihrer Farbe wie Chip und
    /// Liste. nil = Titel in Tinte ohne Zeichen.
    var stage: FindingStatus? = nil
    var tracesMatter = false

    /// Lauf 28 (AK2): Farbe des Titels – Stufenfarbe (Rot bzw. nach Schwere Ocker/Rot), ohne Stufe Tinte.
    static func titleColor(stage: FindingStatus?, tracesMatter: Bool) -> Color {
        stage?.ink(tracesMatter: tracesMatter) ?? Palette.ink
    }

    /// Lauf 28 (AK2): Zeichen vor dem Titel – genau `FindingStatus.symbol`; ohne Stufe keines.
    static func titleSymbol(stage: FindingStatus?) -> String? { stage?.symbol }

    /// Lauf 26 (AG4): „Nüsse · enthalten“; ohne Stufe nur der Name.
    static func heading(title: String?, term: String, status: String?) -> String {
        let name = title ?? term
        guard let status, !status.isEmpty else { return name }
        return name + " · " + status
    }

    /// Lauf 26 (AG4): Begründungszeile unter dem Foto nur ohne Stufe im Titel.
    static func showsReason(status: String?) -> Bool { (status ?? "").isEmpty }

    /// Lauf 26 (AG4): mehr Luft – zwischen Foto und „Ganzes Foto zeigen“ 16 pt (vorher 8), zwischen den Teilen 18 (14).
    static let photoButtonGap: CGFloat = 16
    static let partSpacing: CGFloat = 18

    @State private var match: PhotoSpot.Match?
    @State private var searching = true
    /// Lauf 13 (Z2): einmal in `.task` berechnet (aufrecht, höchstens 2048 px), nicht bei jedem Neuzeichnen.
    @State private var upright: UIImage?
    /// Lauf 12 (L10): Pinch-Zoom auf dem ganzen Foto (1- bis 4-fach).
    @State private var zoom: CGFloat = 1
    @GestureState private var pinch: CGFloat = 1

    private var spot: CGRect? { match?.rect }

    /// Lauf 21 (W3): gemessene Höhe des Inhalts (ohne Leiste) und gewählte Blatthöhe.
    @State private var contentHeight: CGFloat = 0
    @State private var detent: PresentationDetent = PhotoSpotView.fittedDetent(contentHeight: 0)

    /// Lauf 21 (W3): Platz für Titelleiste und unteren Rand des Blatts (Punkte), zur Inhaltshöhe dazu.
    /// Lauf 24 (AB6): 72 statt 100. Gemessen (Bild 3-ergebnis-stelle-im-foto, Lauf 23, 1 pt ≈ 1 px): Blattkante oben
    /// y 415, Inhalt (mit 16 pt Rand) ab y 484 → 69 pt über dem Inhalt; Inhalt endet y 826, Blatt bei y 890 – 64 pt
    /// leerer Fuß (≈ 80 pt unter der letzten Zeile). 28 pt weniger lassen nur den Rand des Blatts frei.
    static let sheetChrome: CGFloat = 72
    /// Lauf 24 (AB6): gemessener Platz über dem Inhalt (Titelleiste); `sheetChrome` darf nie darunter liegen, sonst
    /// scrollt der Inhalt und „Keine Garantie“ läge unter der Kante.
    static let measuredTopChrome: CGFloat = 69

    /// Lauf 24 (AB3, Sicherheit): Zeile unter dem Titel „gefunden als „Haselnüsse““ – nur wenn der Titel ein
    /// Oberbegriff ist, der sich vom gefundenen Wort unterscheidet (sonst stünde dasselbe Wort zweimal).
    static func foundLine(title: String?, term: String) -> String? {
        let word = term.trimmingCharacters(in: .whitespaces)
        guard let title, !word.isEmpty, Matching.key(title) != Matching.key(word) else { return nil }
        return T("bon.found", word)
    }
    /// Lauf 25 (AE4): Titel des Blatts links bündig mit dem Inhalt (gleiche Kante wie Foto und Text).
    static let titleAlignment: HorizontalAlignment = .leading
    /// Lauf 21 (W3): niedrigste Blatthöhe (auch beim Suchen, bevor der Inhalt gemessen ist).
    static let minSheetHeight: CGFloat = 320

    /// Lauf 21 (W3): Blatthöhe nach Inhalt – Inhalt plus Leiste, mindestens `minSheetHeight`. Ist der Inhalt höher
    /// als der Bildschirm, begrenzt iOS das Blatt auf die volle Höhe (der Inhalt scrollt).
    static func sheetHeight(contentHeight: CGFloat) -> CGFloat {
        max(minSheetHeight, contentHeight + sheetChrome)
    }

    static func fittedDetent(contentHeight: CGFloat) -> PresentationDetent {
        .height(sheetHeight(contentHeight: contentHeight))
    }

    /// Lauf 12 (L10): Reihenfolge von oben: vergrößerte Fundstelle, gelesene Zeile als Text, Hinweis, ganzes Foto.
    /// Lauf 17 (R7): ohne den vergrößerten Streifen (`zoom` wird nicht mehr gezeigt) – die Fundstelle stand dreifach
    /// da (Streifen, Text, Rahmen im Foto), und der Streifen-Rahmen war links angeschnitten. Jetzt: Hinweis beim Suchen,
    /// das Foto zuerst und groß, darunter die gelesene Zeile und die Begründung (kein leerer Unterteil mehr).
    /// Lauf 20 (U4): die Begründung direkt unter dem Foto und größer, darunter die gelesene Zeile.
    /// Lauf 22 (Y3, Sicherheit): unten „Keine Garantie – Rezepturen ändern sich.“ (dieselbe Zeile wie über den
    /// Produktlisten, `ListGuaranteeNote`) in den vorher leeren Platz unter dem Auszug.
    enum Part: String, CaseIterable { case zoom, readLine, status, photo, reason, guarantee }
    static let order: [Part] = [.status, .photo, .reason, .readLine, .guarantee]
    /// Lauf 17 (R7): Innenabstand der Seite (vorher 20), damit das Foto breiter und damit größer ist.
    static let pagePadding: CGFloat = 16

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: PhotoSpotView.partSpacing) {
                    ForEach(PhotoSpotView.order, id: \.self) { part in
                        switch part {
                        case .status: statusLine
                        case .photo: photoPart
                        case .readLine: readLinePart
                        case .reason: reasonPart
                        case .guarantee: ListGuaranteeNote()
                        case .zoom: EmptyView()
                        }
                    }
                }
                .padding(PhotoSpotView.pagePadding)
                // Lauf 21 (W3): Höhe des Inhalts messen, damit das Blatt nur so hoch ist wie nötig.
                .background(
                    GeometryReader { proxy in
                        Color.clear.preference(key: SpotContentHeightKey.self, value: proxy.size.height)
                    }
                )
            }
            .onPreferenceChange(SpotContentHeightKey.self) { height in
                let rounded = height.rounded(.up)
                if abs(rounded - contentHeight) >= 1 { contentHeight = rounded }
            }
            .linenBackground()
            .navigationTitle(PhotoSpotView.heading(title: title, term: term, status: status))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                // Lauf 24 (AB3, Sicherheit): unter dem Titel „Nüsse“ die Zeile „gefunden als „Haselnüsse““ – wie in
                // der Begründungsliste des Berichts (`bon.found`). Vorher stand nur „Nüsse“ über dem markierten Wort.
                // Lauf 25 (AE4): Titel und Zeile links bündig mit dem Inhalt (vorher mittig untereinander: „Nüsse“
                // bei x ≈ 75 über „gefunden als …“ bei x ≈ 25, Bild 3-ergebnis-stelle-im-foto y ≈ 470–495). Immer
                // links, auch ohne „gefunden als“-Zeile, damit das Blatt gleich aussieht.
                ToolbarItem(placement: .principal) {
                    VStack(alignment: PhotoSpotView.titleAlignment, spacing: 0) {
                        // Lauf 28 (AK2, Sicherheit): Stufenzeichen und Stufenfarbe wie Chip und Liste.
                        HStack(alignment: .firstTextBaseline, spacing: 5) {
                            if let symbol = PhotoSpotView.titleSymbol(stage: stage) {
                                Image(systemName: symbol)
                                    .font(.subheadline.weight(.bold))
                                    .accessibilityHidden(true)
                            }
                            Text(PhotoSpotView.heading(title: title, term: term, status: status))
                                .font(.headline)
                        }
                        .foregroundStyle(PhotoSpotView.titleColor(stage: stage, tracesMatter: tracesMatter))
                        if let found = PhotoSpotView.foundLine(title: title, term: term) {
                            Text(found)
                                .font(.caption)
                                .foregroundStyle(ReceiptFont.detailColor)
                        }
                    }
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .accessibilityElement(children: .combine)
                    .accessibilityAddTraits(.isHeader)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.close")) { dismiss() }
                }
            }
        }
        // Halbe Höhe zuerst (Nebenbei, Lauf 2). Lauf 15 (O9): gleich volle Höhe, damit das ganze Foto sichtbar ist
        // (vorher unten abgeschnitten), und nur eine Schließen-Form („Schließen“ oben) – ohne Griff-Strich.
        // Lauf 21 (W3): Höhe nach Inhalt (vorher war das Blatt zur Hälfte leer); hochziehen auf volle Höhe geht weiter.
        .presentationDetents(Set([PhotoSpotView.fittedDetent(contentHeight: contentHeight), detent, .large]),
                             selection: $detent)
        .presentationDragIndicator(.hidden)
        .onChange(of: contentHeight) { _, height in
            if detent != .large { detent = PhotoSpotView.fittedDetent(contentHeight: height) }
        }
        .task {
            // Lauf 13 (Z2): aufrecht und verkleinert abseits des Hauptthreads, Ausschnitt einmal danach.
            // Lauf 14 (AB2): Texterkennung auf dem Originalfoto (`PhotoSpot.searchImage`), gleichzeitig mit dem
            // Verkleinern. Auf 2048 px wurde Kleingedrucktes (x-Höhe 7–9 px) schlechter gefunden. Die Fundstelle ist
            // ein Anteil des Bildes und passt deshalb auch auf das verkleinerte Anzeigebild.
            let original = image, wanted = term
            async let search = PhotoSpot.find(wanted, in: original)
            let ready = await PhotoSpot.preparedInBackground(original)
            upright = ready
            let found = await search
            // Lauf 20 (U4): Ausschnitt um die Fundstelle einmal berechnen.
            if let found { cropped = PhotoSpotView.crop(ready, to: PhotoSpotView.contentRegion(found)) }
            match = found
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

    /// Lauf 20 (U4): Ausschnitt um die Fundstelle (wenn gefunden und nicht „ganzes Foto“ gewählt) – weniger leere
    /// Fläche. Der Ausschnitt ist gekennzeichnet: darunter steht ein Knopf „Ganzes Foto zeigen“ (nichts still gekürzt).
    @State private var showsWhole = false
    @State private var cropped: UIImage?

    @ViewBuilder
    private var photoPart: some View {
        if let upright {
            VStack(alignment: .leading, spacing: PhotoSpotView.photoButtonGap) {
                if let match, let cropped, !showsWhole {
                    photo(cropped, region: PhotoSpotView.contentRegion(match))
                } else {
                    photo(upright, region: PhotoSpotView.wholeRegion)
                }
                if match != nil && cropped != nil {
                    Button {
                        showsWhole.toggle()
                    } label: {
                        Label(showsWhole ? T("spot.crop") : T("spot.whole"),
                              systemImage: showsWhole ? "viewfinder" : "photo")
                    }
                    .font(theme.font(.subheadline, weight: .semibold))
                    .tint(theme.accent)
                }
            }
        } else {
            ProgressView()
                .frame(maxWidth: .infinity, minHeight: 120)
        }
    }

    @ViewBuilder
    private var readLinePart: some View {
        if let text = match?.text, !text.isEmpty {
            VStack(alignment: .leading, spacing: 4) {
                // Lauf 27 (AH7): gekürzter Text („…“ vorn oder hinten) heißt sichtbar „Ausschnitt“.
                Text(PhotoSpot.readLabel(text))
                    .font(theme.font(.caption, weight: .semibold))
                    .foregroundStyle(Palette.secondaryInk)
                // Lauf 20 (U4): das gefundene Wort im gelesenen Text fett auf rosa Fläche (wie im Bericht) – auch,
                // wenn das Foto nur die Zeile umrahmen kann.
                Text(PhotoSpotView.highlighted(text, term: term))
                    .font(theme.font(.body))
                    .foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .textSelection(.enabled)
            }
        }
    }

    /// Lauf 17 (R7): Begründung unter dem Foto (Tinte, kein Rot – Farbe steht nur für das Urteil im Bericht).
    /// Lauf 20 (U4): eine Stufe größer (Text statt Unterzeile) und direkt unter dem Foto.
    @ViewBuilder
    private var reasonPart: some View {
        if let reason, !reason.isEmpty, PhotoSpotView.showsReason(status: status) {
            // Lauf 23 (Z1, Sicherheit): ohne „i“ (steht nur für den Status „Kein Treffer“).
            Text(reason)
                .font(theme.font(PhotoSpotView.reasonStyle, weight: .semibold))
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// Lauf 20 (U4): Schriftstufe der Begründung (vorher `.subheadline`).
    static let reasonStyle: Font.TextStyle = .body

    /// Lauf 20 (U4): ganzes Bild als Anteil (0 bis 1).
    static let wholeRegion = CGRect(x: 0, y: 0, width: 1, height: 1)
    /// Lauf 20 (U4): Höhe des Ausschnitts als Vielfaches der gefundenen Zeile, mindestens dieser Anteil des Bildes.
    static let contextLines: CGFloat = 9
    static let minRegionShare: CGFloat = 0.35
    /// Lauf 20 (U4): Ist die gelesene Wortlage fast so breit wie die Zeile, gilt sie nicht als Wortlage (die
    /// Texterkennung gibt dann oft die ganze Zeile zurück); dann bleibt der Rahmen um die Zeile.
    static let wordShareLimit: CGFloat = 0.9

    /// Lauf 20 (U4): Wortlage, wenn sie wirklich nur das Wort ist (schmaler als die Zeile, nicht leer).
    static func usableWord(_ match: PhotoSpot.Match) -> CGRect? {
        guard let word = match.word, word.width > 0, word.height > 0,
              word.width < match.rect.width * wordShareLimit else { return nil }
        return word
    }

    /// Lauf 20 (U4): Was der rote Rahmen umschließt: das Wort, sonst die Zeile.
    static func highlightRect(_ match: PhotoSpot.Match) -> CGRect {
        usableWord(match) ?? match.rect
    }

    /// Lauf 20 (U4): Ausschnitt des Fotos um die Fundstelle: volle Breite, Höhe `contextLines` Zeilen (mindestens
    /// `minRegionShare` des Bildes), mittig auf der Zeile und innerhalb des Bildes.
    static func contentRegion(_ match: PhotoSpot.Match) -> CGRect {
        let height = min(1, max(match.rect.height * contextLines, minRegionShare))
        let top = min(max(0, match.rect.midY - height / 2), 1 - height)
        return CGRect(x: 0, y: top, width: 1, height: height)
    }

    /// Lauf 20 (U4): Rechteck (Anteil des ganzen Bildes) als Anteil des Ausschnitts.
    static func relative(_ rect: CGRect, in region: CGRect) -> CGRect {
        guard region.width > 0, region.height > 0 else { return rect }
        return CGRect(x: (rect.minX - region.minX) / region.width, y: (rect.minY - region.minY) / region.height,
                      width: rect.width / region.width, height: rect.height / region.height)
    }

    /// Lauf 20 (U4): Stelle des gesuchten Worts im gelesenen Text (ohne Groß-/Kleinschreibung und Akzente).
    static func highlightRange(in text: String, term: String) -> Range<String.Index>? {
        let wanted = term.trimmingCharacters(in: .whitespaces)
        guard !wanted.isEmpty else { return nil }
        return text.range(of: wanted, options: [.caseInsensitive, .diacriticInsensitive])
    }

    /// Lauf 20 (U4): gelesener Text mit hervorgehobenem Wort.
    static func highlighted(_ text: String, term: String) -> AttributedString {
        var attributed = AttributedString(text)
        let wanted = term.trimmingCharacters(in: .whitespaces)
        guard highlightRange(in: text, term: wanted) != nil,
              let range = attributed.range(of: wanted, options: [.caseInsensitive, .diacriticInsensitive]) else {
            return attributed
        }
        attributed[range].font = Font.body.weight(.bold)
        attributed[range].backgroundColor = Palette.hitFill
        return attributed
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
    /// Lauf 20 (U4): `region` ist der gezeigte Teil des Fotos (Anteil des ganzen Bildes); Zeile und Wort werden
    /// darauf umgerechnet. Abgedunkelt wird außerhalb der Zeile, der rote Rahmen umschließt das Wort (falls die
    /// Wortlage bekannt ist), sonst die Zeile.
    /// Lauf 21 (W2, Sicherheit): ohne Abdunkeln. Vorher blieb die ganze Zeile hell, der Rest wurde abgedunkelt – die
    /// helle Zeile rechts neben dem Rahmen sah aus wie ein weißer Kasten über dem Text, und Kiwi im selben Ausschnitt
    /// wirkte unmarkiert. Jetzt ist das Foto überall gleich (Graustufen), nur das gesuchte Wort hat den roten Rahmen;
    /// nichts wird abgedeckt.
    private func photo(_ shown: UIImage, region: CGRect) -> some View {
        let target = match.map { PhotoSpotView.relative(PhotoSpotView.highlightRect($0), in: region) }
        return Image(uiImage: shown)
                        .resizable()
                        .scaledToFit()
                        .saturation(PhotoSpotView.photoSaturation)
                        .overlay {
                            GeometryReader { proxy in
                                if let target {
                                    // Lauf 20: Rahmen ums Wort. Lauf 21 (W2): kein Abdunkeln mehr (`shadesPhoto`).
                                    let box = PhotoSpotView.frameRect(target, in: proxy.size)
                                    // Lauf 28 (AK5): Linie ganz außen (strokeBorder), innen 2 pt frei um das Wort.
                                    RoundedRectangle(cornerRadius: 3, style: .continuous)
                                        .strokeBorder(Palette.red, lineWidth: PhotoSpotView.frameLine)
                                        // AL6: leichte Füllung, das Wort bleibt voll lesbar.
                                        .background(Palette.red.opacity(PhotoSpotView.frameFill),
                                                    in: RoundedRectangle(cornerRadius: 3, style: .continuous))
                                        .frame(width: box.width, height: box.height)
                                        .position(x: box.midX, y: box.midY)
                                }
                            }
                        }
                        // Lauf 12 (L10): mit zwei Fingern vergrößern (zur Fundstelle hin).
                        .scaleEffect(PhotoSpotView.clampedZoom(zoom * pinch),
                                     anchor: target.map { UnitPoint(x: $0.midX, y: $0.midY) } ?? .center)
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
    /// Lauf 28 (AK5): 2 pt freier Abstand zwischen Wort und Innenkante der Linie, auf allen Seiten gleich. Vorher lag
    /// die 2-pt-Linie mittig auf der Kante 4 pt seitlich vom Wort und reichte bis 5 pt hinaus – sie überdeckte
    /// „(8 %)“ neben „Haselnüsse“ (Bild 3-ergebnis-stelle-im-foto, y ≈ 610); oben/unten lag sie mit 0,8 pt fast
    /// auf den Buchstaben.
    static let framePadding: CGFloat = 2
    /// Lauf 16 (Q6): Linie des Rahmens 2 pt mittig auf der Kante (vorher 3 pt bei 4 pt Luft: 5,5 pt über der Zeile).
    /// Lauf 28 (AK5): 1,5 pt, ganz außerhalb des freien Abstands (`strokeBorder`) – reicht 3,5 pt über das Wort.
    /// AL6: 2 pt statt 1,5.
    static let frameLine: CGFloat = 2
    static let frameFill: Double = 0.12

    /// Lauf 16 (Q6): Wie weit der Rahmen samt Linie über/unter die gelesene Zeile reicht (Punkte).
    /// Lauf 28 (AK5): Abstand plus ganze Linie (die Linie liegt außen).
    static func frameReach(lineHeight: CGFloat) -> CGFloat {
        verticalPadding(lineHeight: lineHeight) + frameLine
    }
    static let shadeOpacity: Double = 0.45
    /// Lauf 21 (W2, Sicherheit): Das Foto wird nicht mehr abgedunkelt (kein heller Kasten um die Zeile, nichts
    /// abgedeckt). `shade(around:in:)` und `shadeOpacity` bleiben nur als Rechnung.
    static let shadesPhoto = false
    /// Lauf 16 (Q6): Sättigung des ganzen Fotos (0 = Graustufen, neutral statt bordeaux).
    static let photoSaturation: Double = 0

    /// Rahmen um die Zeile in Punkten der Anzeige.
    /// Lauf 28 (AK5): Außenkante des Rahmens – Wort plus `framePadding` plus Linie (gezeichnet mit `strokeBorder`).
    static func frameRect(_ spot: CGRect, in size: CGSize) -> CGRect {
        let rect = CGRect(x: spot.minX * size.width, y: spot.minY * size.height,
                          width: spot.width * size.width, height: spot.height * size.height)
        return rect.insetBy(dx: -(framePadding + frameLine), dy: -(verticalPadding(lineHeight: rect.height) + frameLine))
    }

    /// Lauf 16 (Q6): Luft über/unter der Zeile in Punkten.
    /// Lauf 28 (AK5): wie seitlich `framePadding` (vorher 15 % der Zeilenhöhe, bei 12-pt-Zeilen nur 1,8 pt).
    static func verticalPadding(lineHeight: CGFloat) -> CGFloat {
        framePadding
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
