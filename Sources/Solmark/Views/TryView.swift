import AppKit
import SwiftUI
import SolmarkCore

struct TryView: View {
    /// A few everyday sentences with common mistakes: ழ/ள/ல, ன/ண and ர/ற mix-ups.
    /// English words in it are checked too, when English is ticked on the Set Up page.
    static let sample = "வனக்கம்! நேற்று மாலை மளை பெய்தது. நான் தன்னீர் குடித்துவிட்டு பல்ளிக்குச் சென்றேன். "
        + "என் நன்பர்கள் அங்கே காத்திருந்தனர். நன்ரி. See you at the meeting tomorow."

    private var model: SpellingModel { .shared }
    @State private var text = TryView.sample
    @State private var findings: [Finding] = []
    @State private var checkedText: String?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                PageHeader(
                    title: "Try it",
                    subtitle: "Type or paste Tamil, and English if it's ticked on the Set Up page. The red underlines "
                        + "come from macOS itself, so you'll see the same ones in Mail, Notes, Pages and Safari. "
                        + "Right-click a word for suggestions.")

                if model.systemLanguageCode == nil {
                    notLoaded
                }

                SpellTextView(text: $text)
                    .frame(height: 200)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                    .overlay(RoundedRectangle(cornerRadius: 8).strokeBorder(Color.primary.opacity(0.15)))

                HStack {
                    Button("Check Spelling") { runCheck() }
                        .keyboardShortcut(.return, modifiers: .command)
                        .buttonStyle(.borderedProminent)
                        .disabled(model.systemLanguageCode == nil)
                    Button("Sample Text") {
                        text = TryView.sample
                        clearResults()
                    }
                    Button("Clear") {
                        text = ""
                        clearResults()
                    }
                    Spacer()
                    if let summary { Text(summary).foregroundStyle(.secondary) }
                }

                if checkedText != nil {
                    results
                }
            }
            .padding(28)
            .frame(maxWidth: 820, alignment: .leading)
        }
        .onChange(of: text) { _, newValue in
            if newValue != checkedText { clearResults() }
        }
    }

    private var notLoaded: some View {
        Card {
            Label("macOS hasn't loaded Tamil spelling yet.", systemImage: "exclamationmark.triangle")
                .font(.headline)
                .foregroundStyle(.orange)
            Text(model.isInstalled
                 ? "Tick Tamil under Spelling → Set Up in Keyboard settings, then quit and reopen Solmark. "
                    + "If Tamil still doesn't appear, restart your Mac."
                 : "Install it on the Set Up page first.")
            HStack {
                if model.isInstalled {
                    Button("Restart Spelling") { Task { await model.restartAndCheck() } }
                } else {
                    Button("Go to Set Up") { model.section = .setup }
                }
            }
        }
    }

    private var summary: String? {
        guard checkedText != nil else { return nil }
        // Tamil and English words. A Tamil letter with its vowel sign is one Character.
        let words = text.split { !($0.isLetter || $0 == "'") }.count
        switch findings.count {
        case 0: return "No mistakes found in \(words) words."
        case 1: return "1 word to check, out of \(words)."
        default: return "\(findings.count) words to check, out of \(words)."
        }
    }

    private var results: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                ForEach(findings) { finding in
                    FindingRow(finding: finding,
                               replace: { replace(finding, with: $0) },
                               addToMyWords: { addToMyWords(finding.word) })
                    Divider()
                }
            }
        }
    }

    private func runCheck() {
        findings = model.check(text)
        checkedText = text
    }

    private func clearResults() {
        findings = []
        checkedText = nil
    }

    private func replace(_ finding: Finding, with guess: String) {
        let ns = text as NSString
        guard NSMaxRange(finding.range) <= ns.length, ns.substring(with: finding.range) == finding.word else { return }
        text = ns.replacingCharacters(in: finding.range, with: guess)
        runCheck()
    }

    private func addToMyWords(_ word: String) {
        Task {
            await model.addWord(word)
            runCheck()
        }
    }
}

private struct FindingRow: View {
    let finding: Finding
    let replace: (String) -> Void
    let addToMyWords: () -> Void

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Text(finding.word)
                .font(.title3.weight(.semibold))
                .foregroundStyle(.red)
                .frame(minWidth: 120, alignment: .leading)
                .textSelection(.enabled)
            if finding.guesses.isEmpty {
                Text("No suggestions").foregroundStyle(.secondary)
            } else {
                // Suggestions in a row; click one to put it in the text.
                HStack(spacing: 6) {
                    ForEach(finding.guesses, id: \.self) { guess in
                        Button(guess) { replace(guess) }
                            .help("Replace with \(guess)")
                    }
                }
            }
            Spacer()
            Button("Add to My Words", action: addToMyWords)
                .buttonStyle(.link)
                .help("Stop marking this word as wrong, in every app")
        }
        .padding(.vertical, 8)
    }
}
