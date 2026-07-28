import AppKit
import SwiftUI

final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApplication.shared.setActivationPolicy(.accessory)
    }
}

@main
struct TemperatureMenuBarApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @StateObject private var sensor = TemperatureMonitor()

    var body: some Scene {
        MenuBarExtra {
            Text(sensor.temperatureText)
            Text(sensor.status)

            if let port = sensor.port {
                Text(port)
            }

            Divider()

            Button("Reconnect") {
                sensor.reconnect()
            }

            Button("Quit") {
                NSApplication.shared.terminate(nil)
            }
            .keyboardShortcut("q")
        } label: {
            Text("🌡 \(sensor.temperatureText)")
                .monospacedDigit()
        }
        .menuBarExtraStyle(.menu)
    }
}
