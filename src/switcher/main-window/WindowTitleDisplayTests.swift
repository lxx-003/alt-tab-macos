import XCTest

/// Pins VS Code / Cursor display-title rewrite: workspace before open file, without touching stored titles.
///
/// Groups: A passthrough · B reorder · C index mapping.
final class WindowTitleDisplayTests: XCTestCase {
    private let vscode = "com.microsoft.VSCode"
    private let insiders = "com.microsoft.VSCodeInsiders"
    private let cursor = "com.todesktop.230313mzl4w4u92"

    // MARK: - A. Passthrough

    func testNonEditorBundleUnchanged() {
        XCTAssertEqual(WindowTitleDisplay.displayTitle("a.swift - demo", bundleIdentifier: "com.apple.dt.Xcode"),
                       "a.swift - demo")
    }

    func testNilBundleUnchanged() {
        XCTAssertEqual(WindowTitleDisplay.displayTitle("a.swift - demo", bundleIdentifier: nil),
                       "a.swift - demo")
    }

    func testNoSeparatorUnchanged() {
        XCTAssertEqual(WindowTitleDisplay.displayTitle("demo", bundleIdentifier: vscode), "demo")
    }

    func testEmptyPartUnchanged() {
        XCTAssertEqual(WindowTitleDisplay.displayTitle("a.swift - ", bundleIdentifier: vscode), "a.swift - ")
        XCTAssertEqual(WindowTitleDisplay.displayTitle(" - demo", bundleIdentifier: vscode), " - demo")
    }

    // MARK: - B. Reorder

    func testSwapsFileAndProject() {
        XCTAssertEqual(WindowTitleDisplay.displayTitle("a.swift - demo", bundleIdentifier: vscode),
                       "demo - a.swift")
    }

    func testKeepsTrailingParts() {
        XCTAssertEqual(WindowTitleDisplay.displayTitle("a.swift - demo - Visual Studio Code", bundleIdentifier: vscode),
                       "demo - a.swift - Visual Studio Code")
    }

    func testDirtyMarkerStaysWithFile() {
        XCTAssertEqual(WindowTitleDisplay.displayTitle("● a.swift - demo", bundleIdentifier: vscode),
                       "demo - ● a.swift")
    }

    func testVsCodeInsidersAndCursor() {
        XCTAssertEqual(WindowTitleDisplay.displayTitle("a.swift - demo", bundleIdentifier: insiders),
                       "demo - a.swift")
        XCTAssertEqual(WindowTitleDisplay.displayTitle("a.swift - demo", bundleIdentifier: cursor),
                       "demo - a.swift")
    }

    // MARK: - C. Index mapping

    func testDisplayIndexIdentityWhenUnchanged() {
        let title = "demo"
        XCTAssertEqual(WindowTitleDisplay.displayIndex(0, title: title, bundleIdentifier: vscode), 0)
        XCTAssertEqual(WindowTitleDisplay.displayIndex(3, title: title, bundleIdentifier: "com.apple.Safari"), 3)
    }

    func testDisplayIndexAfterSwap() {
        let title = "ab - cd"
        // "ab" (0,1) → after swap starts at index 5 in "cd - ab"
        XCTAssertEqual(WindowTitleDisplay.displayIndex(0, title: title, bundleIdentifier: vscode), 5)
        XCTAssertEqual(WindowTitleDisplay.displayIndex(1, title: title, bundleIdentifier: vscode), 6)
        // "cd" (5,6) → starts at 0
        XCTAssertEqual(WindowTitleDisplay.displayIndex(5, title: title, bundleIdentifier: vscode), 0)
        XCTAssertEqual(WindowTitleDisplay.displayIndex(6, title: title, bundleIdentifier: vscode), 1)
        // separator stays in the first separator slot
        XCTAssertEqual(WindowTitleDisplay.displayIndex(2, title: title, bundleIdentifier: vscode), 2)
    }
}
