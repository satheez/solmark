import AppKit
import SwiftUI

@MainActor
struct SolmarkApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    var body: some Scene {
        Window("Solmark", id: "main") {
            MainView()
        }
        .defaultSize(width: 860, height: 640)
        // Let the user size the window, instead of following each page's ideal size.
        .windowResizability(.contentMinSize)
        .commands {
            CommandGroup(replacing: .newItem) {}
            CommandGroup(after: .toolbar) { SectionCommands() }
        }
    }
}

/// ⌘1 to ⌘4 switch between the sections.
@MainActor
private struct SectionCommands: View {
    var body: some View {
        ForEach(Array(AppSection.allCases.enumerated()), id: \.element) { index, section in
            Button(section.title) { SpellingModel.shared.section = section }
                .keyboardShortcut(KeyEquivalent(Character(String(index + 1))))
        }
        Divider()
    }
}

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationWillFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.regular)
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        true
    }
}
