# AntiNude SDK iOS — Demo

Minimal SwiftUI app that demonstrates [an-sdk-ios](https://github.com/AntiNude/an-sdk-ios) **v0.9.0**. Pick a photo, run the on-device scan, see the verdict — and a record appears in your AntiNude dashboard.

> The Xcode project pins the SDK to `exactVersion: 0.9.0`. To upgrade later, change `XCRemoteSwiftPackageReference` in `ANSdkDemo.xcodeproj/project.pbxproj` (or via Xcode → Package Dependencies).

## Requirements

- Xcode 15+
- iOS 16+ (uses `PhotosPicker`)

## Run it

1. Clone:
   ```sh
   git clone https://github.com/AntiNude/an-sdk-ios-demo.git
   cd an-sdk-ios-demo
   ```
2. Create your local `Config.swift` (gitignored — keeps your API key off GitHub):
   ```sh
   cp ANSdkDemo/ANSdkDemo/Config.example.swift ANSdkDemo/ANSdkDemo/Config.swift
   ```
   Open `ANSdkDemo/ANSdkDemo/Config.swift` and replace `ak_live_REPLACE_ME` with a key from [https://antinude.site/keys](https://antinude.site/keys).
3. Open `ANSdkDemo/ANSdkDemo.xcodeproj` in Xcode.
4. Xcode will resolve the `ANSdk` Swift Package automatically (see Package Dependencies in the navigator).
5. Pick an iOS Simulator (iPhone 15 or any iOS 16+ device) and **Run** (⌘R).

Pick an image → tap **Scan** → see the verdict card and a new entry in `https://antinude.site/stats`.

## What it does

- Uses `PhotosPicker` to grab a `Data` from the library.
- Calls `client.scanImage(data)` — inference runs **on-device** using NudeNet 320n (~12 MB ONNX model bundled with the SDK). Image bytes never leave the phone; only the verdict and per-class scores are reported to `/api/v1/scan`.
- Renders verdict (safe/unsafe), top category, score, request id, latency, model version.

## Disable telemetry

```swift
private let client = ANClient(
    apiKey: Config.apiKey,
    baseURL: Config.baseURL,
    reportToServer: false
)
```

With `reportToServer: false` the SDK runs the classifier locally and returns the result without any network call — useful for offline testing or when you don't want the scan to show up in the dashboard.

## Files

- `ANSdkDemo/ANSdkDemo.xcodeproj` — Xcode project.
- `ANSdkDemo/ANSdkDemo/ANSdkDemoApp.swift` — app entry.
- `ANSdkDemo/ANSdkDemo/ContentView.swift` — the SwiftUI view.
- `ANSdkDemo/ANSdkDemo/Config.example.swift` — template; copy to `Config.swift` (gitignored) and add your key.
