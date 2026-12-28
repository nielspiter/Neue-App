import SwiftUI
import UIKit
import Vision

/// Schwärzen vor dem Senden: Namen und andere persönliche Angaben werden auf dem iPhone überdeckt,
/// bevor ein Foto zur Auswertung geht. Das geschwärzte Bild ist das einzige, das gesendet und gespeichert wird.
public struct RedactionConfig: Sendable {
    /// Wörter, die ein persönliches Feld ankündigen (z. B. „Name", „Klasse"). Die Zeile wird
    /// bis zum rechten Rand geschwärzt, weil der Eintrag meist handgeschrieben dahinter steht. Nur eine deutlich getrennte
    /// zweite Spalte, die sicher nichts Persönliches ist (Aufgabe, Betrag, Briefdatum), bleibt frei.
    public var keywords: [String]
    /// Nur im oberen Teil der Seite suchen (0.35 = oberes Drittel). 1 = ganze Seite.
    public var searchedTopShare: Double
    /// Erklärender Satz über dem Bild, `nil` = Standardtext des Kerns.
    public var hint: String?

    /// Rückfrage, bevor ein Balken über erkannten Angaben verschwindet. `nil` = sofort entfernen wie bisher.
    public var confirmRemoval: Confirmation?

    public struct Confirmation: Sendable {
        public var question: String
        public var button: String
        public init(question: String, button: String) {
            self.question = question
            self.button = button
        }
    }

    public init(keywords: [String] = RedactionConfig.nameFields, searchedTopShare: Double = 0.35, hint: String? = nil, confirmRemoval: Confirmation? = nil) {
        self.keywords = keywords
        self.searchedTopShare = searchedTopShare
        self.hint = hint
        self.confirmRemoval = confirmRemoval
    }

    /// Kopfzeile eines Arbeitsblatts oder einer Klassenarbeit.
    public static let nameFields = ["name", "vorname", "nachname", "zuname", "klasse", "datum", "schüler", "schülerin", "class", "date", "student"]
    /// Briefkopf: Adresse, Kundennummer, Konto.
    public static let letterFields = ["kundennummer", "kunden-nr", "aktenzeichen", "iban", "steuernummer", "geburtsdatum", "versichertennummer", "customer number", "account"]
}

public enum Redaction {
    /// Sucht Felder mit persönlichen Angaben. Läuft nur auf dem iPhone (Vision).
    /// - Returns: Rechtecke in Anteilen des Bildes (0 bis 1), Ursprung oben links.
    public static func suggestions(for image: UIImage, config: RedactionConfig) async -> [CGRect] {
        await Task.detached(priority: .userInitiated) { () -> [CGRect] in
            guard let cgImage = PhotoStudio.upright(image, maxSide: 2048).cgImage else { return [] }
            let request = VNRecognizeTextRequest()
            request.recognitionLevel = .accurate
            request.usesLanguageCorrection = false
            request.recognitionLanguages = ["de-DE", "en-US"]
            do {
                try VNImageRequestHandler(cgImage: cgImage, options: [:]).perform([request])
            } catch {
                return []
            }
            let lines = (request.results ?? []).compactMap { observation -> (String, CGRect)? in
                guard let text = observation.topCandidates(1).first?.string else { return nil }
                // Vision zählt von unten links; hier oben links.
                let box = observation.boundingBox
                return (text, CGRect(x: box.minX, y: 1 - box.maxY, width: box.width, height: box.height))
            }
            return rects(from: lines, config: config)
        }.value
    }

