import SwiftUI
import SolmarkCore

struct WordsView: View {
    private var model: SpellingModel { .shared }
    @State private var newWord = ""
    @State private var feedback: String?
    @State private var selection = Set<String>()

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

            List(model.personal.words, id: \.self, selection: $selection) { word in
                Text(word).font(.title3)
            }
            .contextMenu(forSelectionType: String.self) { words in
                Button("Remove") { remove(words) }
            }
            .onDeleteCommand { remove(selection) }
            .frame(minHeight: 180, maxHeight: .infinity)
            .overlay {
                if model.personal.words.isEmpty {
                    Text("No words yet").foregroundStyle(.secondary)
                }
            }

            HStack {
                Text("\(model.personal.words.count) words").foregroundStyle(.secondary)
                Spacer()
                Button("Remove") { remove(selection) }
                    .disabled(selection.isEmpty || model.busy)
            }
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
            selection.subtract(words)
        }
    }
}
