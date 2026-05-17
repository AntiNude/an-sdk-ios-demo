import SwiftUI
import PhotosUI
import ANSdk

struct ContentView: View {
    @State private var pickerItem: PhotosPickerItem?
    @State private var imageData: Data?
    @State private var uiImage: UIImage?
    @State private var result: ScanResult?
    @State private var errorText: String?
    @State private var isScanning = false

    // `@State` initializer fires once per view lifetime, not per render —
    // important because Detector loads the 320n.onnx model at init time and
    // we don't want to repeat that on every body evaluation.
    @State private var clientInit: (client: ANClient?, error: String?) = {
        do {
            let c = try ANClient(
                apiKey: Config.apiKey.isEmpty ? "demo" : Config.apiKey,
                baseURL: Config.baseURL,
                reportToServer: !Config.apiKey.isEmpty
            )
            return (c, nil)
        } catch let e as ANError {
            return (nil, "SDK init failed (\(e.code.rawValue)): \(e.message)")
        } catch {
            return (nil, "SDK init failed: \(error.localizedDescription)")
        }
    }()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("AntiNude SDK Demo")
                    .font(.largeTitle).bold()
                Text("Base URL: \(Config.baseURL.absoluteString)")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                if let msg = clientInit.error {
                    warningCard(msg)
                }
                if Config.apiKey.isEmpty {
                    warningCard("No API key configured. Scans will run on-device but telemetry is disabled. Set AN_API_KEY in Config.swift to report verdicts.")
                }

                PhotosPicker(
                    selection: $pickerItem,
                    matching: .images,
                    photoLibrary: .shared()
                ) {
                    Text(imageData == nil ? "Pick an image" : "Pick another image")
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(Color.accentColor)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                }
                .onChange(of: pickerItem) { newItem in
                    Task { await loadImage(from: newItem) }
                }
                if let img = uiImage {
                    Image(uiImage: img)
                        .resizable()
                        .scaledToFit()
                        .frame(maxHeight: 240)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                if let bytes = imageData {
                    Text("Size: \(bytes.count / 1024) KB")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Button(action: scan) {
                    Text(isScanning ? "Scanning…" : "Scan")
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(canScan ? Color.accentColor : Color.gray)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                }
                .disabled(!canScan)

                if let r = result {
                    resultCard(r)
                }
                if let e = errorText {
                    warningCard(e)
                }
            }
            .padding()
        }
    }

    private var canScan: Bool {
        !isScanning && imageData != nil && clientInit.client != nil
    }

    private func loadImage(from item: PhotosPickerItem?) async {
        guard let item else { return }
        result = nil
        errorText = nil
        do {
            guard let data = try await item.loadTransferable(type: Data.self) else { return }
            imageData = data
            uiImage = UIImage(data: data)
        } catch {
            errorText = "Failed to load image: \(error.localizedDescription)"
        }
    }

    private func scan() {
        guard let data = imageData, let client = clientInit.client else { return }
        isScanning = true
        result = nil
        errorText = nil
        Task {
            defer { isScanning = false }
            do {
                result = try await client.scanImage(data)
            } catch let e as ANError {
                errorText = "\(e.code.rawValue) (HTTP \(e.statusCode)): \(e.message)"
            } catch {
                errorText = error.localizedDescription
            }
        }
    }

    @ViewBuilder
    private func resultCard(_ r: ScanResult) -> some View {
        let safe = r.verdict == "safe"
        VStack(alignment: .leading, spacing: 6) {
            Text(r.verdict.uppercased())
                .font(.title2).bold()
                .foregroundStyle(safe ? Color.green : Color.red)
            if let c = r.topCategory { Text("Top category: \(c)") }
            if let s = r.topScore {
                Text(String(format: "Score: %.2f", s))
            }
            if let dets = r.detections, !dets.isEmpty {
                Divider()
                Text("Detections (\(dets.count))").font(.subheadline).bold()
                ForEach(Array(dets.enumerated()), id: \.offset) { _, d in
                    Text(String(format: "  %.2f  %@", d.score, d.category))
                        .font(.system(.caption, design: .monospaced))
                }
            }
            if let id = r.requestId {
                Text("Request: \(id)").font(.caption).foregroundStyle(.secondary)
            }
            Text("Latency: \(r.latencyMs) ms")
                .font(.caption).foregroundStyle(.secondary)
            Text("Model: \(r.modelVersion)")
                .font(.caption).foregroundStyle(.secondary)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(
            RoundedRectangle(cornerRadius: 12).stroke(Color.secondary.opacity(0.3))
        )
    }

    @ViewBuilder
    private func warningCard(_ text: String) -> some View {
        Text(text)
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.orange.opacity(0.15))
            .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}
