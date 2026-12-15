import SwiftUI

/// Eine Runde Fragen: Tagesetappe, Thema, gemerkte Fragen, Fragen zu einem Schild (Übung mit Erklärung)
/// oder Übungsprüfung (ohne Rückmeldung bis zur Abgabe, mit Zeit).
/// Aufbau Frage-Bildschirm Platz 1 (entwuerfe: frage-V3): Szene randlos oben, Antworten als A/B/C-Blöcke,
/// Fehlerpunkte links unten, „Prüfen“ rechts unten.
struct QuizView: View {
    enum Mode: Equatable { case practice(title: String), exam }

    let mode: Mode
    let questions: [Question]
    /// Antworten zählen für den Fortschritt der Tagesetappe (Heute: „noch N Fragen“).
    var countsForLeg = false
    var onFinish: (_ wrong: [Question]) -> Void

    @Environment(LearningStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var index = 0
    @State private var selected: Set<Int> = []
    @State private var numberText = ""
    @State private var checked = false
    @State private var wrong: [Question] = []
    @State private var examAnswers: [String: Bool] = [:]
    @State private var start = Date()
    @State private var confirmQuit = false
    @State private var confirmSubmit = false
    @State private var showFull = false

    private var q: Question? { questions.indices.contains(index) ? questions[index] : nil }
    private var isExam: Bool { mode == .exam }

    var body: some View {
        VStack(spacing: 0) {
            if let q {
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        scene(q)
                        VStack(alignment: .leading, spacing: 14) {
                            Text(q.text)
                                .font(AppFont.head(24, relativeTo: .title2))
                                .foregroundStyle(Palette.ink)
                                .fixedSize(horizontal: false, vertical: true)
                                .accessibilityAddTraits(.isHeader)
                            Text(q.isNumber ? T("quiz.enterNumber") : T("quiz.tapAll"))
                                .font(AppFont.small).foregroundStyle(Palette.muted)
                            if q.isNumber { numberField(q) } else { answers(q) }
                            if checked && !isExam { feedback(q) }
                        }
                        .padding(.horizontal, 16)
                        .padding(.top, 16)
                        .padding(.bottom, 24)
                    }
                }
                footer(q)
            }
        }
        .asphalt()
        .confirmationDialog(T("quiz.quit.title"), isPresented: $confirmQuit, titleVisibility: .visible) {
            Button(T("quiz.quit.yes"), role: .destructive) { dismiss() }
            Button(T("common.cancel"), role: .cancel) {}
        }
        // Abgabe-Sperre (SOLL 9c): Abgeben erst nach der letzten Frage und nur mit Bestätigung, wie in der echten Prüfung.
        .confirmationDialog(T("quiz.submit.title"), isPresented: $confirmSubmit, titleVisibility: .visible) {
            Button(T("quiz.submitExam")) { if let q { submitExam(q) } }
            Button(T("common.cancel"), role: .cancel) {}
        } message: {
            Text(T("quiz.submit.msg", questions.count))
        }
    }

    // MARK: Teile

    private func scene(_ q: Question) -> some View {
        ZStack(alignment: .topLeading) {
            RoadScene(sign: q.sign)
                .frame(height: 250)
                .frame(maxWidth: .infinity)
            HStack(spacing: 8) {
                Button { confirmQuit = true } label: {
                    Image(systemName: "xmark").font(.system(size: 17, weight: .bold))
                        .frame(width: 44, height: 44).background(Palette.bg.opacity(0.85))
                }
                .buttonStyle(.plain)
                .foregroundStyle(Palette.ink)
                .accessibilityLabel(T("quiz.quit.title"))
                TimelineView(.periodic(from: .now, by: 1)) { _ in
                    Text("\(index + 1) / \(questions.count) · \(isExam ? examClock : T(q.topic.titleKey))")
                        .font(AppFont.smallBold).foregroundStyle(Palette.ink)
                        .padding(.horizontal, 10).frame(minHeight: 30)
                        .background(Palette.bg.opacity(0.85))
                }
                Spacer()
                if !isExam {
                    Button { store.toggleFlag(q) } label: {
                        Image(systemName: store.state(q.id).flagged ? "bookmark.fill" : "bookmark")
                            .font(.system(size: 17, weight: .bold))
                            .frame(width: 44, height: 44).background(Palette.bg.opacity(0.85))
                    }
                    .buttonStyle(.plain)
                    .foregroundStyle(Palette.accent)
                    .accessibilityLabel(T("quiz.flag"))
                }
            }
            .padding(12)
        }
        .overlay(alignment: .bottom) { Rectangle().fill(Palette.marker).frame(height: 3) }
    }

    private var examClock: String {
        let left = max(0, ExamRules.minutes * 60 - Int(Date().timeIntervalSince(start)))
        return T("quiz.minutesLeft", left / 60)
    }

    private func answers(_ q: Question) -> some View {
        VStack(spacing: 10) {
            ForEach(Array(q.answers.enumerated()), id: \.offset) { i, a in
                let on = selected.contains(i)
                let tone: Color? = checked && !isExam ? (a.correct ? Palette.ok : (on ? Palette.bad : nil)) : nil
                Button {
                    guard !checked || isExam else { return }
                    Haptic.tap()
                    if on { selected.remove(i) } else { selected.insert(i) }
                } label: {
                    HStack(spacing: 0) {
                        Text(["A", "B", "C"][min(i, 2)])
                            .font(AppFont.head(22, relativeTo: .title3))
                            .frame(width: 52)
                            .frame(maxHeight: .infinity)
                            .foregroundStyle(on ? Palette.onAccent : Palette.ink)
                            .background(on ? Palette.accent : Palette.card)
                        Text(a.text)
                            .font(AppFont.body)
                            .foregroundStyle(Palette.ink)
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.horizontal, 14).padding(.vertical, 12)
                        Spacer(minLength: 0)
                    }
                    .frame(minHeight: 58)
                    .overlay(RoundedRectangle(cornerRadius: Radius.small).stroke(tone ?? (on ? Palette.ink : Palette.line), lineWidth: tone == nil ? (on ? 2 : 1) : 3))
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(on ? .isSelected : [])
            }
        }
    }

    private func numberField(_ q: Question) -> some View {
        HStack(spacing: 10) {
            TextField("0", text: $numberText)
                .keyboardType(.decimalPad)
                .font(AppFont.head(34))
                .foregroundStyle(Palette.ink)
                .padding(.horizontal, 14)
                .frame(minHeight: 62)
                .overlay(RoundedRectangle(cornerRadius: Radius.small).stroke(Palette.ink, lineWidth: 2))
                .disabled(checked && !isExam)
            if let unit = q.unit { Text(unit).font(AppFont.head(24)).foregroundStyle(Palette.muted) }
        }
    }

    private func feedback(_ q: Question) -> some View {
        let right = isRight(q)
        return VStack(alignment: .leading, spacing: 6) {
            Text(right ? T("quiz.right") : T("quiz.wrong"))
                .font(AppFont.head(22)).foregroundStyle(right ? Palette.ok : Palette.bad)
            if q.isNumber, !right, let n = q.number {
                Text(T("quiz.correctNumber", n.formatted(.number.locale(AppLang.locale)), q.unit ?? ""))
                    .font(AppFont.bodyBold).foregroundStyle(Palette.ink)
            }
            // Kurz-Tipp vor der ausführlichen Erklärung (SOLL 9c): erster Satz, Rest auf Wunsch.
            let parts = Self.split(q.explanation)
            Text(T("quiz.tip")).font(AppFont.smallBold).foregroundStyle(Palette.muted)
            Text(parts.tip).font(AppFont.bodyBold).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true)
            if !parts.rest.isEmpty {
                if showFull {
                    Text(parts.rest).font(AppFont.body).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true)
                } else {
                    Button(T("quiz.more")) { showFull = true }
                        .font(AppFont.smallBold).foregroundStyle(Palette.ink).underline()
                        .frame(minHeight: 44)
                        .buttonStyle(.plain)
                }
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Palette.card)
        .overlay(alignment: .leading) { Rectangle().fill(right ? Palette.ok : Palette.bad).frame(width: 4) }
    }

    private func footer(_ q: Question) -> some View {
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 0) {
                Text("\(q.points)").font(AppFont.head(22)).foregroundStyle(Palette.ink)
                + Text(" " + T("quiz.points")).font(AppFont.small).foregroundStyle(Palette.ink)
                Text(T("quiz.atStake")).font(AppFont.small).foregroundStyle(Palette.muted)
            }
            .accessibilityElement(children: .combine)
            Spacer(minLength: 8)
            LaneButton(title: buttonTitle) { advance(q) }
                .frame(maxWidth: 220)
                .disabled(!hasInput(q))
                .opacity(hasInput(q) ? 1 : 0.45)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(Palette.bg)
        .overlay(alignment: .top) { Rectangle().fill(Palette.line).frame(height: 1) }
    }

    private var buttonTitle: String {
        if isExam { return index + 1 == questions.count ? T("quiz.submitExam") : T("quiz.next") }
        return checked ? (index + 1 == questions.count ? T("quiz.finish") : T("quiz.next")) : T("quiz.check")
    }

    // MARK: Ablauf

    private func hasInput(_ q: Question) -> Bool {
        q.isNumber ? !numberText.trimmingCharacters(in: .whitespaces).isEmpty : !selected.isEmpty
    }

    private func parsedNumber() -> Double? {
        Double(numberText.replacingOccurrences(of: ",", with: ".").trimmingCharacters(in: .whitespaces))
    }

    private func isRight(_ q: Question) -> Bool {
        q.isNumber ? q.isCorrect(number: parsedNumber()) : q.isCorrect(selected: selected)
    }

    /// Teilt eine Erklärung in den ersten Satz (Kurz-Tipp) und den Rest.
    static func split(_ text: String) -> (tip: String, rest: String) {
        let t = text.trimmingCharacters(in: .whitespacesAndNewlines)
        var i = t.startIndex
        while i < t.endIndex {
            let c = t[i]
            let n = t.index(after: i)
            if ".!?".contains(c), n < t.endIndex, t[n] == " " {
                // Abkürzungen wie „z. B.“, „Abs.“, „Nr.“ und Zahlen wie „3.“ sind kein Satzende.
                let word = (t[t.startIndex..<i].split(separator: " ").last.map(String.init) ?? "")
                    .trimmingCharacters(in: .punctuationCharacters)
                let abbreviations: Set<String> = ["Abs", "Nr", "bzw", "ggf", "inkl", "ca", "usw", "Kl", "vgl", "etc", "Art", "Anl"]
                if word.count >= 2, !abbreviations.contains(word), !word.allSatisfy(\.isNumber) {
                    return (String(t[...i]), String(t[n...]).trimmingCharacters(in: .whitespaces))
                }
            }
            i = n
        }
        return (t, "")
    }

    private func submitExam(_ q: Question) {
        examAnswers[q.id] = isRight(q)
        if !isRight(q) { wrong.append(q) }
        next()
    }

    private func advance(_ q: Question) {
        if isExam {
            if index + 1 == questions.count { confirmSubmit = true; return }
            examAnswers[q.id] = isRight(q)
            if !isRight(q) { wrong.append(q) }
            next()
            return
        }
        if !checked {
            let right = isRight(q)
            store.record(q, correct: right, leg: countsForLeg)
            if !right { wrong.append(q) }
            Haptic.result(right)
            checked = true
        } else {
            next()
        }
    }

    private func next() {
        if index + 1 < questions.count {
            index += 1; selected = []; numberText = ""; checked = false; showFull = false
        } else {
            onFinish(wrong)
        }
    }
}

