import XCTest
@testable import PhotoCore

/// Foto-Qualitätsseite (zu dunkel / unscharf): VoiceOver-Ansage aus den sichtbaren Texten, Rückruf an die App optional.
final class PhotoProblemAnnouncementTests: XCTestCase {
    func testAnnouncementIsTheVisibleTitleAndTip() {
        for issue in [PhotoIssue.tooDark, .tooBlurry] {
            let text = PhotoProblemView.announcement(title: issue.title, message: issue.tip)
            XCTAssertTrue(text.contains(issue.title.trimmingCharacters(in: .whitespacesAndNewlines)))
            XCTAssertTrue(text.contains(issue.tip.trimmingCharacters(in: .whitespacesAndNewlines)))
        }
        XCTAssertEqual(PhotoProblemView.announcement(title: "Zu dunkel", message: "Mehr Licht!"), "Zu dunkel. Mehr Licht!")
        XCTAssertEqual(PhotoProblemView.announcement(title: "Zu dunkel", message: " "), "Zu dunkel.")
    }

    func testCallbackIsOptionalAndReceivesTheIssue() {
        XCTAssertNil(ScanFlowConfig(title: "t", tips: [], analyzingSteps: []).onPhotoIssue)
        var seen: [PhotoIssue] = []
        let config = ScanFlowConfig(title: "t", tips: [], analyzingSteps: [], onPhotoIssue: { seen.append($0) })
        config.onPhotoIssue?(.tooBlurry)
        XCTAssertEqual(seen, [.tooBlurry])
    }
}
