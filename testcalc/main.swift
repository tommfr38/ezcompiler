import AppKit

final class Calc: NSObject, NSApplicationDelegate {
    var window: NSWindow!
    let display = NSTextField(labelWithString: "0")
    var current = "0", stored: Double?, op: String?, fresh = true

    let rows: [[String]] = [["C", "±", "%", "÷"], ["7", "8", "9", "×"], ["4", "5", "6", "−"], ["1", "2", "3", "+"], ["0", ".", "="]]

    func applicationDidFinishLaunching(_ n: Notification) {
        let w: CGFloat = 80, h: CGFloat = 64, pad: CGFloat = 8
        let size = NSSize(width: 4 * w + 5 * pad, height: 5 * h + 6 * pad + 90)
        window = NSWindow(contentRect: NSRect(origin: .zero, size: size), styleMask: [.titled, .closable, .miniaturizable],
                          backing: .buffered, defer: false)
        window.title = "Calculator"
        window.backgroundColor = NSColor(white: 0.12, alpha: 1)
        window.center()
        let root = window.contentView!

        display.frame = NSRect(x: pad * 2, y: size.height - 84, width: size.width - pad * 4, height: 70)
        display.alignment = .right
        display.font = .monospacedDigitSystemFont(ofSize: 44, weight: .light)
        display.textColor = .white
        display.lineBreakMode = .byClipping
        root.addSubview(display)

        for (r, row) in rows.enumerated() {
            var x = pad
            for label in row {
                let wide = label == "0"
                let bw = wide ? 2 * w + pad : w
                let b = NSButton(frame: NSRect(x: x, y: pad + CGFloat(4 - r) * (h + pad), width: bw, height: h))
                b.title = label
                b.font = .systemFont(ofSize: 24, weight: .medium)
                b.isBordered = false
                b.wantsLayer = true
                b.layer?.cornerRadius = 14
                let isOp = "÷×−+=".contains(label), isTop = ["C", "±", "%"].contains(label)
                b.layer?.backgroundColor = (isOp ? NSColor.systemOrange : isTop ? NSColor(white: 0.45, alpha: 1) : NSColor(white: 0.25, alpha: 1)).cgColor
                b.attributedTitle = NSAttributedString(string: label, attributes: [.foregroundColor: NSColor.white, .font: NSFont.systemFont(ofSize: 24, weight: .medium)])
                b.target = self; b.action = #selector(tap(_:))
                root.addSubview(b)
                x += bw + pad
            }
        }
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)

        NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [self] e in
            let map: [String: String] = ["*": "×", "/": "÷", "-": "−", "\r": "=", "\u{3}": "=", "\u{7f}": "C", "\u{1b}": "C"]
            guard let c = e.characters, let ch = c.first.map(String.init) else { return e }
            let key = map[ch] ?? ch
            if "0123456789.+−×÷=%C".contains(key) { press(key); return nil }
            return e
        }
    }

    @objc func tap(_ s: NSButton) { press(s.title) }

    func value() -> Double { Double(current) ?? 0 }
    func show(_ v: Double) {
        if v.isNaN || v.isInfinite { current = "Error"; display.stringValue = current; return }
        current = v == v.rounded() && abs(v) < 1e15 ? String(Int(v)) : String(format: "%.10g", v)
        display.stringValue = current
    }

    func apply() {
        guard let a = stored, let o = op else { return }
        let b = value()
        switch o { case "+": show(a + b); case "−": show(a - b); case "×": show(a * b); default: show(b == 0 ? .nan : a / b) }
    }

    func press(_ k: String) {
        if current == "Error" && k != "C" { return }
        switch k {
        case "C": current = "0"; stored = nil; op = nil; fresh = true; display.stringValue = "0"
        case "±": show(-value())
        case "%": show(value() / 100)
        case "+", "−", "×", "÷":
            if op != nil && !fresh { apply() }
            stored = value(); op = k; fresh = true
        case "=":
            apply(); stored = nil; op = nil; fresh = true
        case ".":
            if fresh { current = "0."; fresh = false } else if !current.contains(".") { current += "." }
            display.stringValue = current
        default:
            if fresh || current == "0" { current = k; fresh = false } else if current.count < 15 { current += k }
            display.stringValue = current
        }
    }
}

let app = NSApplication.shared
app.setActivationPolicy(.regular)
let delegate = Calc()
app.delegate = delegate
app.run()