    /// Aus erkannten Zeilen (Text und Lage, oben links gezählt) die zu schwärzenden Rechtecke bilden.
    /// `year` ist das laufende Jahr; daran unterscheidet sich ein Briefdatum von einem Geburtsdatum.
    static func rects(from lines: [(String, CGRect)], config: RedactionConfig,
                      year: Int = Calendar(identifier: .gregorian).component(.year, from: Date())) -> [CGRect] {
        let keywords = config.keywords.map { $0.lowercased() }
        // Kleinschreibung einmal je Zeile: Manche Apps suchen mit Tausenden Stichwörtern.
        let found = lines.map { (text: $0.0, box: $0.1, lowered: $0.0.lowercased()) }
            .filter { line in line.box.minY <= config.searchedTopShare && keywords.contains { announces($0, in: line.text, lowered: line.lowered) } }
        let labels = found.map(\.box)
        var result: [CGRect] = []
        var empty: [(box: CGRect, right: CGFloat, below: [CGRect], isAddress: Bool)] = []
        let fields = found.map { line in
            let isEmpty = keywords.contains { isLabelOnly(line.text, lowered: line.lowered, keyword: $0) }
            let isAddress = SecondColumn.isAddressField(line.text)
            return (line: line, isEmpty: isEmpty, isAddress: isAddress,
                    below: isEmpty ? entriesBelow(line.box, in: lines, besides: labels, isAddress: isAddress) : [])
        }
        let besideEmpty = fields.filter(\.isEmpty).flatMap { entriesBeside($0.line.box, in: lines, besides: labels) }
        let names = SecondColumn.nameWords(found.map(\.text) + fields.flatMap { $0.below.map(\.text) } + lines.filter { besideEmpty.contains($0.1) }.map(\.0))
        for (line, isEmpty, isAddress, below) in fields {
            let field: SecondColumn.Field = isAddress && (!isEmpty || below.contains { SecondColumn.isStreet($0.text) }) ? .address
                : !isEmpty && SecondColumn.isNumberField(line.text) ? .number : .other
            // Neben einem leeren Feld ohne Schreiblinie könnte das Nächste der Eintrag selbst sein: nur mit großem Abstand Schluss.
            let gap: CGFloat = isEmpty && !line.text.contains("__") && field != .address ? 0.15 : SecondColumn.gap
            let right = rightEnd(of: line.box, in: lines, labels: labels, gap: gap, field: field, year: year, names: names)
            if let rect = bar(over: line.box, to: right) { result.append(rect) }
            if isEmpty { empty.append((line.box, right, below.map(\.box), isAddress)) }
        }
        // Steht nur das Feldwort da, ist der Eintrag eine eigene Zeile: daneben, sonst darunter. Eine Anschrift kann beides haben.
        // Erst alles daneben, dann alles darunter: Ein schmaler Balken darunter soll keinen breiten daneben ersparen.
        var below: [CGRect] = []
        for label in empty {
            let beside = entriesBeside(label.box, in: lines, besides: labels).filter { $0.minX < label.right }
            for entry in beside where !result.contains(where: { covers($0, entry) }) {
                // Der Eintrag kann etwas höher oder tiefer stehen als das Feldwort: Der Balken endet nie vor dem des Feldworts.
                let right = max(label.right, rightEnd(of: entry, in: lines, labels: labels, gap: SecondColumn.gap, field: .other, year: year, names: names))
                if let rect = bar(over: entry, to: right) { result.append(rect) }
            }
            if beside.isEmpty || label.isAddress { below += label.below }
        }
        for entry in below where !result.contains(where: { covers($0, entry) }) {
            if let rect = bar(over: entry, to: entry.maxX + entry.height * padding) { result.append(rect) }
        }
        return result
    }

    /// Mit Spielraum: `CGRect.contains` scheitert bei Brüchen schon am Rundungsfehler.
    static func covers(_ bar: CGRect, _ box: CGRect) -> Bool {
        let slack: CGFloat = 0.001
        return bar.minX <= box.minX + slack && bar.maxX >= box.maxX - slack && bar.minY <= box.minY + slack && bar.maxY >= box.maxY - slack
    }

    private static let padding: CGFloat = 0.35

    private static func bar(over box: CGRect, to right: CGFloat) -> CGRect? {
        let margin = box.height * padding
        let rect = CGRect(x: box.minX, y: box.minY - margin, width: right - box.minX, height: box.height + 2 * margin)
            .intersection(CGRect(x: 0, y: 0, width: 1, height: 1))
        return rect.isNull || rect.isEmpty ? nil : rect
    }

