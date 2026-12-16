import SwiftUI
import SolmarkCore

struct SetupView: View {
    private var model: SpellingModel { .shared }
    @State private var confirmRemove = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                PageHeader(
                    title: "Tamil spelling for every app",
                    subtitle: "Solmark adds Tamil to your Mac's own spell checker, so Mail, Notes, Pages, TextEdit, "
                        + "Safari and most other apps underline Tamil spelling mistakes and suggest fixes.")

                status
                languages
                stepTurnOn
                stepTry
                troubleshooting
            }
            .padding(28)
            .frame(maxWidth: 760, alignment: .leading)
        }
    }

    // MARK: Status and step 1

    @ViewBuilder private var status: some View {
        Card {
            HStack(alignment: .top, spacing: 14) {
                StepNumber(number: 1, done: model.isInstalled && !model.needsUpdate)
                VStack(alignment: .leading, spacing: 8) {
                    Text("Add Tamil to your Mac's spell checker").font(.title3.bold())
                    statusText
                    statusButtons
                }
            }
        }
        .confirmationDialog("Remove Tamil spelling?", isPresented: $confirmRemove) {
            Button("Remove", role: .destructive) { model.remove() }
        } message: {
            Text("Apps stop checking Tamil spelling. Your own words are kept, so you can install again later.")
        }
    }

    @ViewBuilder private var statusText: some View {
        switch model.state {
        case .notInstalled:
            Text("One click copies a Tamil dictionary of about 83,000 words into your Mac's Spelling folder. "
                 + "It stays on your Mac: nothing is sent anywhere.")
                .fixedSize(horizontal: false, vertical: true)
        case .installed:
            let version = model.installedTamilVersion ?? ""
            if model.needsUpdate {
                Label("An updated dictionary is ready (installed \(version), new \(model.bundledVersion)).",
                      systemImage: "arrow.down.circle")
            } else if model.languagesChanged {
                Label("Click Update to check \(model.languageNames) together.", systemImage: "arrow.down.circle")
            } else {
                Label("Installed: \(model.languageNames). Tamil dictionary version \(version).",
                      systemImage: "checkmark.circle.fill")
                    .foregroundStyle(.green)
            }
            if model.systemLanguageCode != nil {
                Label("macOS lists Tamil as a spelling language.", systemImage: "checkmark.circle")
                    .foregroundStyle(.secondary)
            } else if model.freshSystemLanguageCode != nil {
                Label("macOS now lists Tamil. Quit and reopen Solmark to use it on the Try page.",
                      systemImage: "checkmark.circle")
                    .foregroundStyle(.secondary)
            } else if model.checkingSystem {
                Label("Asking macOS whether it lists Tamil…", systemImage: "hourglass")
                    .foregroundStyle(.secondary)
            } else {
                Label("macOS doesn't list Tamil yet. Restart your Mac, then click Check Again. "
                      + "If it still doesn't, see the troubleshooting tips below.",
                      systemImage: "exclamationmark.triangle")
                    .foregroundStyle(.orange)
                    .fixedSize(horizontal: false, vertical: true)
            }
        case .otherDictionary:
            Text("Your Mac already has a Tamil dictionary that Solmark didn't install. "
                 + "If you replace it, Solmark moves it to a backup folder and puts it back if you remove Solmark's.")
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    @ViewBuilder private var statusButtons: some View {
        HStack(spacing: 10) {
            if model.busy {
                ProgressView().controlSize(.small)
                Text("Installing…").foregroundStyle(.secondary)
            } else {
                switch model.state {
                case .notInstalled:
                    Button("Install Tamil Spelling") { Task { await model.install() } }
                        .buttonStyle(.borderedProminent)
                        .controlSize(.large)
                case .installed:
                    if model.needsUpdate || model.languagesChanged {
                        Button("Update") { Task { await model.install() } }
                            .buttonStyle(.borderedProminent)
                    }
                    Button("Restart Spelling") { Task { await model.restartAndCheck() } }
                        .help("Makes macOS read the dictionary again")
                    Button("Check Again") { Task { await model.checkSystem() } }
                        .disabled(model.checkingSystem)
                        .help("Asks macOS again whether it lists Tamil")
                    Button("Remove…") { confirmRemove = true }
                case .otherDictionary:
                    Button("Replace with Solmark's Dictionary") { Task { await model.install() } }
                        .buttonStyle(.borderedProminent)
                }
                Button("Show in Finder") { model.showSpellingFolder() }
                    .buttonStyle(.link)
            }
        }
        .padding(.top, 4)
    }

    // MARK: Languages checked together

    private var languages: some View {
        Card {
            HStack(alignment: .top, spacing: 14) {
                Image(systemName: "character.bubble")
                    .font(.system(size: 18))
                    .foregroundStyle(Color.accentColor)
                    .frame(width: 28, height: 28)
                VStack(alignment: .leading, spacing: 8) {
                    Text("Check English too").font(.title3.bold())
                    Text("macOS checks spelling in one language at a time, so with Tamil chosen every English word "
                         + "gets a red underline. Solmark can add English words to its Tamil dictionary, so Tamil "
                         + "and English in the same text are both checked, with Tamil chosen.")
                        .fixedSize(horizontal: false, vertical: true)
                    VStack(alignment: .leading, spacing: 6) {
                        Toggle(isOn: .constant(true)) {
                            languageLabel("Tamil", detail: "தமிழ், always")
                        }
                        .disabled(true)
                        ForEach(ExtraLanguage.allCases) { extra in
                            Toggle(isOn: Binding(
                                get: { model.settings.extraLanguages.contains(extra) },
                                set: { on in Task { await model.setExtra(extra, on: on) } })) {
                                languageLabel(extra.name, detail: extra.example)
                            }
                            .disabled(model.busy)
                        }
                    }
                    .toggleStyle(.checkbox)
                    .padding(.top, 2)
                    Text("Tick both Englishes to accept either spelling. Changes apply straight away"
                         + (model.isInstalled ? "." : ", once Tamil spelling is installed."))
                        .font(.callout)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }

    private func languageLabel(_ name: String, detail: String) -> some View {
        HStack(spacing: 6) {
            Text(name)
            Text(detail).foregroundStyle(.secondary)
        }
    }

    // MARK: Steps 2 and 3

    private var stepTurnOn: some View {
        Card {
            HStack(alignment: .top, spacing: 14) {
                StepNumber(number: 2, done: false)
                VStack(alignment: .leading, spacing: 8) {
                    Text("Turn on Tamil spelling").font(.title3.bold())
                    // LocalizedStringKey, so the **bold** markers are drawn as bold.
                    Text(LocalizedStringKey(
                        "Open **Keyboard** settings. Under **Text Input**, click **Edit…** next to Input Sources. "
                        + "Open the **Spelling** menu and choose **Set Up…**. Tick **Tamil** (it may show as "
                        + "**ta** or **தமிழ்**), then click **Done**. Then choose **Tamil** in the same menu: with "
                        + "English ticked above, it checks Tamil and English together. "
                        + "Quit and reopen the app you're typing in."))
                        .fixedSize(horizontal: false, vertical: true)
                    Text("The wording can differ a little between macOS versions.")
                        .font(.callout)
                        .foregroundStyle(.secondary)
                    Button("Open Keyboard Settings") { model.openKeyboardSettings() }
                        .padding(.top, 4)
                }
            }
        }
    }

    private var stepTry: some View {
        Card {
            HStack(alignment: .top, spacing: 14) {
                StepNumber(number: 3, done: false)
                VStack(alignment: .leading, spacing: 8) {
                    Text("Try it").font(.title3.bold())
                    Text("Type a few Tamil words with a mistake in them. They get a red underline, and a right-click "
                         + "shows suggestions, in any app that checks spelling.")
                        .fixedSize(horizontal: false, vertical: true)
                    Button("Open Try It") { model.section = .tryIt }
                        .padding(.top, 4)
                }
            }
        }
    }

    private var troubleshooting: some View {
        DisclosureGroup("If an app doesn't underline Tamil") {
            VStack(alignment: .leading, spacing: 8) {
                Text("• In that app, check **Edit → Spelling and Grammar → Check Spelling While Typing**.")
                Text("• Click **Restart Spelling** above, then quit and reopen the app.")
                Text("• If Tamil still isn't listed, restart your Mac, then click **Check Again**.")
                Text("• Still nothing? In Terminal, run **./scripts/diagnose-spelling.sh** from Solmark's source "
                     + "folder, and send the report it prints to whoever is helping you.")
                Text("• Some apps, like Microsoft Word and Google Docs, use their own spell checker instead of the Mac's.")
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, 6)
        }
    }
}

struct StepNumber: View {
    let number: Int
    let done: Bool

    var body: some View {
        ZStack {
            Circle().fill(done ? Color.green : Color.accentColor)
            if done {
                Image(systemName: "checkmark").font(.system(size: 13, weight: .bold))
            } else {
                Text("\(number)").font(.system(size: 14, weight: .bold))
            }
        }
        .foregroundStyle(.white)
        .frame(width: 28, height: 28)
        .accessibilityLabel(done ? "Step \(number), done" : "Step \(number)")
    }
}
