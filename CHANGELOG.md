# Changelog

All notable changes to **ANSdkDemo** (AntiNude iOS demo app) are
documented here.

Demo versions track the SDK release the demo is built against.

## [0.9.0] — 2026-05-25

### Changed
- SPM dependency pinned to `https://github.com/AntiNude/an-sdk-ios.git`
  at `exactVersion = 0.9.0` (was `branch = main`). Reproducible builds —
  Xcode no longer pulls whatever happens to be on `main` at the time of
  resolve.
- README: drop `mock in v0.2.x` wording, bump version refs, mention
  NudeNet 320n.

### Notes (history)
- **Pre-0.9** — demo tracked the SDK's `main` branch. It functionally
  ran against the real NudeNet detector from the SDK's 0.3 milestone
  onward, but the project file did not pin a specific tag.
