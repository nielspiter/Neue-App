import SwiftUI
import SwiftData
import PhotoCore

/// Reiter „Doktor“: offene und abgeschlossene Fälle, neuer Fall.
struct DoctorView: View {
    let onNewCase: () -> Void
    @Query(sort: \DoctorCase.createdAt, order: .reverse) private var cases: [DoctorCase]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text(T("doc.title"))
                        .font(HerbFont.name(32, relativeTo: .largeTitle))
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
        }
    }
}

struct CaseList: View {
    let cases: [DoctorCase]

    var body: some View {
        VStack(spacing: 0) {
            ForEach(cases) { item in
                NavigationLink {
                    CaseDetailView(doctorCase: item)
                } label: {
                    HStack(alignment: .top, spacing: 12) {
                        SpecimenThumb(photo: item.photo, size: 46)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(T("doc.case.number", String(format: "%02d", item.number), item.createdAt.formatted(.dateTime.day().month(.twoDigits).locale(PlantLanguage.locale))))
                                .font(HerbFont.mono(11))
                                .foregroundStyle(Herb.violet)
                            Text(item.diagnosis?.problem ?? "")
                                .font(HerbFont.text(15, weight: .semibold))
                                .foregroundStyle(Herb.ink)
                                .multilineTextAlignment(.leading)
                            Text(item.diagnosis?.plantName ?? "")
                                .font(HerbFont.text(13))
                                .foregroundStyle(Herb.mute)
                        }
                        Spacer()
                        Stamp(text: item.isOpen ? T("stamp.open") : T("stamp.closed"), color: item.isOpen ? Herb.violet : Herb.mute)
                    }
                    .padding(.vertical, 10)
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
                Text(T("doc.case.header", String(format: "%02d", number), diagnosis.plantName,
                       date.formatted(.dateTime.day().month(.twoDigits).locale(PlantLanguage.locale))))
                    .font(HerbFont.mono(11))
                    .foregroundStyle(Herb.violet)
                Text(diagnosis.problem)
                    .font(HerbFont.name(26, relativeTo: .title))
                    .foregroundStyle(Herb.ink)
                    .accessibilityAddTraits(.isHeader)
            }
            HStack(alignment: .top, spacing: 14) {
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
                        .font(.system(size: 24, weight: .semibold))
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
                            Text(T("doc.more.causes", diagnosis.causes.count - 1))
                                .font(.system(size: 15, weight: .medium))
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
                                    .font(.system(size: 15))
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
            HStack(alignment: .firstTextBaseline) {
                Text(cause.title).font(.system(size: 16, weight: .semibold))
                Spacer()
                LikelihoodMarks(level: cause.level)
            }
            Text(T("doc.check", cause.check))
                .font(.system(size: 14))
                .foregroundStyle(Herb.mute)
                .fixedSize(horizontal: false, vertical: true)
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
        .accessibilityLabel(ConfidenceBars.label(level))
    }
}

/// Ergebnis der Diagnose direkt nach den Fotos.
struct DiagnosisResultView: View {
    let image: UIImage
    let diagnosis: Diagnosis
    let isDemo: Bool
    let onRetake: () -> Void
    let onDone: (Bool) -> Void

    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Query private var cases: [DoctorCase]
    @Query private var specimens: [Specimen]

    @State private var doneSteps: Set<Int> = []
    /// Ob die Erinnerung an die Nachkontrolle wirklich kommt (Blattkunde-P5): nie „geplant“ zusagen, wenn Mitteilungen aus sind.
    @State private var promise: Reminders.Promise = .ifAllowed

    private var nextNumber: Int { Ledger.nextNumber(existing: cases.map(\.number)) }

    var body: some View {
        GeometryReader { viewport in
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                // Fallblatt und Nachkontrolle füllen die erste Seite (Blattkunde-D14): „Neu aufnehmen“ beginnt erst unter dem
                // Knopfblock, statt halb darunter zu liegen.
                VStack(alignment: .leading, spacing: 16) {
                if isDemo { DemoMark() }
                CaseSheet(diagnosis: diagnosis, number: nextNumber, date: .now, photo: image, doneSteps: $doneSteps)
                // Hinweis über der Nachkontrolle (Blattkunde-D8), ganz lesbar statt halb unter dem Knopfblock.
                Text(T("doc.disclaimer"))
                    .font(HerbFont.text(12, relativeTo: .caption))
                    .foregroundStyle(Herb.mute)
                    .fixedSize(horizontal: false, vertical: true)
                HStack(alignment: .firstTextBaseline) {
                    Text(T("doc.recheck", recheckDate.formatted(.dateTime.day().month(.twoDigits).locale(PlantLanguage.locale))))
                        .font(HerbFont.text(15, weight: .semibold))
                        .foregroundStyle(Herb.ink)
                    Spacer()
                    switch promise {
                    case .sure: Stamp(text: T("stamp.planned"))
                    case .ifAllowed: Stamp(text: T("stamp.ifallowed"), color: Herb.mute)
                    case .none: Stamp(text: T("stamp.off"), color: Herb.warn)
                    }
                }
                .task { promise = await ReminderAccess.promise() }
                }
                .frame(minHeight: max(0, viewport.size.height - 12 - 16), alignment: .top)
                Button(action: onRetake) {
                    Label(T("doc.retake"), systemImage: "camera")
                }
                .buttonStyle(OutlineButtonStyle())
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
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(Herb.violet)
                        .frame(maxWidth: .infinity, minHeight: 36)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 20)
            .padding(.top, 10)
            .padding(.bottom, 6)
            .bottomBarBackground()
        }
        .herbSheet()
    }

    private var recheckDate: Date {
        Calendar.current.date(byAdding: .day, value: diagnosis.recheckDays, to: .now) ?? .now
    }

    private func save() {
        let item = DoctorCase(number: nextNumber, diagnosis: diagnosis, photo: PhotoStore.jpeg(image))
        item.doneSteps = doneSteps
        context.insert(item)
        try? context.save()
        Achievements.evaluate(specimens: specimens, cases: cases + [item], badges: badges)
        let number = item.number
        let plant = diagnosis.plantName
        let days = diagnosis.recheckDays
        Task {
            if await Reminders.requestPermission() {
                await Reminders.scheduleOnce(id: "pflanzen.recheck.\(number)", afterDays: days, hour: 18,
                                             title: AppRecipe.displayName, body: T("rem.recheck", plant))
            }
        }
        onDone(true)
    }
}

/// Gespeicherter Fall: Fallblatt, Kontrollfoto (vorher/nachher), Fall schließen.
struct CaseDetailView: View {
    @Bindable var doctorCase: DoctorCase
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @Query private var cases: [DoctorCase]
    @Query private var specimens: [Specimen]
    @State private var showsCamera = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                if let diagnosis = doctorCase.diagnosis {
                    CaseSheet(diagnosis: diagnosis, number: doctorCase.number, date: doctorCase.createdAt,
                              photo: doctorCase.photo.flatMap(UIImage.init(data:)),
                              doneSteps: Binding(get: { doctorCase.doneSteps }, set: { doctorCase.doneSteps = $0; try? context.save() }))
                }
                if let followUp = doctorCase.followUpPhoto.flatMap(UIImage.init(data:)) {
                    VStack(alignment: .leading, spacing: 8) {
                        FieldLabel(T("doc.compare"), color: Herb.ink)
                        HStack(spacing: 12) {
                            comparePhoto(doctorCase.photo.flatMap(UIImage.init(data:)), date: doctorCase.createdAt)
                            comparePhoto(followUp, date: doctorCase.followUpAt ?? .now)
                        }
                    }
                }
                if doctorCase.isOpen {
                    if let recheck = doctorCase.recheckAt {
                        Text(T("doc.recheck", recheck.formatted(.dateTime.day().month(.twoDigits).locale(PlantLanguage.locale))))
                            .font(HerbFont.text(15, weight: .semibold))
                            .foregroundStyle(Herb.ink)
                    }
                    Button { showsCamera = true } label: {
                        Label(T("doc.followup"), systemImage: "camera")
                    }
                    .buttonStyle(BlockButtonStyle())
                    .accessibilityIdentifier("doc.followup")
                    Button {
                        doctorCase.closedAt = .now
                        try? context.save()
                        Reminders.cancel(["pflanzen.recheck.\(doctorCase.number)"])
                        Achievements.evaluate(specimens: specimens, cases: cases, badges: badges)
                    } label: {
                        Label(T("doc.healed"), systemImage: "checkmark")
                    }
                    .buttonStyle(OutlineButtonStyle())
                } else if let closed = doctorCase.closedAt {
                    Text(T("doc.closed.on", closed.formatted(.dateTime.day().month(.twoDigits).year().locale(PlantLanguage.locale))))
                        .font(HerbFont.mono(12))
                        .foregroundStyle(Herb.mute)
                }
            }
            .padding(20)
        }
        .herbSheet()
        .fullScreenCover(isPresented: $showsCamera) {
            PhotoCapture { image in
                showsCamera = false
                guard let image else { return }
                doctorCase.followUpPhoto = PhotoStore.jpeg(image)
                doctorCase.followUpAt = .now
                try? context.save()
            }
            .ignoresSafeArea()
        }
    }

    private func comparePhoto(_ image: UIImage?, date: Date) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Color.clear
                .aspectRatio(3.0 / 4.0, contentMode: .fit)
                .overlay {
                    if let image { Image(uiImage: image).resizable().scaledToFill() } else { Herb.ochre }
                }
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            Text(date.formatted(.dateTime.day().month(.abbreviated).locale(PlantLanguage.locale)))
                .font(.system(size: 13)).foregroundStyle(Herb.mute)
        }
        .frame(maxWidth: .infinity)
    }
}

/// Einfache Aufnahme für das Kontrollfoto: Kamera, ohne Kamera (Simulator) die Fotomediathek. Nichts verlässt das Gerät.
struct PhotoCapture: UIViewControllerRepresentable {
    let onFinish: (UIImage?) -> Void

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = UIImagePickerController.isSourceTypeAvailable(.camera) ? .camera : .photoLibrary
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
