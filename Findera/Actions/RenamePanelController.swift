//
//  RenamePanelController.swift
//  Findera
//

import AppKit

/// The floating panel that asks for a new file's name.
final class RenamePanelController: NSObject, NSTextFieldDelegate {
    /// nil when cancelled, otherwise the confirmed name.
    typealias Completion = @MainActor (String?) -> Void

    private let panel = RenamePanel(
        contentRect: NSRect(x: 0, y: 0, width: 280, height: 136),
        styleMask: [.borderless],
        backing: .buffered,
        defer: false
    )
    private let input = NSTextField()
    private let errorLabel = NSTextField(labelWithString: "")
    private var file: URL?
    private var completion: Completion?

    override init() {
        super.init()
        buildViews()
    }

    func prompt(for file: URL, completion: @escaping Completion) {
        self.file = file
        self.completion = completion
        input.stringValue = file.lastPathComponent
        errorLabel.stringValue = ""
        placeNearTop()
        panel.makeKeyAndOrderFront(nil)
        selectBaseName()
    }

    private func buildViews() {
        panel.isFloatingPanel = true
        // A floating panel is hidden while the app is inactive, so keep it on screen even when
        // the app couldn't bring itself to the front.
        panel.hidesOnDeactivate = false
        panel.level = .floating
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = false
        panel.isReleasedWhenClosed = false
        panel.isMovableByWindowBackground = false

        let content = NSView()
        let title = NSTextField(labelWithString: L10n.text("rename.title", "New file name"))
        input.bezelStyle = .roundedBezel
        input.delegate = self
        input.cell?.usesSingleLineMode = true
        input.cell?.lineBreakMode = .byTruncatingTail
        errorLabel.textColor = .systemRed
        errorLabel.font = .systemFont(ofSize: NSFont.smallSystemFontSize)
        errorLabel.stringValue = " "
        let cancel = NSButton(title: L10n.text("rename.cancel", "Cancel"), target: self, action: #selector(cancelClicked))
        cancel.keyEquivalent = "\u{1b}"
        let confirm = NSButton(title: L10n.text("rename.confirm", "Rename"), target: self, action: #selector(confirmClicked))
        confirm.keyEquivalent = "\r"

        for view in [title, input, errorLabel, cancel, confirm] as [NSView] {
            view.translatesAutoresizingMaskIntoConstraints = false
            content.addSubview(view)
        }
        NSLayoutConstraint.activate([
            title.topAnchor.constraint(equalTo: content.topAnchor, constant: 16),
            title.leadingAnchor.constraint(equalTo: content.leadingAnchor, constant: 20),
            input.leadingAnchor.constraint(equalTo: title.leadingAnchor),
            input.trailingAnchor.constraint(equalTo: content.trailingAnchor, constant: -20),
            input.topAnchor.constraint(equalTo: title.bottomAnchor, constant: 6),
            errorLabel.topAnchor.constraint(equalTo: input.bottomAnchor, constant: 4),
            errorLabel.leadingAnchor.constraint(equalTo: input.leadingAnchor),
            errorLabel.trailingAnchor.constraint(lessThanOrEqualTo: input.trailingAnchor),
            confirm.leadingAnchor.constraint(greaterThanOrEqualTo: content.leadingAnchor, constant: 20),
            confirm.trailingAnchor.constraint(equalTo: content.trailingAnchor, constant: -20),
            confirm.topAnchor.constraint(equalTo: errorLabel.bottomAnchor, constant: 10),
            confirm.bottomAnchor.constraint(equalTo: content.bottomAnchor, constant: -16),
            cancel.trailingAnchor.constraint(equalTo: confirm.leadingAnchor, constant: -8),
            cancel.centerYAnchor.constraint(equalTo: confirm.centerYAnchor),
        ])

        if #available(macOS 26.0, *) {
            // Liquid Glass; the view draws its own shadow.
            let glass = NSGlassEffectView(frame: NSRect(x: 0, y: 0, width: 280, height: 136))
            glass.cornerRadius = 16
            glass.contentView = content
            panel.contentView = glass
        } else {
            content.wantsLayer = true
            content.layer?.cornerRadius = 12
            content.layer?.backgroundColor = NSColor.windowBackgroundColor.cgColor
            panel.contentView = content
            panel.hasShadow = true
        }
    }

    /// Top center of the screen the pointer is on, under the menu bar.
    private func placeNearTop() {
        let mouse = NSEvent.mouseLocation
        let screen = NSScreen.screens.first { $0.frame.contains(mouse) } ?? NSScreen.main
        let visible = screen?.visibleFrame ?? NSRect(x: 0, y: 0, width: 1440, height: 900)
        panel.setFrameOrigin(NSPoint(x: visible.midX - panel.frame.width / 2, y: visible.maxY - panel.frame.height - 12))
    }

    private func selectBaseName() {
        guard panel.makeFirstResponder(input), let fileName = file?.lastPathComponent else { return }
        // Selects "Notes" in "Notes.txt". A hidden file such as ".gitignore" selects the whole name.
        let base = (fileName as NSString).deletingPathExtension
        let length = base.isEmpty ? fileName.count : base.count
        (input.currentEditor() as? NSTextView)?.selectedRange = NSRange(location: 0, length: length)
    }

    @objc private func confirmClicked() {
        guard let file else { return }
        do {
            let name = try NewFileName.validate(input.stringValue, current: file.lastPathComponent, in: file.deletingLastPathComponent())
            close(name)
        } catch {
            errorLabel.stringValue = error.localizedDescription
            NSSound.beep()
        }
    }

    @objc private func cancelClicked() {
        close(nil)
    }

    private func close(_ name: String?) {
        panel.orderOut(nil)
        let completion = self.completion
        self.completion = nil
        self.file = nil
        completion?(name)
    }

    // Return and Escape in the text field confirm and cancel.
    func control(_ obj: NSControl, textView: NSTextView, doCommandBy commandSelector: Selector) -> Bool {
        switch commandSelector {
        case #selector(NSResponder.insertNewline(_:)):
            confirmClicked()
            return true
        case #selector(NSResponder.cancelOperation(_:)):
            cancelClicked()
            return true
        default:
            return false
        }
    }
}

/// A borderless panel that still accepts typing.
private final class RenamePanel: NSPanel {
    override var canBecomeKey: Bool { true }
}
