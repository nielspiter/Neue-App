import AVFoundation
import SwiftUI
import SwiftData
import PhotoCore

/// Reiter „Doktor“: Gibt es einen offenen Fall, steht zuerst die Antwort: das Foto, was die Pflanze hat und was jetzt hilft.
/// Darunter neuer Fall und die übrigen Fälle.
struct DoctorView: View {
    let onNewCase: () -> Void
    /// Fall, den der Start öffnen will.
    @Binding var openCase: DoctorCase?
    /// Nur für Bildschirmfotos (`-shotCase YES`): öffnet den Beispiel-Fall.
    @MainActor private static var didOpenShot = false
    @Query(sort: \DoctorCase.createdAt, order: .reverse) private var cases: [DoctorCase]
    @Environment(\.herbToday) private var today

    /// Zuerst ein Fall, dessen Nachkontrolle fällig ist, sonst der neueste offene (wie auf dem Start).
    private var current: DoctorCase? { cases.first { $0.isRecheckDue(now: today) } ?? cases.first(where: \.isOpen) }

    private var intro: some View {
        VStack(alignment: .leading, spacing: 14) {
            PageTitle(T("doc.title"))
            Text(T("doc.intro"))
                .font(HerbFont.scaled(17))
                .foregroundStyle(Herb.mute)
                .fixedSize(horizontal: false, vertical: true)
            Button(action: onNewCase) { Label(T("doc.new"), systemImage: "camera") }
                .buttonStyle(BlockButtonStyle())
        }
        .padding(.horizontal, 20)
        .padding(.top, 8)
        .padding(.bottom, 20)
    }

    var body: some View {
        NavigationStack {
            GeometryReader { proxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        if let current {
                            NavigationLink { CaseDetailView(doctorCase: current) } label: { CurrentCase(doctorCase: current) }
                                .buttonStyle(.plain)
                            Button(action: onNewCase) { Label(T("doc.new"), systemImage: "camera") }
                                .buttonStyle(OutlineButtonStyle())
                                .padding(20)
                        } else {
                            intro
                        }
                        LazyVStack(spacing: 2) {
                            ForEach(cases.filter { $0.id != current?.id }) { item in
                                NavigationLink { CaseDetailView(doctorCase: item) } label: { CaseTile(doctorCase: item) }
                                    .buttonStyle(.plain)
                            }
                        }
                    }
                    .padding(.bottom, 110)
                }
                .ignoresSafeArea(edges: current == nil ? [] : .top)
                .overlay(alignment: .top) { if current != nil { TopVeil(height: proxy.safeAreaInsets.top + 12) } }
            }
            .herbSheet()
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(item: $openCase) { CaseDetailView(doctorCase: $0) }
            .onChange(of: cases.count, initial: true) { _, _ in
                guard UserDefaults.standard.bool(forKey: "shotCase"), !Self.didOpenShot, let first = cases.first else { return }
                Self.didOpenShot = true
                openCase = first
            }
        }
    }
}

/// Der offene Fall auf dem Reiter: großes Foto (mit Kontrollfoto: erstes und neuestes nebeneinander), darunter der Stand, das eine, das jetzt hilft, und das nächste Foto.
struct CurrentCase: View {
    let doctorCase: DoctorCase
    @Environment(\.herbToday) private var today
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if let diagnosis = doctorCase.diagnosis?.shown {
                CasePhotos(doctorCase: doctorCase, diagnosis: diagnosis)
                    .frame(height: typeSize.isAccessibilitySize ? 340 : 380)
                CaseTitle(diagnosis: diagnosis, headline: doctorCase.headline).padding(.horizontal, 20).padding(.top, 16)
                if !diagnosis.quickFix.isEmpty {
                    QuickFix(text: diagnosis.quickFix).padding(.horizontal, 20).padding(.top, 16)
                }
            }
            ArrowRow(title: doctorCase.statusText(now: today)).padding(.horizontal, 20).padding(.top, 8)
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

/// Sofortmaßnahme als ein kurzer Satz, groß (Blattkunde-D6).
struct QuickFix: View {
    let text: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            FieldLabel(T("doc.quickfix"))
            Text(text)
                .herbFont(24, cap: 36)
                .foregroundStyle(Herb.ink)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

extension DoctorCase {
    /// Überschrift des Falls: anfangs das Problem; mit Kontrollfoto, was sich verändert hat, sonst von wann das neue Foto ist.
    var headline: String {
        guard let latest = followUps.last else { return diagnosis?.shown.problem ?? "" }
        if let note = latest.note, !note.isEmpty { return note }
        return T("doc.progress.photo", latest.date.formatted(Date.FormatStyle.plant().day().month(.wide)))
    }

