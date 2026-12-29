//
//  ActionPresenter.swift
//  Findera
//

import AppKit

@MainActor
protocol ActionPresenting {
    func prompt(in directory: URL, suggestedName: String, completion: @escaping NewFilePanelController.Completion)
    func showToast(_ message: String, onDismiss: @escaping @MainActor () -> Void)
    func dismissToast()
    func showAutomationAlert(onDismiss: @MainActor () -> Void)
    func showSettings()
    func resignFocus()
}

final class ActionPresenter: ActionPresenting {
    private let newFilePanel = NewFilePanelController()
    private let toast = ToastController()

    func prompt(in directory: URL, suggestedName: String, completion: @escaping NewFilePanelController.Completion) {
        AppActivation.bringToFront()
        newFilePanel.prompt(in: directory, suggestedName: suggestedName, completion: completion)
    }

    func showToast(_ message: String, onDismiss: @escaping @MainActor () -> Void) {
        toast.show(message, avoiding: newFilePanel.visibleFrame, onDismiss: onDismiss)
    }

    func dismissToast() {
        toast.dismiss()
    }

    func showAutomationAlert(onDismiss: @MainActor () -> Void) {
        AppActivation.bringToFront()
        let alert = NSAlert()
        alert.messageText = L10n.text("alert.failed", "The action failed")
        alert.informativeText = ActionError.automationDenied.localizedDescription
        alert.addButton(withTitle: L10n.text("settings.openSystemSettings", "Open System Settings"))
        alert.addButton(withTitle: L10n.text("alert.ok", "OK"))
        if alert.runModal() == .alertFirstButtonReturn {
            AutomationPermission.showSettings()
        } else {
            onDismiss()
        }
    }

    func showSettings() {
        SettingsWindow.show()
    }

    /// Opening a URL can activate the app even when it has no window.
    func resignFocus() {
        guard NSApp.isActive else { return }
        if !NSApp.windows.contains(where: { $0.isVisible && !($0 is ToastPanel) }) {
            NSApp.hide(nil)
        }
    }
}
