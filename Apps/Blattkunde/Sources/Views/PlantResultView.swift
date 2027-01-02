import SwiftUI
import SwiftData
import PhotoCore

/// Ergebnis „Bestimmen“: Foto randlos mit Name und Sicherheit, direkt darunter das Giftfeld, dann was zu tun ist: wie oft gießen.
/// Merkmale, Pflege, Doppelgänger, Quelle und Haftungssatz folgen beim Rollen. Unten ein Hauptknopf: in den Garten oder, solange die
/// Bestimmung unsicher ist, erst das fehlende Foto.
struct PlantResultView: View {
    let image: UIImage
    /// Schon geprüft (`PlantID.shown`): Kein Satz der KI verspricht hier Essbarkeit oder gibt bei Unsicherheit Entwarnung.
    private let analysis: PlantID
    /// Die Antwort der KI, wie sie gespeichert wird.
    private let raw: PlantID
    let isDemo: Bool
    /// Hinweis ganz oben, z. B. wenn ein ergänztes Foto kein neues Ergebnis gebracht hat.
    var note: String?
    /// „Foto ergänzen“: bekommt das neue Foto; `nil`, wenn das hier nicht (mehr) geht.
    let onAddPhoto: ((UIImage) -> Void)?
    let onRetake: () -> Void
    /// Das Ergebnis ist auf dem Bildschirm.
    var onShown: () -> Void = {}
    /// Wo der Beleg jetzt liegt, „garden“ oder „herbar“ (nil = nur schließen).
    let onDone: (String?) -> Void

    init(image: UIImage, analysis: PlantID, isDemo: Bool, note: String? = nil, onAddPhoto: ((UIImage) -> Void)?,
         onRetake: @escaping () -> Void, onShown: @escaping () -> Void = {}, onDone: @escaping (String?) -> Void) {
        self.image = image
        self.raw = analysis
        self.analysis = analysis.shown
        self.isDemo = isDemo
        self.note = note
        self.onAddPhoto = onAddPhoto
        self.onRetake = onRetake
        self.onShown = onShown
        self.onDone = onDone
    }

    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Environment(CoreServices.self) private var core
    @Query private var specimens: [Specimen]
    @Query private var cases: [DoctorCase]
    @State private var showsCamera = false
    @State private var addedPhoto: UIImage?
    /// Vergebene Belegnummer nach dem Speichern: Ein zweites Tippen legt keinen zweiten Beleg an.
    @State private var savedNumber: Int?
    @State private var isScrolled = false
    @State private var asksWatered = false
    @State private var saveFailed = false
    /// Das Sichern hat schon einmal nicht geklappt: Dann schließt das Kreuz ohne neuen Versuch.
    @State private var hasFailed = false
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var nextNumber: Int { savedNumber ?? Ledger.nextNumber(existing: specimens.map(\.number)) }

    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue

    private var isLarge: Bool { typeSize.isAccessibilitySize }
    private static let careID = "care"
    private static let boldCareID = "care-bold"
    private static let lookalikesID = "lookalikes"
    private var isBold: Bool { LookVariant.shown(lookRaw) == .bold }
    /// Neue Gestaltung: gemessene Höhe von Gift-Angabe und Rat; den Rest des ersten Bildes füllt das Foto.
    @State private var blockHeight: CGFloat = 240
    /// Oberkante der festen Knöpfe und ob gerade Inhalt darunter durchläuft.
    @State private var barTop: CGFloat = 0
    @State private var fadesBar = false

    var body: some View {
        Group {
            if isBold { boldPage } else { classicPage }
        }
        .onAppear(perform: onShown)
        .modifier(LastWateredQuestion(isPresented: $asksWatered) { save(inGarden: true, wateredDaysAgo: $0) })
        .alert(T("save.failed.title"), isPresented: $saveFailed) {
            Button(coreText("common.ok")) {}
        } message: { Text(T("save.failed.body")) }
        .fullScreenCover(isPresented: $showsCamera, onDismiss: {
            // Erst nach dem Schließen der Kamera weiter: Die neue Auswertung ersetzt diese Seite.
            guard let photo = addedPhoto else { return }
            addedPhoto = nil
            onAddPhoto?(photo)
        }) {
            PhotoCapture { image in
                addedPhoto = image
                showsCamera = false
            }
            .ignoresSafeArea()
        }
    }

