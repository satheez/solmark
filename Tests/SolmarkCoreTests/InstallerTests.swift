import XCTest
@testable import SolmarkCore

/// These run against a throwaway home folder, never the real one.
final class InstallerTests: XCTestCase {
    private var home: URL!
    private var installer: SpellingInstaller!
    private let aff = "SET UTF-8\nTRY அ\n"
    private let dic = HunspellDic(entries: ["மழை", "தமிழ்/A"])

    override func setUpWithError() throws {
        home = FileManager.default.temporaryDirectory
            .appendingPathComponent("solmark-" + UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: home, withIntermediateDirectories: true)
        installer = SpellingInstaller(language: .tamil, home: home)
    }

    override func tearDownWithError() throws {
        try FileManager.default.removeItem(at: home)
    }

    private func read(_ url: URL) throws -> String { try String(contentsOf: url, encoding: .utf8) }

    func testFreshInstall() throws {
        XCTAssertEqual(installer.state(), .notInstalled)
        var personal = PersonalWords()
        personal.add("சதீஸ்")
        let summary = try installer.install(aff: aff, dic: dic, version: "2025.05.10-abc", personal: personal)

        XCTAssertEqual(installer.state(), .installed(version: "2025.05.10-abc"))
        XCTAssertEqual(summary.wordCount, 3)
        XCTAssertNil(summary.backedUpTo)
        XCTAssertEqual(installer.affURL.lastPathComponent, "ta.aff")
        XCTAssertTrue(try read(installer.affURL).hasPrefix(SpellingInstaller.markerPrefix))
        XCTAssertTrue(try read(installer.affURL).contains("\nSET UTF-8\n"))
        XCTAssertEqual(try read(installer.dicURL), "3\nமழை\nதமிழ்/A\nசதீஸ்\n")
        XCTAssertEqual(installer.loadPersonalWords().words, ["சதீஸ்"])
    }

    func testInstallsWithEnglishWords() throws {
        var personal = PersonalWords()
        personal.add("சதீஸ்")
        let summary = try installer.install(aff: aff, dic: dic, version: "v1+en-v2", personal: personal,
                                            english: ["hello", "world", "hello"])
        XCTAssertEqual(installer.state(), .installed(version: "v1+en-v2"))
        XCTAssertEqual(summary.englishWordCount, 2)
        XCTAssertEqual(summary.wordCount, 5)
        XCTAssertEqual(try read(installer.dicURL), "5\nமழை\nதமிழ்/A\nசதீஸ்\nhello\nworld\n")
        let installedAff = try read(installer.affURL)
        XCTAssertTrue(installedAff.contains("\nTRY அesianrt"))
        XCTAssertTrue(installedAff.contains("\nICONV ’ '\n"))
        XCTAssertEqual(installer.loadPersonalWords().words, ["சதீஸ்"], "English words don't go into My Words")
    }

    func testWithoutEnglishTheAffIsUnchanged() throws {
        let summary = try installer.install(aff: aff, dic: dic, version: "v1", personal: PersonalWords())
        XCTAssertEqual(summary.englishWordCount, 0)
        XCTAssertFalse(try read(installer.affURL).contains("ICONV"))
    }

    func testNoContainerCopyWithoutTheContainer() throws {
        let summary = try installer.install(aff: aff, dic: dic, version: "v1", personal: PersonalWords())
        XCTAssertEqual(summary.containerCopy, .notNeeded)
        XCTAssertFalse(FileManager.default.fileExists(atPath: installer.containerSpellingFolder.path))
    }

    func testCopiesIntoTheSpellingContainerAndRemovesIt() throws {
        try FileManager.default.createDirectory(at: installer.appleSpellContainer, withIntermediateDirectories: true)
        let summary = try installer.install(aff: aff, dic: dic, version: "v1", personal: PersonalWords())
        XCTAssertEqual(summary.containerCopy, .copied)
        XCTAssertTrue(installer.hasContainerCopy)
        let copied = installer.containerSpellingFolder.appendingPathComponent("ta.dic")
        XCTAssertEqual(try read(copied), try read(installer.dicURL))

        try installer.remove()
        XCTAssertFalse(FileManager.default.fileExists(atPath: copied.path))
        XCTAssertFalse(installer.hasContainerCopy)
    }

    func testLeavesAnotherDictionaryInTheContainerAlone() throws {
        let folder = installer.containerSpellingFolder
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        try "SET UTF-8\n".write(to: folder.appendingPathComponent("ta.aff"), atomically: true, encoding: .utf8)
        let summary = try installer.install(aff: aff, dic: dic, version: "v1", personal: PersonalWords())
        XCTAssertEqual(summary.containerCopy, .skippedOtherDictionary)
        XCTAssertEqual(try read(folder.appendingPathComponent("ta.aff")), "SET UTF-8\n")
    }

    func testReinstallReplacesItsOwnFiles() throws {
        try installer.install(aff: aff, dic: dic, version: "1", personal: PersonalWords())
        try installer.install(aff: aff, dic: dic, version: "2", personal: PersonalWords())
        XCTAssertEqual(installer.state(), .installed(version: "2"))
        XCTAssertFalse(FileManager.default.fileExists(atPath: installer.backupFolder.path))
    }

    func testAnotherDictionaryIsBackedUpAndPutBack() throws {
        try FileManager.default.createDirectory(at: installer.spellingFolder, withIntermediateDirectories: true)
        try "SET UTF-8\n".write(to: installer.affURL, atomically: true, encoding: .utf8)
        try "1\nவேறு\n".write(to: installer.dicURL, atomically: true, encoding: .utf8)
        XCTAssertEqual(installer.state(), .otherDictionary)

        let summary = try installer.install(aff: aff, dic: dic, version: "1", personal: PersonalWords())
        let backup = try XCTUnwrap(summary.backedUpTo)
        XCTAssertEqual(try read(backup.appendingPathComponent("ta.dic")), "1\nவேறு\n")
        XCTAssertEqual(installer.state(), .installed(version: "1"))

        try installer.remove()
        XCTAssertEqual(installer.state(), .otherDictionary)
        XCTAssertEqual(try read(installer.dicURL), "1\nவேறு\n")
    }

    func testRemoveLeavesOtherDictionariesAlone() throws {
        try FileManager.default.createDirectory(at: installer.spellingFolder, withIntermediateDirectories: true)
        try "1\nவேறு\n".write(to: installer.dicURL, atomically: true, encoding: .utf8)
        try installer.remove()
        XCTAssertEqual(try read(installer.dicURL), "1\nவேறு\n")
    }

    func testRemoveKeepsPersonalWords() throws {
        var personal = PersonalWords()
        personal.add("சதீஸ்")
        try installer.install(aff: aff, dic: dic, version: "1", personal: personal)
        try installer.remove()
        XCTAssertEqual(installer.state(), .notInstalled)
        XCTAssertEqual(installer.loadPersonalWords().words, ["சதீஸ்"])
    }

    func testVersionFromMarker() {
        XCTAssertEqual(SpellingInstaller.version(
            fromMarker: "# Installed by Solmark. Dictionary version 2025.05.10-ab12cd34. Solmark rewrites"),
            "2025.05.10-ab12cd34")
        XCTAssertEqual(SpellingInstaller.version(fromMarker: "# Installed by Solmark."), "unknown")
    }
}