    /// Wo der Balken über einem Feld endet: am rechten Rand oder kurz vor der zweiten Spalte. Die Lücke davor bleibt schwarz,
    /// dort kann Handschrift stehen, die nicht erkannt wurde. Schluss ist nur, wenn von dort an alles in dieser Höhe
    /// sicher nicht zum Feld gehört oder einen eigenen Balken hat.
    private static func rightEnd(of box: CGRect, in lines: [(String, CGRect)], labels: [CGRect], gap: CGFloat, field: SecondColumn.Field, year: Int, names: Set<String>) -> CGFloat {
        // Bei schiefem Foto wandert die Zeile nach oben oder unten: Zur Höhe des Felds gehört auch, was an seinen Nachbarn anschließt.
        var row: [(String, CGRect)] = []
        for line in lines.filter({ $0.1 != box && $0.1.maxX > box.maxX }).sorted(by: { $0.1.minX < $1.1.minX })
        where sharesRow(line.1, with: box) || row.contains(where: { sharesRow(line.1, with: $0.1) }) {
            row.append(line)
        }
        let isFree = row.map { !labels.contains($0.1) && SecondColumn.isUnrelated($0.0, to: field, year: year, names: names) }
        var reached = box.maxX
        for index in row.indices {
            if isFree[index], row[index].1.minX - reached >= gap,
               row.indices[index...].allSatisfy({ isFree[$0] || labels.contains(row[$0].1) }) {
                return row[index].1.minX - 0.005
            }
            reached = max(reached, row[index].1.maxX)
        }
        return 1
    }

    private static func sharesRow(_ box: CGRect, with other: CGRect) -> Bool {
        let margin = other.height * padding
        return min(box.maxY, other.maxY + margin) - max(box.minY, other.minY - margin) > box.height * 0.2
    }

    /// Links vom nächsten Feldwort in derselben Höhe („Name   Klasse   Datum“ als Kopf einer Tabelle).
    private static func nextLabel(after label: CGRect, in labels: [CGRect]) -> CGFloat {
        labels.filter { abs($0.midY - label.midY) < label.height * 0.75 && $0.minX > label.maxX - 0.02 }.map(\.minX).min() ?? 1
    }

    /// Zeilen neben einem alleinstehenden Feldwort. `labels` sind die Zeilen, die selbst ein Feldwort tragen.
    private static func entriesBeside(_ label: CGRect, in lines: [(String, CGRect)], besides labels: [CGRect]) -> [CGRect] {
        let end = nextLabel(after: label, in: labels)
        return lines.map(\.1).filter { box in
            !labels.contains(box) && abs(box.midY - label.midY) < max(box.height, label.height) * 0.75 && box.minX >= label.maxX - 0.02 && box.minX < end
        }
    }

    /// Zeilen unter einem alleinstehenden Feldwort, die sein Eintrag sein können; bei einer Anschrift der ganze Block.
    private static func entriesBelow(_ label: CGRect, in lines: [(String, CGRect)], besides labels: [CGRect], isAddress: Bool) -> [(text: String, box: CGRect)] {
        let end = nextLabel(after: label, in: labels)
        let others = lines.filter { !labels.contains($0.1) && looksLikeEntry($0.0, isAddress: isAddress) }
        var result: [(text: String, box: CGRect)] = []
        var last = label
        for _ in 0..<(isAddress ? 4 : 1) {
            let below = others.filter { _, box in
                box.midY > last.maxY && box.minY - last.maxY < label.height * 1.5 && abs(box.minX - label.minX) < 0.15
            }
            guard let first = below.min(by: { $0.1.minY < $1.1.minY })?.1 else { break }
            // Vor- und Nachname können als zwei Zeilen erkannt sein: alles in derselben Höhe bis zum nächsten Feldwort gehört dazu.
            result += others.filter { _, box in
                abs(box.midY - first.midY) < first.height * 0.75 && box.minX > label.minX - 0.15 && box.minX < end
            }.map { (text: $0.0, box: $0.1) }
            last = first
        }
        return result
    }

