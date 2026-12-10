//
//  TerminalSettingsView.swift
//  Findera
//

import SwiftUI

struct TerminalSettingsView: View {
    @Bindable var settings: AppSettings

    var body: some View {
        Form {
            Picker(L10n.text("settings.terminals.default", "Default terminal"), selection: defaultTerminal) {
                ForEach(settings.menuTerminals, id: \.self) { terminal in
                    Text(terminal.displayName).tag(terminal)
                }
            }
            Section(L10n.text("settings.terminals.shown", "Terminals shown in menus")) {
                ForEach(settings.installed, id: \.self) { terminal in
                    Toggle(isOn: shown(terminal)) {
                        Text(terminal.displayName)
                    }
                }
            }
        }
        .formStyle(.grouped)
        .onAppear { settings.refreshTerminals() }
    }

    private var defaultTerminal: Binding<TerminalID> {
        Binding(
            get: { settings.defaultTerminal },
            set: { settings.preferredTerminal = $0 }
        )
    }

    private func shown(_ terminal: TerminalID) -> Binding<Bool> {
        Binding(
            get: { settings.shownTerminals?.contains(terminal) ?? settings.installed.contains(terminal) },
            set: { isShown in
                var shown = settings.shownTerminals ?? Set(settings.installed)
                if isShown {
                    shown.insert(terminal)
                } else {
                    shown.remove(terminal)
                }
                settings.shownTerminals = shown
            }
        )
    }
}
