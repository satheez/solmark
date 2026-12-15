import Foundation
import SolmarkCore

/// The dictionary that ships inside Solmark.app, in Contents/Resources/Dictionaries/<code>.
enum BundledDictionary {
    enum LoadError: LocalizedError {
        case missing(String)

        var errorDescription: String? {
            switch self {
            case .missing(let name):
                return "Solmark's \(name) file is missing from the app. Download Solmark again."
            }
        }
    }

    static func folder(for language: SpellingLanguage) -> URL {
        folder(named: language.code)
    }

    /// Contents/Resources/Dictionaries/<name>, or Resources/Dictionaries/<name> in the source folder.
    static func folder(named name: String) -> URL {
        let inApp = Bundle.main.resourceURL?
            .appendingPathComponent("Dictionaries/\(name)", isDirectory: true)
        if let inApp, FileManager.default.fileExists(atPath: inApp.path) {
            return inApp
        }
        // Run with `swift run` from the source folder: use Resources/ next to Package.swift.
        return URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent()
            .deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Resources/Dictionaries/\(name)", isDirectory: true)
    }

    private static func read(_ name: String, for language: SpellingLanguage) throws -> String {
        try read(name, in: folder(for: language))
    }

    private static func read(_ name: String, in folder: URL) throws -> String {
        let url = folder.appendingPathComponent(name)
        guard let text = try? String(contentsOf: url, encoding: .utf8) else { throw LoadError.missing(name) }
        return text
    }

    /// English words, added to the Tamil dictionary when "Accept English words" is on.
    static func englishWords() throws -> [String] {
        EnglishWords.words(fromList: try read("english-words.txt", in: folder(named: "en")))
    }

    static func englishVersion() throws -> String {
        try read("VERSION", in: folder(named: "en")).trimmingCharacters(in: .whitespacesAndNewlines)
    }

    static func version(for language: SpellingLanguage) throws -> String {
        try read("VERSION", for: language).trimmingCharacters(in: .whitespacesAndNewlines)
    }

    static func aff(for language: SpellingLanguage) throws -> String {
        try read("\(language.code).aff", for: language)
    }

    static func dic(for language: SpellingLanguage) throws -> HunspellDic {
        HunspellDic(text: try read("\(language.code).dic", for: language))
    }
}
