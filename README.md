# AntiNude SDK iOS — Demo

Minimal SwiftUI app that demonstrates [an-sdk-ios](https://github.com/AntiNude/an-sdk-ios) v0.2.x. Pick a photo, run on-device scan, see the verdict — and a record appears in your AntiNude dashboard.

## Requirements

- Xcode 15+
- iOS 16+ (uses `PhotosPicker`)

## One-time setup

Xcode project files are intentionally not committed (they're noisy and hard to merge). Create the project locally:

1. **Xcode → File → New → Project…**
   - Template: **iOS / App**
   - Product Name: `ANSdkDemo`
   - Interface: **SwiftUI**
   - Language: **Swift**
   - Save it into this repo directory (overwriting nothing important).
2. Delete the auto-generated `ContentView.swift` and `ANSdkDemoApp.swift`, then **drag** the files from `ANSdkDemo/` (this folder) into the project navigator — choose "Create groups", target: ANSdkDemo.
3. **File → Add Package Dependencies…**, paste `https://github.com/AntiNude/an-sdk-ios.git`, select **Up to Next Major** from `0.2.0`, add to the `ANSdkDemo` target.
4. Add the photo library usage description in **Signing & Capabilities → Info** (or `Info.plist`):
   - Key: `NSPhotoLibraryUsageDescription`
   - Value: `Pick an image to scan with the AntiNude SDK demo.`
5. Configure your API key:
   ```sh
   cp ANSdkDemo/Config.example.swift ANSdkDemo/Config.swift
   ```
   Open `Config.swift` and replace `ak_live_REPLACE_ME` with a real key from [https://antinude.site/keys](https://antinude.site/keys). `Config.swift` is gitignored.
6. **Run** on a simulator or device.

## What it does

- Uses `PhotosPicker` to grab a `Data` from the library.
- Calls `client.scanImage(data)` — inference runs on-device (mock in v0.2), only the verdict is reported to `/api/v1/scan`.
- Renders verdict (safe/unsafe), top category, score, request id, latency, model version.

## Disable telemetry

```swift
private let client = ANClient(
    apiKey: Config.apiKey,
    baseURL: Config.baseURL,
    reportToServer: false
)
```