    private var classicPage: some View {
        ScrollViewReader { reader in
            PhotoPage(headerHeight: isLarge ? 316 : 356, isScrolled: $isScrolled, firstBlock: isLarge ? 0 : 340) { top in
                photo(top: top)
            } content: {
                VStack(alignment: .leading, spacing: 0) {
                    FirstBlock {
                        ToxicBand(raw)
                        VStack(alignment: .leading, spacing: 20) {
                            if let note { quiet(note) }
                            if analysis.asksForMorePhotos { morePhoto }
                            careLink(reader)
                            if Keep.canSave(isDemo: isDemo) && savedNumber == nil { quiet(T("result.kept")) }
                            if isLarge { actions }
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 20)
                    }
                    details
                        .id(Self.careID)
                        .padding(.horizontal, 20)
                        .padding(.bottom, 24)
                }
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if !isLarge {
                actions
                    .padding(.horizontal, 20)
                    .padding(.top, 10)
                    .padding(.bottom, 4)
                    .bottomBarBackground()
            } else if !isScrolled {
                moreBelow
            }
        }
    }

    // MARK: Neue Gestaltung

    /// Ein Bild, eine Warnung, eine Handlung: Das Foto füllt alles, was Gift-Angabe und Knöpfe übrig lassen, und trägt den Namen.
    /// Pflege, Doppelgänger, Quelle und Haftungssatz folgen beim Rollen („Pflege ansehen“).
    private var boldPage: some View {
        ScrollViewReader { reader in
            PhotoPage(headerHeight: isLarge ? 340 : 200, isScrolled: $isScrolled, firstBlock: isLarge ? 0 : blockHeight) { top in
                hero(top: top)
            } content: {
                VStack(alignment: .leading, spacing: 0) {
                    FirstBlock { boldFirst(reader) }
                    Color.clear.frame(height: 1).id(Self.boldCareID).accessibilityHidden(true)
                    boldDetails
                        .padding(.horizontal, 20)
                        .padding(.bottom, 24)
                }
            }
            .safeAreaInset(edge: .bottom, spacing: 0) { boldBar(reader) }
        }
    }

    private func hero(top: CGFloat) -> some View {
        GeometryReader { proxy in
            WaterPhoto(image: image, level: nil, shade: 0)
                .overlay(alignment: .bottom) { heroCaption(size: proxy.size, top: top) }
        }
        .overlay(alignment: .topTrailing) {
            CloseCircle(onPhoto: true, strong: true) { close() }
                .padding(.trailing, 16)
                .padding(.top, top + 8)
        }
    }

    /// Bleibt immer unter Uhr und Schließen-Knopf; ein langer Name wird dafür kleiner.
    private func heroCaption(size: CGSize, top: CGFloat) -> some View {
        let room: CGFloat = max(130, size.height - top - 56)
        let wanted: CGFloat = size.height < 400 && !isLarge ? 38 : 46
        return VStack(alignment: .leading, spacing: 4) {
            if isDemo { ExamplePill().dynamicTypeSize(...DynamicTypeSize.accessibility1).padding(.bottom, 5) }
            HeroName(text: UnsurePlant.headline(analysis), wanted: wanted, width: size.width - 40)
            heroLine
        }
        .foregroundStyle(.white)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 20)
        .padding(.bottom, 16)
        .background {
            LinearGradient(stops: Self.heroShade, startPoint: .top, endPoint: .bottom)
                .padding(.top, -90)
                .allowsHitTesting(false)
        }
        .frame(maxHeight: room, alignment: .bottom)
    }

    /// Dunkelt unabhängig vom Foto so weit ab, dass Weiß auch auf hellen Blättern lesbar bleibt.
    private static let heroShade: [Gradient.Stop] = [
        .init(color: Herb.shade.opacity(0), location: 0),
        .init(color: Herb.shade.opacity(0.58), location: 0.4),
        .init(color: Herb.shade.opacity(0.85), location: 1)
    ]

    /// Gibt es weitere Kandidaten, stehen sie in einer eigenen Zeile unter der Warnung (`otherRow`), der botanische Name dann weiter unten.
    @ViewBuilder private var heroLine: some View {
        let botanical = analysis.botanicalName
        if analysis.isCertain {
            let label = Certainty.label(analysis.confidenceLevel)
            let name = Text(botanical).italic()
            let line = botanical.isEmpty ? Text(label) : name + Text(", " + label)
            heroText(line)
                .accessibilityLabel((botanical.isEmpty ? "" : botanical + ". ") + T("conf.a11y", label))
        } else if UnsurePlant.others(analysis) == nil, !botanical.isEmpty {
            heroText(Text(botanical).italic())
        }
    }

