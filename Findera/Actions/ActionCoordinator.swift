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
    private let presenter: any ActionPresenting
    private let copyToPasteboard: @MainActor (String) -> Bool

    init(
        settings: AppSettings = .shared,
        presenter: (any ActionPresenting)? = nil,
        copyToPasteboard: @escaping @MainActor (String) -> Bool = { CopyPath.copy($0) }
    ) {
        self.settings = settings
        self.presenter = presenter ?? ActionPresenter()
        self.copyToPasteboard = copyToPasteboard
        super.init()
    }

    func showSettings() {
        presenter.dismissToast()
        presenter.showSettings()
    }

    /// Handles a findera:// URL sent by the extension.
    func handle(_ url: URL) {
        // A terminal may have been installed since the menus were last worked out.
        settings.refreshTerminals()
        do {
            switch try ActionRequestCodec.command(from: url) {
            case .showSettings:
                showSettings()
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
            showSettings()
        case .action(let action, let terminal):
            // The menu bar menu has no Finder context yet, so read it first.
            settings.refreshTerminals()
            do {
                perform(action, terminal: terminal, context: try FinderScriptQuery().context())
            } catch let error as ActionError {
                present(error)
            } catch {
                present(.finderQuery(error.localizedDescription))
            }
        }
    }

    func perform(_ action: AppAction, terminal: TerminalID?, context: FinderContext) {
        presenter.dismissToast()
        switch action {
        case .newFile:
            guard let directory = TargetResolver.directory(for: context) else {
                present(.targetNotFound)
                return
            }
            let suggestedName = NewFileName.uniqueName(in: directory)
            presenter.prompt(in: directory, suggestedName: suggestedName) { [weak self] name in
                self?.finishNewFile(in: directory, name: name)
            }
        case .copyPath:
            let paths = TargetResolver.paths(for: context)
            guard !paths.isEmpty else {
                present(.targetNotFound)
                return
            }
            guard copyToPasteboard(CopyPath.text(for: paths)) else {
                present(.copyPath)
                return
            }
            presenter.resignFocus()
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

    private func finishNewFile(in directory: URL, name: String?) {
        guard let name else {
            presenter.resignFocus()
            return
        }
        do {
            let file = try NewFileService.createFile(named: name, in: directory)
            NSWorkspace.shared.activateFileViewerSelecting([file])
        } catch {
            present(.createFile(error.localizedDescription))
        }
    }

    func present(_ error: ActionError) {
        let onDismiss: @MainActor () -> Void = { [weak self] in self?.presenter.resignFocus() }
        if error == .automationDenied {
            presenter.dismissToast()
            presenter.showAutomationAlert(onDismiss: onDismiss)
        } else {
            presenter.showToast(error.localizedDescription, onDismiss: onDismiss)
        }
    }
}
