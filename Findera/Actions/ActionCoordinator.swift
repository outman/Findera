//
//  ActionCoordinator.swift
//  Findera
//

import AppKit
import OSLog

/// Runs the three functions, from the extension's requests or from the menu bar menu.
final class ActionCoordinator: NSObject {
    private let log = Logger(subsystem: "cn.basecrypto.Findera", category: "app")
    private let settings: AppSettings
    private let finderQuery: FinderScriptQuery
    private let renamePanel = RenamePanelController()

    init(settings: AppSettings = .shared, finderQuery: FinderScriptQuery = FinderScriptQuery()) {
        self.settings = settings
        self.finderQuery = finderQuery
        super.init()
    }

    /// Handles a findera:// URL sent by the extension.
    func handle(_ url: URL) {
        // A terminal may have been installed since the menus were last worked out.
        settings.refreshTerminals()
        do {
            switch try ActionRequestCodec.command(from: url) {
            case .showSettings:
                SettingsWindow.show()
            case .perform(let request):
                perform(request.action, terminal: request.terminal, context: request.context)
            }
        } catch {
            log.error("Rejected request: \(String(describing: error), privacy: .public)")
        }
    }

    @objc func performMenuCommand(_ sender: NSMenuItem) {
        guard let command = MenuCommand(menuItem: sender) else { return }
        switch command {
        case .settings:
            SettingsWindow.show()
        case .action(let action, let terminal):
            // The menu bar menu has no Finder context yet, so read it first.
            settings.refreshTerminals()
            do {
                perform(action, terminal: terminal, context: try finderQuery.context())
            } catch let error as ActionError {
                present(error)
            } catch {
                present(.finderQuery(error.localizedDescription))
            }
        }
    }

    func perform(_ action: AppAction, terminal: TerminalID?, context: FinderContext) {
        switch action {
        case .newFile:
            // Only this function takes keyboard input.
            AppActivation.bringToFront()
            guard let directory = TargetResolver.directory(for: context) else {
                present(.targetNotFound)
                return
            }
            do {
                let file = try NewFileService.createFile(in: directory)
                renamePanel.prompt(for: file) { [weak self] name in
                    self?.finishNewFile(file, name: name)
                }
            } catch {
                present(.createFile(error.localizedDescription))
            }
        case .copyPath:
            let paths = TargetResolver.paths(for: context)
            guard !paths.isEmpty else {
                present(.targetNotFound)
                return
            }
            CopyPath.copy(CopyPath.text(for: paths))
            let text = paths.count == 1
                ? L10n.text("toast.copied.one", "Path copied")
                : L10n.format("toast.copied.many", "%lld paths copied", paths.count)
            ToastController.shared.show(text) { [weak self] in
                self?.resignFocus()
            }
        case .openTerminal:
            guard let directory = TargetResolver.directory(for: context) else {
                present(.targetNotFound)
                return
            }
            let terminal = terminal ?? settings.defaultTerminal
            Task {
                do {
                    try await OpenTerminalService.open(directory, in: terminal, registry: settings.registry)
                } catch let error as ActionError {
                    present(error)
                } catch {
                    present(.openTerminal(error.localizedDescription))
                }
            }
        }
    }

    private func finishNewFile(_ file: URL, name: String?) {
        if let name, name != file.lastPathComponent {
            do {
                _ = try NewFileService.rename(file, to: name)
            } catch {
                present(.renameFile(error.localizedDescription))
            }
        }
        NSWorkspace.shared.activateFileViewerSelecting([file])
    }

    /// Opening the URL can bring the app to the front although it has no window, so give the
    /// focus back once the toast is gone.
    private func resignFocus() {
        guard NSApp.isActive else { return }
        let hasVisibleWindows = NSApp.windows.contains { $0.isVisible && !($0 is ToastPanel) }
        if !hasVisibleWindows {
            NSApp.hide(nil)
        }
    }

    private func present(_ error: ActionError) {
        AppActivation.bringToFront()
        let alert = NSAlert()
        alert.messageText = L10n.text("alert.failed", "The action failed")
        alert.informativeText = error.errorDescription ?? ""
        if error == .automationDenied {
            alert.addButton(withTitle: L10n.text("settings.openSystemSettings", "Open System Settings"))
        }
        alert.addButton(withTitle: L10n.text("alert.ok", "OK"))
        if alert.runModal() == .alertFirstButtonReturn, error == .automationDenied {
            AutomationPermission.showSettings()
        }
    }
}