    /// Kurz genug für Name, Klasse oder Datum; keine Frage, kein Satz, keine nummerierte Aufgabe, keine Rechnung, kein Betrag, keine Überschrift.
    /// Straße und Hausnummer zählen immer, unter „Anschrift“ auch mit mehr Wörtern und in jeder Schreibweise.
    private static func looksLikeEntry(_ text: String, isAddress: Bool) -> Bool {
        if matches("\\d\\s*=|=\\s*\\d|\\d\\s*[+−×÷·]\\s*\\d|[€$£]|\\d\\s*(?i:euro|eur|cent)(?!\\p{L})", text) { return false }
        if SecondColumn.isStreet(text) { return true }
        if isAddress, SecondColumn.isAddressLine(text) { return true }
        return text.split(whereSeparator: \.isWhitespace).count <= 4
            // Nur Wörter, die kaum in Namen vorkommen. „Das“, „La“ und „De“ fehlen mit Absicht (Das Gupta, La Rosa, De Vries).
            && !matches("^\\W*(?:(?i:der|die|ein|eine|the|les|los|gli|het)\\s+\\p{L}|\\p{L}*(?i:rechnen|rechnung|rechnungen|schreibung|aufgaben?|übung|übungen)\\W*$)", text)
            && !matches("[?.!:]\\s*$|^\\s*\\d+[.)]\\s*(?:\\p{L}|$)|^\\s*\\p{L}+\\.?\\s+\\d+\\s*[.:)]?\\s*$", text)
    }

    static func matches(_ pattern: String, _ text: String) -> Bool {
        text.range(of: pattern, options: .regularExpression) != nil
    }

    /// Mehrzahl-Endungen der Feldwörter: Namen, Schülerinnen, students, classes, Élèves.
    private static let plural = "(?i:nen|en|es|n|s|e)"
    private static let name = "\\p{Lu}[\\p{L}'’-]+"

    /// Ob `keyword` in dieser Zeile ein Feld ankündigt. Im Zweifel ja: Ein Balken lässt sich antippen, ein übersehener Name geht hinaus.
    /// `lowered` ist `line` in Kleinbuchstaben.
    /// Teile eines anderen Worts zählen nicht: „geb." trifft „Geb.-Datum", aber nicht „Ergeb.", „date" nicht „Update", „mrn" nicht „mRNA".
    static func announces(_ keyword: String, in line: String, lowered: String) -> Bool {
        guard let first = keyword.first, let last = keyword.last else { return false }
        if last == ":", first.isLetter {
            // Auch ohne Doppelpunkt, wenn am Zeilenanfang gleich Vor- und Nachname folgen: „Patient Müller, Hans“.
            let bare = String(keyword.dropLast())
            if bare.last?.isWhitespace == false, lowered.contains(bare),
               matches("^\\W*" + word(bare) + "\\s+" + name + ",?\\s+" + name + "\\s*(?:$|[,;(*\\d])", line) { return true }
        }
        guard lowered.contains(keyword) else { return false }
        let field = word(keyword)
        if matches((first.isLetter ? "(?<!\\p{L})" : "") + field + (last.isLetter ? "(?!\\p{L})" : ""), line) { return true }
        guard first.isLetter, last.isLetter else { return false }
        return [
            // Ende eines Worts: „Schülername Lena“, „Achternaam“, „Ihre Krankenversichertennummer lautet A123“.
            "^\\W*\\p{L}{3,}" + field + "(?!\\p{L})",
            "(?<!\\p{L})\\p{L}{3,}" + field + "(?!\\p{L})(?:\\s*[:_]|\\s+\\p{Lu}|\\s*$|\\D{0,20}\\d)",
            // Mehrzahl: „Namen: Lena, Max“, „Apellidos“, „Vor- und Nachnamen: …“, aber nicht „Namen der Flüsse“.
            "^\\W*(?:\\p{L}{3,})?" + field + plural + "(?:\\s*[:_\\d]|\\s+\\p{Lu}|\\s*$)",
            "(?<!\\p{L})(?:\\p{L}{3,})?" + field + plural + "\\s*[:_\\d]",
            // Anfang eines Worts, wenn ein Name folgt: „Klassenarbeit Lena Beispiel“, „Klassenlehrer: Frau Muster“.
            "^\\W*" + field + "\\p{L}+[\\s,:–-]+" + name + ",?\\s+(?:" + name + "|\\d)",
            // „Klassenarbeit Nr. 1 Mia Muster 7b“, „Klassenarbeit von Mia Muster“.
            "^\\W*" + field + "\\p{L}+[-.\\s](?:.{0,12}?\\s)?" + name + "\\s+" + name + "\\s*(?:$|[,;(\\d])",
            // Mehrzahl mit Zusatz vor dem Doppelpunkt: „Namen der Gruppe: Mia, Ben“; klein geschriebene Aufzählung: „Namen lena, max“.
            "^\\W*(?:\\p{L}{3,})?" + field + plural + "\\s[^:]{1,30}:",
            "^\\W*(?:\\p{L}{3,})?" + field + plural + "\\s+(?!(?i:und|and|et|y|e|en|i)\\s)\\p{L}+(?:\\s*,|\\s+(?i:und|and|et|y|e|en|i)\\s)",
            // „Schülernummer 4711“, „Schülernr. 12“.
            field + "(?i:nummer|nr\\.?|number)\\s*:?\\s*\\d"
        ].contains { matches($0, line) }
    }

