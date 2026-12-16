import XCTest
@testable import SolmarkCore

final class WordListTests: XCTestCase {
    func testReadsDicIgnoringCountAndByteOrderMarks() {
        let dic = HunspellDic(text: "\u{FEFF}3\n\u{FEFF}அவ/TN\nமழை\n\nதமிழ்\n")
        XCTAssertEqual(dic.entries, ["அவ/TN", "மழை", "தமிழ்"])
        XCTAssertEqual(dic.stems, ["அவ", "மழை", "தமிழ்"])
    }

    func testWritesTheRealCount() {
        let dic = HunspellDic(text: "10\nமழை\nதமிழ்\n")
        XCTAssertEqual(dic.text, "2\nமழை\nதமிழ்\n")
    }

    func testAddingSkipsWordsAlreadyThere() {
        var dic = HunspellDic(entries: ["அவ/TN", "மழை"])
        let added = dic.add(["மழை", "அவ", "சொல்மார்க்", "சொல்மார்க்"])
        XCTAssertEqual(added, ["சொல்மார்க்"])
        XCTAssertEqual(dic.entries, ["அவ/TN", "மழை", "சொல்மார்க்"])
    }

    func testPersonalWords() {
        var words = PersonalWords()
        XCTAssertEqual(words.add("  சதீஸ் "), .added("சதீஸ்"))
        XCTAssertEqual(words.add("சதீஸ்"), .alreadyAdded("சதீஸ்"))
        // English names and words are accepted too, since English can be checked with Tamil.
        XCTAssertEqual(words.add("Satheez"), .added("Satheez"))
        XCTAssertEqual(words.add("don't"), .added("don't"))
        XCTAssertEqual(words.add("abc123"), .notATamilWord)
        XCTAssertEqual(words.add("-abc"), .notATamilWord)
        XCTAssertEqual(words.add("இரண்டு சொல்"), .notATamilWord)
        XCTAssertEqual(Set(words.words), ["சதீஸ்", "Satheez", "don't"])
        for word in ["சதீஸ்", "Satheez", "don't"] { words.remove(word) }
        XCTAssertEqual(words.words, [])
    }

    func testPersonalWordsFileRoundTrip() {
        var words = PersonalWords()
        words.add("யாழ்ப்பாணம்")
        words.add("ஒலைமார்க்")
        let read = PersonalWords(fileText: words.fileText)
        XCTAssertEqual(read, words)
        XCTAssertTrue(words.fileText.hasPrefix("#"))
    }
}
