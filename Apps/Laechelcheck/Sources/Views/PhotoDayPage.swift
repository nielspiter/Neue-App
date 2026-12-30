import SwiftUI
import PhotoCore

/// Das Ergebnis, sobald der Aufnahmetag feststeht. Ein Foto ohne bekannten Tag zählt nie still als heutiges.
struct DatedResult: View {
    let scan: ScanResult<SmileAnalysis>
    let photoDay: PhotoDay
    /// `true` = das Foto liegt jetzt im Verlauf.
    let onDone: (Bool) -> Void

    /// Das Beispielfoto der Bildschirmfotos ist von heute, außer die Frage selbst soll fotografiert werden (`-shotAskDay YES`).
    private var origin: PhotoDay.Origin {
        scan.isDemo && photoDay.origin == .unknown && !UserDefaults.standard.bool(forKey: "shotAskDay") ? .today : photoDay.origin
    }

    var body: some View {
        switch origin {
        case .unknown: PhotoDayPage(image: scan.image, onChoose: { photoDay.set($0) }, onClose: { onDone(false) })
        case .today: ShadeResultView(scan: scan, libraryDay: nil, onDone: onDone)
        case .day(let date): ShadeResultView(scan: scan, libraryDay: date, onDone: onDone)
        }
    }
}

/// Fragt nach dem Aufnahmetag. Der Knopf nennt den gewählten Tag, damit „heute“ eine Antwort ist und keine Annahme.
struct PhotoDayPage: View {
    let image: UIImage
    let onChoose: (Date) -> Void
    let onClose: () -> Void
    @State private var day = Date.now
    @State private var asksDiscard = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                TitleText(T("photoday.title")).padding(.trailing, 56)
                Text(T("photoday.detail")).font(.body).foregroundStyle(Smile.mute).fixedSize(horizontal: false, vertical: true)
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: .infinity, maxHeight: 200)
                    .accessibilityLabel(T("result.photo.a11y"))
                DatePicker(T("photoday.title"), selection: $day, in: (PhotoDay.oldest() ?? .distantPast)...Date.now, displayedComponents: .date)
                    .datePickerStyle(.graphical)
                    .labelsHidden()
                    .tint(Smile.accent)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, Smile.margin)
            .padding(.top, 14)
            .padding(.bottom, 24)
        }
        .background(Smile.page.ignoresSafeArea())
        .overlay(alignment: .topTrailing) {
            RoundButton(symbol: "xmark", label: T("common.close"), isBar: true) { asksDiscard = true }
                .padding(.trailing, Smile.margin)
                .padding(.top, 8)
        }
        .bottomActions(isShown: true) { Button(Self.answer(day)) { onChoose(day) }.buttonStyle(PillStyle()) }
        // Die Auswertung ist schon gemacht: Ein Tipp daneben darf sie nicht wegwerfen.
        .confirmationDialog(T("result.close.title"), isPresented: $asksDiscard, titleVisibility: .visible) {
            Button(T("result.close.discard"), role: .destructive, action: onClose)
        }
    }

    static func answer(_ day: Date, calendar: Calendar = TextLanguage.calendar) -> String {
        calendar.isDateInToday(day) ? T("photoday.today") : T("photoday.use", day.inTextLanguage())
    }
}
