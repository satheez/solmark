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

/// Checking Tamil and English together.
final class ExtraLanguageTests: XCTestCase {
    private var home: URL!
    private var installer: SpellingInstaller!

    override func setUpWithError() throws {
        home = FileManager.default.temporaryDirectory
            .appendingPathComponent("solmark-" + UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: home, withIntermediateDirectories: true)
        installer = SpellingInstaller(language: .tamil, home: home)
    }

    override func tearDownWithError() throws {
        try FileManager.default.removeItem(at: home)
    }

    func testEnglishWordsAreAddedWithoutFlags() throws {
        let dic = HunspellDic(entries: ["மழை", "தமிழ்/A"])
        let version = ExtraLanguage.combinedVersion(tamil: "2025.05.10-abc", extras: [.englishGB, .englishUS])
        let summary = try installer.install(
            aff: "SET UTF-8\nTRY அ\n", dic: dic, version: version, personal: PersonalWords(),
            extraWords: ["hello", "colour", "மழை"], extraTryCharacters: "ea")

        XCTAssertEqual(version, "2025.05.10-abc+en_US+en_GB")
        XCTAssertEqual(installer.state(), .installed(version: version))
        // மழை is already there, so it isn't added twice.
        XCTAssertEqual(summary.wordCount, 4)
        let dicText = try String(contentsOf: installer.dicURL, encoding: .utf8)
        XCTAssertEqual(dicText, "4\nமழை\nதமிழ்/A\nhello\ncolour\n")
        let affText = try String(contentsOf: installer.affURL, encoding: .utf8)
        XCTAssertTrue(affText.contains("\nTRY அea\n"))
    }

    func testTryLineIsAddedWhenMissing() {
        XCTAssertEqual(SpellingInstaller.addingTryCharacters("ab", to: "SET UTF-8\nREP 0\n"), "SET UTF-8\nTRY ab\nREP 0\n")
        XCTAssertEqual(SpellingInstaller.addingTryCharacters("", to: "SET UTF-8\n"), "SET UTF-8\n")
        XCTAssertEqual(SpellingInstaller.addingTryCharacters("ab", to: "TRY ba"), "TRY ba")
    }

    func testCombinedVersionRoundTrip() {
        let split = ExtraLanguage.split(combinedVersion: "2025.05.10-abc+en_GB")
        XCTAssertEqual(split.tamil, "2025.05.10-abc")
        XCTAssertEqual(split.extras, [.englishGB])
        XCTAssertEqual(ExtraLanguage.split(combinedVersion: "2025.05.10-abc").extras, [])
        XCTAssertEqual(ExtraLanguage.combinedVersion(tamil: "v1", extras: []), "v1")
    }

    func testSettingsDefaultToBothEnglishesAndAreSaved() throws {
        XCTAssertEqual(SpellingSettings.load(from: installer.settingsURL), .default)
        XCTAssertEqual(SpellingSettings.default.extraLanguages, [.englishUS, .englishGB])
        let mine = SpellingSettings(extraLanguages: [.englishGB])
        try mine.save(to: installer.settingsURL)
        XCTAssertEqual(SpellingSettings.load(from: installer.settingsURL), mine)
        try SpellingSettings(extraLanguages: []).save(to: installer.settingsURL)
        XCTAssertEqual(SpellingSettings.load(from: installer.settingsURL).extraLanguages, [])
    }
}