    /// Nur das Feldwort, ohne Eintrag: „Achternaam“, „Name:“, „Nombre y apellidos“.
    static func isLabelOnly(_ text: String, lowered: String, keyword: String) -> Bool {
        let bare = keyword.trimmingCharacters(in: CharacterSet(charactersIn: ": "))
        guard !bare.isEmpty, lowered.contains(bare) else { return false }
        return matches("^\\W*(?:\\p{L}+[-,/]*\\s*(?:(?:und|u\\.|and|et|y|e|en|i)\\s+)?)?" + word(bare) + "(?:" + plural + ")?[\\s:_.]*$", text)
    }

    private static func word(_ keyword: String) -> String { "(?i:" + NSRegularExpression.escapedPattern(for: keyword) + ")" }

    /// Ob vor dem Entfernen eines Balkens gefragt wird: nur über erkannten Angaben und nur, wenn die App eine Rückfrage vorgibt.
    static func asksBeforeRemoving(_ bar: CGRect, recognised: [CGRect], config: RedactionConfig) -> Bool {
        config.confirmRemoval != nil && recognised.contains(bar)
    }

    /// Rechtecke (Anteile, Ursprung oben links) deckend schwarz ins Bild zeichnen.
    public static func apply(_ rects: [CGRect], to image: UIImage) -> UIImage {
        guard !rects.isEmpty else { return image }
        let base = PhotoStudio.upright(image, maxSide: max(image.size.width, image.size.height))
        let size = base.size
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true
        return UIGraphicsImageRenderer(size: size, format: format).image { context in
            base.draw(in: CGRect(origin: .zero, size: size))
            UIColor.black.setFill()
            for rect in rects {
                context.fill(CGRect(x: rect.minX * size.width, y: rect.minY * size.height, width: rect.width * size.width, height: rect.height * size.height))
            }
        }
    }
}

/// Vorschau vor dem Senden: zeigt, was der Kern schwärzen würde. Der Nutzer zieht mit dem Finger weitere
/// Balken und tippt einen Balken an, um ihn zu entfernen. „Weiter" gibt die geschwärzten Fotos zurück.
struct RedactionView: View {
    @Environment(\.theme) private var theme
    let images: [UIImage]
    let config: RedactionConfig
    /// Ob die Fotos in feiner Auflösung gesendet werden (kleine Schrift). Bestimmt die Größe in der Vorschau.
    var sendsFineDetail = false
    let onDone: ([UIImage]) -> Void
    let onRetake: () -> Void
    let onClose: () -> Void

    @State private var rects: [[CGRect]]
    @State private var page = 0
    @State private var draft: CGRect?
    @State private var recognised: [Int: [CGRect]] = [:]
    @State private var pendingRemoval: PendingRemoval?
    @State private var isSearching = true
    @State private var showsOutgoing = false

    init(images: [UIImage], config: RedactionConfig, sendsFineDetail: Bool = false, onDone: @escaping ([UIImage]) -> Void, onRetake: @escaping () -> Void, onClose: @escaping () -> Void) {
        self.images = images
        self.config = config
        self.sendsFineDetail = sendsFineDetail
        self.onDone = onDone
        self.onRetake = onRetake
        self.onClose = onClose
        _rects = State(initialValue: Array(repeating: [], count: images.count))
    }

