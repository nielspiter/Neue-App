import SwiftUI
import UIKit
import PhotoCore

/// Woran es lag und was als Nächstes hilft (neue Gestaltung). Nur aus dem Ergebnis abgeleitet, getestet.
enum NotConfirmed {
    enum Cause: Equatable {
        /// Ein Satz der Foto-KI, warum die Bilder nicht zu gebrauchen sind (auch: Die App ist erst ab 18).
        case unusable(String)
        case filter, light
        /// Diese Fotos (Nummer ab 1) zeigen für die Foto-KI jemand anderen.
        case different([Int])
        case unclear
    }

    enum Match { case same, different, unclear }

    static func cause(of output: CheckOutput) -> Cause {
        let check = output.verification
        if !output.usable, !output.note.isEmpty { return .unusable(output.note) }
        if check.strongFilter { return .filter }
        if !check.lightOk { return .light }
        let others = check.compared.filter(\.isDifferent).map(\.photo)
        return others.isEmpty ? .unclear : .different(others)
    }

    static func text(_ cause: Cause) -> String {
        switch cause {
        case .unusable(let note): return note
        case .filter: return T("verify.filter.yes")
        case .light: return T("verify.light.bad")
        case .different(let photos): return T("verify.no.different", photos.map(String.init).joined(separator: ", "))
        case .unclear: return T("verify.not.body")
        }
    }

    /// Dieselben drei Hinweise wie vor dem Selfie; der passende steht vorn.
    static func steps(_ cause: Cause) -> [String] {
        switch cause {
        case .light: return ["verify.tip2", "verify.tip1", "verify.tip3"]
        case .filter: return ["verify.tip3", "verify.tip1", "verify.tip2"]
        case .unusable, .different, .unclear: return ["verify.tip1", "verify.tip2", "verify.tip3"]
        }
    }

    /// Foto (Nummer ab 1). Sagt das Ergebnis nichts dazu, ist es unklar.
    static func match(photo: Int, in output: CheckOutput) -> Match {
        guard let item = output.verification.compared.first(where: { $0.photo == photo }) else { return .unclear }
        if item.isSame { return .same }
        return item.isDifferent ? .different : .unclear
    }

    /// Was sonst noch gesagt wurde und nicht schon oben steht: Begründungen der Fotos, die nicht passen, Tipp und Hinweis.
    static func remarks(of output: CheckOutput, unsent: [Int]) -> [String] {
        var out: [String] = output.verification.compared.filter { !$0.isSame && !$0.reason.isEmpty }
            .map { T("verify.photo", $0.photo) + ": " + $0.reason }
        if let note = Verification.note(uncompared: unsent) { out.append(note) }
        if !output.verification.retakeTip.isEmpty { out.append(output.verification.retakeTip) }
        if !output.note.isEmpty, cause(of: output) != .unusable(output.note) { out.append(output.note) }
        return out
    }
}

/// „Noch nicht bestätigt“: ein Satz zur Ursache, welches Foto passt, dann drei Schritte fürs nächste Selfie.
struct NotConfirmedView: View {
    let job: CheckJob
    let output: CheckOutput
    @Environment(\.dynamicTypeSize) private var typeSize

    private static let gap: CGFloat = 16

