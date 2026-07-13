# WindowTitleDisplay — Specs

## Summary

VS Code / Cursor window titles put the open file before the workspace (`file - project`).
`WindowTitleDisplay` rewrites that for the switcher tile label to `project - file`, scoped to known
editor bundle IDs. Stored `Window.title` is unchanged.

## Behavior & edge cases

- **Target apps only**: `com.microsoft.VSCode`, `com.microsoft.VSCodeInsiders`,
  `com.todesktop.230313mzl4w4u92` (Cursor; Nightly shares this id). Other apps pass through.
- **No separator**: title with no ` - ` is returned unchanged (workspace-only / empty editor).
- **Two+ parts**: first two ` - `-separated parts swap; any trailing parts stay in place
  (e.g. `file - project - Visual Studio Code` → `project - file - Visual Studio Code`).
- **Empty parts**: titles that would produce an empty segment around ` - ` are left unchanged.
- **Nil / unknown bundle id**: no rewrite.
- **Search highlights**: `displayIndex` maps Character indices from the raw title into the rewritten
  string so yellow match spans stay correct after the swap.

## Test scenarios

Mirrors `WindowTitleDisplayTests.swift` 1:1.

### A. Passthrough
- **testNonEditorBundleUnchanged** — other apps keep the raw title.
- **testNilBundleUnchanged** — nil bundle id → no rewrite.
- **testNoSeparatorUnchanged** — workspace-only title stays as-is.
- **testEmptyPartUnchanged** — malformed empty segment → unchanged.

### B. Reorder
- **testSwapsFileAndProject** — `file - project` → `project - file`.
- **testKeepsTrailingParts** — swaps only the first two parts.
- **testDirtyMarkerStaysWithFile** — `● file - project` → `project - ● file`.
- **testVsCodeInsidersAndCursor** — Insiders + Cursor bundle ids both rewrite.

### C. Index mapping
- **testDisplayIndexIdentityWhenUnchanged** — passthrough titles map index → same index.
- **testDisplayIndexAfterSwap** — indices in each part land in the swapped display positions.
