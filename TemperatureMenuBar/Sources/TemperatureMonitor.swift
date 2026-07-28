import Darwin
import Foundation

final class TemperatureMonitor: ObservableObject {
    @Published private(set) var temperature: Double?
    @Published private(set) var status = "Searching for Arduino…"
    @Published private(set) var port: String?

    var temperatureText: String {
        guard let temperature else {
            return "— °C"
        }

        return String(format: "%.1f °C", temperature)
    }

    private var serialHandle: FileHandle?
    private var retryTimer: Timer?
    private var incomingData = Data()

    init() {
        reconnect()

        retryTimer = Timer.scheduledTimer(withTimeInterval: 2, repeats: true) {
            [weak self] _ in
            if self?.serialHandle == nil {
                self?.connect()
            }
        }
    }

    deinit {
        retryTimer?.invalidate()
        closePort()
    }

    func reconnect() {
        closePort()
        temperature = nil
        status = "Searching for Arduino…"
        connect()
    }

    private func connect() {
        guard serialHandle == nil else {
            return
        }

        guard let detectedPort = findArduinoPort() else {
            port = nil
            status = "Arduino disconnected"
            return
        }

        guard let handle = openSerialPort(detectedPort) else {
            port = detectedPort
            status = "Port unavailable"
            return
        }

        port = detectedPort
        status = "Waiting for data…"
        serialHandle = handle

        handle.readabilityHandler = { [weak self] readableHandle in
            let data = readableHandle.availableData

            DispatchQueue.main.async {
                guard let self else {
                    return
                }

                if data.isEmpty {
                    self.closePort()
                    self.status = "Arduino disconnected"
                } else {
                    self.consume(data)
                }
            }
        }
    }

    private func findArduinoPort() -> String? {
        let devices = (try? FileManager.default.contentsOfDirectory(atPath: "/dev")) ?? []

        return devices
            .filter { $0.hasPrefix("cu.usbmodem") }
            .sorted()
            .map { "/dev/\($0)" }
            .first
    }

    private func openSerialPort(_ path: String) -> FileHandle? {
        let descriptor = Darwin.open(path, O_RDWR | O_NOCTTY | O_NONBLOCK)
        guard descriptor >= 0 else {
            return nil
        }

        var settings = termios()
        guard tcgetattr(descriptor, &settings) == 0 else {
            Darwin.close(descriptor)
            return nil
        }

        cfmakeraw(&settings)
        cfsetspeed(&settings, speed_t(B9600))
        settings.c_cflag |= tcflag_t(CLOCAL | CREAD)
        settings.c_cflag &= ~tcflag_t(CSTOPB | PARENB)
        settings.c_cflag = (settings.c_cflag & ~tcflag_t(CSIZE)) | tcflag_t(CS8)

        guard tcsetattr(descriptor, TCSANOW, &settings) == 0 else {
            Darwin.close(descriptor)
            return nil
        }

        var controlLines = Int32(TIOCM_DTR | TIOCM_RTS)
        _ = ioctl(descriptor, TIOCMBIS, &controlLines)
        _ = fcntl(descriptor, F_SETFL, 0)

        return FileHandle(
            fileDescriptor: descriptor,
            closeOnDealloc: true
        )
    }

    private func consume(_ data: Data) {
        incomingData.append(data)

        while let newline = incomingData.firstIndex(of: 0x0A) {
            let lineData = incomingData[..<newline]
            incomingData.removeSubrange(...newline)

            guard let line = String(data: lineData, encoding: .utf8),
                  let marker = [
                      "degrees C:",
                      "degress C:"
                  ].compactMap({ line.range(of: $0) }).first else {
                continue
            }

            let valueText = line[marker.upperBound...]
                .trimmingCharacters(in: .whitespacesAndNewlines)

            if let value = Double(valueText) {
                temperature = value
                status = "Connected"
            }
        }
    }

    private func closePort() {
        serialHandle?.readabilityHandler = nil
        try? serialHandle?.close()
        serialHandle = nil
        incomingData.removeAll(keepingCapacity: true)
    }
}
