import AppKit

/// Asks macOS which spelling languages it offers.
///
/// A running app keeps the list it got the first time it asked, so Solmark can't see a newly
/// loaded dictionary in its own process. Instead it starts a second copy of itself with
/// `--list-spelling-languages`, which prints a fresh list and quits.
enum SpellingProbe {
    static let argument = "--list-spelling-languages"

    /// Run by the second copy: print one language code a line.
    static func printLanguages() {
        print(NSSpellChecker.shared.availableLanguages.joined(separator: "\n"))
    }

    /// The fresh list, or nil if the second copy couldn't run.
    static func freshLanguages() async -> [String]? {
        guard let path = Bundle.main.executablePath else { return nil }
        let argument = argument
        return await Task.detached(priority: .utility) { () -> [String]? in
            let process = Process()
            process.executableURL = URL(fileURLWithPath: path)
            process.arguments = [argument]
            let pipe = Pipe()
            process.standardOutput = pipe
            process.standardError = FileHandle.nullDevice
            do { try process.run() } catch { return nil }
            let data = pipe.fileHandleForReading.readDataToEndOfFile()
            process.waitUntilExit()
            guard process.terminationStatus == 0 else { return nil }
            return String(decoding: data, as: UTF8.self)
                .split(whereSeparator: \.isNewline)
                .map(String.init)
        }.value
    }

    /// The code macOS uses for `code`, such as "ta" or "ta_IN", if it's in the list.
    static func match(_ code: String, in languages: [String]) -> String? {
        languages.first { $0 == code || $0.hasPrefix(code + "_") || $0.hasPrefix(code + "-") }
    }
}
