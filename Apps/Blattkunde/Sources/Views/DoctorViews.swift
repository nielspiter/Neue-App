import AVFoundation
import SwiftUI
import SwiftData
import PhotoCore

/// Reiter „Doktor“: offene und abgeschlossene Fälle, neuer Fall.
struct DoctorView: View {
    let onNewCase: () -> Void
    /// Fall, den der Start öffnen will.
    @Binding var openCase: DoctorCase?
    /// Nur für Bildschirmfotos (`-shotCase YES`): öffnet den Beispiel-Fall.
    @MainActor private static var didOpenShot = false
    @Query(sort: \DoctorCase.createdAt, order: .reverse) private var cases: [DoctorCase]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text(T("doc.title"))
                        .font(HerbFont.name(32))
                        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                        .foregroundStyle(Herb.ink)
                        .accessibilityAddTraits(.isHeader)
                    Text(T("doc.intro"))
                        .font(HerbFont.text(15))
                        .foregroundStyle(Herb.mute)
                    Button(action: onNewCase) {
                        Label(T("doc.new"), systemImage: "camera")
                    }
                    .buttonStyle(BlockButtonStyle())
                    if cases.isEmpty {
                        Sheet(dashed: true) {
                            Text(T("doc.empty"))
                                .font(HerbFont.text(14))
                                .foregroundStyle(Herb.mute)
                        }
                    } else {
                        CaseList(cases: cases)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, 120)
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

struct CaseList: View {
    let cases: [DoctorCase]
    @Environment(\.herbToday) private var today

