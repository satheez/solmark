import Foundation

/// Small helpers for Tamil text in Unicode.
public enum TamilText {
    /// Puts text in the form the dictionary uses: composed (NFC), without byte-order marks or
    /// zero-width spaces, and trimmed. Text pasted from PDFs and old web pages often has
    /// "ொ" stored as "ெ" + "ா"; after this the two spellings compare equal.
    public static func normalized(_ text: String) -> String {
        text.precomposedStringWithCanonicalMapping
            .replacingOccurrences(of: "\u{FEFF}", with: "")
            .replacingOccurrences(of: "\u{200B}", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// Tamil letters and vowel signs. Tamil digits and symbols (U+0BE6 to U+0BFF) are left out,
    /// because they are never spelled wrong.
    static func isTamilLetter(_ scalar: Unicode.Scalar) -> Bool {
        (0x0B80...0x0BE5).contains(scalar.value)
    }

    /// Zero-width joiner and non-joiner, which some keyboards put inside Tamil words.
    static func isJoiner(_ scalar: Unicode.Scalar) -> Bool {
        scalar.value == 0x200C || scalar.value == 0x200D
    }

    static func isMark(_ scalar: Unicode.Scalar) -> Bool {
        switch scalar.properties.generalCategory {
        case .nonspacingMark, .spacingMark, .enclosingMark: return true
        default: return false
        }
    }

    /// True for one Tamil word: Tamil letters only (joiners and inner hyphens allowed), starting
    /// with a letter rather than a vowel sign or virama.
    public static func isWord(_ text: String) -> Bool {
        let scalars = Array(text.unicodeScalars)
        guard let first = scalars.first, let last = scalars.last else { return false }
        guard isTamilLetter(first), !isMark(first), last != "-" else { return false }
        return scalars.allSatisfy { isTamilLetter($0) || isJoiner($0) || $0 == "-" }
    }

    /// The Tamil words in a piece of text, in order. Anything that isn't Tamil (English,
    /// digits, punctuation, spaces) separates words.
    public static func wordRanges(in text: String) -> [Range<String.Index>] {
        var ranges: [Range<String.Index>] = []
        var start: String.Index?
        var end = text.startIndex
        let scalars = text.unicodeScalars

        func close() {
            if let s = start, s < end {
                // A hyphen only counts inside a word.
                var e = end
                while e > s, scalars[scalars.index(before: e)] == "-" { e = scalars.index(before: e) }
                if s < e { ranges.append(s..<e) }
            }
            start = nil
        }

        var i = scalars.startIndex
        while i < scalars.endIndex {
            let scalar = scalars[i]
            let next = scalars.index(after: i)
            if isTamilLetter(scalar) || (start != nil && (isJoiner(scalar) || scalar == "-")) {
                if start == nil {
                    if isMark(scalar) {
                        // A stray vowel sign can't start a word.
                        i = next
                        continue
                    }
                    start = i
                }
                end = next
            } else {
                close()
            }
            i = next
        }
        close()
        return ranges
    }

    /// The Tamil words in a piece of text, normalised.
    public static func words(in text: String) -> [String] {
        wordRanges(in: text).map { normalized(String(text[$0])) }
    }
}
