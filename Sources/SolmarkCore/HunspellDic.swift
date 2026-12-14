import Foundation

/// A Hunspell word list (.dic file): a count on the first line, then one entry per line.
/// An entry is a word, optionally followed by "/" and affix flags, such as "அவ/TNAB".
public struct HunspellDic: Equatable, Sendable {
    public private(set) var entries: [String]

    public init(entries: [String]) {
        self.entries = entries
    }

    /// Reads the text of a .dic file. Byte-order marks and blank lines are ignored, and the
    /// count on the first line is not trusted: it's recalculated when the file is written.
    public init(text: String) {
        var lines = text.replacingOccurrences(of: "\u{FEFF}", with: "")
            .components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
        if let first = lines.first, Int(first) != nil {
            lines.removeFirst()
        }
        entries = lines
    }

    /// The word part of an entry, without its flags.
    public static func stem(of entry: String) -> String {
        if let slash = entry.firstIndex(of: "/") {
            return String(entry[..<slash])
        }
        return entry
    }

    public var stems: Set<String> {
        Set(entries.map(Self.stem))
    }

    /// Adds words that aren't already in the list, at the end, without flags. Returns the
    /// words that were really added.
    @discardableResult
    public mutating func add(_ words: [String]) -> [String] {
        var known = stems
        var added: [String] = []
        for word in words where !known.contains(word) {
            known.insert(word)
            entries.append(word)
            added.append(word)
        }
        return added
    }

    /// The .dic file text, with the right count on the first line.
    public var text: String {
        ([String(entries.count)] + entries).joined(separator: "\n") + "\n"
    }
}