    /// „erledigt“, „Nachkontrolle jetzt fällig“ oder wann das nächste Foto dran ist.
    func statusText(now: Date) -> String {
        guard isOpen else { return T("stamp.closed") }
        guard !isRecheckDue(now: now), let day = recheckAt else { return T("doc.recheck.due") }
        return T("doc.recheck", day.formatted(Date.FormatStyle.plant().day().month(.wide)))
    }
}

/// Ein Fall als breites Foto (das neueste): wie es um sie steht, welche es ist und wann das nächste Foto dran ist.
struct CaseTile: View {
    let doctorCase: DoctorCase
    @Environment(\.herbToday) private var today
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        WaterPhoto(image: PhotoCache.image(doctorCase.followUps.last?.photo ?? doctorCase.photo), level: nil, shade: 0.8)
            .frame(minHeight: typeSize.isAccessibilitySize ? 380 : 250)
            .overlay(alignment: .bottomLeading) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(doctorCase.headline).herbFont(24, cap: 36).lineLimit(3).minimumScaleFactor(0.7)
                    Text(doctorCase.diagnosis?.shownName ?? T("plant.generic")).lineLimit(1)
                    Text(doctorCase.statusText(now: today)).fontWeight(.semibold).lineLimit(2)
                }
                .font(HerbFont.scaled(17))
                .foregroundStyle(.white)
                .multilineTextAlignment(.leading)
                .padding(20)
            }
            .accessibilityElement(children: .combine)
    }
}

/// Foto mit einem feinen Ring um die befallene Stelle; der Ausschnitt rückt sie ins Bild.
struct MarkedPhoto: View {
    let image: UIImage?
    let spot: DamageSpot?
    var shade: CGFloat = 0.6

    private var focus: CGPoint? { spot.map { CGPoint(x: $0.x, y: $0.y) } }

    var body: some View {
        WaterPhoto(image: image, level: nil, shade: shade, focus: focus)
            .overlay {
                if let spot, let image {
                    GeometryReader { proxy in
                        let rect = PhotoFit.rect(image: image.size, in: proxy.size, focus: focus)
                        let radius: CGFloat = max(22, CGFloat(spot.r) * rect.width)
                        let center = CGPoint(x: rect.minX + CGFloat(spot.x) * rect.width, y: rect.minY + CGFloat(spot.y) * rect.height)
                        ring
                            .frame(width: radius * 2, height: radius * 2)
                            .position(center)
                    }
                }
            }
            .clipped()
    }

