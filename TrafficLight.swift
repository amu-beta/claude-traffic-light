import Cocoa

class TrafficLight: NSObject, NSApplicationDelegate {
    var statusItem: NSStatusItem!
    var currentColor = "red"
    var flashTimer: Timer?
    var watchTimer: Timer?
    var flashOn = false
    let stateDir = NSHomeDirectory() + "/.claude/traffic-light-states"
    let staleSeconds: TimeInterval = 3600  // sessions older than this are ignored

    func applicationDidFinishLaunching(_ aNotification: Notification) {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        drawCircle(color: .systemRed)

        let menu = NSMenu()
        menu.addItem(NSMenuItem(title: "Quit", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q"))
        statusItem.menu = menu

        try? FileManager.default.createDirectory(atPath: stateDir, withIntermediateDirectories: true)

        watchTimer = Timer.scheduledTimer(withTimeInterval: 0.3, repeats: true) { _ in
            self.checkState()
        }
    }

    func aggregateState() -> String {
        guard let files = try? FileManager.default.contentsOfDirectory(atPath: stateDir) else {
            return "red"
        }
        let fm = FileManager.default
        let now = Date()
        var hasOrange = false
        var hasGreen = false
        for name in files where name.hasSuffix(".state") {
            let path = stateDir + "/" + name
            if let attrs = try? fm.attributesOfItem(atPath: path),
               let mtime = attrs[.modificationDate] as? Date,
               now.timeIntervalSince(mtime) > staleSeconds {
                try? fm.removeItem(atPath: path)
                continue
            }
            guard let s = try? String(contentsOfFile: path, encoding: .utf8)
                    .trimmingCharacters(in: .whitespacesAndNewlines) else { continue }
            if s == "orange" { hasOrange = true }
            else if s == "green" { hasGreen = true }
        }
        if hasOrange { return "orange" }
        if hasGreen { return "green" }
        return "red"
    }

    func checkState() {
        let state = aggregateState()
        if state != currentColor {
            setColor(state)
        }
    }

    func setColor(_ color: String) {
        DispatchQueue.main.async {
            self.currentColor = color
            self.flashTimer?.invalidate()
            self.flashTimer = nil

            switch color {
            case "green":
                self.flashTimer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { _ in
                    self.flashOn.toggle()
                    self.drawCircle(color: self.flashOn ? .systemGreen : .systemGreen.withAlphaComponent(0.15))
                }
            case "orange":
                self.drawCircle(color: .systemOrange)
            default:
                self.drawCircle(color: .systemRed)
            }
        }
    }

    func drawCircle(color: NSColor) {
        guard let button = statusItem.button else { return }
        let diameter: CGFloat = 10
        let imageSize = diameter + 8
        let image = NSImage(size: NSSize(width: imageSize, height: imageSize))
        let offset = (imageSize - diameter) / 2
        image.isTemplate = false
        image.lockFocus()
        color.setFill()
        let path = NSBezierPath(ovalIn: NSRect(x: offset, y: offset, width: diameter, height: diameter))
        path.fill()
        image.unlockFocus()
        button.image = image
    }
}

let app = NSApplication.shared
let delegate = TrafficLight()
app.delegate = delegate
app.setActivationPolicy(.accessory)
app.run()
