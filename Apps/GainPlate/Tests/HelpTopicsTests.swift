import XCTest
@testable import GainPlate

/// D61: Jeder Themen-Knopf findet mindestens einen Artikel.
final class HelpTopicsTests: XCTestCase {
    func testEveryTopicFindsArticles() {
        for topic in HelpTopics.all {
            XCTAssertFalse(HelpCenter.search(topic.word, plan: nil).isEmpty, topic.word)
        }
    }
}