    var body: some View {
        VStack(spacing: 0) {
            ForEach(cases) { item in
                NavigationLink {
                    CaseDetailView(doctorCase: item)
                } label: {
                    Adaptive(alignment: .top, spacing: 12) {
                        SpecimenThumb(photo: item.photo, size: 46)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(T("doc.case.number", String(format: "%02d", item.number), item.createdAt.formatted(.dateTime.day().month(.twoDigits).locale(PlantLanguage.locale))))
                                .font(HerbFont.mono(11))
                                .foregroundStyle(Herb.violet)
                            Text(item.diagnosis?.problem ?? "")
                                .font(HerbFont.text(15, weight: .semibold))
                                .foregroundStyle(Herb.ink)
                                .multilineTextAlignment(.leading)
                            Text(item.isRecheckDue(now: today) ? T("start.case.due") : (item.diagnosis?.shownName ?? T("plant.generic")))
                                .font(HerbFont.text(13))
                                .foregroundStyle(item.isRecheckDue(now: today) ? Herb.warn : Herb.mute)
                                .multilineTextAlignment(.leading)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        Stamp(text: item.isOpen ? T("stamp.open") : T("stamp.closed"), color: item.isOpen ? Herb.violet : Herb.mute)
                    }
                    .padding(.vertical, 10)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                Rectangle().fill(Herb.line).frame(height: 1)
            }
        }
    }
}

/// Fallblatt (Soll V7): das eine, das jetzt hilft; Ursachen A–C mit Wahrscheinlichkeit und Prüfhinweis; Schritte; Nachkontrolle.
struct CaseSheet: View {
    let diagnosis: Diagnosis
    let number: Int
    let date: Date
    let photo: UIImage?
    @Binding var doneSteps: Set<Int>
    @State private var showsMoreCauses = false

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                Text(T("doc.case.header", String(format: "%02d", number), diagnosis.shownName,
                       date.formatted(.dateTime.day().month(.twoDigits).locale(PlantLanguage.locale))))
                    .font(HerbFont.mono(11))
                    .foregroundStyle(Herb.violet)
                Text(diagnosis.problem)
                    .font(HerbFont.name(26))
                    .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                    .foregroundStyle(Herb.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
            }
            Adaptive(alignment: .top, spacing: 14) {
                Group {
                    if let photo {
                        Image(uiImage: photo).resizable().scaledToFill()
                    } else {
                        LeafGlyph().padding(18)
                    }
                }
                .frame(width: 96, height: 112)
                .background(Herb.card)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                // Sofortmaßnahme als ein kurzer Satz, groß (Blattkunde-D6).
                VStack(alignment: .leading, spacing: 4) {
                    FieldLabel(T("doc.quickfix"))
                    Text(diagnosis.quickFix)
                        .font(HerbFont.scaled(24, weight: .semibold))
                        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                        .foregroundStyle(Herb.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            if let first = diagnosis.causes.first {
                VStack(alignment: .leading, spacing: 8) {
                    FieldLabel(T("doc.cause.likely"), color: Herb.ink)
                    causeRow(first)
                    if diagnosis.causes.count > 1 {
                        DisclosureGroup(isExpanded: $showsMoreCauses) {
                            VStack(alignment: .leading, spacing: 10) {
                                ForEach(Array(diagnosis.causes.dropFirst().enumerated()), id: \.offset) { _, cause in causeRow(cause) }
                            }
                            .padding(.top, 8)
                        } label: {
                            Text(TN("doc.more.causes", diagnosis.causes.count - 1, diagnosis.causes.count - 1))
                                .font(HerbFont.scaled(15, weight: .medium))
                                .foregroundStyle(Herb.violet)
                        }
                        .tint(Herb.violet)
                    }
                }
            }
            if !diagnosis.steps.isEmpty {
                VStack(alignment: .leading, spacing: 2) {
                    FieldLabel(T("doc.steps"), color: Herb.ink)
                    ForEach(Array(diagnosis.steps.enumerated()), id: \.offset) { index, step in
                        let done = doneSteps.contains(index)
                        Button {
                            if done { doneSteps.remove(index) } else { doneSteps.insert(index) }
                        } label: {
                            HStack(alignment: .top, spacing: 10) {
                                Image(systemName: done ? "checkmark.circle.fill" : "circle")
                                    .font(.system(size: 20))
                                    .foregroundStyle(done ? Herb.violet : Herb.mute)
                                Text(step)
                                    .font(HerbFont.scaled(15))
                                    .foregroundStyle(done ? Herb.mute : Herb.ink)
                                    .strikethrough(done, color: Herb.mute)
                                    .fixedSize(horizontal: false, vertical: true)
                                Spacer(minLength: 0)
                            }
                            .padding(.vertical, 6)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(done ? .isSelected : [])
                    }
                }
            }
        }
    }

    private func causeRow(_ cause: Cause) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Adaptive(alignment: .firstTextBaseline, spacing: 8) {
                Text(cause.title).font(HerbFont.scaled(16, weight: .semibold))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .fixedSize(horizontal: false, vertical: true)
                LikelihoodMarks(level: cause.level)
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

/// Drei Kästchen für die Wahrscheinlichkeit (wie die Sicherheits-Balken).
struct LikelihoodMarks: View {
    let level: Int

    var body: some View {
        HStack(spacing: 3) {
            ForEach(0..<3, id: \.self) { index in
                Capsule()
                    .fill(index < level ? Herb.violet : Herb.line)
                    .frame(width: 14, height: 6)
            }
        }
        .accessibilityElement()
        .accessibilityLabel(ConfidenceBars.label(level))
    }
}

/// Ergebnis der Diagnose direkt nach den Fotos.
struct DiagnosisResultView: View {
    let image: UIImage
    let diagnosis: Diagnosis
    let isDemo: Bool
    /// Hinweis ganz oben, z. B. wenn ein ergänztes Foto kein neues Ergebnis gebracht hat.
    var note: String?
    /// „Foto ergänzen“: bekommt das neue Foto; `nil`, wenn das hier nicht (mehr) geht.
    let onAddPhoto: ((UIImage) -> Void)?
    let onRetake: () -> Void
    /// Das Ergebnis ist auf dem Bildschirm.
    var onShown: () -> Void = {}
    let onDone: (Bool) -> Void

    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Query private var cases: [DoctorCase]
    @Query private var specimens: [Specimen]

    @State private var doneSteps: Set<Int> = []
    /// Ob die Erinnerung an die Nachkontrolle wirklich kommt (Blattkunde-P5): nie „geplant“ zusagen, wenn Mitteilungen aus sind.
    @State private var promise: Reminders.Promise = .ifAllowed

    @State private var showsCamera = false
    @State private var addedPhoto: UIImage?
    /// Vergebene Fallnummer nach dem Speichern: Ein zweites Tippen legt keinen zweiten Fall an.
    @State private var savedNumber: Int?

    private var nextNumber: Int { savedNumber ?? Ledger.nextNumber(existing: cases.map(\.number)) }

    var body: some View {
        GeometryReader { viewport in
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                // Fallblatt und Nachkontrolle füllen die erste Seite (Blattkunde-D14): „Neu aufnehmen“ beginnt erst unter dem
                // Knopfblock, statt halb darunter zu liegen.
                VStack(alignment: .leading, spacing: 16) {
                if isDemo { DemoMark() }
                if let note {
                    Text(note)
                        .font(HerbFont.text(14))
                        .foregroundStyle(Herb.mute)
                        .fixedSize(horizontal: false, vertical: true)
                }
                CaseSheet(diagnosis: diagnosis, number: nextNumber, date: .now, photo: image, doneSteps: $doneSteps)
                // Hinweis über der Nachkontrolle (Blattkunde-D8), ganz lesbar statt halb unter dem Knopfblock.
                Text(T("doc.disclaimer"))
                    .font(HerbFont.text(12))
                    .foregroundStyle(Herb.mute)
                    .fixedSize(horizontal: false, vertical: true)
                Adaptive(alignment: .firstTextBaseline, spacing: 8) {
                    Text(T("doc.recheck", recheckDate.formatted(.dateTime.day().month(.twoDigits).locale(PlantLanguage.locale))))
                        .font(HerbFont.text(15, weight: .semibold))
                        .foregroundStyle(Herb.ink)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .fixedSize(horizontal: false, vertical: true)
                    switch promise {
                    case .sure: Stamp(text: T("stamp.planned"))
                    case .ifAllowed: Stamp(text: T("stamp.ifallowed"), color: Herb.mute)
                    case .none: Stamp(text: T("stamp.off"), color: Herb.warn)
                    }
                }
                .task { promise = await ReminderAccess.promise() }
                }
                .frame(minHeight: max(0, viewport.size.height - 12 - 16), alignment: .top)
                if onAddPhoto != nil {
                    // Das neue Foto kommt zu den vorhandenen dazu und zählt nicht als weitere Auswertung (Blattkunde-P2).
                    Button { showsCamera = true } label: { Label(T("doc.retake"), systemImage: "camera") }
                        .buttonStyle(OutlineButtonStyle())
                    Text(T("more.add.body"))
                        .font(HerbFont.text(13))
                        .foregroundStyle(Herb.mute)
                        .fixedSize(horizontal: false, vertical: true)
                } else {
                    Button(action: onRetake) { Label(T("doc.again"), systemImage: "camera") }
                        .buttonStyle(OutlineButtonStyle())
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)
            .padding(.bottom, PlantResultView.fadeHeight + 16)
        }
        }
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: 6) {
                Button(action: save) { Label(T("doc.save"), systemImage: "calendar.badge.clock") }
                    .buttonStyle(BlockButtonStyle())
                Button { onDone(false) } label: {
                    Text(T("doc.close"))
                        .font(HerbFont.scaled(15, weight: .medium))
                        .foregroundStyle(Herb.violet)
                        .frame(maxWidth: .infinity, minHeight: 44)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 20)
            .padding(.top, 10)
            .padding(.bottom, 6)
            .bottomBarBackground()
        }
        .herbSheet()
        .onAppear(perform: onShown)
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

    private var recheckDate: Date {
        Calendar.current.date(byAdding: .day, value: diagnosis.recheckDays, to: .now) ?? .now
    }

    private func save() {
        guard savedNumber == nil else { return }
        let number = nextNumber
        savedNumber = number
        let item = DoctorCase(number: number, diagnosis: diagnosis, photo: PhotoStore.jpeg(image))
        item.doneSteps = doneSteps
        context.insert(item)
        try? context.save()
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

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                if let diagnosis = doctorCase.diagnosis {
                    CaseSheet(diagnosis: diagnosis, number: doctorCase.number, date: doctorCase.createdAt,
                              photo: doctorCase.photo.flatMap(UIImage.init(data:)),
                              doneSteps: Binding(get: { doctorCase.doneSteps }, set: { doctorCase.doneSteps = $0; try? context.save() }))
                }
                compare
                if doctorCase.isOpen { openActions } else { closedActions }
                Button(role: .destructive) { confirmDelete = true } label: {
                    Text(T("doc.delete")).font(HerbFont.text(14)).frame(maxWidth: .infinity, minHeight: 44)
                }
                .confirmationDialog(T("doc.delete.confirm"), isPresented: $confirmDelete, titleVisibility: .visible) {
                    Button(T("doc.delete"), role: .destructive, action: delete)
                }
            }
            .padding(20)
        }
        .herbSheet()
        .fullScreenCover(isPresented: $showsCamera) {
            PhotoCapture { image in
                showsCamera = false
                guard let image, let photo = PhotoStore.jpeg(image) else { return }
                doctorCase.addFollowUp(photo: photo)
                try? context.save()
                reschedule()
            }
            .ignoresSafeArea()
        }
    }

    /// Vorher und nachher: das erste Foto und jedes Kontrollfoto, zwei je Reihe.
    @ViewBuilder private var compare: some View {
        let followUps = doctorCase.followUps
        if !followUps.isEmpty {
            VStack(alignment: .leading, spacing: 8) {
                FieldLabel(T("doc.compare"), color: Herb.ink)
                LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                    comparePhoto(doctorCase.photo, date: doctorCase.createdAt)
                    ForEach(followUps.indices, id: \.self) { index in
                        comparePhoto(followUps[index].photo, date: followUps[index].date)
                    }
                }
            }
        }
    }

