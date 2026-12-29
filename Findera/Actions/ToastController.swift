//
//  ToastController.swift
//  Findera
//

import AppKit

/// Shows an error without taking focus. Only an explicit request for details opens a dialog.
final class ToastController: NSObject {
    private static let minWidth: CGFloat = 160
    private static let minHeight: CGFloat = 44
    private static let maxTextWidth: CGFloat = 360
    private static let iconSpacing: CGFloat = 8
    private static let horizontalPadding: CGFloat = 18
    private static let verticalPadding: CGFloat = 12

    private let panel = ToastPanel(
        contentRect: NSRect(x: 0, y: 0, width: 200, height: 44),
        styleMask: [.borderless, .nonactivatingPanel],
        backing: .buffered,
        defer: false
    )
    private let iconView = NSImageView()
    private let label = NSTextField(wrappingLabelWithString: "")
    private let detailsButton = NSButton(title: L10n.text("toast.details", "Details…"), target: nil, action: nil)
    private var dismissTask: Task<Void, Never>?
    private var onDismiss: (@MainActor () -> Void)?

    var canHide: Bool { panel.canHide }

    override init() {
        super.init()
        panel.isFloatingPanel = true
        panel.level = .statusBar
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = false
        panel.hidesOnDeactivate = false
        // Returning focus to Finder hides the app, which must not hide an active error toast.
        panel.canHide = false
        panel.isReleasedWhenClosed = false

        let symbolConfig = NSImage.SymbolConfiguration(pointSize: NSFont.systemFontSize, weight: .medium)
        iconView.image = NSImage(systemSymbolName: "exclamationmark.circle.fill", accessibilityDescription: nil)?
            .withSymbolConfiguration(symbolConfig)
        iconView.contentTintColor = .systemRed
        iconView.setContentHuggingPriority(.required, for: .horizontal)
        iconView.setContentCompressionResistancePriority(.required, for: .horizontal)

        label.font = .systemFont(ofSize: NSFont.systemFontSize, weight: .medium)
        label.alignment = .natural
        label.lineBreakMode = .byWordWrapping
        label.preferredMaxLayoutWidth = Self.maxTextWidth

        detailsButton.target = self
        detailsButton.action = #selector(showDetails)
        detailsButton.controlSize = .small
        detailsButton.isHidden = true
        detailsButton.setContentCompressionResistancePriority(.required, for: .horizontal)
        let stack = NSStackView(views: [iconView, label, detailsButton])
        stack.orientation = .horizontal
        stack.alignment = .centerY
        stack.spacing = Self.iconSpacing
        stack.translatesAutoresizingMaskIntoConstraints = false

        let container = NSView()
        container.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.centerXAnchor.constraint(equalTo: container.centerXAnchor),
            stack.centerYAnchor.constraint(equalTo: container.centerYAnchor),
            stack.leadingAnchor.constraint(greaterThanOrEqualTo: container.leadingAnchor, constant: Self.horizontalPadding),
            stack.trailingAnchor.constraint(lessThanOrEqualTo: container.trailingAnchor, constant: -Self.horizontalPadding),
            stack.topAnchor.constraint(greaterThanOrEqualTo: container.topAnchor, constant: Self.verticalPadding),
            stack.bottomAnchor.constraint(lessThanOrEqualTo: container.bottomAnchor, constant: -Self.verticalPadding),
            label.widthAnchor.constraint(lessThanOrEqualToConstant: Self.maxTextWidth),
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
                container.leadingAnchor.constraint(equalTo: hud.leadingAnchor),
                container.trailingAnchor.constraint(equalTo: hud.trailingAnchor),
                container.topAnchor.constraint(equalTo: hud.topAnchor),
                container.bottomAnchor.constraint(equalTo: hud.bottomAnchor),
            ])
            panel.contentView = hud
            panel.hasShadow = true
        }
    }

    func show(
        _ text: String,
        avoiding obstacle: NSRect? = nil,
        duration: Duration? = nil,
        onDismiss: (@MainActor () -> Void)? = nil
    ) {
        dismiss()
        self.onDismiss = onDismiss
        let size = prepare(text)
        panel.setContentSize(size)
        updateCornerRadius(for: size.height)
        panel.setFrameOrigin(PanelPlacement.origin(for: panel.frame.size, avoiding: obstacle))
        panel.orderFrontRegardless()

        // Give the user more time to open the full message.
        let delay = duration ?? .seconds(detailsButton.isHidden ? 2.5 : 8)
        dismissTask = Task { [weak self] in
            do { try await Task.sleep(for: delay) } catch { return }
            guard !Task.isCancelled, let self else { return }
            let completion = self.onDismiss
            self.clear()
            completion?()
        }
    }

    /// Superseding an error must not give away focus belonging to the next action.
    func dismiss() {
        dismissTask?.cancel()
        clear()
    }

    private func clear() {
        guard dismissTask != nil else { return }
        dismissTask = nil
        onDismiss = nil
        panel.orderOut(nil)
    }

    func prepare(_ text: String) -> NSSize {
        label.stringValue = text
        let bounds = NSSize(width: Self.maxTextWidth, height: .greatestFiniteMagnitude)
        label.maximumNumberOfLines = 0
        label.cell?.truncatesLastVisibleLine = false
        let fullSize = label.sizeThatFits(bounds)
        label.maximumNumberOfLines = 3
        label.cell?.truncatesLastVisibleLine = true
        let textSize = label.sizeThatFits(bounds)
        detailsButton.isHidden = fullSize.height <= textSize.height
        let buttonWidth = detailsButton.isHidden ? 0 : detailsButton.fittingSize.width + Self.iconSpacing
        let iconWidth = iconView.image == nil ? 0 : max(iconView.fittingSize.width, 16) + Self.iconSpacing
        let width = max(ceil(textSize.width + iconWidth + buttonWidth) + Self.horizontalPadding * 2, Self.minWidth)
        let height = max(ceil(textSize.height) + Self.verticalPadding * 2, Self.minHeight)
        return NSSize(width: width, height: height)
    }

    @objc private func showDetails() {
        guard let alert = makeDetailsAlert() else { return }
        let completion = onDismiss
        dismiss()
        AppActivation.bringToFront()
        alert.runModal()
        completion?()
    }

    func makeDetailsAlert() -> NSAlert? {
        guard !detailsButton.isHidden else { return nil }
        let alert = NSAlert()
        alert.messageText = L10n.text("alert.failed", "The action failed")
        alert.addButton(withTitle: L10n.text("alert.ok", "OK"))
        let scroll = NSTextView.scrollableTextView()
        scroll.frame.size = NSSize(width: 420, height: 180)
        scroll.borderType = .bezelBorder
        if let textView = scroll.documentView as? NSTextView {
            textView.isEditable = false
            textView.isSelectable = true
            textView.font = .systemFont(ofSize: NSFont.systemFontSize)
            textView.textContainerInset = NSSize(width: 4, height: 6)
            textView.string = label.stringValue
            alert.accessoryView = scroll
        } else {
            alert.informativeText = label.stringValue
        }
        return alert
    }

    private func updateCornerRadius(for height: CGFloat) {
        let radius: CGFloat = height <= 48 ? height / 2 : 16
        if #available(macOS 26.0, *) {
            (panel.contentView as? NSGlassEffectView)?.cornerRadius = radius
        } else {
            panel.contentView?.layer?.cornerRadius = radius
        }
    }
}

/// A panel that shows without activating the app.
final class ToastPanel: NSPanel {
    override var canBecomeKey: Bool { false }
    override var canBecomeMain: Bool { false }
}