    var body: some View {
        VStack(spacing: 14) {
            HStack {
                Button(action: onClose) {
                    Image(systemName: "xmark")
                        .font(.body.weight(.bold))
                        .foregroundStyle(.secondary)
                        .frame(width: 40, height: 40)
                        .background(.thinMaterial, in: Circle())
                }
                .accessibilityLabel(L("common.close"))
                Spacer()
                if images.count > 1 {
                    Text("\(page + 1) / \(images.count)")
                        .font(theme.font(.subheadline, weight: .medium))
                        .foregroundStyle(.secondary)
                        .monospacedDigit()
                }
            }
            VStack(spacing: 6) {
                Text(L("redact.title"))
                    .font(theme.heading(.title3))
                    .multilineTextAlignment(.center)
                Text(config.hint ?? L("redact.hint"))
                    .font(theme.font(.subheadline))
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            canvas(for: page)
                .frame(maxHeight: .infinity)
                .overlay { if isSearching { ProgressView().controlSize(.large) } }
            HStack(spacing: 10) {
                if !rects[page].isEmpty {
                    Button(L("redact.undo")) {
                        remove(rects[page].count - 1, from: page)
                    }
                    .buttonStyle(.secondary)
                }
                Button(page + 1 < images.count ? L("redact.next") : L("redact.send")) {
                    Haptics.tap()
                    if page + 1 < images.count {
                        withAnimation { page += 1 }
                    } else {
                        onDone(zip(images, rects).map { Redaction.apply($1, to: $0) })
                    }
                }
                .buttonStyle(.primary)
                .disabled(isSearching)
            }
            HStack(spacing: 22) {
                Button(L("failure.retake"), action: onRetake)
                // Zeigt das Bild genau so, wie es das iPhone verlässt: geschwärzt, verkleinert, ohne Ortsangaben.
                Button(L("redact.outgoing.show")) { showsOutgoing = true }
                    .disabled(isSearching)
            }
            .font(theme.font(.subheadline, weight: .medium))
            .foregroundStyle(.secondary)
            Label(L("redact.private"), systemImage: "lock.fill")
                .font(theme.font(.caption))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 10)
        .screenBackground()
        .sheet(isPresented: $showsOutgoing) {
            OutgoingPreview(
                images: zip(images, rects).map { Redaction.apply($1, to: $0) }, fine: sendsFineDetail
            )
            .environment(\.theme, theme)
        }
        .confirmationDialog(
            config.confirmRemoval?.question ?? "",
            isPresented: Binding(get: { pendingRemoval != nil }, set: { if !$0 { pendingRemoval = nil } }),
            titleVisibility: .visible, presenting: pendingRemoval
        ) { pending in
            // Mit dem übergebenen Wert arbeiten: Beim Schließen kann `pendingRemoval` schon vor dieser Aktion leer sein.
            Button(config.confirmRemoval?.button ?? "", role: .destructive) {
                if let bar = rects[pending.page].firstIndex(of: pending.rect) { rects[pending.page].remove(at: bar) }
            }
        }
        .task {
            for index in images.indices {
                let found = await Redaction.suggestions(for: images[index], config: config)
                if !found.isEmpty { rects[index] = found }
                recognised[index] = found
            }
            isSearching = false
            #if DEBUG
            // Automatische Bildschirmfotos: `-shotOutgoing YES` öffnet die Vorschau „So geht es hinaus" direkt.
            if UserDefaults.standard.bool(forKey: "shotOutgoing") { showsOutgoing = true }
            #endif
        }
    }

    /// Über erkannten Angaben wird erst gefragt, wenn die App das eingeschaltet hat; selbst gezogene Balken gehen sofort weg.
    private func remove(_ bar: Int, from index: Int) {
        guard rects[index].indices.contains(bar) else { return }
        if Redaction.asksBeforeRemoving(rects[index][bar], recognised: recognised[index] ?? [], config: config) {
            pendingRemoval = PendingRemoval(page: index, rect: rects[index][bar])
        } else {
            Haptics.tick()
            rects[index].remove(at: bar)
        }
    }

    private struct PendingRemoval {
        let page: Int
        let rect: CGRect
    }

    /// Foto mit Balken. Ziehen legt einen neuen Balken an, Antippen entfernt einen vorhandenen.
    private func canvas(for index: Int) -> some View {
        let image = images[index]
        return GeometryReader { proxy in
            let fitted = Self.fit(image.size, in: proxy.size)
            ZStack(alignment: .topLeading) {
                Image(uiImage: image)
                    .resizable()
                    .frame(width: fitted.width, height: fitted.height)
                ForEach(Array(rects[index].enumerated()), id: \.offset) { item in
                    Rectangle()
                        .fill(.black)
                        .frame(width: item.element.width * fitted.width, height: item.element.height * fitted.height)
                        .offset(x: item.element.minX * fitted.width, y: item.element.minY * fitted.height)
                        .onTapGesture { remove(item.offset, from: index) }
                        .accessibilityLabel(L("redact.bar"))
                        .accessibilityHint(L("redact.bar.hint"))
                }
                if let draft {
                    Rectangle()
                        .fill(.black.opacity(0.7))
                        .frame(width: draft.width * fitted.width, height: draft.height * fitted.height)
                        .offset(x: draft.minX * fitted.width, y: draft.minY * fitted.height)
                }
            }
            .frame(width: fitted.width, height: fitted.height)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 8)
                    .onChanged { value in
                        draft = Self.normalized(from: value.startLocation, to: value.location, in: fitted)
                    }
                    .onEnded { value in
                        let rect = Self.normalized(from: value.startLocation, to: value.location, in: fitted)
                        draft = nil
                        if rect.width > 0.02, rect.height > 0.005 {
                            Haptics.tick()
                            rects[index].append(rect)
                        }
                    }
            )
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    static func fit(_ size: CGSize, in box: CGSize) -> CGSize {
        guard size.width > 0, size.height > 0, box.width > 0, box.height > 0 else { return .zero }
        let scale = min(box.width / size.width, box.height / size.height)
        return CGSize(width: size.width * scale, height: size.height * scale)
    }

    static func normalized(from start: CGPoint, to end: CGPoint, in size: CGSize) -> CGRect {
        guard size.width > 0, size.height > 0 else { return .zero }
        let rect = CGRect(x: min(start.x, end.x), y: min(start.y, end.y), width: abs(end.x - start.x), height: abs(end.y - start.y))
            .intersection(CGRect(origin: .zero, size: size))
        guard !rect.isNull else { return .zero }
        return CGRect(x: rect.minX / size.width, y: rect.minY / size.height, width: rect.width / size.width, height: rect.height / size.height)
    }
}

/// „So geht es hinaus": die Fotos genau so, wie sie das iPhone verlassen (geschwärzt, verkleinert, neu gezeichnet und
/// damit ohne Ortsangaben und Kameradaten), mit Größe in Pixeln und Dateigröße.
struct OutgoingPreview: View {
    @Environment(\.theme) private var theme
    @Environment(\.dismiss) private var dismiss
    let images: [UIImage]
    let fine: Bool

