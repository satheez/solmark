import Foundation

/// Copies a Hunspell dictionary into ~/Library/Spelling, where macOS's own spell checker finds
/// it and offers it to every app. Also keeps the user's own words, merged into the copy.
///
/// Solmark marks the files it writes with a first comment line in the .aff file, so it never
/// overwrites or removes a dictionary someone else put there. Such files are moved to a backup
/// folder first, and put back when Solmark's dictionary is removed.
public struct SpellingInstaller: Sendable {
    public static let markerPrefix = "# Installed by Solmark."

    public let language: SpellingLanguage
    /// ~/Library/Spelling
    public let spellingFolder: URL
    /// ~/Library/Application Support/Solmark
    public let supportFolder: URL

    /// The spelling service's own group container. Recent macOS versions may read spelling files
    /// from its Library/Spelling folder instead of ~/Library/Spelling, so Solmark puts a copy there
    /// too, when that container exists.
    public let appleSpellContainer: URL

    public init(language: SpellingLanguage, home: URL) {
        self.language = language
        spellingFolder = home.appendingPathComponent("Library/Spelling", isDirectory: true)
        supportFolder = home.appendingPathComponent("Library/Application Support/Solmark", isDirectory: true)
        appleSpellContainer = home.appendingPathComponent("Library/Group Containers/group.com.apple.AppleSpell",
                                                          isDirectory: true)
    }

    /// ~/Library/Group Containers/group.com.apple.AppleSpell/Library/Spelling
    public var containerSpellingFolder: URL {
        appleSpellContainer.appendingPathComponent("Library/Spelling", isDirectory: true)
    }

    public var affURL: URL { spellingFolder.appendingPathComponent("\(language.code).aff") }
    public var dicURL: URL { spellingFolder.appendingPathComponent("\(language.code).dic") }
    public var personalWordsURL: URL { supportFolder.appendingPathComponent("my-words-\(language.code).txt") }
    /// Which extra languages to check with Tamil.
    public var settingsURL: URL { supportFolder.appendingPathComponent("settings.json") }
    public var backupFolder: URL { supportFolder.appendingPathComponent("Backup", isDirectory: true) }

    public enum State: Equatable, Sendable {
        case notInstalled
        /// Solmark's dictionary is in place. `version` is the dictionary version written in it.
        case installed(version: String)
        /// A dictionary for this language is there, but Solmark didn't put it there.
        case otherDictionary
    }

    public func state() -> State {
        let fm = FileManager.default
        guard fm.fileExists(atPath: affURL.path) || fm.fileExists(atPath: dicURL.path) else {
            return .notInstalled
        }
        guard let version = installedVersion() else { return .otherDictionary }
        return .installed(version: version)
    }

    /// Reads the version from Solmark's marker line, or nil if the files aren't Solmark's.
    func installedVersion() -> String? {
        guard let handle = try? FileHandle(forReadingFrom: affURL) else { return nil }
        defer { try? handle.close() }
        let head = (try? handle.read(upToCount: 512)) ?? Data()
        guard let firstLine = String(decoding: head, as: UTF8.self).components(separatedBy: .newlines).first,
              firstLine.hasPrefix(Self.markerPrefix) else { return nil }
        return Self.version(fromMarker: firstLine)
    }

    /// "# Installed by Solmark. Dictionary version 2025.05.10-ab12cd34. Solmark rewrites …"
    /// gives "2025.05.10-ab12cd34".
    static func version(fromMarker line: String) -> String {
        guard let range = line.range(of: "Dictionary version ") else { return "unknown" }
        let word = line[range.upperBound...].prefix { $0 != " " }
        var version = String(word)
        while version.hasSuffix(".") { version.removeLast() }
        return version.isEmpty ? "unknown" : version
    }

    public struct Summary: Equatable, Sendable {
        public let version: String
        public let wordCount: Int
        public let personalWordCount: Int
        /// Where another dictionary was moved, if there was one.
        public let backedUpTo: URL?
        /// Whether a second copy went into the spelling service's own container.
        public let containerCopy: ContainerCopy
    }

    public enum ContainerCopy: Equatable, Sendable {
        /// The spelling service's container doesn't exist on this Mac, so there was nothing to do.
        case notNeeded
        case copied
        /// A dictionary that Solmark didn't write is already there, so Solmark left it alone.
        case skippedOtherDictionary
        /// macOS refused, for example because Solmark wasn't allowed to change another app's data.
        case failed(String)
    }

    /// Writes the dictionary, with the user's own words added, into the Spelling folder.
    /// - Parameters:
    ///   - aff: text of the bundled .aff file.
    ///   - dic: the bundled word list.
    ///   - version: the bundled dictionary version (with the extra languages, see
    ///     `ExtraLanguage.combinedVersion`).
    ///   - extraWords: words of other languages to accept too, such as English. They are added
    ///     without affix flags, so the Tamil rules never apply to them.
    ///   - extraTryCharacters: letters to add to the .aff file's TRY line, so typos in those
    ///     words get suggestions too.
    @discardableResult
    public func install(aff: String, dic: HunspellDic, version: String, personal: PersonalWords,
                        extraWords: [String] = [], extraTryCharacters: String = "",
                        now: Date = Date()) throws -> Summary {
        let fm = FileManager.default
        try fm.createDirectory(at: spellingFolder, withIntermediateDirectories: true)
        try fm.createDirectory(at: supportFolder, withIntermediateDirectories: true)

        var backedUpTo: URL?
        if state() == .otherDictionary {
            backedUpTo = try backUpOtherDictionary(now: now)
        }

        var merged = dic
        merged.add(personal.words)
        merged.add(extraWords)
        let marker = "\(Self.markerPrefix) Dictionary version \(version). "
            + "Solmark rewrites this file; add your own words in the Solmark app instead."
        let cleanAff = aff.replacingOccurrences(of: "\u{FEFF}", with: "")
        let affText = marker + "\n" + Self.addingTryCharacters(extraTryCharacters, to: cleanAff)

        // Write the word list first, so the pair is never left with a new .aff and an old .dic.
        try Data(merged.text.utf8).write(to: dicURL, options: .atomic)
        try Data(affText.utf8).write(to: affURL, options: .atomic)
        try Data(personal.fileText.utf8).write(to: personalWordsURL, options: .atomic)

        return Summary(version: version, wordCount: merged.entries.count,
                       personalWordCount: personal.words.count, backedUpTo: backedUpTo,
                       containerCopy: copyIntoContainer())
    }

