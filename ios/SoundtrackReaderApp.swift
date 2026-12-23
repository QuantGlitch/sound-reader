// Soundtrack Reader: a small iPhone app that shows the web reader and lets it play
// real haptics (a heartbeat, knocks, blows, rumbling carriages) through Core Haptics.
// The page sends messages such as {kind: "heart", strength: 0.8} to the "haptic" handler.

import SwiftUI
import WebKit
import CoreHaptics
import AVFoundation

// Put the address of your GitHub Pages reader here.
let readerURL = URL(string: "https://YOUR-USER-NAME.github.io/YOUR-REPOSITORY/")!

@main
struct SoundtrackReaderApp: App {
    init() {
        // Play the soundtrack even when the ringer switch is on silent.
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .default)
        try? AVAudioSession.sharedInstance().setActive(true)
    }
    var body: some Scene {
        WindowGroup { ReaderView().ignoresSafeArea(edges: .bottom) }
    }
}

struct ReaderView: UIViewRepresentable {
    func makeCoordinator() -> Bridge { Bridge() }

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true                 // camera preview for eye tracking
        config.mediaTypesRequiringUserActionForPlayback = []
        config.userContentController.add(context.coordinator, name: "haptic")
        let web = WKWebView(frame: .zero, configuration: config)
        web.uiDelegate = context.coordinator
        web.allowsBackForwardNavigationGestures = true
        web.load(URLRequest(url: readerURL))
        return web
    }

    func updateUIView(_ web: WKWebView, context: Context) {}
}

final class Bridge: NSObject, WKScriptMessageHandler, WKUIDelegate {
    private var engine: CHHapticEngine?

    override init() {
        super.init()
        guard CHHapticEngine.capabilitiesForHardware().supportsHaptics else { return }
        engine = try? CHHapticEngine()
        engine?.playsHapticsOnly = true
        engine?.resetHandler = { [weak self] in try? self?.engine?.start() }
        try? engine?.start()
    }

    // Messages from the page
    func userContentController(_ controller: WKUserContentController, didReceive message: WKScriptMessage) {
        guard let body = message.body as? [String: Any] else { return }
        let kind = body["kind"] as? String ?? "tap"
        let strength = Float((body["strength"] as? NSNumber)?.doubleValue ?? 0.7)
        let duration = (body["dur"] as? NSNumber)?.doubleValue ?? 0.3
        play(kind: kind, strength: max(0.05, min(1, strength)), duration: duration)
    }

    private func play(kind: String, strength s: Float, duration: Double) {
        guard let engine else { return }
        var events: [CHHapticEvent] = []

        func tap(_ time: TimeInterval, _ intensity: Float, _ sharpness: Float) {
            events.append(CHHapticEvent(eventType: .hapticTransient, parameters: [
                CHHapticEventParameter(parameterID: .hapticIntensity, value: intensity),
                CHHapticEventParameter(parameterID: .hapticSharpness, value: sharpness)
            ], relativeTime: time))
        }
        func hum(_ time: TimeInterval, _ length: TimeInterval, _ intensity: Float, _ sharpness: Float) {
            events.append(CHHapticEvent(eventType: .hapticContinuous, parameters: [
                CHHapticEventParameter(parameterID: .hapticIntensity, value: intensity),
                CHHapticEventParameter(parameterID: .hapticSharpness, value: sharpness)
            ], relativeTime: time, duration: length))
        }

        switch kind {
        case "heart":                       // a soft, deep thump: the page sends the "lub" and the "dub"
            tap(0, s, 0.1)
            hum(0, 0.08, s * 0.6, 0.0)
        case "knock":                       // three knocks on a door
            for i in 0..<3 { tap(Double(i) * 0.22, s, 0.7) }
        case "hit":                         // a blow, a slam, a gunshot
            tap(0, 1, 0.5)
            hum(0.01, 0.35, s * 0.8, 0.05)
        case "rumble":                      // carriages, thunder, a waggon under the arch
            hum(0, duration, s, 0.02)
        default:                            // a latch, a bell, a door handle
            tap(0, s, 0.6)
        }

        do {
            try engine.start()
            let player = try engine.makePlayer(with: CHHapticPattern(events: events, parameters: []))
            try player.start(atTime: CHHapticTimeImmediate)
        } catch { }
    }

    // Give the page the camera for eye tracking (iOS asks you once for the app itself).
    func webView(_ webView: WKWebView,
                 requestMediaCapturePermissionFor origin: WKSecurityOrigin,
                 initiatedByFrame frame: WKFrameInfo,
                 type: WKMediaCaptureType,
                 decisionHandler: @escaping (WKPermissionDecision) -> Void) {
        decisionHandler(.grant)
    }
}