    @ViewBuilder private var openActions: some View {
        if let recheck = doctorCase.recheckAt {
            let due = doctorCase.isRecheckDue(now: today)
            Text(due ? T("start.case.due") : T("doc.recheck", recheck.formatted(.dateTime.day().month(.twoDigits).locale(PlantLanguage.locale))))
                .font(HerbFont.text(15, weight: .semibold))
                .foregroundStyle(due ? Herb.warn : Herb.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
        Button { showsCamera = true } label: {
            Label(T("doc.followup"), systemImage: "camera")
        }
        .buttonStyle(BlockButtonStyle())
        .accessibilityIdentifier("doc.followup")
        Button {
            doctorCase.closedAt = .now
            try? context.save()
            reschedule()
            Achievements.evaluate(specimens: specimens, cases: cases, badges: badges)
        } label: {
            Label(T("doc.healed"), systemImage: "checkmark")
        }
        .buttonStyle(OutlineButtonStyle())
    }

    @ViewBuilder private var closedActions: some View {
        if let closed = doctorCase.closedAt {
            Text(T("doc.closed.on", closed.formatted(.dateTime.day().month(.twoDigits).year().locale(PlantLanguage.locale))))
                .font(HerbFont.mono(12))
                .foregroundStyle(Herb.mute)
        }
        Button {
            doctorCase.closedAt = nil
            try? context.save()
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
        Reminders.cancel([DoctorCase.reminderID(doctorCase.number)])
        let store = context
        let item = doctorCase
        dismiss()
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(450))
            store.delete(item)
            try? store.save()
        }
    }

    private func comparePhoto(_ data: Data?, date: Date) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Color.clear
                .aspectRatio(3.0 / 4.0, contentMode: .fit)
                .overlay {
                    if let image = data.flatMap(UIImage.init(data:)) { Image(uiImage: image).resizable().scaledToFill() } else { Herb.ochre }
                }
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            Text(date.formatted(.dateTime.day().month(.abbreviated).locale(PlantLanguage.locale)))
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
            onFinish(info[.originalImage] as? UIImage)
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) { onFinish(nil) }
    }
}