    /// „Auch möglich: Baumfreund“ als eigene Zeile unter der Warnung. Ein Tipp führt zu den Doppelgängern mit botanischem Namen und Unterschied.
    private func otherRow(_ others: String, reader: ScrollViewProxy) -> some View {
        Button { jump(reader, to: Self.lookalikesID) } label: {
            VStack(spacing: 0) {
                HairLine()
                HStack(spacing: 12) {
                    Text(others)
                        .font(HerbFont.scaled(17, weight: .medium))
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                    Image(systemName: "chevron.down")
                        .font(HerbFont.scaled(13, weight: .semibold))
                        .foregroundStyle(Herb.mute)
                        .accessibilityHidden(true)
                }
                .foregroundStyle(Herb.ink)
                .padding(.vertical, 6)
                .frame(minHeight: 46)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityHint(T("result.lookalike"))
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
    }

    private func heroText(_ text: Text) -> some View {
        text.font(HerbFont.scaled(17))
            .lineLimit(3)
            .minimumScaleFactor(0.7)
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }

    private func boldFirst(_ reader: ScrollViewProxy) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            if UnsurePlant.showsOneWarning(analysis) {
                UnsureWarning()
            } else {
                ToxicBand(raw, fitted: true)
            }
            if let note {
                quiet(note).padding(.horizontal, 20).padding(.top, 12)
            }
            if !analysis.isCertain, let others = UnsurePlant.others(analysis) {
                otherRow(others, reader: reader).padding(.horizontal, 20).padding(.top, 12)
            }
            if isLarge {
                boldActions(reader).padding(.horizontal, 20).padding(.top, 16)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            GeometryReader { box in
                let frame: CGRect = box.frame(in: .global)
                // Der Block endet genau über den Knöpfen. Nur wenn dort etwas darunter durchläuft, läuft der Inhalt weich aus.
                let runsUnder: Bool = abs(frame.maxY - barTop) > 2
                Color.clear
                    .onChange(of: frame.height, initial: true) { _, now in blockHeight = now }
                    .onChange(of: runsUnder, initial: true) { _, now in fadesBar = now }
            }
        }
    }

    @ViewBuilder private func boldBar(_ reader: ScrollViewProxy) -> some View {
        if !isLarge {
            boldActions(reader)
                .padding(.horizontal, 20)
                .padding(.top, 14)
                .padding(.bottom, 10)
                .background {
                    GeometryReader { box in
                        Color.clear.onChange(of: box.frame(in: .global).minY, initial: true) { _, now in barTop = now }
                    }
                }
                .bottomBarBackground(fades: fadesBar, height: 12)
        } else if !isScrolled {
            moreBelow
        }
    }

    /// Ein Hauptknopf: sicher bestimmt der Garten, sonst das Foto, das fehlt; ob es etwas kostet, steht direkt darunter.
    /// Danach eine ruhige Textzeile: Pflege ansehen und merken.
    private func boldActions(_ reader: ScrollViewProxy) -> some View {
        VStack(spacing: 0) {
            if analysis.asksForMorePhotos {
                Button(action: takeMissingPhoto) { photoLabel }
                    .buttonStyle(BlockButtonStyle())
                // „Neu aufnehmen“ nennt den fehlenden Teil nicht, also steht er hier.
                if onAddPhoto == nil { barNote(T("more.title", partName(analysis.needMore))) }
                barNote(onAddPhoto == nil ? T("unsure.counts") : T("unsure.free"))
            } else {
                Button(action: addToGarden) { gardenLabel }
                    .buttonStyle(BlockButtonStyle())
            }
            // Erst wenn auch die kleinste Schrift nicht nebeneinander passt, stehen sie untereinander.
            ViewThatFits(in: .horizontal) {
                secondRow(reader, size: 17)
                secondRow(reader, size: 16)
                secondRow(reader, size: 15)
                VStack(spacing: 0) {
                    careJump(reader, size: 17)
                    saveLink(size: 17)
                }
            }
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            .padding(.top, 4)
        }
    }

    /// „In meinen Garten“ und was das heißt: mit Gießplan. Ohne Gießabstand hätte auch der Garten keinen.
    private var gardenLabel: some View {
        VStack(spacing: 1) {
            Text(T("result.garden"))
            if raw.care.waterEveryDays > 0 {
                Text(T("save.garden.what"))
                    .font(HerbFont.scaled(15))
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private var photoLabel: some View {
        Label(onAddPhoto == nil ? T("more.button") : UnsurePlant.photoButton(analysis.needMore), systemImage: "camera")
    }

    /// Gleich breit, eine feine Linie dazwischen; nur ein zu langes Wort bekommt mehr Platz.
    private func secondRow(_ reader: ScrollViewProxy, size: CGFloat) -> some View {
        FairRow {
            careJump(reader, size: size).lineLimit(1)
            saveLink(size: size).lineLimit(1)
                .overlay(alignment: .leading) { Herb.line.frame(width: 1, height: 20).accessibilityHidden(true) }
        }
    }

    private func barNote(_ text: String) -> some View {
        Text(text)
            .font(HerbFont.scaled(15))
            .foregroundStyle(Herb.mute)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            .padding(.top, 6)
    }

    /// Sicher bestimmt: „Nur merken“ (Fund ohne Gießplan, im Herbar). Sonst öffnet sich die Wahl zwischen Garten und Herbar, je mit einem Satz zum Unterschied.
    @ViewBuilder private func saveLink(size: CGFloat) -> some View {
        if analysis.asksForMorePhotos {
            Menu {
                Button { addToGarden() } label: {
                    Text(T("result.garden"))
                    if raw.care.waterEveryDays > 0 { Text(T("save.garden.what")) }
                    Image(systemName: "drop")
                }
                Button { save(inGarden: false) } label: {
                    Text(T("result.only"))
                    Text(T("save.herbar.what"))
                    Image(systemName: "leaf")
                }
            } label: {
                quietLabel(T("unsure.save"), size: size)
            }
            .menuOrder(.fixed)
        } else {
            Button { save(inGarden: false) } label: { quietLabel(T("result.only"), size: size) }
                .buttonStyle(.plain)
                .accessibilityHint(T("save.herbar.what"))
        }
    }

    private func careJump(_ reader: ScrollViewProxy, size: CGFloat) -> some View {
        Button { jump(reader, to: Self.boldCareID) } label: {
            quietLabel(T("result.more.care"), size: size, symbol: "chevron.down")
        }
        .buttonStyle(.plain)
    }

    /// Etwas unter dem oberen Rand, damit die Uhr nichts verdeckt.
    private func jump(_ reader: ScrollViewProxy, to id: String) {
        withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.3)) { reader.scrollTo(id, anchor: UnitPoint(x: 0.5, y: 0.11)) }
    }

    /// Nebenweg unter dem Hauptknopf: nur Text, ohne Fläche, mit voller Tipphöhe.
    private func quietLabel(_ title: String, size: CGFloat, symbol: String? = nil) -> some View {
        HStack(spacing: 5) {
            Text(title)
                .font(HerbFont.scaled(size, weight: .medium))
                .multilineTextAlignment(.center)
            if let symbol { Image(systemName: symbol).font(HerbFont.scaled(12, weight: .semibold)).accessibilityHidden(true) }
        }
        .foregroundStyle(Herb.ink)
        .padding(.horizontal, 10)
        .frame(maxWidth: .infinity, minHeight: 44)
        .contentShape(Rectangle())
    }

    /// Was früher im ersten Bild stand und hier keinen Platz hat, beginnt den unteren Teil: Gießabstand und botanischer Name der Vermutung.
    private var boldDetails: some View {
        VStack(alignment: .leading, spacing: 12) {
            // In sehr großer Schrift steht der Satz schon im Warnfeld.
            if UnsurePlant.showsOneWarning(analysis), !isLarge {
                Text(UnsureWarning.below).font(HerbFont.scaled(17, weight: .semibold)).fixedSize(horizontal: false, vertical: true)
            }
            if interval > 0 { SectionTitle(TN("result.water", interval, interval)) }
            if UnsurePlant.others(analysis) != nil, !analysis.botanicalName.isEmpty {
                Text(analysis.commonName + ": ").font(HerbFont.scaled(17)) + Text(analysis.botanicalName).font(HerbFont.botanical(17))
            }
            details
            // Ohne Gießabstand hätte auch der Garten keinen Plan.
            if raw.care.waterEveryDays > 0 { quiet(T("save.difference")) }
            if Keep.canSave(isDemo: isDemo) && savedNumber == nil { quiet(T("result.kept")) }
        }
        .foregroundStyle(Herb.ink)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 16)
    }

    private func takeMissingPhoto() {
        if onAddPhoto == nil { retake() } else { showsCamera = true }
    }

    // MARK: Foto

    private func photo(top: CGFloat) -> some View {
        WaterPhoto(image: image, level: nil)
            .overlay(alignment: .bottomLeading) {
                VStack(alignment: .leading, spacing: 3) {
                    if isDemo { ExamplePill().dynamicTypeSize(...DynamicTypeSize.accessibility1).padding(.bottom, 6) }
                    Text(analysis.commonName)
                        .herbFont(44, cap: 52)
                        .tracking(-1)
                        .lineLimit(3)
                        .minimumScaleFactor(0.5)
                        .accessibilityAddTraits(.isHeader)
                    if !analysis.botanicalName.isEmpty { Text(analysis.botanicalName).italic().lineLimit(2).minimumScaleFactor(0.6) }
                    Text(Certainty.label(analysis.confidenceLevel))
                        .accessibilityLabel(T("conf.a11y", Certainty.label(analysis.confidenceLevel)))
                }
                .font(HerbFont.scaled(17))
                .foregroundStyle(.white)
                // Größer reichte der Name bis in die hellen Blätter oben, wo Weiß schlecht zu lesen ist.
                .dynamicTypeSize(...DynamicTypeSize.accessibility3)
                .padding(.horizontal, 20)
                .padding(.bottom, 16)
            }
            .overlay(alignment: .topTrailing) {
                CloseCircle(onPhoto: true) { close() }
                    .padding(.trailing, 16)
                    .padding(.top, top + 8)
            }
    }

    /// Sehr große Schrift: Endet das erste Bild genau zwischen zwei Feldern, zeigt der Pfeil, dass es weitergeht. Das Foto ist dafür
    /// niedriger, damit alle drei Gift-Felder über ihm Platz haben. Er verschwindet beim Rollen.
    private var moreBelow: some View {
        VStack(spacing: 0) {
            HairLine()
            Image(systemName: "chevron.down")
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(Herb.ink)
                .frame(maxWidth: .infinity, minHeight: 40)
        }
        .background(Herb.sheet.ignoresSafeArea(edges: .bottom))
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    // MARK: Inhalt

    private func quiet(_ text: String) -> some View {
        Text(text)
            .font(HerbFont.scaled(15))
            .foregroundStyle(Herb.mute)
            .fixedSize(horizontal: false, vertical: true)
    }

    /// „Erkannt an: Löcher im Blatt, Luftwurzeln“: ein Satz, keine Nummern, denn im Foto ist nichts eingezeichnet.
    @ViewBuilder private var recognised: some View {
        if !analysis.features.isEmpty {
            Text(T("result.features.a11y", analysis.features.joined(separator: ", ")))
                .font(HerbFont.scaled(17))
                .foregroundStyle(Herb.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// Soll V1: unter der höchsten Stufe gezielt um den Teil bitten, der die Bestimmung entscheidet.
    private var morePhoto: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(T("more.title", partName(analysis.needMore)))
                .font(HerbFont.scaled(20, weight: .semibold))
                .foregroundStyle(Herb.ink)
                .fixedSize(horizontal: false, vertical: true)
            if !analysis.otherCandidates.isEmpty {
                Text(T("result.candidates", analysis.otherCandidates.joined(separator: ", ")))
                    .font(HerbFont.scaled(17))
                    .foregroundStyle(Herb.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            quiet(onAddPhoto == nil ? T("more.body") : T("more.add.body"))
        }
    }

    /// Der Abstand, der jetzt gilt: Die KI nennt einen Sommerwert, im Winter rechnet die App ihn um.
    private var interval: Int { Watering.interval(everyDays: raw.care.waterEveryDays, seasonal: true) }

    private func careLink(_ reader: ScrollViewProxy) -> some View {
        Button {
            withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.4)) { reader.scrollTo(Self.careID, anchor: .top) }
        } label: {
            VStack(spacing: 0) {
                HairLine()
                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 1) {
                        if interval > 0 {
                            Text(TN("result.water", interval, interval))
                                .font(HerbFont.scaled(20, weight: .semibold)).foregroundStyle(Herb.ink)
                        }
                        Text(analysis.lookalikes.isEmpty ? T("result.more.care") : T("result.more"))
                            .font(HerbFont.scaled(15)).foregroundStyle(Herb.mute)
                    }
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                    Image(systemName: "chevron.down").font(HerbFont.scaled(13, weight: .semibold)).foregroundStyle(Herb.mute)
                        .accessibilityHidden(true)
                }
                .padding(.vertical, 10)
                .frame(minHeight: 62)
                HairLine()
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private var details: some View {
        VStack(alignment: .leading, spacing: 20) {
            VStack(alignment: .leading, spacing: 12) {
                recognised
                SectionTitle(T("care.sheet"))
                careLine(T("care.water"), analysis.care.water)
                if interval > 0 { quiet(Watering.checkText(seasonal: true)) }
                careLine(T("care.light"), analysis.care.light)
                careLine(T("care.soil"), analysis.care.soil)
                careLine(T("care.temperature"), analysis.care.temperature)
                careLine(T("care.fertilize"), analysis.care.fertilize)
                careLine(T("care.tip"), analysis.tip)
            }
            if !analysis.lookalikes.isEmpty { lookalikes.id(Self.lookalikesID) }
            VStack(alignment: .leading, spacing: 6) {
                if !analysis.family.isEmpty { quiet(T("result.family", analysis.family)) }
                if !analysis.toxicity.source.isEmpty { quiet(T("tox.source", analysis.toxicity.source)) }
                quiet(T("result.disclaimer"))
                // Sonst steht dieselbe Zeile schon im Giftfeld.
                if analysis.toxicity.worst == .safe { PoisonHelpRow() }
            }
        }
        .padding(.top, 8)
    }

    private var lookalikes: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionTitle(T("result.lookalike"))
            ForEach(analysis.lookalikes, id: \.self) { item in
                VStack(alignment: .leading, spacing: 2) {
                    Text(item.commonName).font(HerbFont.scaled(17, weight: .semibold))
                    if !item.botanicalName.isEmpty { Text(item.botanicalName).font(HerbFont.botanical(15)).foregroundStyle(Herb.mute) }
                    if !item.difference.isEmpty { Text(item.difference).font(HerbFont.scaled(17)) }
                }
                .fixedSize(horizontal: false, vertical: true)
                .foregroundStyle(Herb.ink)
            }
        }
    }

    @ViewBuilder private func careLine(_ label: String, _ value: String) -> some View {
        if !value.isEmpty {
            VStack(alignment: .leading, spacing: 2) {
                FieldLabel(label)
                Text(value).font(HerbFont.scaled(17)).foregroundStyle(Herb.ink).fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    // MARK: Aktionen

    /// Ein Hauptknopf. Ist die Bestimmung unsicher, ist es das fehlende Foto; der Garten rückt an die zweite Stelle.
    private var actions: some View {
        VStack(spacing: 4) {
            if analysis.asksForMorePhotos {
                Button { if onAddPhoto == nil { retake() } else { showsCamera = true } } label: {
                    Label(onAddPhoto == nil ? T("more.button") : T("more.add.button"), systemImage: "camera")
                }
                .buttonStyle(BlockButtonStyle())
                Button(action: addToGarden) { Text(T("result.garden")) }
                    .buttonStyle(OutlineButtonStyle())
                    .padding(.top, 6)
            } else {
                Button(action: addToGarden) { Text(T("result.garden")) }
                    .buttonStyle(BlockButtonStyle())
            }
            Button { save(inGarden: false) } label: {
                Text(T("result.herbar"))
                    .font(HerbFont.scaled(17, weight: .semibold))
                    .foregroundStyle(Herb.jade)
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
    }

    /// Neu aufnehmen. Reicht es nicht mehr für eine weitere Auswertung, bleibt dieser Fund im Herbar.
    private func retake() {
        if Keep.keepsOnRetake(isDemo: isDemo, isSaved: savedNumber != nil, hasFailed: hasFailed, canScan: core.gate.canScan),
           !insert(inGarden: false) { return }
        onRetake()
    }

    /// Erst fragen, wann zuletzt gegossen wurde: Sonst begänne der Plan heute, obwohl die Pflanze vielleicht seit einer Woche trocken steht.
    private func addToGarden() {
        guard savedNumber == nil else { return }
        if raw.care.waterEveryDays > 0 { asksWatered = true } else { save(inGarden: true) }
    }

    /// `daysAgo` = vor so vielen Tagen gegossen; `nil` = nicht angegeben, der Plan zählt ab heute.
    private func save(inGarden: Bool, wateredDaysAgo daysAgo: Int? = nil) {
        guard savedNumber == nil, Keep.canSave(isDemo: isDemo), insert(inGarden: inGarden, wateredDaysAgo: daysAgo) else { return }
        core.notePositiveMoment()
        Task {
            if inGarden { await Watering.offerRemindersIfNeeded() }
            await Watering.scheduleAll(context: context)
        }
        onDone(inGarden ? "garden" : "herbar")
    }

    /// Legt den Beleg an. `false` = hat nicht geklappt, die Meldung steht da.
    private func insert(inGarden: Bool, wateredDaysAgo daysAgo: Int? = nil) -> Bool {
        let number = nextNumber
        let specimen = Specimen(number: number, analysis: raw, photo: PhotoStore.jpeg(image), inGarden: inGarden)
        if let daysAgo { specimen.begin(wateredDaysAgo: daysAgo) }
        guard Keep.insert(specimen, context: context) else {
            saveFailed = true
            hasFailed = true
            return false
        }
        savedNumber = number
        Achievements.evaluate(specimens: specimens + [specimen], cases: cases, badges: badges)
        return true
    }

    /// Schließen ohne Wahl: Der Fund geht nicht verloren, er kommt ins Herbar.
    private func close() {
        if Keep.keepsOnClose(isDemo: isDemo, isSaved: savedNumber != nil, hasFailed: hasFailed), !insert(inGarden: false) { return }
        onDone(nil)
    }

    /// Beim Namen genannt wird nur, was die KI verlangt hat; ohne Angabe hilft die ganze Pflanze.
    private func partName(_ part: String) -> String {
        switch part {
        case "flower": return T("part.flower")
        case "leaf_underside": return T("part.leaf_underside")
        case "whole_plant": return T("part.whole_plant")
        case "bark": return T("part.bark")
        case "fruit": return T("part.fruit")
        default: return T("part.whole_plant")
        }
    }
}

extension View {
    /// Ruhige Fläche unter festen Knöpfen mit kurzem weichem Übergang nach oben: Inhalt läuft aus, statt als halbe Zeile abzubrechen.
    /// `fades: false` = darüber endet eine Fläche genau an den Knöpfen, nichts läuft darunter durch.
    /// `height`: Höhe des Übergangs.
    func bottomBarBackground(fades: Bool = true, height: CGFloat = 24) -> some View {
        background {
            VStack(spacing: 0) {
                LinearGradient(colors: [Herb.sheet.opacity(0), Herb.sheet], startPoint: .top, endPoint: .bottom)
                    .frame(height: height)
                    .opacity(fades ? 1 : 0)
                Herb.sheet
            }
            .padding(.top, -height)
            .ignoresSafeArea(edges: .bottom)
            .allowsHitTesting(false)
        }
    }
}

/// Fotos verkleinert speichern (nur auf dem Gerät).
enum PhotoStore {
    static func jpeg(_ image: UIImage, maxSide: CGFloat = 1200) -> Data? {
        let size = image.size
        let scale = min(1, maxSide / max(size.width, size.height, 1))
        let target = CGSize(width: size.width * scale, height: size.height * scale)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let resized = UIGraphicsImageRenderer(size: target, format: format).image { _ in
            image.draw(in: CGRect(origin: .zero, size: target))
        }
        return resized.jpegData(compressionQuality: 0.72)
    }
}

/// „Wann zuletzt gegossen?“, immer wenn eine Pflanze in den Garten kommt. `nil` = weiß ich nicht: Der Plan zählt ab heute.
struct LastWateredQuestion: ViewModifier {
    @Binding var isPresented: Bool
    let answer: (Int?) -> Void

    func body(content: Content) -> some View {
        content.confirmationDialog(T("watered.ask"), isPresented: $isPresented, titleVisibility: .visible) {
            Button(T("watered.ask.today")) { answer(0) }
            Button(T("watered.ask.yesterday")) { answer(1) }
            Button(T("watered.ask.days")) { answer(3) }
            Button(T("watered.ask.week")) { answer(7) }
            Button(T("watered.ask.skip")) { answer(nil) }
        }
    }
}