/// Gezeichnete Verkehrsszene: Fahrbahn in Fluchtperspektive mit Leitlinie; zeigt die Frage ein Zeichen, steht es am Rand.
struct RoadScene: View {
    let sign: String?
    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width, h = geo.size.height
            ZStack {
                Rectangle().fill(Palette.card)
                Path { p in
                    p.move(to: CGPoint(x: w * 0.42, y: 0)); p.addLine(to: CGPoint(x: w * 0.58, y: 0))
                    p.addLine(to: CGPoint(x: w * 1.05, y: h)); p.addLine(to: CGPoint(x: -w * 0.05, y: h)); p.closeSubpath()
                }
                .fill(Palette.newLane)
                Path { p in p.move(to: CGPoint(x: w / 2, y: 0)); p.addLine(to: CGPoint(x: w / 2, y: h)) }
                    .stroke(Palette.ink, style: StrokeStyle(lineWidth: 5, dash: [22, 16]))
                if let sign {
                    VStack(spacing: 0) {
                        SignView(number: sign, size: min(h * 0.55, 150))
                        Rectangle().fill(Palette.muted).frame(width: 6, height: h * 0.25)
                    }
                    .position(x: w * 0.74, y: h * 0.48)
                } else {
                    Capsule().fill(Palette.accent).frame(width: w * 0.5, height: 26).position(x: w / 2, y: h + 4)
                }
            }
            .clipped()
        }
        .accessibilityHidden(sign == nil)
    }
}