    /// Weiß mit dunklem Saum: auf hellen wie dunklen Blättern zu sehen, ohne eine Farbe mit eigener Bedeutung.
    private var ring: some View {
        ZStack {
            Circle().strokeBorder(Herb.shade.opacity(0.4), lineWidth: 4)
            Circle().strokeBorder(Color.white, lineWidth: 2).padding(1)
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// Fotos oben im Fall: solange es nur eines gibt, ohne Schrift darauf; danach das erste und das neueste nebeneinander, beide mit Datum.
struct CasePhotos: View {
    let doctorCase: DoctorCase
    let diagnosis: Diagnosis

    var body: some View {
        if let latest = doctorCase.followUps.last {
            HStack(spacing: 2) {
                // Nur ein schmaler dunkler Streifen für das Datum: Der Schaden bleibt hell.
                MarkedPhoto(image: PhotoCache.image(doctorCase.photo), spot: diagnosis.spot, shade: 0.3)
                    .overlay(alignment: .bottomLeading) { day(doctorCase.createdAt).padding(.leading, 20) }
                WaterPhoto(image: PhotoCache.image(latest.photo), level: nil, shade: 0.3, focus: diagnosis.spot.map { CGPoint(x: $0.x, y: $0.y) })
                    .overlay(alignment: .bottomLeading) {
                        VStack(alignment: .leading, spacing: 6) {
                            if DemoGarden.isShown { ExamplePill().dynamicTypeSize(...DynamicTypeSize.accessibility1) }
                            day(latest.date)
                        }
                        .padding(.leading, 12)
                    }
            }
        } else {
            MarkedPhoto(image: PhotoCache.image(doctorCase.photo), spot: diagnosis.spot, shade: 0)
        }
    }

    private func day(_ date: Date) -> some View {
        Text(date.formatted(Date.FormatStyle.plant().day().month(.wide)))
            .font(HerbFont.scaled(15, weight: .semibold))
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .foregroundStyle(.white)
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .padding(.trailing, 8)
            .padding(.bottom, 14)
    }
}

/// Überschrift und Pflanze unter dem Foto: auf Weiß immer lesbar, egal wie hell das Blatt ist.
struct CaseTitle: View {
    let diagnosis: Diagnosis
    let headline: String
    /// Das Problem vom Anfang, wenn die Überschrift schon vom neuen Foto handelt.
    var before: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            PageTitle(headline)
            Text(diagnosis.shownName).font(HerbFont.scaled(17)).foregroundStyle(Herb.mute)
            if let before {
                Text(T("doc.progress.before", before))
                    .font(HerbFont.scaled(15))
                    .foregroundStyle(Herb.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .multilineTextAlignment(.leading)
    }
}

/// Fallblatt (Soll V7): das eine, das jetzt hilft; direkt darunter die Schritte; danach Ursachen mit Wahrscheinlichkeit und Prüfhinweis.
struct CaseSheet: View {
    let diagnosis: Diagnosis
    @Binding var doneSteps: Set<Int>
    /// Fester Satz, wenn die Antwort der KI Gift, Haustiere oder Essen berührt (`Diagnosis.cautionKey`).
    var caution: String?
    /// Im gespeicherten Fall steht die Sofortmaßnahme schon über dem Knopf.
    var showsQuickFix = true
    @State private var showsMoreCauses = false

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            if let caution {
                Text(caution)
                    .font(HerbFont.scaled(17, weight: .semibold))
                    .foregroundStyle(Herb.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if showsQuickFix, !diagnosis.quickFix.isEmpty {
                QuickFix(text: diagnosis.quickFix)
            }
            if diagnosis.steps.contains(where: { !$0.isEmpty }) {
                VStack(alignment: .leading, spacing: 2) {
                    SectionTitle(T("doc.steps"))
                    // Leer = von der Prüfung zurückgehalten; die Nummern der abgehakten Schritte bleiben gleich.
                    ForEach(Array(diagnosis.steps.enumerated()).filter { !$0.element.isEmpty }, id: \.offset) { index, step in
                        let done = doneSteps.contains(index)
                        Button {
                            if done { doneSteps.remove(index) } else { doneSteps.insert(index) }
                        } label: {
                            HStack(alignment: .top, spacing: 10) {
                                Image(systemName: done ? "checkmark.circle.fill" : "circle")
                                    .font(.system(size: 20))
                                    .foregroundStyle(done ? Herb.jade : Herb.mute)
                                Text(step)
                                    .font(HerbFont.scaled(17))
                                    .foregroundStyle(done ? Herb.mute : Herb.ink)
                                    .strikethrough(done, color: Herb.mute)
                                    .fixedSize(horizontal: false, vertical: true)
                                Spacer(minLength: 0)
                            }
                            .padding(.vertical, 6)
                            .frame(minHeight: 44)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(done ? .isSelected : [])
                    }
                }
            }
            if let first = diagnosis.causes.first {
                VStack(alignment: .leading, spacing: 8) {
                    FieldLabel(T("doc.cause.likely"))
                    causeRow(first, isFirst: true)
                    if diagnosis.causes.count > 1 {
                        DisclosureGroup(isExpanded: $showsMoreCauses) {
                            VStack(alignment: .leading, spacing: 10) {
                                ForEach(Array(diagnosis.causes.dropFirst().enumerated()), id: \.offset) { _, cause in causeRow(cause) }
                            }
                            .padding(.top, 8)
                        } label: {
                            Text(TN("doc.more.causes", diagnosis.causes.count - 1, diagnosis.causes.count - 1))
                                .font(HerbFont.scaled(15, weight: .medium))
                                .foregroundStyle(Herb.jade)
                        }
                        .tint(Herb.jade)
                    }
                }
            }
        }
    }

    private func causeRow(_ cause: Cause, isFirst: Bool = false) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Adaptive(alignment: .firstTextBaseline, spacing: 8) {
                Text(cause.title).font(HerbFont.scaled(16, weight: .semibold))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .fixedSize(horizontal: false, vertical: true)
                // Die erste steht schon unter „Wahrscheinlichste Ursache“; ein Wort braucht sie nur, wenn auch sie nicht sehr wahrscheinlich ist.
                if !isFirst || cause.level < 3 {
                    Text(Certainty.label(cause.level)).font(HerbFont.scaled(15)).foregroundStyle(Herb.mute)
                }
            }
            if !cause.check.isEmpty {
                Text(T("doc.check", cause.check))
                    .font(HerbFont.text(14))
                    .foregroundStyle(Herb.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .foregroundStyle(Herb.ink)
        .accessibilityElement(children: .combine)
    }
}

/// Ergebnis der Diagnose direkt nach den Fotos.
struct DiagnosisResultView: View {
    let image: UIImage
    /// Schon geprüft (`Diagnosis.shown`).
    private let diagnosis: Diagnosis
    /// Die Antwort der KI, wie sie gespeichert wird.
    private let raw: Diagnosis
    let isDemo: Bool
    /// Hinweis ganz oben, z. B. wenn ein ergänztes Foto kein neues Ergebnis gebracht hat.
    var note: String?
    /// „Foto ergänzen“: bekommt das neue Foto; `nil`, wenn das hier nicht (mehr) geht.
    let onAddPhoto: ((UIImage) -> Void)?
    let onRetake: () -> Void
    /// Das Ergebnis ist auf dem Bildschirm.
    var onShown: () -> Void = {}
    let onDone: (Bool) -> Void

    init(image: UIImage, diagnosis: Diagnosis, isDemo: Bool, note: String? = nil, onAddPhoto: ((UIImage) -> Void)?,
         onRetake: @escaping () -> Void, onShown: @escaping () -> Void = {}, onDone: @escaping (Bool) -> Void) {
        self.image = image
        self.raw = diagnosis
        self.diagnosis = diagnosis.shown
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
    @Query private var cases: [DoctorCase]
    @Query private var specimens: [Specimen]

    @State private var asksDiscard = false
    @State private var doneSteps: Set<Int> = []
    /// Ob die Erinnerung an die Nachkontrolle wirklich kommt (Blattkunde-P5): nie „geplant“ zusagen, wenn Mitteilungen aus sind.
    @State private var promise: Reminders.Promise = .ifAllowed

    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var showsCamera = false
    @State private var addedPhoto: UIImage?
    /// Vergebene Fallnummer nach dem Speichern: Ein zweites Tippen legt keinen zweiten Fall an.
    @State private var savedNumber: Int?
    @State private var saveFailed = false

    private var nextNumber: Int { savedNumber ?? Ledger.nextNumber(existing: cases.map(\.number)) }

    var body: some View {
        PhotoPage(headerHeight: 340) { top in
            MarkedPhoto(image: image, spot: spot, shade: 0)
                .overlay(alignment: .topLeading) { if isDemo { ExamplePill().padding(.leading, 20).padding(.top, top + 20) } }
                .overlay(alignment: .topTrailing) { CloseCircle(onPhoto: true) { close() }.padding(.trailing, 16).padding(.top, top + 8) }
        } content: {
            VStack(alignment: .leading, spacing: 20) {
                if let note {
                    Text(note)
                        .font(HerbFont.scaled(15))
                        .foregroundStyle(Herb.mute)
                        .fixedSize(horizontal: false, vertical: true)
                }
                CaseTitle(diagnosis: diagnosis, headline: diagnosis.problem)
                CaseSheet(diagnosis: diagnosis, doneSteps: $doneSteps, caution: raw.cautionKey.map { T($0) })
                recheckBlock
                if isLarge { saveButton }
                retakeBlock
                VStack(alignment: .leading, spacing: 2) {
                    Text(T("doc.disclaimer"))
                        .font(HerbFont.scaled(15))
                        .foregroundStyle(Herb.mute)
                        .fixedSize(horizontal: false, vertical: true)
                    PoisonHelpRow()
                }
            }
            .padding(20)
            // Der weiche Rand über dem festen Knopf deckt sonst die letzte Zeile halb zu.
            .padding(.bottom, 12)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if !isLarge {
                saveButton
                    .padding(.horizontal, 20)
                    .padding(.top, 10)
                    .padding(.bottom, 10)
                    .bottomBarBackground()
            }
        }
        .onAppear(perform: onShown)
        .confirmationDialog(T("discard.diagnosis"), isPresented: $asksDiscard, titleVisibility: .visible) {
            Button(T("doc.save"), action: save)
            Button(T("discard.confirm"), role: .destructive) { onDone(false) }
        }
        .alert(T("save.failed.title"), isPresented: $saveFailed) {
            Button(coreText("common.ok")) {}
        } message: { Text(T("save.failed.body")) }
        .fullScreenCover(isPresented: $showsCamera, onDismiss: {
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

    private var isLarge: Bool { typeSize.isAccessibilitySize }

    /// Eine Beispiel-Diagnose gehört zu einem anderen Foto: Auf dem eigenen wird dann nichts markiert.
    private var spot: DamageSpot? { isDemo && !UserDefaults.standard.bool(forKey: "doctorShot") ? nil : diagnosis.spot }

    private var saveButton: some View {
        Button(action: save) { Text(T("doc.save")) }
            .buttonStyle(BlockButtonStyle())
    }

    private var recheckBlock: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(T("doc.recheck", recheckDate.formatted(Date.FormatStyle.plant().day().month(.wide))))
                .font(HerbFont.scaled(17, weight: .semibold))
                .foregroundStyle(Herb.ink)
                .fixedSize(horizontal: false, vertical: true)
            switch promise {
            case .sure: Stamp(text: T("stamp.planned"))
            case .ifAllowed: Stamp(text: T("stamp.ifallowed"), color: Herb.mute)
            case .none: Stamp(text: T("stamp.off"), color: Herb.warn)
            }
        }
        .task { promise = await ReminderAccess.promise() }
    }

    @ViewBuilder private var retakeBlock: some View {
        if onAddPhoto != nil {
            // Das neue Foto kommt zu den vorhandenen dazu und zählt nicht als weitere Auswertung (Blattkunde-P2).
            VStack(alignment: .leading, spacing: 8) {
                Button { showsCamera = true } label: { Label(T("doc.retake"), systemImage: "camera") }
                    .buttonStyle(OutlineButtonStyle())
                Text(T("more.add.body"))
                    .font(HerbFont.scaled(15))
                    .foregroundStyle(Herb.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
        } else {
            Button {
                // Ohne freie Auswertung käme nur die Bezahlseite, und die Diagnose wäre weg.
                if core.gate.canScan { onRetake() } else { close() }
            } label: { Label(T("doc.again"), systemImage: "camera") }
                .buttonStyle(OutlineButtonStyle())
        }
    }

    private var recheckDate: Date {
        Calendar.current.date(byAdding: .day, value: diagnosis.recheckDays, to: .now) ?? .now
    }

    private func close() {
        if Keep.asksBeforeDiscard(isDemo: isDemo, isSaved: savedNumber != nil) { asksDiscard = true } else { onDone(false) }
    }

    private func save() {
        guard savedNumber == nil, Keep.canSave(isDemo: isDemo) else { return }
        let number = nextNumber
        let item = DoctorCase(number: number, diagnosis: raw, photo: PhotoStore.jpeg(image))
        item.doneSteps = doneSteps
        guard Keep.insert(item, context: context) else {
            saveFailed = true
            return
        }
        savedNumber = number
        Achievements.evaluate(specimens: specimens, cases: cases + [item], badges: badges)
        Task {
            if await Reminders.requestPermission() { await Watering.scheduleRecheck(item) }
        }
        onDone(true)
    }
}

/// Gespeicherter Fall: Fallblatt, alle Kontrollfotos mit Datum, Fall schließen, wieder öffnen oder löschen.
struct CaseDetailView: View {
    @Bindable var doctorCase: DoctorCase
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.herbToday) private var today
    @Query private var cases: [DoctorCase]
    @Query private var specimens: [Specimen]
    @State private var showsCamera = false
    @State private var confirmDelete = false
    /// Gerade kam ein Kontrollfoto dazu: Nach dem Schließen der Kamera fragt die Seite, was sich verändert hat.
    @State private var hasNewPhoto = false
    @State private var asksChange = false
    @State private var change = ""

    var body: some View {
        PhotoPage(headerHeight: 340) { _ in
            if let diagnosis = doctorCase.diagnosis?.shown {
                CasePhotos(doctorCase: doctorCase, diagnosis: diagnosis)
            } else {
                Herb.card
            }
        } content: {
            VStack(alignment: .leading, spacing: 20) {
                if let diagnosis = doctorCase.diagnosis?.shown {
                    CaseTitle(diagnosis: diagnosis, headline: doctorCase.headline,
                              before: doctorCase.followUps.isEmpty ? nil : diagnosis.problem)
                    if !diagnosis.quickFix.isEmpty { QuickFix(text: diagnosis.quickFix) }
                }
                // Die eine Handlung steht vor den Ursachen, damit sie ohne Rollen ganz über der Menüleiste liegt.
                if doctorCase.isOpen { followUpAction }
                if let diagnosis = doctorCase.diagnosis?.shown {
                    CaseSheet(diagnosis: diagnosis,
                              doneSteps: Binding(get: { doctorCase.doneSteps }, set: { doctorCase.doneSteps = $0; context.sichernOderMelden() }),
                              caution: doctorCase.diagnosis?.cautionKey.map { T($0) },
                              showsQuickFix: false)
                }
                compare
                VStack(alignment: .leading, spacing: 10) {
                    if doctorCase.isOpen { healedButton } else { closedActions }
                }
                Text(T("doc.case.number", String(format: "%02d", doctorCase.number),
                       doctorCase.createdAt.formatted(Date.FormatStyle.plant().day().month(.wide).year())))
                    .font(HerbFont.scaled(15))
                    .foregroundStyle(Herb.mute)
                Button(role: .destructive) { confirmDelete = true } label: {
                    Text(T("doc.delete")).font(HerbFont.text(15)).frame(maxWidth: .infinity, minHeight: 44)
                }
                .confirmationDialog(T("doc.delete.confirm"), isPresented: $confirmDelete, titleVisibility: .visible) {
                    Button(T("doc.delete"), role: .destructive, action: delete)
                }
            }
            .padding(20)
            .padding(.bottom, 90)
        }
        .toolbarBackground(.hidden, for: .navigationBar)
        .fullScreenCover(isPresented: $showsCamera, onDismiss: {
            guard hasNewPhoto else { return }
            hasNewPhoto = false
            change = ""
            asksChange = true
        }) {
            PhotoCapture { image in
                showsCamera = false
                guard let image else { return }
                guard let photo = PhotoStore.jpeg(image) else {
                    Sicherungsfehler.zeigenFotoFehler()
                    return
                }
                doctorCase.addFollowUp(photo: photo)
                context.sichernOderMelden()
                reschedule()
                hasNewPhoto = true
            }
            .ignoresSafeArea()
        }
        .alert(T("doc.progress.ask"), isPresented: $asksChange) {
            TextField(T("doc.progress.hint"), text: $change)
            Button(coreText("common.ok")) {
                doctorCase.describeLatest(change)
                context.sichernOderMelden()
            }
        } message: { Text(T("doc.progress.body")) }
    }

    /// Alle Fotos des Falls, zwei je Reihe; bei nur einem Kontrollfoto stehen beide schon oben.
    @ViewBuilder private var compare: some View {
        let followUps = doctorCase.followUps
        if followUps.count > 1 {
            VStack(alignment: .leading, spacing: 8) {
                SectionTitle(T("doc.compare"))
                LazyVGrid(columns: [GridItem(.flexible(), spacing: 2), GridItem(.flexible(), spacing: 2)], spacing: 12) {
                    comparePhoto(doctorCase.photo, date: doctorCase.createdAt)
                    ForEach(followUps.indices, id: \.self) { index in
                        comparePhoto(followUps[index].photo, date: followUps[index].date)
                    }
                }
            }
        }
    }

    /// Wann das nächste Foto dran ist und der Knopf dafür.
    private var followUpAction: some View {
        VStack(alignment: .leading, spacing: 10) {
            recheckLine
            Button { showsCamera = true } label: {
                Label(T("doc.followup"), systemImage: "camera")
            }
            .buttonStyle(BlockButtonStyle())
            .accessibilityIdentifier("doc.followup")
        }
    }

    @ViewBuilder private var recheckLine: some View {
        if let recheck = doctorCase.recheckAt {
            let due = doctorCase.isRecheckDue(now: today)
            Text(due ? T("doc.recheck.due") : T("doc.recheck", recheck.formatted(Date.FormatStyle.plant().day().month(.wide))))
                .font(HerbFont.text(15, weight: .semibold))
                .foregroundStyle(due ? Herb.warn : Herb.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var healedButton: some View {
        Button {
            doctorCase.closedAt = .now
            context.sichernOderMelden()
            reschedule()
            Achievements.evaluate(specimens: specimens, cases: cases, badges: badges)
        } label: {
            Label(T("doc.healed"), systemImage: "checkmark")
        }
        .buttonStyle(OutlineButtonStyle())
    }

    @ViewBuilder private var closedActions: some View {
        if let closed = doctorCase.closedAt {
            Text(T("doc.closed.on", closed.formatted(Date.FormatStyle.plant().day().month(.twoDigits).year())))
                .font(HerbFont.scaled(15))
                .foregroundStyle(Herb.mute)
        }
        Button {
            doctorCase.closedAt = nil
            context.sichernOderMelden()
            reschedule()
        } label: {
            Label(T("doc.reopen"), systemImage: "arrow.uturn.backward")
        }
        .buttonStyle(OutlineButtonStyle())
    }

    private func reschedule() {
        let item = doctorCase
        Task { await Watering.scheduleRecheck(item) }
    }

    /// Erst die Seite schließen, dann löschen: Auf der Seite darf kein gelöschter Fall mehr stehen.
    private func delete() {
        let store = context
        let number = doctorCase.number
        let item = doctorCase
        dismiss()
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(450))
            store.delete(item)
            guard store.sichern() else {
                Sicherungsfehler.zeigenNichtGeloescht()
                return
            }
            Watering.cancelRecheck(number: number)
        }
    }

    private func comparePhoto(_ data: Data?, date: Date) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Color.clear
                .aspectRatio(3.0 / 4.0, contentMode: .fit)
                .overlay {
                    if let image = PhotoCache.image(data, maxPixels: 800) { Image(uiImage: image).resizable().scaledToFill() } else { Herb.tint }
                }
                .clipped()
            Text(date.formatted(Date.FormatStyle.plant().day().month(.abbreviated)))
                .font(HerbFont.text(13)).foregroundStyle(Herb.mute)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }
}

/// Einfache Aufnahme für Kontrollfoto und „Foto ergänzen“: Kamera, ohne Kamera (oder verboten) die Fotomediathek.
struct PhotoCapture: UIViewControllerRepresentable {
    let onFinish: (UIImage?) -> Void

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        // Kamera verboten: Mediathek statt schwarzem Bild.
        let status = AVCaptureDevice.authorizationStatus(for: .video)
        let allowed = status == .authorized || status == .notDetermined
        picker.sourceType = allowed && UIImagePickerController.isSourceTypeAvailable(.camera) ? .camera : .photoLibrary
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ controller: UIImagePickerController, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator(onFinish: onFinish) }

    final class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let onFinish: (UIImage?) -> Void
        init(onFinish: @escaping (UIImage?) -> Void) { self.onFinish = onFinish }

        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            let image = info[.originalImage] as? UIImage
            // Ohne Bild sähe es sonst aus wie „Abbrechen“.
            if image == nil { Task { @MainActor in Sicherungsfehler.zeigenFotoFehler() } }
            onFinish(image)
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) { onFinish(nil) }
    }
}
