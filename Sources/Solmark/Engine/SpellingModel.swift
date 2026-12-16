import AppKit
import Observation
import SolmarkCore

enum AppSection: String, CaseIterable, Hashable {
    case setup, tryIt, myWords, about

    var title: String {
        switch self {
        case .setup: return "Set Up"
        case .tryIt: return "Try It"
        case .myWords: return "My Words"
        case .about: return "About"
        }
    }

    var symbol: String {
        switch self {
        case .setup: return "checkmark.seal"
        case .tryIt: return "text.cursor"
        case .myWords: return "text.book.closed"
        case .about: return "info.circle"
        }
    }
}

/// A word macOS's spell checker marked as wrong, with its suggestions.
struct Finding: Identifiable, Equatable {
    var id: Int { range.location }
    let range: NSRange
    let word: String
    let guesses: [String]
}

/// Everything the window shows: whether the dictionary is installed, the user's own words,
/// and checking text with macOS's spell checker.
@MainActor
@Observable
final class SpellingModel {
    static let shared = SpellingModel()

    let language: SpellingLanguage = .tamil
    let installer: SpellingInstaller

    var section: AppSection = .setup
    private(set) var state: SpellingInstaller.State = .notInstalled
    private(set) var personal = PersonalWords()
    /// The version of the Tamil dictionary inside Solmark.
    private(set) var bundledVersion = ""
    /// Languages checked together with Tamil (English), as the user chose them.
    private(set) var settings = SpellingSettings.default
    /// The language code macOS's spell checker lists for Tamil, once it has found the dictionary.
    private(set) var systemLanguageCode: String?
    /// The same, from a fresh copy of Solmark, so it sees a dictionary macOS loaded after
    /// Solmark started. nil until checked, or if macOS doesn't list Tamil.
    private(set) var freshSystemLanguageCode: String?
    private(set) var checkingSystem = false
    private(set) var busy = false
    var notice: Notice?

    struct Notice: Equatable {
        let text: String
        let isError: Bool
    }

    private init() {
        installer = SpellingInstaller(language: .tamil, home: FileManager.default.homeDirectoryForCurrentUser)
        // `--section myWords` opens on that section. Used to take the README screenshots.
        let arguments = CommandLine.arguments
        if let index = arguments.firstIndex(of: "--section"), index + 1 < arguments.count,
           let start = AppSection(rawValue: arguments[index + 1]) {
            section = start
        }
        refresh()
    }

    var isInstalled: Bool {
        if case .installed = state { return true }
        return false
    }

    /// The installed Tamil dictionary is older than the one inside Solmark.
    var needsUpdate: Bool {
        if case .installed(let version) = state {
            return ExtraLanguage.split(combinedVersion: version).tamil != bundledVersion
        }
        return false
    }

    /// The Tamil dictionary version that is installed, without the extra languages.
    var installedTamilVersion: String? {
        if case .installed(let version) = state { return ExtraLanguage.split(combinedVersion: version).tamil }
        return nil
    }

    /// The extra languages in the installed dictionary.
    var installedExtras: Set<ExtraLanguage> {
        if case .installed(let version) = state { return ExtraLanguage.split(combinedVersion: version).extras }
        return []
    }

    /// "Tamil and English (US)" and so on, for messages.
    var languageNames: String {
        let names = ["Tamil"] + ExtraLanguage.allCases.filter(settings.extraLanguages.contains).map(\.name)
        return ListFormatter.localizedString(byJoining: names)
    }

    func refresh() {
        state = installer.state()
        personal = installer.loadPersonalWords()
        settings = SpellingSettings.load(from: installer.settingsURL)
        bundledVersion = (try? BundledDictionary.version(for: language)) ?? ""
        systemLanguageCode = SpellingProbe.match(language.code, in: NSSpellChecker.shared.availableLanguages)
        Task { await checkSystem() }
    }

    /// Asks macOS again, in a fresh process, whether it lists Tamil.
    func checkSystem() async {
        guard !checkingSystem else { return }
        checkingSystem = true
        defer { checkingSystem = false }
        let languages = await SpellingProbe.freshLanguages() ?? NSSpellChecker.shared.availableLanguages
        freshSystemLanguageCode = SpellingProbe.match(language.code, in: languages)
    }

    /// Restarts the spelling service, gives it a moment, then checks again.
    func restartAndCheck() async {
        restartSpelling()
        try? await Task.sleep(for: .seconds(2))
        refresh()
        await checkSystem()
    }

    // MARK: - Installing

