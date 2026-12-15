import Foundation

/// English support: Solmark can add English words to its Tamil dictionary, so English typed
/// among Tamil isn't underlined, even when Tamil is the Mac's only spelling language.
public enum EnglishWords {
    /// Latin letters for Hunspell's TRY line, most common first, so misspelled English words get
    /// suggestions too.
    static let tryLetters = "esianrtolcdugmphbyfvkwzxjqESIANRTOLCDUGMPHBYFVKWZXJQ'"

    /// Reads the bundled list: one word per line. Blank lines and lines starting with # are ignored.
    public static func words(fromList text: String) -> [String] {
        text.components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty && !$0.hasPrefix("#") }
    }

    /// The version written into the installed dictionary, so turning English on or off, or a new
    /// English list, makes Solmark install again.
    public static func combinedVersion(tamil: String, english: String) -> String {
        "\(tamil)+en-\(english)"
    }

    /// The .aff text with English added: Latin letters on the TRY line, and curly apostrophes
    /// read as straight ones (ICONV), so "don’t" is found as "don't".
    public static func aff(addingEnglishTo aff: String) -> String {
        var lines = aff.components(separatedBy: "\n")
        var hasTry = false
        for index in lines.indices where lines[index].hasPrefix("TRY ") || lines[index].hasPrefix("TRY\t") {
            hasTry = true
            let existing = Set(lines[index].dropFirst(4))
            lines[index] += String(tryLetters.filter { !existing.contains($0) })
        }
        let setIndex = lines.firstIndex { $0.hasPrefix("SET ") }
        var insertAt = setIndex.map { $0 + 1 } ?? 0
        if !hasTry {
            lines.insert("TRY \(tryLetters)", at: insertAt)
            insertAt += 1
        }
        if !lines.contains(where: { $0.hasPrefix("ICONV") }) {
            lines.insert(contentsOf: ["ICONV 1", "ICONV ’ '"], at: insertAt)
        }
        return lines.joined(separator: "\n")
    }
}
