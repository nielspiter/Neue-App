import SwiftUI
import UIKit
import Vision

/// Schwärzen vor dem Senden: Namen und andere persönliche Angaben werden auf dem iPhone überdeckt,
/// bevor ein Foto zur Auswertung geht. Das geschwärzte Bild ist das einzige, das gesendet und gespeichert wird.
public struct RedactionConfig: Sendable {
    /// Wörter, die ein persönliches Feld ankündigen (z. B. „Name", „Klasse"). Die Zeile wird ab dem Wort
    /// bis zum rechten Rand geschwärzt, weil der Eintrag meist handgeschrieben dahinter steht.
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
    public static let nameFields = ["name", "vorname", "nachname", "klasse", "datum", "schüler", "schülerin", "class", "date", "student"]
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
    static func rects(from lines: [(String, CGRect)], config: RedactionConfig) -> [CGRect] {
        let keywords = config.keywords.map { $0.lowercased() }
        var result: [CGRect] = []
        for (text, box) in lines where box.minY <= config.searchedTopShare {
            let lowered = text.lowercased()
            guard keywords.contains(where: { announces($0, in: lowered) }) else { continue }
            let padding = box.height * 0.35
            let rect = CGRect(x: box.minX, y: box.minY - padding, width: 1 - box.minX, height: box.height + 2 * padding)
                .intersection(CGRect(x: 0, y: 0, width: 1, height: 1))
            if !rect.isNull, !rect.isEmpty { result.append(rect) }
        }
        return result
    }

    /// Ob `keyword` als ganzes Wort in der Zeile steht (beide klein geschrieben): „geb." trifft „Geb.-Datum", aber nicht „Ergeb.".
    /// Mitten im Wort zählt nur das Ende einer Feldbezeichnung, der gleich ein Eintrag folgt: „Familienname: …", „Geburtsdatum 01.02.".
    static func announces(_ keyword: String, in line: String) -> Bool {
        guard !keyword.isEmpty, line.contains(keyword) else { return false }
        let word = NSRegularExpression.escapedPattern(for: keyword)
        let startsWithLetter = keyword.first?.isLetter == true
        let endsWithLetter = keyword.last?.isLetter == true
        let whole = (startsWithLetter ? "(?<!\\p{L})" : "") + word + (endsWithLetter ? "(?!\\p{L})" : "")
        if line.range(of: whole, options: .regularExpression) != nil { return true }
        guard endsWithLetter else { return false }
        return line.range(of: word + "(?:\\s*[:_]|\\s*\\d|\\s+\\p{L}\\d)", options: .regularExpression) != nil
    }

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

