import Foundation

/// The user's own words: names, places and terms that the dictionary doesn't know.
/// Saved as plain text, one word per line, so it's easy to back up or edit.
public struct PersonalWords: Equatable, Sendable {
    public private(set) var words: [String]

    public init(words: [String] = []) {
        self.words = []
        for word in words { _ = add(word) }
    }

    /// Reads the saved file. Blank lines and lines starting with # are ignored.
    public init(fileText: String) {
        let lines = fileText.components(separatedBy: .newlines)
            .map(TamilText.normalized)
            .filter { !$0.isEmpty && !$0.hasPrefix("#") }
        self.init(words: lines)
    }

    public enum AddResult: Equatable, Sendable {
        case added(String)
        case alreadyAdded(String)
        /// The text isn't a single Tamil or English word.
        case notATamilWord
    }

    /// Adds one word, after normalising it. Several words at once aren't accepted, because a
    /// typo in one would hide it.
    @discardableResult
    public mutating func add(_ text: String) -> AddResult {
        let word = TamilText.normalized(text)
        guard TamilText.isWord(word) || Self.isEnglishWord(word) else { return .notATamilWord }
        guard !words.contains(word) else { return .alreadyAdded(word) }
        words.append(word)
        words.sort(by: Self.tamilOrder)
        return .added(word)
    }

    /// An English word, name or short form, such as "Satheez", "eFutures" or "don't": English
    /// letters, with ' or - inside. English words are accepted too, since Solmark can check
    /// English with Tamil.
    public static func isEnglishWord(_ text: String) -> Bool {
        guard let first = text.unicodeScalars.first, let last = text.unicodeScalars.last,
              text.count <= 40 else { return false }
        let letters = CharacterSet(charactersIn: "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ")
        let inside = letters.union(CharacterSet(charactersIn: "'-"))
        return letters.contains(first) && letters.contains(last)
            && text.unicodeScalars.allSatisfy(inside.contains)
    }

    public mutating func remove(_ word: String) {
        words.removeAll { $0 == word }
    }

    public var fileText: String {
        "# Solmark: my words. One Tamil or English word per line.\n" + words.map { $0 + "\n" }.joined()
    }

    /// Tamil dictionary order where the system knows it (அ ஆ … க ங ச …), otherwise Unicode order.
    static func tamilOrder(_ a: String, _ b: String) -> Bool {
        #if canImport(Darwin)
        return a.compare(b, locale: Locale(identifier: "ta")) == .orderedAscending
        #else
        return a < b
        #endif
    }
}
