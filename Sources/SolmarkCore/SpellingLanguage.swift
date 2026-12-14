import Foundation

/// A language Solmark adds to the Mac's spell checker. Tamil only for now; Sinhala can be
/// added later as a second case with its own dictionary folder.
public enum SpellingLanguage: String, CaseIterable, Sendable {
    case tamil = "ta"

    /// Hunspell file name without extension: macOS reads ~/Library/Spelling/<code>.aff and .dic.
    public var code: String { rawValue }

    public var englishName: String {
        switch self {
        case .tamil: return "Tamil"
        }
    }

    public var nativeName: String {
        switch self {
        case .tamil: return "தமிழ்"
        }
    }
}
