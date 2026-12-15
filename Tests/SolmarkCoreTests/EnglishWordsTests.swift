import XCTest
@testable import SolmarkCore

final class EnglishWordsTests: XCTestCase {
    func testReadsTheList() {
        XCTAssertEqual(EnglishWords.words(fromList: "# comment\nhello\n\n  world \ndon't\n"),
                       ["hello", "world", "don't"])
    }

    func testAddsLatinLettersToTryAndCurlyApostrophes() {
        let aff = EnglishWords.aff(addingEnglishTo: "SET UTF-8\nTRY அஆe\nREP 0\n")
        let lines = aff.components(separatedBy: "\n")
        XCTAssertEqual(lines[0], "SET UTF-8")
        XCTAssertEqual(lines[1], "ICONV 1")
        XCTAssertEqual(lines[2], "ICONV ’ '")
        XCTAssertTrue(lines[3].hasPrefix("TRY அஆe"))
        XCTAssertTrue(lines[3].contains("s") && lines[3].contains("Q") && lines[3].contains("'"))
        XCTAssertEqual(lines[3].filter { $0 == "e" }.count, 1, "letters already there aren't repeated")
        XCTAssertEqual(lines[4], "REP 0")
    }

    func testAddsATryLineWhenThereIsNone() {
        let aff = EnglishWords.aff(addingEnglishTo: "SET UTF-8\nICONV 1\nICONV x y\n")
        XCTAssertEqual(aff.components(separatedBy: "\n")[1], "TRY " + EnglishWords.tryLetters)
        XCTAssertEqual(aff.components(separatedBy: "ICONV 1").count, 2, "an existing ICONV is left alone")
    }

    func testCombinedVersion() {
        XCTAssertEqual(EnglishWords.combinedVersion(tamil: "2025.05.10-ab", english: "2020.12.07-cd"),
                       "2025.05.10-ab+en-2020.12.07-cd")
    }
}
