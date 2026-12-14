// Asks macOS's own spell checker about Tamil words, to see that it reads the dictionary in
// ~/Library/Spelling. Run on a Mac with: swift scripts/system-spellcheck.swift
import AppKit

let checker = NSSpellChecker.shared
let languages = checker.availableLanguages
print("Spelling languages macOS offers:", languages.joined(separator: ", "))

guard let tamil = languages.first(where: { $0 == "ta" || $0.hasPrefix("ta_") || $0.hasPrefix("ta-") }) else {
    print("✗ macOS doesn't list Tamil. Check that ta.aff and ta.dic are in ~/Library/Spelling")
    print("  (or ~/Library/Group Containers/group.com.apple.AppleSpell/Library/Spelling),")
    print("  then restart your Mac and run this again.")
    exit(1)
}
print("✓ macOS lists Tamil as \"\(tamil)\"")

let text = "வனக்கம்! நேற்று மாலை மளை பெய்தது. நான் தன்னீர் குடித்துவிட்டு பல்ளிக்குச் சென்றேன். நன்ரி."
let expected: Set<String> = ["வனக்கம்", "மளை", "தன்னீர்", "பல்ளிக்குச்", "நன்ரி"]
let tag = NSSpellChecker.uniqueSpellDocumentTag()
var found: [String] = []
var start = 0
let ns = text as NSString
while start < ns.length {
    let range = checker.checkSpelling(of: text, startingAt: start, language: tamil, wrap: false,
                                      inSpellDocumentWithTag: tag, wordCount: nil)
    if range.location == NSNotFound || range.length == 0 || range.location < start { break }
    let word = ns.substring(with: range)
    let guesses = checker.guesses(forWordRange: range, in: text, language: tamil, inSpellDocumentWithTag: tag) ?? []
    print("  \(word) → \(guesses.prefix(4).joined(separator: ", "))")
    found.append(word)
    start = range.location + range.length
}

if Set(found) == expected {
    print("✓ macOS marked exactly the five mistakes")
} else {
    print("✗ Expected \(expected.sorted()), got \(found)")
    exit(1)
}
