//
//  ActionCoordinatorTests.swift
//  FinderaTests
//

import AppKit
import Testing
@testable import Findera

@MainActor
struct ActionCoordinatorTests {
    private let presenter = RecordingPresenter()
    private let folder = URL(fileURLWithPath: "/Users/me/Notes/", isDirectory: true)

    @Test func copyPathSucceedsSilentlyAndResignsFocus() {
        var copiedText: String?
        let coordinator = makeCoordinator { text in
            copiedText = text
            return true
        }
        let context = FinderContext(targeted: folder, items: [folder.appendingPathComponent("a.txt")])
        coordinator.perform(.copyPath, terminal: nil, context: context)

        #expect(copiedText == "/Users/me/Notes/a.txt")
        #expect(presenter.events == [.resign])
    }

    @Test func copyPathFailureResignsFocusOnlyAfterDismissal() {
        let coordinator = makeCoordinator { _ in false }
        coordinator.perform(.copyPath, terminal: nil, context: FinderContext(targeted: folder))
        #expect(presenter.events == [.toast(ActionError.copyPath.localizedDescription)])

        presenter.onDismiss?()
        #expect(presenter.events.last == .resign)
    }

    @Test func newFileClearsAnEarlierErrorBeforePrompting() {
        let coordinator = makeCoordinator()
        coordinator.present(.copyPath)
        coordinator.perform(.newFile, terminal: nil, context: FinderContext(targeted: folder))

        #expect(presenter.events == [.toast(ActionError.copyPath.localizedDescription), .dismiss, .prompt])
        #expect(presenter.onDismiss == nil)
    }

    @Test func successfulRetryClearsErrorAndResignsOnlyOnce() {
        let coordinator = makeCoordinator()
        coordinator.present(.copyPath)
        coordinator.perform(.copyPath, terminal: nil, context: FinderContext(targeted: folder))

        #expect(presenter.events == [.toast(ActionError.copyPath.localizedDescription), .dismiss, .resign])
    }

    @Test(arguments: AppAction.allCases)
    func missingTargetShowsErrorToast(action: AppAction) {
        makeCoordinator().perform(action, terminal: nil, context: FinderContext())
        #expect(presenter.events == [.toast(ActionError.targetNotFound.localizedDescription)])
    }

    @Test func openingSettingsClearsAnEarlierError() {
        checkSettingsPresentation { $0.showSettings() }
    }

    @Test func settingsURLClearsAnEarlierError() {
        checkSettingsPresentation { $0.handle(ActionRequestCodec.settingsURL) }
    }

    @Test func settingsMenuCommandClearsAnEarlierError() {
        let item = NSMenuItem()
        item.identifier = NSUserInterfaceItemIdentifier(MenuCommand.settings.identifier)
        checkSettingsPresentation { $0.performMenuCommand(item) }
    }

    private func checkSettingsPresentation(_ open: (ActionCoordinator) -> Void) {
        let coordinator = makeCoordinator()
        coordinator.present(.copyPath)
        open(coordinator)

        #expect(presenter.events == [.toast(ActionError.copyPath.localizedDescription), .dismiss, .settings])
        #expect(presenter.onDismiss == nil)
    }

    @Test func operationalErrorsShowToastWhileAutomationDeniedShowsAlert() {
        let coordinator = makeCoordinator()
        let errors: [ActionError] = [
            .targetNotFound, .copyPath, .finderQuery("boom"), .terminalNotFound(.ghostty),
            .createFile("permission denied"), .openTerminal("launch failed"),
        ]
        for error in errors {
            coordinator.present(error)
        }
        #expect(presenter.events == errors.map { .toast($0.localizedDescription) })

        coordinator.present(.automationDenied)
        #expect(presenter.events.suffix(3) == [.dismiss, .alert, .resign])
    }

    private func makeCoordinator(
        copyToPasteboard: @escaping @MainActor (String) -> Bool = { _ in true }
    ) -> ActionCoordinator {
        let settings = AppSettings(
            defaults: makeDefaults(),
            sharedDefaults: nil,
            registry: TerminalRegistry(appURLs: [:])
        )
        return ActionCoordinator(settings: settings, presenter: presenter, copyToPasteboard: copyToPasteboard)
    }
}

@MainActor
private final class RecordingPresenter: ActionPresenting {
    enum Event: Equatable {
        case toast(String), dismiss, alert, prompt, settings, resign
    }

    var events: [Event] = []
    var onDismiss: (@MainActor () -> Void)?

    func prompt(in directory: URL, suggestedName: String, completion: @escaping NewFilePanelController.Completion) {
        events.append(.prompt)
    }

    func showToast(_ message: String, onDismiss: @escaping @MainActor () -> Void) {
        events.append(.toast(message))
        self.onDismiss = onDismiss
    }

    func dismissToast() {
        if onDismiss != nil { events.append(.dismiss) }
        onDismiss = nil
    }

    func showAutomationAlert(onDismiss: @MainActor () -> Void) {
        events.append(.alert)
        onDismiss()
    }

    func showSettings() {
        events.append(.settings)
    }

    func resignFocus() {
        events.append(.resign)
    }
}