    /// Dieselbe Aufbereitung wie beim Senden (`ImagePrep.uploadJPEG`).
    private var outgoing: [Outgoing] {
        images.compactMap { image in
            guard let data = ImagePrep.uploadJPEG(image, fine: fine), let shown = UIImage(data: data) else { return nil }
            return Outgoing(image: shown, bytes: data.count)
        }
    }

    struct Outgoing {
        let image: UIImage
        let bytes: Int

        /// Größe in Pixeln, z. B. „1536 × 2048".
        var pixels: String {
            let width = Int((image.size.width * image.scale).rounded())
            let height = Int((image.size.height * image.scale).rounded())
            return "\(width) × \(height)"
        }

        var size: String { ByteCountFormatter.string(fromByteCount: Int64(bytes), countStyle: .file) }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    Text(L("redact.outgoing.hint"))
                        .font(theme.font(.subheadline))
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                    ForEach(Array(outgoing.enumerated()), id: \.offset) { item in
                        VStack(spacing: 8) {
                            Image(uiImage: item.element.image)
                                .resizable()
                                .scaledToFit()
                                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                .accessibilityLabel(L("redact.outgoing.photo", item.offset + 1))
                            Text(L("redact.outgoing.facts", item.element.pixels, item.element.size))
                                .font(theme.font(.footnote))
                                .foregroundStyle(.secondary)
                                .multilineTextAlignment(.center)
                        }
                    }
                }
                .padding(20)
            }
            .navigationTitle(L("redact.outgoing.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(L("common.close")) { dismiss() }
                }
            }
        }
    }
}

