import XCTest
@testable import SolmarkCore

final class TamilTextTests: XCTestCase {
    func testNormalisingJoinsSplitVowelSigns() {
        // "கொ" typed as க + ெ + ா (as old PDFs do) and as க + ொ.
        let split = "\u{0B95}\u{0BC6}\u{0BBE}ழும்பு"
        let composed = "\u{0B95}\u{0BCA}ழும்பு"
        XCTAssertNotEqual(split.unicodeScalars.count, composed.unicodeScalars.count)
        XCTAssertEqual(TamilText.normalized(split).unicodeScalars.map(\.value),
                       composed.unicodeScalars.map(\.value))
    }

    func testNormalisingDropsInvisibleCharacters() {
        XCTAssertEqual(TamilText.normalized("\u{FEFF} தமிழ்\u{200B}\n"), "தமிழ்")
    }

    func testIsWord() {
        XCTAssertTrue(TamilText.isWord("தமிழ்"))
        XCTAssertTrue(TamilText.isWord("அ"))
        XCTAssertTrue(TamilText.isWord("கை-வேலை"))
        XCTAssertFalse(TamilText.isWord(""))
        XCTAssertFalse(TamilText.isWord("தமிழ் மொழி"))
        XCTAssertFalse(TamilText.isWord("Tamil"))
        XCTAssertFalse(TamilText.isWord("தமிழ்2"))
        XCTAssertFalse(TamilText.isWord("௧௨"), "Tamil digits aren't words")
        XCTAssertFalse(TamilText.isWord("ுதமிழ்"), "a vowel sign can't start a word")
        XCTAssertFalse(TamilText.isWord("தமிழ்-"))
    }

    func testWordsInMixedText() {
        let text = "நான் Mac-ல் \"தமிழ்\" எழுதுகிறேன், 2026-இல்! கை-வேலை -"
        XCTAssertEqual(TamilText.words(in: text), ["நான்", "ல்", "தமிழ்", "எழுதுகிறேன்", "இல்", "கை-வேலை"])
    }

    func testWordRangesPointIntoTheText() {
        let text = "Hello வணக்கம் world"
        let ranges = TamilText.wordRanges(in: text)
        XCTAssertEqual(ranges.count, 1)
        XCTAssertEqual(String(text[ranges[0]]), "வணக்கம்")
    }

    func testStrayVowelSignIsSkipped() {
        XCTAssertEqual(TamilText.words(in: "a\u{0BBF}மழை"), ["மழை"])
    }
}
