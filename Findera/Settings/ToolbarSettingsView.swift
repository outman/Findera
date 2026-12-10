//
//  ToolbarSettingsView.swift
//  Findera
//

import SwiftUI

struct ToolbarSettingsView: View {
    @State private var extensionOn = false
    @State private var enableFailed = false
    @State private var confirmingRestart = false

    var body: some View {
        Form {
            Section {
                Label(
                    extensionOn
                        ? L10n.text("settings.extension.on", "The Finder extension is on.")
                        : L10n.text("settings.extension.off", "The Finder extension is off."),
                    systemImage: extensionOn ? "checkmark.circle.fill" : "circle"
                )
            }
            Section {
                VStack(alignment: .leading, spacing: 4) {
                    ForEach(Array(steps.enumerated()), id: \.offset) { _, step in
                        Text(step)
                    }
                }
                .font(.callout)
                HStack {
                    Button(L10n.text("settings.extension.enable", "Turn On")) {
                        do {
                            try ExtensionStatus.enable()
                            extensionOn = true
                        } catch {
                            enableFailed = true
                        }
                    }
                    .disabled(extensionOn)
                    Button(L10n.text("settings.openSystemSettings", "Open System Settings")) {
                        ExtensionStatus.showManagementInterface()
                    }
                    Button(L10n.text("settings.extension.restartFinder", "Restart Finder")) {
                        confirmingRestart = true
                    }
                }
            }
        }
        .formStyle(.grouped)
        .onAppear { extensionOn = ExtensionStatus.isEnabled }
        .alert(
            L10n.text("alert.failed", "The action failed"),
            isPresented: $enableFailed
        ) {
            Button(L10n.text("alert.ok", "OK"), role: .cancel) {}
        } message: {
            Text(L10n.text("settings.extension.enableFailed", "Can't turn on the extension. Open System Settings and allow it there."))
        }
        .confirmationDialog(
            L10n.text("settings.extension.restartFinder.title", "Restart Finder?"),
            isPresented: $confirmingRestart,
            titleVisibility: .visible
        ) {
            Button(L10n.text("settings.extension.restartFinder", "Restart Finder"), role: .destructive) {
                ExtensionStatus.restartFinder()
            }
        } message: {
            Text(L10n.text("settings.extension.restartFinder.message", "Open Finder windows close and reopen."))
        }
    }

    private var steps: [String] {
        L10n.text(
            "settings.extension.steps",
            "1. Run Findera once.\n2. In System Settings, open General → Login Items & Extensions → Extensions, find Findera under By App, and turn on its Finder extension.\n3. Restart Finder if the button doesn't appear.\n4. In Finder, choose View → Customize Toolbar… and drag Findera into the toolbar."
        ).components(separatedBy: "\n")
    }
}
