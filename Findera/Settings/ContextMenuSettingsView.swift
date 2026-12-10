//
//  ContextMenuSettingsView.swift
//  Findera
//

import SwiftUI

struct ContextMenuSettingsView: View {
    @Bindable var settings: AppSettings

    var body: some View {
        @Bindable var settings = settings
        Form {
            Toggle(isOn: $settings.contextMenuEnabled) {
                Text(L10n.text("settings.contextMenu.show", "Show in Finder context menus"))
            }
            Section(L10n.text("settings.contextMenu.functions", "Functions to show")) {
                ForEach(AppAction.displayOrder, id: \.self) { action in
                    Toggle(isOn: shown(action)) {
                        Text(action.title)
                    }
                }
            }
            .disabled(!settings.contextMenuEnabled)
            Toggle(isOn: $settings.contextMenuUseSubmenu) {
                Text(L10n.text("settings.contextMenu.submenu", "Group under a Findera submenu"))
            }
            .disabled(!settings.contextMenuEnabled)
        }
        .formStyle(.grouped)
    }

    private func shown(_ action: AppAction) -> Binding<Bool> {
        Binding(
            get: { settings.contextMenuActions.contains(action) },
            set: { isShown in
                if isShown {
                    settings.contextMenuActions.insert(action)
                } else {
                    settings.contextMenuActions.remove(action)
                }
            }
        )
    }
}
