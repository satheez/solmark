import AppKit
import SwiftUI

struct AboutView: View {
    private var model: SpellingModel { .shared }

    private var appVersion: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "development"
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                HStack(spacing: 14) {
                    Image(nsImage: NSApp.applicationIconImage)
                        .resizable()
                        .frame(width: 64, height: 64)
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Solmark").font(.largeTitle.bold())
                        Text("Version \(appVersion) · dictionary \(model.bundledVersion)")
                            .foregroundStyle(.secondary)
                    }
                }

                Text("Tamil spell check for every Mac app. Free and open source. Solmark makes no network "
                     + "connections and keeps everything on your Mac.")
                    .fixedSize(horizontal: false, vertical: true)

                Card {
                    Text("Tamil dictionary").font(.headline)
                    Text("Based on the Thamizha Solthiruthi Tamil dictionary by the Thamizha team "
                         + "(Ve. Elanjelian, Radhakrishnan, S. Muguntharaj, Vijay, Malathi Selvaraj, Suji, "
                         + "Sri Ramadoss and others), as published in LibreOffice's dictionaries. "
                         + "Mozilla Public License 1.1.")
                        .fixedSize(horizontal: false, vertical: true)
                    Text("Solmark fixes two rule counts in its affix file, adds everyday words that were "
                         + "missing and common letter mix-ups (ழ ள ல, ந ன ண, ர ற) for suggestions, and removes "
                         + "a few misspellings. The full list of changes is in the source code.")
                        .fixedSize(horizontal: false, vertical: true)
                        .foregroundStyle(.secondary)
                }

                HStack(spacing: 16) {
                    Link("Source code", destination: URL(string: "https://github.com/satheez/solmark")!)
                    Link("Report a wrong word", destination: URL(string: "https://github.com/satheez/solmark/issues")!)
                }

                Text("App: MIT licence. Dictionary: Mozilla Public License 1.1.")
                    .font(.callout)
                    .foregroundStyle(.secondary)
            }
            .padding(28)
            .frame(maxWidth: 760, alignment: .leading)
        }
    }
}
