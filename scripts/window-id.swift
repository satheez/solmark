// Prints the window number of the named app's largest on-screen window, for `screencapture -l`.
// Usage: swift scripts/window-id.swift Solmark
import CoreGraphics
import Foundation

let owner = CommandLine.arguments.dropFirst().first ?? "Solmark"
let windows = CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements], kCGNullWindowID)
    as? [[String: Any]] ?? []
let mine = windows.filter { ($0[kCGWindowOwnerName as String] as? String) == owner && ($0[kCGWindowLayer as String] as? Int) == 0 }
func area(_ window: [String: Any]) -> Double {
    let bounds = window[kCGWindowBounds as String] as? [String: Double] ?? [:]
    return (bounds["Width"] ?? 0) * (bounds["Height"] ?? 0)
}
guard let best = mine.max(by: { area($0) < area($1) }), let number = best[kCGWindowNumber as String] as? Int else {
    FileHandle.standardError.write("No on-screen window for \(owner)\n".data(using: .utf8)!)
    exit(1)
}
print(number)
