import Foundation

/// A language whose words Solmark can add to its Tamil dictionary, so text in both is checked
/// at once.
///
/// macOS checks spelling in one language at a time. With Tamil chosen in the Spelling menu,
/// every English word in the same text is marked wrong. Adding English words to the Tamil
/// dictionary means the Tamil spelling language accepts both: Tamil words are checked with the
/// Tamil rules, English words against the English list.
public enum ExtraLanguage: String, CaseIterable, Codable, Sendable, Identifiable {
    case englishUS = "en_US"
    case englishGB = "en_GB"

    public var id: String { rawValue }

    /// The folder in Resources/Dictionaries that holds its words.txt.
    public var code: String { rawValue }

    public var name: String {
        switch self {
        case .englishUS: return "English (US)"
        case .englishGB: return "English (UK)"
        }
    }

    /// Words that show the difference, for the settings page.
    public var example: String {
        switch self {
        case .englishUS: return "color, organize, center"
        case .englishGB: return "colour, organise, centre"
        }
    }

    /// English letters, added to the Tamil dictionary's TRY line so suggestions for English
    /// typos are found too.
    public static let englishTryCharacters = "esianrtolcdugmphbyfvkwzxqjESIANRTOLCDUGMPHBYFVKWZXQJ'"

    /// The version string written into the installed dictionary: the Tamil version, then the
    /// extra languages, such as "2025.05.10-ab12+en_US+en_GB". Solmark compares it with what it
    /// would install now to tell whether the dictionary is out of date.
    public static func combinedVersion(tamil: String, extras: Set<ExtraLanguage>) -> String {
        ([tamil] + allCases.filter(extras.contains).map(\.code)).joined(separator: "+")
    }

    /// The parts of a combined version string: the Tamil version and the extra languages.
    public static func split(combinedVersion: String) -> (tamil: String, extras: Set<ExtraLanguage>) {
        let parts = combinedVersion.split(separator: "+").map(String.init)
        let extras = Set(parts.dropFirst().compactMap(ExtraLanguage.init(rawValue:)))
        return (parts.first ?? combinedVersion, extras)
    }
}

/// Which extra languages the user wants checked with Tamil. Saved in
/// ~/Library/Application Support/Solmark/settings.json.
public struct SpellingSettings: Codable, Equatable, Sendable {
    public var extraLanguages: Set<ExtraLanguage>

    /// English (US) and English (UK) together: neither spelling of a word is marked wrong.
    public static let `default` = SpellingSettings(extraLanguages: [.englishUS, .englishGB])

    public init(extraLanguages: Set<ExtraLanguage>) {
        self.extraLanguages = extraLanguages
    }

    public static func load(from url: URL) -> SpellingSettings {
        guard let data = try? Data(contentsOf: url),
              let settings = try? JSONDecoder().decode(SpellingSettings.self, from: data)
        else { return .default }
        return settings
    }

    public func save(to url: URL) throws {
        try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        try encoder.encode(self).write(to: url, options: .atomic)
    }
}