    /// Adds letters to the TRY line (the letters Hunspell tries when it suggests fixes), keeping
    /// the ones already there first. Adds a TRY line if there is none.
    static func addingTryCharacters(_ letters: String, to aff: String) -> String {
        guard !letters.isEmpty else { return aff }
        var lines = aff.components(separatedBy: "\n")
        if let index = lines.firstIndex(where: { $0.hasPrefix("TRY ") }) {
            var tryLine = lines[index]
            for letter in letters where !tryLine.dropFirst(4).contains(letter) {
                tryLine.append(letter)
            }
            lines[index] = tryLine
        } else {
            let afterSet = (lines.firstIndex { $0.hasPrefix("SET ") }).map { $0 + 1 } ?? 0
            lines.insert("TRY " + letters, at: afterSet)
        }
        return lines.joined(separator: "\n")
    }

    /// Copies the installed pair into the spelling service's container. Best effort: a failure
    /// here never undoes the main install.
    func copyIntoContainer() -> ContainerCopy {
        let fm = FileManager.default
        guard fm.fileExists(atPath: appleSpellContainer.path) else { return .notNeeded }
        let folder = containerSpellingFolder
        let aff = folder.appendingPathComponent(affURL.lastPathComponent)
        let dic = folder.appendingPathComponent(dicURL.lastPathComponent)
        if (fm.fileExists(atPath: aff.path) || fm.fileExists(atPath: dic.path)) && !Self.isSolmarks(aff) {
            return .skippedOtherDictionary
        }
        do {
            try fm.createDirectory(at: folder, withIntermediateDirectories: true)
            try Data(contentsOf: dicURL).write(to: dic, options: .atomic)
            try Data(contentsOf: affURL).write(to: aff, options: .atomic)
            return .copied
        } catch {
            return .failed(error.localizedDescription)
        }
    }

    /// Whether the container holds Solmark's copy.
    public var hasContainerCopy: Bool {
        Self.isSolmarks(containerSpellingFolder.appendingPathComponent(affURL.lastPathComponent))
    }

    static func isSolmarks(_ aff: URL) -> Bool {
        guard let handle = try? FileHandle(forReadingFrom: aff) else { return false }
        defer { try? handle.close() }
        let head = (try? handle.read(upToCount: 512)) ?? Data()
        return String(decoding: head, as: UTF8.self).hasPrefix(markerPrefix)
    }

    /// Removes Solmark's dictionary and puts back the newest backed-up one, if any.
    /// Never touches files that Solmark didn't write. The user's own words are kept.
    public func remove() throws {
        guard case .installed = state() else { return }
        let fm = FileManager.default
        if hasContainerCopy {
            for name in [affURL.lastPathComponent, dicURL.lastPathComponent] {
                try? fm.removeItem(at: containerSpellingFolder.appendingPathComponent(name))
            }
        }
        for url in [affURL, dicURL] where fm.fileExists(atPath: url.path) {
            try fm.removeItem(at: url)
        }
        if let latest = latestBackup() {
            for name in [affURL.lastPathComponent, dicURL.lastPathComponent] {
                let saved = latest.appendingPathComponent(name)
                if fm.fileExists(atPath: saved.path) {
                    try fm.moveItem(at: saved, to: spellingFolder.appendingPathComponent(name))
                }
            }
            try? fm.removeItem(at: latest)
        }
    }

    public func loadPersonalWords() -> PersonalWords {
        guard let text = try? String(contentsOf: personalWordsURL, encoding: .utf8) else { return PersonalWords() }
        return PersonalWords(fileText: text)
    }

    public func savePersonalWords(_ words: PersonalWords) throws {
        try FileManager.default.createDirectory(at: supportFolder, withIntermediateDirectories: true)
        try Data(words.fileText.utf8).write(to: personalWordsURL, options: .atomic)
    }

    // MARK: - Backups

    private func backUpOtherDictionary(now: Date) throws -> URL {
        let fm = FileManager.default
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd HH.mm.ss"
        let folder = backupFolder.appendingPathComponent("\(language.code) \(formatter.string(from: now))",
                                                          isDirectory: true)
        try fm.createDirectory(at: folder, withIntermediateDirectories: true)
        for url in [affURL, dicURL] where fm.fileExists(atPath: url.path) {
            try fm.moveItem(at: url, to: folder.appendingPathComponent(url.lastPathComponent))
        }
        return folder
    }

    private func latestBackup() -> URL? {
        let prefix = "\(language.code) "
        let names = (try? FileManager.default.contentsOfDirectory(atPath: backupFolder.path)) ?? []
        // Folder names end in a sortable date and time.
        guard let newest = names.filter({ $0.hasPrefix(prefix) }).sorted().last else { return nil }
        return backupFolder.appendingPathComponent(newest, isDirectory: true)
    }
}