    var body: some View {
        let cause = NotConfirmed.cause(of: output)
        let remarks = NotConfirmed.remarks(of: output, unsent: job.unsentNumbers)
        VStack(alignment: .leading, spacing: 0) {
            Txt(T("verify.no.title"), .title).padding(.top, 8).accessibilityAddTraits(.isHeader)
            Txt(NotConfirmed.text(cause)).padding(.top, 6)
            faces.padding(.top, 20)
            if !remarks.isEmpty {
                VStack(alignment: .leading, spacing: 6) {
                    ForEach(Array(remarks.enumerated()), id: \.offset) { _, line in Txt(line, .note, Palette.sub) }
                }
                .padding(.top, 16)
            }
            Heading(T("verify.no.how")).padding(.top, 24)
            VStack(alignment: .leading, spacing: 0) {
                ForEach(Array(NotConfirmed.steps(cause).enumerated()), id: \.offset) { index, key in
                    step(index + 1, T(key), isLast: index == 2)
                }
            }
            .padding(.top, 4)
            FootLine(text: T("verify.no.free") + " " + T("verify.footer")).padding(.top, 14)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: Selfie und Fotos

    /// Nebeneinander, bei sehr großer Schrift untereinander mit dem Wort daneben.
    private var faces: some View {
        let isLarge = typeSize.isAccessibilitySize
        let layout = isLarge ? AnyLayout(VStackLayout(alignment: .leading, spacing: 12))
            : AnyLayout(HStackLayout(alignment: .top, spacing: Self.gap))
        let count = CGFloat(job.photos.count + 1)
        let room: CGFloat = Typo.screenWidth - 2 * Palette.margin - Self.gap * (count - 1)
        let size: CGFloat = isLarge ? 84 : min(96, room / count)
        return layout {
            face(job.selfie, title: T("verify.no.selfie"), match: nil, size: size)
            ForEach(Array(job.photos.enumerated()), id: \.offset) { index, image in
                face(image, title: T("verify.photo", index + 1), match: NotConfirmed.match(photo: index + 1, in: output), size: size)
            }
        }
    }

    private func face(_ image: UIImage?, title: String, match: NotConfirmed.Match?, size: CGFloat) -> some View {
        let isLarge = typeSize.isAccessibilitySize
        let layout = isLarge ? AnyLayout(HStackLayout(alignment: .center, spacing: 14)) : AnyLayout(VStackLayout(spacing: 6))
        let inset: CGFloat = isLarge ? size + 54 : Typo.screenWidth - size
        return layout {
            picture(image, size: size)
                .overlay(alignment: .bottomTrailing) { if let match { badge(match) } }
                .accessibilityHidden(true)
            VStack(alignment: isLarge ? .leading : .center, spacing: 1) {
                Txt(title, .note, weight: .semibold, inset: inset)
                if let match { Txt(Self.word(match), .note, Palette.sub, inset: inset) }
            }
            .multilineTextAlignment(isLarge ? .leading : .center)
        }
        .frame(width: isLarge ? nil : size)
        .accessibilityElement(children: .combine)
    }

    private func picture(_ image: UIImage?, size: CGFloat) -> some View {
        Palette.soft
            .overlay(alignment: .top) {
                if let image { Image(uiImage: image).resizable().scaledToFill() }
            }
            .overlay {
                if image == nil { Image(systemName: "person").font(.system(size: size * 0.34)).foregroundStyle(Palette.accent) }
            }
            .frame(width: size, height: size)
            .clipShape(Circle())
    }

    private func badge(_ match: NotConfirmed.Match) -> some View {
        Image(systemName: Self.symbol(match))
            .font(.system(size: 12, weight: .bold))
            .foregroundStyle(Palette.paper)
            .frame(width: 24, height: 24)
            .background(match == .same ? Palette.accent : Palette.sub, in: Circle())
            .padding(3)
            .background(Palette.paper, in: Circle())
    }

    private static func symbol(_ match: NotConfirmed.Match) -> String {
        switch match {
        case .same: return "checkmark"
        case .different: return "xmark"
        case .unclear: return "minus"
        }
    }

    private static func word(_ match: NotConfirmed.Match) -> String {
        switch match {
        case .same: return T("verify.no.same")
        case .different: return T("verify.no.other")
        case .unclear: return T("verify.no.unclear")
        }
    }

    // MARK: Schritte

    private func step(_ number: Int, _ text: String, isLast: Bool) -> some View {
        VStack(spacing: 0) {
            HStack(alignment: .center, spacing: 12) {
                Text("\(number)")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Palette.accent)
                    .frame(width: 26, height: 26)
                    .background(Palette.soft, in: Circle())
                    .accessibilityHidden(true)
                Txt(text, inset: 80).frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.vertical, 10)
            if !isLast { Hair() }
        }
    }
}

#if DEBUG
extension DemoCheck {
    /// `-shotNotConfirmed YES`: Beispiel für „Noch nicht bestätigt“, nur für Bildschirmfotos.
    static var notConfirmed: CheckOutput {
        CheckOutput(mode: "verify", usable: true,
                    verification: .init(status: "not_confirmed", confidence: .low, compared: [
                        .init(photo: 1, match: "same_person", reason: T("demo.reason.same")),
                        .init(photo: 2, match: "not_compared", reason: T("demo.reason.small"))
                    ], strongFilter: false, lightOk: false, retakeTip: ""),
                    photoAdvice: [], note: "")
    }
}
#endif
