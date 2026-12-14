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
        let inApp = Bundle.main.resourceURL?
            .appendingPathComponent("Dictionaries/\(language.code)", isDirectory: true)
        if let inApp, FileManager.default.fileExists(atPath: inApp.path) {
            return inApp
        }
        // Run with `swift run` from the source folder: use Resources/ next to Package.swift.
        return URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent()
            .deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Resources/Dictionaries/\(language.code)", isDirectory: true)
    }

    private static func read(_ name: String, for language: SpellingLanguage) throws -> String {
        let url = folder(for: language).appendingPathComponent(name)
        guard let text = try? String(contentsOf: url, encoding: .utf8) else { throw LoadError.missing(name) }
        return text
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