    func install() async {
        guard !busy else { return }
        busy = true
        defer { busy = false }
        let installer = installer
        let language = language
        let personal = personal
        let extras = settings.extraLanguages
        let names = languageNames
        do {
            // The word lists are a few megabytes, so read and write them away from the main thread.
            let summary = try await Task.detached(priority: .userInitiated) { () throws -> SpellingInstaller.Summary in
                var extraWords: [String] = []
                for extra in ExtraLanguage.allCases where extras.contains(extra) {
                    extraWords += try BundledDictionary.words(for: extra)
                }
                return try installer.install(
                    aff: try BundledDictionary.aff(for: language),
                    dic: try BundledDictionary.dic(for: language),
                    version: ExtraLanguage.combinedVersion(tamil: try BundledDictionary.version(for: language),
                                                           extras: extras),
                    personal: personal,
                    extraWords: extraWords,
                    extraTryCharacters: extras.isEmpty ? "" : ExtraLanguage.englishTryCharacters)
            }.value
            restartSpelling()
            try? await Task.sleep(for: .seconds(1))
            refresh()
            var text = "\(names) spelling is installed, with \(summary.wordCount.formatted()) words."
            if let backup = summary.backedUpTo {
                text += " The Tamil dictionary that was there before is saved in \(backup.path)."
            }
            switch summary.containerCopy {
            case .failed(let reason):
                text += " Solmark couldn't put a second copy in the spelling service's own folder (\(reason))."
            case .skippedOtherDictionary:
                text += " The spelling service's own folder already has another Tamil dictionary, so Solmark left it."
            case .notNeeded, .copied:
                break
            }
            notice = Notice(text: text, isError: false)
        } catch {
            refresh()
            notice = Notice(text: "Couldn't install Tamil spelling: \(error.localizedDescription)", isError: true)
        }
    }

    func remove() {
        do {
            try installer.remove()
            restartSpelling()
            refresh()
            notice = Notice(text: "Tamil spelling is removed. Your own words are kept for next time.", isError: false)
        } catch {
            refresh()
            notice = Notice(text: "Couldn't remove Tamil spelling: \(error.localizedDescription)", isError: true)
        }
    }

    /// macOS reads the Spelling folder when its spelling service starts. Quitting the service
    /// makes it start again, with the new files, the next time an app checks spelling.
    func restartSpelling() {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/killall")
        process.arguments = ["AppleSpell"]
        process.standardOutput = FileHandle.nullDevice
        process.standardError = FileHandle.nullDevice
        try? process.run()
        process.waitUntilExit()
    }

    func openKeyboardSettings() {
        if let url = URL(string: "x-apple.systempreferences:com.apple.Keyboard-Settings.extension") {
            NSWorkspace.shared.open(url)
        }
    }

    func showSpellingFolder() {
        if FileManager.default.fileExists(atPath: installer.affURL.path) {
            NSWorkspace.shared.activateFileViewerSelecting([installer.affURL])
        } else {
            NSWorkspace.shared.open(installer.spellingFolder)
        }
    }

    // MARK: - Languages

    /// Turns checking an extra language together with Tamil on or off. If the dictionary is
    /// installed, it is rewritten straight away.
    func setExtra(_ extra: ExtraLanguage, on: Bool) async {
        var updated = settings
        if on { updated.extraLanguages.insert(extra) } else { updated.extraLanguages.remove(extra) }
        guard updated != settings else { return }
        do {
            try updated.save(to: installer.settingsURL)
            settings = updated
            if isInstalled { await install() }
        } catch {
            notice = Notice(text: "Couldn't save the languages: \(error.localizedDescription)", isError: true)
        }
    }

    /// The installed dictionary doesn't have the languages chosen now (for example after an
    /// update from a version without English).
    var languagesChanged: Bool {
        isInstalled && installedExtras != settings.extraLanguages
    }

    // MARK: - My words

    /// Adds a word to the user's list, and to the installed dictionary straight away.
    @discardableResult
    func addWord(_ text: String) async -> PersonalWords.AddResult {
        var updated = personal
        let result = updated.add(text)
        guard case .added = result else { return result }
        await save(updated)
        return result
    }

    func removeWord(_ word: String) async {
        var updated = personal
        updated.remove(word)
        await save(updated)
    }

    private func save(_ words: PersonalWords) async {
        do {
            try installer.savePersonalWords(words)
            personal = words
            if isInstalled { await install() }
        } catch {
            notice = Notice(text: "Couldn't save your words: \(error.localizedDescription)", isError: true)
        }
    }

    // MARK: - Checking

    /// Checks text with macOS's own spell checker in Tamil, the same check every app gets.
    func check(_ text: String) -> [Finding] {
        guard let code = systemLanguageCode else { return [] }
        let checker = NSSpellChecker.shared
        let tag = NSSpellChecker.uniqueSpellDocumentTag()
        defer { checker.closeSpellDocument(withTag: tag) }
        let length = (text as NSString).length
        var findings: [Finding] = []
        var start = 0
        while start < length {
            let range = checker.checkSpelling(
                of: text, startingAt: start, language: code, wrap: false,
                inSpellDocumentWithTag: tag, wordCount: nil)
            guard range.location != NSNotFound, range.length > 0, range.location >= start else { break }
            let word = (text as NSString).substring(with: range)
            let guesses = checker.guesses(forWordRange: range, in: text, language: code,
                                          inSpellDocumentWithTag: tag) ?? []
            findings.append(Finding(range: range, word: word, guesses: Array(guesses.prefix(6))))
            start = range.location + range.length
        }
        return findings
    }
}
