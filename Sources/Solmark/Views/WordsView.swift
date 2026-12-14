import SwiftUI
import SolmarkCore

struct WordsView: View {
    private var model: SpellingModel { .shared }
    @State private var newWord = ""
    @State private var feedback: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            PageHeader(
                title: "My words",
                subtitle: "Names, places and terms the dictionary doesn't know. Words you add here stop "
                    + "getting a red underline in every app.")

            HStack {
                TextField("Add a Tamil word", text: $newWord)
                    .textFieldStyle(.roundedBorder)
                    .font(.title3)
                    .onSubmit(add)
                Button("Add", action: add)
                    .disabled(newWord.trimmingCharacters(in: .whitespaces).isEmpty || model.busy)
            }
            if let feedback {
                Text(feedback).foregroundStyle(.secondary)
            }
            if !model.isInstalled {
                Label("Your words go into the dictionary when you install Tamil spelling on the Set Up page.",
                      systemImage: "info.circle")
                    .foregroundStyle(.secondary)
            }

            // Plain rows: a List with selection here drew a blank window in testing on macOS 26.
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 0) {
                    ForEach(model.personal.words, id: \.self) { word in
                        WordRow(word: word) { remove([word]) }
                        Divider()
                    }
                }
            }
            .frame(minHeight: 180, maxHeight: .infinity)
            .background(Color(nsColor: .textBackgroundColor), in: RoundedRectangle(cornerRadius: 8))
            .overlay(RoundedRectangle(cornerRadius: 8).strokeBorder(Color.primary.opacity(0.15)))
            .overlay {
                if model.personal.words.isEmpty {
                    Text("No words yet").foregroundStyle(.secondary)
                }
            }

            Text("\(model.personal.words.count) words").foregroundStyle(.secondary)
        }
        .padding(28)
        .frame(maxWidth: 760, alignment: .leading)
    }

    private func add() {
        let text = newWord
        Task {
            switch await model.addWord(text) {
            case .added(let word):
                feedback = "Added \(word)."
                newWord = ""
            case .alreadyAdded(let word):
                feedback = "\(word) is already in your words."
            case .notATamilWord:
                feedback = "Type one Tamil word, without spaces, digits or English letters."
            }
        }
    }

    private func remove(_ words: Set<String>) {
        guard !words.isEmpty else { return }
        Task {
            for word in words { await model.removeWord(word) }
        }
    }
}

private struct WordRow: View {
    let word: String
    let remove: () -> Void
    @State private var hovering = false

    var body: some View {
        HStack {
            Text(word).font(.title3).textSelection(.enabled)
            Spacer()
            Button(action: remove) {
                Image(systemName: "minus.circle.fill")
            }
            .buttonStyle(.borderless)
            .foregroundStyle(.secondary)
            .opacity(hovering ? 1 : 0.35)
            .help("Remove \(word)")
            .accessibilityLabel("Remove \(word)")
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .contentShape(Rectangle())
        .onHover { hovering = $0 }
        .contextMenu {
            Button("Remove") { remove() }
        }
    }
}
