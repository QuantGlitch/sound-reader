# Soundtrack Reader: iPhone app with haptics

This small app shows the same reader page you host on GitHub Pages. It adds what Safari can't do: a pulse you feel in your hand (his heartbeat, knocks, blows, passing carriages), and sound that plays even when the ringer switch is on silent.

You need a Mac with Xcode (free from the Mac App Store) and your iPhone with a USB cable. A free Apple ID is enough. With a free Apple ID the app works on your phone for 7 days, then you run it from Xcode again. A paid Apple Developer account ($99 a year) removes that limit.

## Steps

1. In Xcode choose **File › New › Project › iOS › App**.
   Name it `SoundtrackReader`, set Interface to **SwiftUI** and Language to **Swift**.
2. In the left-hand list, delete the two files Xcode made (`SoundtrackReaderApp.swift` and `ContentView.swift`; choose "Move to Trash").
   Then drag this folder's `SoundtrackReaderApp.swift` into the project.
3. Open `SoundtrackReaderApp.swift` and put your GitHub Pages address in `readerURL`.
   For example: `https://yourname.github.io/sound-reader/`
4. Click the project at the top of the list, then the **SoundtrackReader** target.
   - **General › Minimum Deployments:** iOS 16.0 or later.
   - **Info tab:** add the key **Privacy - Camera Usage Description** with the text `Eye tracking follows the line you are reading.`
   - **Signing & Capabilities:** tick "Automatically manage signing" and choose your Apple ID as the Team.
5. Plug in your iPhone, choose it at the top of the Xcode window, and press the ▶ Run button.
   The first time, iPhone asks you to trust the developer: **Settings › General › VPN & Device Management**.
   It also asks you to switch on **Developer Mode**: **Settings › Privacy & Security**.

In the app the **Pulse** button is on by default. Haptics also need **Settings › Sounds & Haptics › System Haptics** to be on.

When you update the page on GitHub, the app picks up the change by itself. You only rebuild in Xcode when this Swift file changes.
