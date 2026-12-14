import AppKit

@main
enum Entry {
    @MainActor
    static func main() {
        if CommandLine.arguments.contains(SpellingProbe.argument) {
            SpellingProbe.printLanguages()
            exit(0)
        }
        SolmarkApp.main()
    }
}
