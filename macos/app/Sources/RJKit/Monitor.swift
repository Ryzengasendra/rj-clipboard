import AppKit

/// Watches a pasteboard; macOS gives no notification, so it is polled.
public final class Monitor {
    private let pasteboard: NSPasteboard
    private let onCopy: (Formats, String) -> Void
    private var lastChange: Int
    private var timer: Timer?

    public init(pasteboard: NSPasteboard, onCopy: @escaping (Formats, String) -> Void) {
        self.pasteboard = pasteboard
        self.onCopy = onCopy
        lastChange = pasteboard.changeCount
    }

    public func start() {
        let timer = Timer(timeInterval: 0.5, repeats: true) { [weak self] _ in self?.poll() }
        RunLoop.main.add(timer, forMode: .common)
        self.timer = timer
    }

    public func poll() {
        let change = pasteboard.changeCount
        guard change != lastChange else { return }
        lastChange = change
        guard let formats = Pasteboard.read(pasteboard) else { return }
        // the best guess there is: macOS does not say who copied
        onCopy(formats, NSWorkspace.shared.frontmostApplication?.bundleIdentifier ?? "")
    }

    /// Put something on the pasteboard without recording it as a new copy.
    public func write(_ formats: Formats) {
        Pasteboard.write(formats, to: pasteboard)
        lastChange = pasteboard.changeCount
    }
}
