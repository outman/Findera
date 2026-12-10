//
//  ToastController.swift
//  Findera
//

import AppKit

/// A short message near the top of the screen. It never takes keyboard focus.
final class ToastController {
    static let shared = ToastController()

    private let panel = ToastPanel(
        contentRect: NSRect(x: 0, y: 0, width: 200, height: 44),
        styleMask: [.borderless, .nonactivatingPanel],
        backing: .buffered,
        defer: false
    )
    private let label = NSTextField(labelWithString: "")
    private var dismissTask: Task<Void, Never>?
    private var onDismiss: (@MainActor () -> Void)?

    private init() {
        panel.isFloatingPanel = true
        panel.level = .statusBar
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = false
        panel.hidesOnDeactivate = false
        panel.isReleasedWhenClosed = false

        label.font = .systemFont(ofSize: NSFont.systemFontSize, weight: .medium)
        label.alignment = .center

        let container = NSView()
        label.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(label)
        NSLayoutConstraint.activate([
            label.centerXAnchor.constraint(equalTo: container.centerXAnchor),
            label.centerYAnchor.constraint(equalTo: container.centerYAnchor),
        ])

        if #available(macOS 26.0, *) {
            // Liquid Glass; the view draws its own shadow.
            let glass = NSGlassEffectView(frame: NSRect(x: 0, y: 0, width: 200, height: 44))
            glass.cornerRadius = 22
            glass.contentView = container
            panel.contentView = glass
        } else {
            let hud = NSVisualEffectView(frame: NSRect(x: 0, y: 0, width: 200, height: 44))
            hud.material = .hudWindow
            hud.state = .active
            hud.wantsLayer = true
            hud.layer?.cornerRadius = 22
            hud.layer?.masksToBounds = true
            container.translatesAutoresizingMaskIntoConstraints = false
            hud.addSubview(container)
            NSLayoutConstraint.activate([
                container.centerXAnchor.constraint(equalTo: hud.centerXAnchor),
                container.centerYAnchor.constraint(equalTo: hud.centerYAnchor),
            ])
            panel.contentView = hud
            panel.hasShadow = true
        }
    }

    /// Shows the message for about 1.5 seconds.
    func show(_ text: String, onDismiss: (@MainActor () -> Void)? = nil) {
        label.stringValue = text
        self.onDismiss = onDismiss
        panel.setContentSize(NSSize(width: max(label.intrinsicContentSize.width + 48, 120), height: 44))

        let mouse = NSEvent.mouseLocation
        let screen = NSScreen.screens.first { $0.frame.contains(mouse) } ?? NSScreen.main
        let visible = screen?.visibleFrame ?? NSRect(x: 0, y: 0, width: 1440, height: 900)
        panel.setFrameOrigin(NSPoint(x: visible.midX - panel.frame.width / 2, y: visible.maxY - panel.frame.height - 12))
        panel.orderFrontRegardless()

        dismissTask?.cancel()
        dismissTask = Task { [weak self] in
            try? await Task.sleep(for: .seconds(1.5))
            guard !Task.isCancelled else { return }
            self?.dismiss()
        }
    }

    private func dismiss() {
        panel.orderOut(nil)
        dismissTask = nil
        let onDismiss = self.onDismiss
        self.onDismiss = nil
        onDismiss?()
    }
}

/// A panel that shows without activating the app.
final class ToastPanel: NSPanel {
    override var canBecomeKey: Bool { false }
    override var canBecomeMain: Bool { false }
}
